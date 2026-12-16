import 'package:flutter/material.dart';

import 'shell_bottom_bar.dart';

/// Riel lateral de navegación para ventanas anchas (>= 600 dp, S18),
/// equivalente a `AggNavigationRail.kt` de la app original: superficie del
/// tema, cabecera con el «+» circular primario y los cuatro destinos
/// centrados verticalmente entre dos espaciadores flexibles.
class ShellNavigationRail extends StatelessWidget {
  const ShellNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onAdd;

  /// Ancho estándar del riel Material 3.
  static const double width = 80;
  static const double _addSize = 48;
  static const double _headerPadding = 12;
  static const double _itemHeight = 56;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final destinations = ShellDestination.values;
    final minimumHeight = (_addSize + _headerPadding * 2) +
        _itemHeight * destinations.length;
    final header = SizedBox(
      height: _addSize + _headerPadding * 2,
      child: Center(child: _RailAddButton(onTap: onAdd)),
    );
    final items = <Widget>[
      for (var i = 0; i < destinations.length; i++)
        _ShellRailNavigationItem(
          key: Key('shell_tab_$i'),
          destination: destinations[i],
          selected: currentIndex == i,
          onTap: () => onDestinationSelected(i),
        ),
    ];
    return Material(
      key: const Key('shell_rail_surface'),
      color: scheme.surface,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: width,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxHeight >= minimumHeight) {
                return Column(
                  children: <Widget>[
                    header,
                    const Spacer(),
                    ...items,
                    const Spacer(),
                  ],
                );
              }
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    header,
                    ...items,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RailAddButton extends StatelessWidget {
  const _RailAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Nueva transacción',
      child: GestureDetector(
        key: const Key('shell_rail_add_button'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            Icons.add_rounded,
            size: 28,
            color: scheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _ShellRailNavigationItem extends StatelessWidget {
  const _ShellRailNavigationItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: SizedBox(
        height: ShellNavigationRail._itemHeight,
        width: ShellNavigationRail.width,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                selected
                    ? destination.selectedIcon
                    : destination.unselectedIcon,
                size: 24,
                color: tint,
              ),
              const SizedBox(height: 3),
              Text(
                destination.label,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tint,
                  fontSize: 11,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: 0,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
