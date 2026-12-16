import 'dart:async';

import 'package:agg/ui/adaptive/agg_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/history_pending_delete.dart';
import '../../domain/use_cases/delete_history_movement_use_case.dart';
import '../../domain/use_cases/load_history_use_case.dart';
import '../view_models/history_messages.dart';
import '../view_models/history_view_model.dart';
import '../widgets/history_category_dialog.dart';
import '../widgets/history_empty_view.dart';
import '../widgets/history_error_view.dart';
import '../widgets/history_filter_bar.dart';
import '../widgets/history_list_view.dart';
import '../widgets/history_loading_view.dart';

/// Pantalla «Historial» sobre los datos remotos (S8, S13, S16).
class HistoryPage extends StatelessWidget {
  const HistoryPage({
    super.key,
    this.onEditMovement,
    this.onDataChanged,
    this.refreshListenable,
  });

  /// Abre la edición y devuelve `true` si guardó cambios (S8).
  final Future<bool> Function(String movementId)? onEditMovement;

  /// Aviso al inicio para recargar cuando cambia el historial (S8).
  final void Function()? onDataChanged;

  /// Señal externa para recargar sin perder la lista visible (S8).
  final Listenable? refreshListenable;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HistoryViewModel>(
      create: (context) => HistoryViewModel(
        loadUseCase: context.read<LoadHistoryUseCase>(),
        deleteUseCase: context.read<DeleteHistoryMovementUseCase>(),
        onDataChanged: onDataChanged,
      )..load(),
      child: ScaffoldMessenger(
        child: _HistoryView(
          onEditMovement: onEditMovement,
          onDataChanged: onDataChanged,
          refreshListenable: refreshListenable,
        ),
      ),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView({
    this.onEditMovement,
    this.onDataChanged,
    this.refreshListenable,
  });

  final Future<bool> Function(String movementId)? onEditMovement;
  final void Function()? onDataChanged;
  final Listenable? refreshListenable;

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  late HistoryViewModel _viewModel;
  StreamSubscription<HistoryEvent>? _eventsSubscription;
  int? _activeSnackbarToken;
  int? _activeSnackbarGeneration;
  int _snackbarGeneration = 0;
  final Set<int> _undoneTokens = <int>{};
  bool _initialized = false;
  bool? _wasTickerEnabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _viewModel = context.read<HistoryViewModel>();
      _eventsSubscription = _viewModel.events.listen(_onEvent);
      widget.refreshListenable?.addListener(_onExternalRefresh);
    }
    final enabled = TickerMode.valuesOf(context).enabled;
    final pending = _viewModel.pendingDelete;
    if (!enabled && pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || TickerMode.valuesOf(context).enabled) {
          return;
        }
        _commitPendingOnLeave(pending);
      });
    }
    if (enabled && _wasTickerEnabled == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_viewModel.refresh());
        }
      });
    }
    _wasTickerEnabled = enabled;
  }

  void _onExternalRefresh() {
    if (!mounted) {
      return;
    }
    unawaited(_viewModel.refresh());
  }

  void _commitPendingOnLeave(HistoryPendingDelete pending) {
    if (_undoneTokens.contains(pending.token)) {
      return;
    }
    final current = _viewModel.pendingDelete;
    if (current == null || current.token != pending.token) {
      return;
    }
    _activeSnackbarToken = null;
    _activeSnackbarGeneration = null;
    unawaited(_viewModel.completeDelete(pending.token, undo: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
    });
  }

  @override
  void dispose() {
    widget.refreshListenable?.removeListener(_onExternalRefresh);
    _eventsSubscription?.cancel();
    super.dispose();
  }

  void _onEvent(HistoryEvent event) {
    if (!mounted) {
      return;
    }
    switch (event) {
      case HistoryErrorMessage(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
    }
  }

  void _syncPendingSnackbar(HistoryPendingDelete? pending) {
    if (pending == null || pending.token == _activeSnackbarToken) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final current = _viewModel.pendingDelete;
      if (current == null || current.token != pending.token) {
        return;
      }
      _showUndoSnackbar(current);
    });
  }

  void _showUndoSnackbar(HistoryPendingDelete pending) {
    final messenger = ScaffoldMessenger.of(context);
    final replacing = _activeSnackbarToken != null;
    final generation = ++_snackbarGeneration;
    _activeSnackbarToken = pending.token;
    _activeSnackbarGeneration = generation;
    if (replacing) {
      messenger.hideCurrentSnackBar();
    }
    final controller = messenger.showSnackBar(
      SnackBar(
        content: const Text(HistoryMessages.undoMessage),
        duration: const Duration(seconds: 6),
        persist: false,
        showCloseIcon: true,
        action: SnackBarAction(
          label: HistoryMessages.undo,
          onPressed: () => _undo(pending),
        ),
      ),
    );
    unawaited(
      controller.closed.then((reason) async {
        if (!mounted ||
            _activeSnackbarGeneration != generation ||
            _activeSnackbarToken != pending.token) {
          return;
        }
        _activeSnackbarToken = null;
        _activeSnackbarGeneration = null;
        if (reason != SnackBarClosedReason.timeout &&
            reason != SnackBarClosedReason.dismiss) {
          return;
        }
        if (_undoneTokens.contains(pending.token)) {
          return;
        }
        final current = _viewModel.pendingDelete;
        if (current == null || current.token != pending.token) {
          return;
        }
        await _viewModel.completeDelete(pending.token, undo: false);
      }),
    );
  }

  void _undo(HistoryPendingDelete pending) {
    _undoneTokens.add(pending.token);
    final result = _viewModel.completeDelete(pending.token, undo: true);
    _activeSnackbarToken = null;
    _activeSnackbarGeneration = null;
    unawaited(result);
  }

  Future<void> _openCategoryDialog(HistoryViewModel viewModel) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => HistoryCategoryDialog(
        categories: viewModel.categories,
        onSelect: (id) {
          Navigator.of(dialogContext).pop();
          viewModel.setCategory(id);
        },
        onCancel: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  Future<void> _openDateRangeDialog(HistoryViewModel viewModel) async {
    final filter = viewModel.filter;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: filter.from != null && filter.to != null
          ? DateTimeRange(start: filter.from!, end: filter.to!)
          : null,
      helpText: HistoryMessages.dateDialogTitle,
      cancelText: HistoryMessages.cancel,
      confirmText: HistoryMessages.apply,
      saveText: HistoryMessages.apply,
    );
    if (picked != null && mounted) {
      viewModel.setDateRange(picked.start, picked.end);
    }
  }

  Future<void> _openEdit(String movementId) async {
    final onEditMovement = widget.onEditMovement;
    final edited =
        onEditMovement == null ? false : await onEditMovement(movementId);
    if (!mounted || !edited) {
      return;
    }
    await _viewModel.refresh();
    if (mounted) {
      widget.onDataChanged?.call();
    }
  }

  void _requestDelete(String movementId) {
    unawaited(_viewModel.requestDelete(movementId));
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HistoryViewModel>();
    _syncPendingSnackbar(viewModel.pendingDelete);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final categoryName = viewModel.filter.categoryId == null
        ? null
        : viewModel.categoryFor(viewModel.filter.categoryId!)?.name;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          HistoryMessages.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        actions: <Widget>[
          IconButton(
            key: const Key('history_category_filter_icon'),
            tooltip: HistoryMessages.searchCategory,
            onPressed: () => _openCategoryDialog(viewModel),
            icon: Icon(
              Icons.search_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      body: switch (viewModel.status) {
        HistoryStatus.loading => const HistoryLoadingView(),
        HistoryStatus.error => HistoryErrorView(
            message: viewModel.errorMessage ?? HistoryMessages.loadError,
            onRetry: viewModel.load,
          ),
        HistoryStatus.data || HistoryStatus.empty =>
          AggAdaptiveBuilder(
            builder: (context, size) {
              final content = Column(
                children: <Widget>[
                  HistoryFilterBar(
                    type: viewModel.filter.type,
                    categoryName: categoryName,
                    from: viewModel.filter.from,
                    to: viewModel.filter.to,
                    hasFilters: viewModel.hasFilters,
                    onType: viewModel.setType,
                    onDateFilter: () => _openDateRangeDialog(viewModel),
                    onCategoryFilter: () => _openCategoryDialog(viewModel),
                    onClearFilters: viewModel.clearFilters,
                  ),
                  Expanded(
                    child: viewModel.isEmpty
                        ? HistoryEmptyView(message: viewModel.emptyMessage)
                        : HistoryListView(
                            months: viewModel.months,
                            categoryFor: viewModel.categoryFor,
                            accountFor: viewModel.accountFor,
                            onEdit: _openEdit,
                            onDelete: _requestDelete,
                          ),
                  ),
                ],
              );
              if (size == AggWindowSize.compact) {
                return content;
              }
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  key: const Key('history_wide_column'),
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SizedBox(width: double.infinity, child: content),
                ),
              );
            },
          ),
      },
    );
  }
}
