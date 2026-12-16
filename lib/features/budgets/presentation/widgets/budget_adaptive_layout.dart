import 'package:agg/ui/adaptive/agg_breakpoints.dart';
import 'package:flutter/material.dart';

/// Cuerpo adaptable de «Presupuesto» (S18): en compacto conserva la columna
/// única con su padding de 18 dp; en ancho (>= 600 dp) deja las píldoras
/// arriba y reparte el presupuesto y la meta en dos columnas iguales con
/// 24 dp de separación y desplazamiento independiente.
class BudgetAdaptiveLayout extends StatelessWidget {
  const BudgetAdaptiveLayout({
    super.key,
    required this.tabs,
    required this.generalCard,
    required this.categorySection,
    required this.savingsCard,
  });

  final Widget tabs;
  final Widget generalCard;
  final Widget categorySection;
  final Widget savingsCard;

  @override
  Widget build(BuildContext context) {
    return AggAdaptiveBuilder(
      builder: (context, size) {
        if (size != AggWindowSize.wide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                tabs,
                const SizedBox(height: 14),
                generalCard,
                const SizedBox(height: 16),
                categorySection,
                const SizedBox(height: 16),
                savingsCard,
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              tabs,
              const SizedBox(height: 14),
              Expanded(
                child: Row(
                  key: const Key('budget_wide_layout'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        key: const Key('budget_pane_budget'),
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            generalCard,
                            const SizedBox(height: 16),
                            categorySection,
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: SingleChildScrollView(
                        key: const Key('budget_pane_savings'),
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[savingsCard],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
