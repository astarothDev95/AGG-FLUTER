import 'package:flutter/material.dart';

/// Destinos de la barra inferior de la app original, limitados a las pantallas
/// que existen en esta etapa.
enum AggBottomDestination { home, history }

/// Marca que oculta la barra inferior heredada cuando la pantalla se monta
/// dentro del shell de cuatro pestañas (T5).
class AggBottomBarScope extends InheritedWidget {
  const AggBottomBarScope({
    super.key,
    required this.hidden,
    required super.child,
  });

  final bool hidden;

  static bool isHidden(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AggBottomBarScope>()
          ?.hidden ??
      false;

  @override
  bool updateShouldNotify(AggBottomBarScope oldWidget) =>
      hidden != oldWidget.hidden;
}

/// Barra inferior compacta de la app Android original: destinos a los costados
/// y el botón elevado de alta centrado sobre el borde superior.
class AggBottomBar extends StatelessWidget {
  const AggBottomBar({
    super.key,
    required this.selected,
    required this.onHome,
    required this.onHistory,
    required this.onAdd,
    this.showHome = true,
    this.showHomeLabel = true,
  });

  final AggBottomDestination selected;
  final VoidCallback onHome;
  final VoidCallback onHistory;
  final VoidCallback onAdd;

  /// Oculta el destino Inicio cuando la ruta actual no tiene una pantalla de
  /// inicio separada.
  final bool showHome;

  /// En el historial se conserva el ícono de Inicio sin repetir su rótulo.
  final bool showHomeLabel;

  @override
  Widget build(BuildContext context) {
    if (AggBottomBarScope.isHidden(context)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Divider(
              height: 1,
              thickness: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
            SizedBox(
              height: 68,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: showHome
                            ? _AggNavigationItem(
                                key: const Key('bottom_nav_home'),
                                icon: Icons.home_rounded,
                                label: showHomeLabel ? 'Inicio' : null,
                                semanticLabel: 'Inicio',
                                selected:
                                    selected == AggBottomDestination.home,
                                onTap: onHome,
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 112),
                      Expanded(
                        child: _AggNavigationItem(
                          key: const Key('bottom_nav_history'),
                          icon: Icons.receipt_long_rounded,
                          label: 'Historial',
                          semanticLabel: 'Historial',
                          selected: selected == AggBottomDestination.history,
                          onTap: onHistory,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: -12,
                    child: Semantics(
                      button: true,
                      label: 'Registrar movimiento',
                      child: GestureDetector(
                        key: const Key('bottom_nav_add'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onAdd,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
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
                            const SizedBox(height: 2),
                            Text(
                              'Registrar movimiento',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AggNavigationItem extends StatelessWidget {
  const _AggNavigationItem({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String? label;
  final String semanticLabel;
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
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: tint),
            if (label != null) ...[
              const SizedBox(height: 3),
              Text(
                label!,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tint,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  height: 1.1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
