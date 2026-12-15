import 'package:agg/features/transactions/domain/use_cases/create_transaction_account_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_category_use_case.dart';
import 'package:agg/features/transactions/domain/models/saved_transaction.dart';
import 'package:agg/features/transactions/domain/use_cases/load_transaction_form_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/save_transaction_use_case.dart';
import 'package:agg/features/transactions/presentation/pages/transaction_form_page.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'transaction_form_harness.dart';

class TransactionFormTestApp {
  const TransactionFormTestApp(this.router, this.results);

  final GoRouter router;
  final List<bool?> results;
}

Future<TransactionFormTestApp> pumpTransactionForm(
  WidgetTester tester,
  TransactionFormHarness harness, {
  String? movementId,
  void Function(SavedTransaction)? onSaved,
  bool settle = true,
  ThemeData? theme,
  bool open = true,
}) async {
  final results = <bool?>[];
  final path = movementId == null ? '/transaccion' : '/transaccion/$movementId';
  final router = GoRouter(
    initialLocation: '/prueba',
    routes: <RouteBase>[
      GoRoute(
        path: '/prueba',
        builder: (context, state) => Scaffold(
          body: Center(
            child: FilledButton(
              key: const Key('open_transaction_form'),
              onPressed: () async {
                results.add(await context.push<bool>(path));
              },
              child: const Text('Abrir formulario'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/transaccion',
        builder: (context, state) => TransactionFormPage(onSaved: onSaved),
      ),
      GoRoute(
        path: '/transaccion/:id',
        builder: (context, state) => TransactionFormPage(
          movementId: state.pathParameters['id'],
          onSaved: onSaved,
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: <SingleChildWidget>[
        Provider<LoadTransactionFormUseCase>.value(value: harness.loadUseCase),
        Provider<SaveTransactionUseCase>.value(value: harness.saveUseCase),
        Provider<CreateTransactionCategoryUseCase>.value(
          value: harness.createCategoryUseCase,
        ),
        Provider<CreateTransactionAccountUseCase>.value(
          value: harness.createAccountUseCase,
        ),
      ],
      child: MaterialApp.router(
        theme: theme ?? AggTheme.light(),
        routerConfig: router,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  if (open) {
    await tester.tap(find.byKey(const Key('open_transaction_form')));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }
  return TransactionFormTestApp(router, results);
}

Future<void> ensureAndTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> fillValidForm(
  WidgetTester tester, {
  String amount = '100,50',
  String? categoryId = 'e1',
  String? accountId = 'a1',
}) async {
  await tester.enterText(find.byKey(const Key('transaction_amount_field')), amount);
  if (categoryId != null) {
    await ensureAndTap(tester, find.byKey(Key('transaction_quick_category_$categoryId')));
  }
  if (accountId != null) {
    await ensureAndTap(tester, find.byKey(const Key('transaction_account_dropdown')));
    await tester.tap(find.text(accountId == 'a1' ? 'Efectivo' : 'Tarjeta').last);
    await tester.pumpAndSettle();
  }
}
