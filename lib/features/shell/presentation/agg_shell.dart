import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../ui/adaptive/agg_breakpoints.dart';
import '../../../ui/agg_bottom_bar.dart';
import 'widgets/shell_bottom_bar.dart';
import 'widgets/shell_navigation_rail.dart';

/// Contenedor del shell de cuatro pestañas; cada rama conserva su estado (S12).
/// Bajo 600 dp mantiene la barra inferior; desde 600 dp muestra el riel lateral
/// y oculta la barra (S18).
class AggShell extends StatelessWidget {
  const AggShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return AggBottomBarScope(
      hidden: true,
      child: AggAdaptiveBuilder(
        builder: (context, size) {
          final isWide = size == AggWindowSize.wide;
          void onDestinationSelected(int index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
          return Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (isWide)
                  ShellNavigationRail(
                    key: const Key('shell_navigation_rail'),
                    currentIndex: navigationShell.currentIndex,
                    onDestinationSelected: onDestinationSelected,
                    onAdd: () => context.push('/registrar'),
                  ),
                Expanded(
                  key: const Key('shell_content'),
                  child: navigationShell,
                ),
              ],
            ),
            bottomNavigationBar: isWide
                ? null
                : ShellBottomBar(
                    currentIndex: navigationShell.currentIndex,
                    onDestinationSelected: onDestinationSelected,
                    onAdd: () => context.push('/registrar'),
                  ),
          );
        },
      ),
    );
  }
}
