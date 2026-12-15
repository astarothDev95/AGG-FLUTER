import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../ui/agg_bottom_bar.dart';
import 'widgets/shell_bottom_bar.dart';

/// Contenedor del shell de cuatro pestañas; cada rama conserva su estado (S12).
class AggShell extends StatelessWidget {
  const AggShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return AggBottomBarScope(
      hidden: true,
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: ShellBottomBar(
          currentIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          onAdd: () => context.push('/registrar'),
        ),
      ),
    );
  }
}
