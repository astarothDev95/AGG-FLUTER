import 'package:agg/ui/adaptive/agg_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el límite ancho es 600 dp: 599 compacto, 600 y 601 anchos', () {
    expect(AggBreakpoints.forWidth(599), AggWindowSize.compact);
    expect(AggBreakpoints.forWidth(600), AggWindowSize.wide);
    expect(AggBreakpoints.forWidth(601), AggWindowSize.wide);
    expect(AggBreakpoints.isWide(599), isFalse);
    expect(AggBreakpoints.isWide(600), isTrue);
    expect(AggBreakpoints.isWide(601), isTrue);
    expect(AggBreakpoints.wideMinWidth, 600);
  });

  testWidgets('AggAdaptiveBuilder expone la clase de ancho desde MediaQuery',
      (tester) async {
    Future<AggWindowSize> sizeAt(double width) async {
      late AggWindowSize result;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: Size(width, 800)),
          child: AggAdaptiveBuilder(
            builder: (context, size) {
              result = size;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return result;
    }

    expect(await sizeAt(599), AggWindowSize.compact);
    expect(await sizeAt(600), AggWindowSize.wide);
    expect(await sizeAt(601), AggWindowSize.wide);
  });
}
