import 'package:flutter/material.dart';

/// Destinos de la barra inferior en el orden de la app original (S12).
enum ShellDestination {
  home('Inicio', Icons.home_rounded, Icons.home_outlined),
  history('Historial', Icons.receipt_long_rounded, Icons.receipt_long_outlined),
  budget('Presupuesto', Icons.bar_chart_rounded, Icons.bar_chart_outlined),
  more('Más', Icons.more_horiz_rounded, Icons.more_horiz_outlined);

  const ShellDestination(this.label, this.selectedIcon, this.unselectedIcon);

  final String label;
  final IconData selectedIcon;
  final IconData unselectedIcon;
}

/// Barra inferior con cuatro pestañas y el botón circular elevado «+» al
/// centro, sin texto visible debajo (S12).
class ShellBottomBar extends StatelessWidget {
  const ShellBottomBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final destinations = ShellDestination.values;
    const half = 2;

    Widget item(int index) {
      final destination = destinations[index];
      return Expanded(
        child: _ShellNavigationItem(
          key: Key('shell_tab_$index'),
          destination: destination,
          selected: currentIndex == index,
          onTap: () => onDestinationSelected(index),
        ),
      );
    }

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
                      for (var i = 0; i < half; i++) item(i),
                      const SizedBox(width: 72),
                      for (var i = half; i < destinations.length; i++) item(i),
                    ],
                  ),
                  Positioned(
                    top: -12,
                    child: Semantics(
                      button: true,
                      label: 'Nueva transacción',
                      child: GestureDetector(
                        key: const Key('shell_add_button'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onAdd,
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

class _ShellNavigationItem extends StatelessWidget {
  const _ShellNavigationItem({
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
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? destination.selectedIcon : destination.unselectedIcon,
              size: 22,
              color: tint,
            ),
            const SizedBox(height: 3),
            Text(
              destination.label,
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
        ),
      ),
    );
  }
}
