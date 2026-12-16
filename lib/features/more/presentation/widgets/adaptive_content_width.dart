import 'package:flutter/material.dart';

import '../../../../ui/adaptive/agg_breakpoints.dart';

/// Centra el contenido en ventanas anchas con un ancho máximo de 720 dp (S18).
class AdaptiveContentWidth extends StatelessWidget {
  const AdaptiveContentWidth({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AggAdaptiveBuilder(
      builder: (context, size) {
        if (!enabled || size == AggWindowSize.compact) {
          return child;
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final width =
                constraints.maxWidth > 720 ? 720.0 : constraints.maxWidth;
            return Center(
              child: SizedBox(
                key: const Key('wide_content_width'),
                width: width,
                height: constraints.maxHeight,
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}
