# AGG Flutter — parity with the original Android app under the course rubric

Objective: track the work that makes the Flutter Android app functionally equivalent to the original Android app in `../AGG` (Jetpack Compose) while meeting the course rubric already recorded in `odd/tasks/agg-remote.md` (S1–S8, T1–T10) and the visual identity in `odd/tasks/agg-original-ui.md` (S1–S2, T1–T3). Branch: `feature/agg-android`.
Status: **delivered** on commit `7c4692a` (tasks T1–T12 completed; final verification in T12 and `docs/PLAN.md` section 9.3), plus adaptive layout and app name implemented in `510472d`, `2bae9d4`, `dca45dc`, `0bd4e97`, `30befd0`, `d4ecec8` (T13–T18 done; T19 partial, phone verification pending; verification recorded in `docs/PLAN.md` section 9.3). Original facts were verified read-only against `../AGG/app/src/main/java/com/agg/app/` and `../AGG/app/src/main/res/values/`; rubric context in `docs/PLAN.md` sections 3–6 and `supabase/schema.sql`. This documentation read-back is uncommitted (parent owns commits).

## Specs

S1 — Original design identity (human words)
> «ya ingrese pero que es ese diseño horrible no seguiste el diseño de la app original»
- Acceptance: the visual identity requirement is the one already recorded in `odd/tasks/agg-original-ui.md` S1; no new requirement is added here.
- Check: as in `odd/tasks/agg-original-ui.md` (already exercised in its T1–T3); the remaining parity screens are checked in T12.

S2 — Compare against the old app on the human's phone (human words)
> «si la veo se parece mucho pero no está igual lo compare con la antigua que tengo en mi telefono puedes validar?»
- Acceptance: the Flutter app is validated against the original app the human has on their phone, not by visual similarity alone.
- Check: side-by-side comparison on the physical phone, recorded in T12; every difference is either fixed or recorded as an explicit rubric adaptation (S13–S17).

S3 — Functional equivalence and rubric compliance (human words)
> «La aplicacion debe ser equivalente en funcionalidad y cumplir con los requisitos de la rúbrica»
- Acceptance: the functional areas S6–S12 match the original, while the rubric requirements recorded in `odd/tasks/agg-remote.md` S1–S8 remain satisfied.
- Check: T12 rubric walkthrough plus the test suite recorded there and in `odd/tasks/agg-remote.md` T10.

S4 — Equivalent to the old app, adapted to the rubric (human words)
> «lo mismo debe ser equivalente a la vieja funcionalmente hablando adaptando a lo indicado en la rúbrica»
- Acceptance: functional equivalence is kept wherever the rubric does not dictate otherwise; adaptations are limited to S13–S17 and each is recorded with its rationale.
- Check: T12 walkthrough; read back of S13–S17 against the second-stage document inputs.

S5 — Name for the greeting (human decision)
- Human decision: for the greeting «Hola, Danny» (original template `Hola, %1$s 👋`), the human chose «Pedir nombre al registrarse».
- Verified original behaviour (correction to the handoff note): the original has no accounts and derives the greeting name from the OS profile user name (API 33+), else the owner part of the device name after ` de `/` of `, else «Usuario»; it does not ask for a name.
- Acceptance: sign-up asks for a name, stores it in Supabase user metadata and Home greets with it; fallback stays «Usuario» when metadata is absent.
- Check: test proving sign-up writes the name to user metadata and Home renders `Hola, <name> 👋`; read back against S6.

S6 — Home parity (a)
- Verified original facts: header with AGG mark and greeting; balance card «Balance actual» = all-time income minus expenses («Ingresos menos gastos acumulados»); month metrics «Ingresos» and «Gastos»; «Gastos por categoría» card whose donut draws every expense category of the current month and whose legend lists the top 4 by month expense with rounded percentage share of the month expense total (empty state «Aún no hay gastos este mes»); hide-amounts toggle on the balance card masks every dashboard amount with «••••»; «Resumen del mes» comparison rule (correction for precision): previous-month expenses missing or zero → «Sin gastos del mes anterior para comparar.», else `percent = round((previous − current) / previous × 100)`, `0` → «Has gastado lo mismo que el mes anterior.», `> 0` → «Has gastado %1$d%% menos que el mes anterior.», `< 0` → «Has gastado %1$d%% más que el mes anterior.».
- Acceptance: same figures, labels, comparison rule, mask/toggle and greeting source per S5.
- Check: pure-domain and widget tests with doubles for balance, month totals, top-4 legend, comparison branches and toggle; manual comparison in T12.

S7 — Transaction form parity (b)
- Verified original facts: pills «Ingreso» / «Gasto» (switching type drops a selected category of the other type); category filtered by the current type, with quick tiles = top 4 by usage count where catch-all defaults (`CategoryIcon.OTHER`) sort last and ties keep incoming order, plus a «Nueva categoría» tile opening a dialog with name, 14 icons (`CategoryIcon`: FOOD, TRANSPORT, ENTERTAINMENT, SERVICES, SHOPPING, HEALTH, EDUCATION, HOME, PETS, TRAVEL, SALARY, WALLET, GIFT, OTHER) and 6 colours (`categoryColors`); amount rules: plain positive decimal with `,` or `.` separator and at most 2 decimals, no thousands separator, no rounding, rejects zero/negative/more than 2 decimals/non-numeric/overflow with «Ingresá un monto mayor que cero con hasta dos decimales.»; category must exist and match the transaction type («Seleccioná una categoría del tipo de transacción elegido.»); date picker defaulting to today; optional description trimmed to null when blank; editing existing transaction under «Editar transacción».
- Acceptance: same rules, labels and dialogs, with categories and the S14 account selector coming from Supabase; creating a category stores it remotely and selects it.
- Check: form tests with doubles for amount parsing, type/category coupling, quick-tile ordering, 14-icon/6-colour dialog, date and optional description; manual comparison in T12.

S8 — History parity (c)
- Verified original facts: pills «Todos» / «Ingresos» / «Egresos»; date range with start-after-end rejected («La fecha inicial no puede ser posterior a la final.»); category filter and «Limpiar filtros»; month grouping descending (`LLLL yyyy`) and rows sorted by date descending; row shows badge, description or category name, date («Hoy, d MMM» for today), signed coloured amount, menu «Editar» / «Eliminar»; delete hides the row immediately and shows the snackbar «Transacción oculta. Se eliminará al cerrar este aviso.» with «Deshacer»; undo cancels without writing, closing the snackbar commits the delete, and a failed delete reports «No se pudo eliminar la transacción. Volvé a intentarlo.».
- Acceptance: same filters, grouping, edit navigation and deferred delete/undo behaviour, executed against the remote service.
- Check: tests with doubles for filters, grouping, edit, deferred delete/undo and remote failure; manual comparison in T12.

S9 — Budgets and savings goal (d)
- Verified original facts: «Presupuesto» tab with one general monthly limit («Presupuesto mensual») and one monthly limit per expense category («Por categoría», «Añadir límite»); only expense categories accepted; limit must be positive («Introduce un importe válido mayor que cero.»); per limit shows «Gastado» (current-month expenses), «Disponible» (limit minus spent) and a progress bar; empty state «Aún no hay límites por categoría. Añade un límite para empezar.»; savings goal card «Meta de ahorro» with «Configurar»/«Editar», name and target > 0, and progress = max(0, all-time income − all-time expenses) / target capped to 1, complete when saved ≥ target (the original use case uses all-time totals, not the “since createdAt” wording of its model comment).
- Acceptance: same limits, spent/available/progress calculations and labels, with budgets and goal stored in Supabase.
- Check: pure-domain tests (T2) for limits, spent/available/progress and savings goal; UI tests with doubles; manual comparison in T12.

S10 — Budget alerts and Android notification (e)
- Verified original facts: alerts are evaluated when saving an expense transaction (never income) for the transaction's month against the general and matching category budgets with limit > 0; thresholds 80% and 100% fire only on crossing (before < threshold and projected ≥ threshold), reporting at most the highest newly crossed threshold per budget using exact integer math; after a successful save, Android posts notification(s) on channel «Alertas de presupuesto», title «Presupuesto», message «Se alcanzó el %1$d%% del presupuesto de %2$s.»; on Android 13+ it checks/requests `POST_NOTIFICATIONS` and respects disabled notifications; notification failures never change a saved transaction; the form also shows the in-app notice «Se cruzó un umbral de presupuesto. Revisa tu progreso.» or «El gasto se guardó, pero no se pudo comprobar el presupuesto.».
- Original defect (confirmed): the message's second argument is `alert.month.toString()` (e.g. `2026-12`), so the month is printed where a budget name belongs; Open points — do not copy.
- Acceptance: same thresholds/crossing semantics and in-app notice; Android local notification with the new dependency and `POST_NOTIFICATIONS`; message must not print the month as a budget name.
- Check: pure-domain tests for 80%/100% crossings including edit deltas and no re-alert when already reached; coordinator tests with a port double; notification check on emulator and phone in T12.

S11 — Más parity (f)
- Verified original facts: original «Más» menu has three entries — «Resumen mensual» (month navigation with previous/next where next stops at the current month, comparison against the previous month with «Sin datos del mes anterior» when absent, same insight rule as Home, expenses by category), «Categorías» (expense/income tabs, create category, predefined not deletable «Las categorías predefinidas no se pueden eliminar.», in-use not deletable «No se puede eliminar: tiene transacciones registradas.») and «Acerca de AGG» dialog (purpose, version, team) — and no sign out.
- Correction to the handoff note: the original has no sign out and no accounts/«Cuentas»; sign out is a rubric addition from `odd/tasks/agg-remote.md` S2 and «Cuentas» is adaptation S14.
- Acceptance: Resumen mensual, Categorías and Acerca de match the original; sign out (rubric) and Cuentas management (S14) work and clear/restore session correctly.
- Check: tests with doubles for month navigation, comparison, category deletion rules, about dialog, sign out and Cuentas; manual comparison in T12.

S12 — Navigation (g)
- Verified original facts: four tabs «Inicio», «Historial», «Presupuesto», «Más» (icon + label), with an elevated circular `+` button centred above the bar, icon only (contentDescription «Nueva transacción», no label under it), opening the transaction form; form and sub-screens are secondary routes, not tabs.
- Acceptance: same four tabs, order, labels and centre add button; protected routes per `odd/tasks/agg-remote.md` S1–S2.
- Check: widget tests for tab labels, add button and navigation; manual comparison in T12.

S13 — Data lives in Supabase only (rubric adaptation h)
- Acceptance: all business data (categories, accounts, movements, budgets, savings goal) is read and written in Supabase; no offline business data, local database, cache or deferred sync; `shared_preferences` holds no business data; the local movement store (`agg_movements_v1`, `MovementLocalDataSource`, `LocalMovementRepository` wiring) is removed; no simulated remote success. Aligned with `odd/tasks/agg-remote.md` S4, S7 and T6.
- Check: T11 removal with `grep`/test evidence as in `odd/tasks/agg-remote.md` S7, plus T12 verification that data persists across restarts and re-sign-in.

S14 — Two master entities: categories and accounts (explicit adaptation decision, i)
- Recorded decision: the original has NO accounts (single-user local Room database, no auth, no sign-out). The rubric (`odd/tasks/agg-remote.md` S3; assignment section 3) requires at least two master entities and one transactional entity related to both. Categories and accounts are the two master entities and movements are the transactional entity related to both (already decided in `odd/tasks/agg-remote.md` S3). Consequences of the adaptation: the transaction form gains an account selector (the original had none) and «Más» gains a «Cuentas» management screen (create/list; the original had none). This adaptation must be recorded in the second-stage document.
- Acceptance: categories and accounts are queryable remote master entities; a movement references one account and one category, both owned by the signed-in user; form selector and «Más > Cuentas» work; original behaviour is otherwise unchanged.
- Check: repository tests with doubles for both master queries and the movement relations; T12 rubric walkthrough demonstrates both master queries.

S15 — Money representation: `numeric(12,2)` in Supabase (j)
- Recorded adaptation: the original Room entities store integer cents (`amountCents`); Supabase stores `numeric(12,2)` (as already stated in `supabase/schema.sql`).
- Acceptance: money columns are `numeric(12,2)` with `check (amount > 0)`; the app exchanges amounts as exact decimal text with two decimals, never as binary floats; domain calculations, comparisons and 80%/100% thresholds use exact arithmetic.
- Check: unit tests for parsing/formatting and exact threshold math; read back of the migration script in T1.

S16 — Loading/data/empty/error states with retry (k)
- Acceptance: every remote flow (auth, Home, transaction form, history, budget/savings, monthly summary, categories, accounts) shows loading, data, empty and error states; network failures show a message with a retry action; no ViewModel performs remote calls itself (aligned with `odd/tasks/agg-remote.md` S4, S5, T7).
- Check: one state test per flow with doubles covering loading, data, empty, error and retry.

S17 — Tests with doubles (l)
- Acceptance: ViewModels, use cases and repositories are tested with doubles (for example `mocktail`/fakes), never against a live Supabase project; tests cover the rules named in S6–S12 (amount rules, quick-tile ordering, delete/undo, budget thresholds, greeting, navigation, states) and preserve the touched existing behaviour.
- Check: `flutter analyze` and `flutter test` per `odd/tasks/agg-remote.md` T10, with evidence recorded in T12.

S18 — Adaptive layout (human decision)
- Human decision: «Corregir el nombre y hacer el diseño adaptable».
- Rubric text (verbatim from the assignment): «Diseño adaptable (+0.4 pts): la interfaz reorganiza su contenido en orientación horizontal o en pantallas grandes, sin desbordamientos.»
- Verified original facts: `MainActivity.kt:22-23` computes `calculateWindowSizeClass(this)` and passes `widthSizeClass` to `AggApp`; `AggApp.kt:60` sets `isWideLayout = widthSizeClass != WindowWidthSizeClass.Compact`, so the wide breakpoint is the Material3 Medium or Expanded width class (≥ 600 dp; Compact is < 600 dp) from `androidx.compose.material3:material3-window-size-class` (`../AGG/app/build.gradle.kts:64`). On wide windows the shell keeps navigation for top-level destinations and the form route (`showNavigation = selectedTopLevel != null || isFormOpen`, `AggApp.kt:109`), never shows the bottom bar (`showBottomBar` requires `!isWideLayout`, `AggApp.kt:111`; on compact the bottom bar is also hidden while the IME is visible), and places `AggNavigationRail` to the left of `AggNavHost` (`Modifier.weight(1f)`, `AggApp.kt:127-135`). Rail contents (`AggNavigationRail.kt:31-63`): surface-coloured `NavigationRail`; its header is a circular primary `FloatingActionButton` with the `+` icon (`contentDescription` «Nueva transacción») wired to the same add action as the bottom bar (`AggNavigationRail.kt:33-44`); then, vertically centred between two `Spacer(Modifier.weight(1f))` (`AggNavigationRail.kt:46,62`), the same four `NavigationRailItem`s in `TopLevelDestination.entries` order with selected/unselected icons and labels «Inicio», «Historial», «Presupuesto», «Más» (`strings.xml:11-14`), disabled while the form is busy (`AggNavigationRail.kt:47-61`). Two-pane screens in the original: Home (`HomeScreen.kt:125-129,151-176`; horizontal padding 24 dp vs 18 dp compact) shows the header full-width and, on success, a `Row` with 24 dp gap of two equal `weight(1f)` vertically scrolling columns — left `DashboardTotals` (balance card plus income/expense metric cards), right `DashboardCategories` (category breakdown donut/legend and «Resumen del mes»); Presupuesto (`BudgetScreen.kt:170-197`; horizontal padding 24 dp vs 18 dp) keeps the header and the Presupuesto/Meta de ahorro tabs on top and splits into two equal `weight(1f)` `LazyColumn`s with 24 dp gap — left `budgetCoreItems` (general budget card, «Por categoría» + «Añadir límite», category rows or empty message), right `SavingsGoalCard`; Más (`MoreScreen.kt:75-90`) is a list-detail `Row` with the menu at `weight(0.4f)` (highlighting the selected section, default `MoreSection.SUMMARY`, `MoreViewModel.kt:16-17`), a `VerticalDivider`, and the detail at `weight(0.6f)` showing `MonthlySummaryRoute(onBack = null, isWideLayout = false)` for Resumen mensual or `CategoriesRoute(onBack = null)` for Categorías (no back arrow); Resumen mensual as the top-level route (`MonthlySummaryScreen.kt:140-156`, `AggNavHost.kt:59`; horizontal padding 24 dp vs 20 dp) shows two equal `weight(1f)` scrolling columns with 24 dp gap — left month selector + totals section (balance, income/expense totals, insight card), right category breakdown, while embedded from wide Más it is forced to `isWideLayout = false` and renders its compact single column. Screens with no wide branch in the original (single stretched column, no `isWideLayout`): Historial (`HistoryScreen.kt`), transaction form (`TransactionFormScreen.kt`) and Categorías (`CategoriesScreen.kt`); «Cuentas» does not exist in the original (S14). Below the breakpoint the app is unchanged.
- Acceptance: below the original's compact threshold the app is unchanged; at or above it the shell shows a navigation rail with the same four destinations plus the add action (the original's wide shell) instead of the bottom bar, and the screens the original splits into two panes are split the same way; content never overflows in portrait phone, landscape phone and tablet sizes, on light and dark themes; no feature is lost.
- Check: widget tests that pump the real app at 360x780, 780x360, 1024x768 and 1280x800 and assert no overflow exceptions, rail vs bottom bar, and the two-pane structure; and a manual check on the physical phone in landscape.

S19 — App name
- Verified facts: the original's `app_name` is «AGG» (`../AGG/app/src/main/res/values/strings.xml:2`); the Flutter manifest label was «agg» (lowercase, `android/app/src/main/AndroidManifest.xml:4`).
- Acceptance: the launcher label is «AGG».
- Check: a test reading the manifest.

## Tasks

Each task owns a disjoint surface: T1 SQL only; T2 domain use cases only; T3 data layer only; T4 auth/sign-up + greeting; T5 composition root, shell and Home; T6 form; T7 history; T8 Más; T9 Presupuesto; T10 alerts/notifications; T11 local-store removal and backup rules; T12 verification and document inputs.

- T1 | S13, S14, S15 | route: writer then verify | status: done | commit: 2916204 — write ONE consolidated, idempotent Supabase migration script for the human to run once in the SQL Editor: `categories` gain `type`, `icon_key`, `colour`, `is_default` plus per-user seeding of the 13 defaults from `DefaultCategories.kt` (9 expense + 4 income) and a backfill for the existing user; `movements` gain `type` and `description`; add `budgets` and `savings_goals` tables; RLS select/insert/update/delete scoped to `auth.uid()` for every table; addresses Risks 1 and 2. Executed twice on throwaway PostgreSQL 16 with `supabase/tests/parity_probe.sql` (18 assertions) and applied once in the real project.
- T2 | S6, S9, S10, S11 | route: writer | status: done | commit: e0c7049 — pure domain use cases (no Flutter, no network) for money, summary, budget and alert calculations with tests: exact arithmetic, Home balance/month totals/comparison, monthly summary, budget spent/available/progress, savings goal progress, 80%/100% crossing.
- T3 | S7, S8, S9, S13, S14 | route: writer | status: done | commit: 5c3beb2, 87ed253 — remote repositories and client extensions for typed categories (type, icon, colour, default), accounts, movements with update/delete/type/description, budgets and savings goal.
- T4 | S5, S6 | route: writer | status: done | commit: be876ce — collect a name at sign-up, store it in Supabase user metadata, and use it for the Home greeting with fallback «Usuario».
- T5 | S6, S12, S16 | route: writer | status: done | commit: 49e7e97, e11409d — rewire the composition root from the local `shared_preferences` store to the remote repositories, add the four-tab shell (Inicio/Historial/Presupuesto/Más) with the elevated centre add button without a label, and reach Home parity (balance, month metrics, donut/top-4 legend, «Resumen del mes», hide-amounts toggle, states).
- T6 | S7, S14, S15 | route: writer | status: done | commit: 0b64172, 58433f2 — transaction form parity: Ingreso/Gasto pills, amount rules, typed category selector and usage-ordered quick tiles (top 4) plus «Nueva categoría» (name, 14 icons, 6 colours), account selector (S14), date, optional description and edit mode.
- T7 | S8 | route: writer | status: done | commit: b79185d, 58433f2 — history parity: Todos/Ingresos/Egresos pills, date range, category filter, clear filters, month grouping, edit, delete with undo snackbar, remote delete and states.
- T8 | S11, S14 | route: writer | status: done | commit: e2765da — Más parity: Resumen mensual with month navigation and comparison, Categorías management (predefined and in-use not deletable), Cuentas management (S14), Acerca de and sign out (`odd/tasks/agg-remote.md` S2).
- T9 | S9 | route: writer | status: done | commit: cfa380b — Presupuesto tab: general and per-expense-category monthly limits with spent/available/progress, and the savings goal card/editor.
- T10 | S10 | route: writer | status: done | commit: 6b7af08 — budget alerts at 80% and 100% after an expense save with in-app notice and Android local notifications (adds `flutter_local_notifications` and the `POST_NOTIFICATIONS` permission; Risk item 5; the delivered message uses «mensual» or the category name and never prints the month).
- T11 | S13 | route: writer | status: done | commit: 7c4692a — remove the local `shared_preferences` business store (`agg_movements_v1`, `MovementLocalDataSource`, `LocalMovementRepository` and its `main.dart` wiring) and update backup rules to exclude `FlutterSharedPreferences.xml` and `FlutterSecureStorage.xml` (links `odd/tasks/agg-remote.md` T6/S7).
- T12 | S2, S3, S4, S16, S17 | route: verify | status: done | commit: 7c4692a (verification on that commit, no own commit) — verified in a clean tree: `flutter analyze` «No issues found!», `flutter test` 437 passed, `flutter build apk --debug` built (176 MB); physical-phone checks over USB on a Galaxy S25 Ultra; migration probe run twice on throwaway PostgreSQL 16 and applied once in the real project; rubric walkthrough and second-stage document inputs recorded in `docs/PLAN.md` sections 4.2, 4.3 and 9.3 (not-verified list in 9.3).
- T13 | S19 | route: writer | status: done | commit: 510472d — Android launcher label set to «AGG»; test reading the manifest in `test/android/launcher_label_test.dart`.
- T14 | S18 | route: writer | status: done | commit: 2bae9d4 — responsive foundation: 600 dp breakpoint matching the original's Compact threshold and the app shell switching between the bottom bar and the navigation rail (same four destinations plus the add action) with compact behavior unchanged below it.
- T15 | S18 | route: writer | status: done | commit: dca45dc — Home two-pane layout on wide windows: header full-width; totals left and categories right in equal scrolling columns. A real overflow defect in the wide Home legend, found by the full suite, was fixed with a regression test (long names and large amounts) before committing.
- T16 | S18 | route: writer | status: done | commit: 0bd4e97 — Presupuesto two-pane layout on wide windows: header and tabs on top; general/category budgets left and savings goal right in equal scrolling columns.
- T17 | S18 | route: writer | status: done | commit: 30befd0 — Más list-detail two-pane layout (menu 0.4 left, selected section 0.6 right, embedded Resumen mensual forced compact, no back arrow) and Resumen mensual top-level two-pane; Categorías and Cuentas centred at max 720 dp.
- T18 | S18 | route: writer | status: done | commit: d4ecec8 — constrain Historial to max 720 dp and the transaction form to max 560 dp; adaptation beyond the original, which has no wide branch there.
- T19 | S18, S19 | route: writer | status: partial | commit: d4ecec8 (verification after that commit, no own commit) — widget tests and `docs/PLAN.md` updated: `flutter analyze` «No issues found!», `flutter test` 534 passed (full suite, run by the parent, including the adaptive widget tests). Pending: manual landscape check on the physical phone (and tablet); the adaptive layout has not been seen on the physical phone in landscape or on a tablet, there is no real-device rotation test, the Home legend fix was verified only by widget tests, and the two-pane layouts were checked only with test doubles.

## Risks

1. Schema drift: `supabase/schema.sql` is reference only and the live project is changed by hand; the app could query missing columns or tables before the migration is applied — T1's single consolidated idempotent script (plus a verification query) closes this.
2. Pre-existing remote data/user: rows and the existing user predate the new columns and per-user default categories; the migration must add columns safely and backfill without losing data — T1.
3. Local business store still mounted until T11 (`agg_movements_v1`) — **closed** in `7c4692a`: the local store was removed, no business data remains in device storage, and backup rules exclude `FlutterSharedPreferences.xml` and `FlutterSecureStorage.xml` (`odd/tasks/agg-remote.md` S7, `docs/PLAN.md` section 5.1).
4. Destructive operations: deleting categories, accounts or movements must respect default/in-use rules and RLS scope; inconsistent failures could leave orphans or hidden data — T3, T7, T8.
5. Android notifications: T10 adds a plugin dependency (Android build/manifest setup plus `POST_NOTIFICATIONS` on Android 13+) and runtime permission handling; notification failures must never alter a confirmed save — T10.
6. Rubric-only features (sign out, Cuentas) are absent from the original and must not be presented as original behaviour; the adaptation must be documented — S11, S14, T8.
7. Unexplained black screenshot of the new app after inactivity on the physical phone: seen once on the Galaxy S25 Ultra, cause not reproduced or known; still open (Open points).
8. Money boundary: original stores integer cents while Supabase stores `numeric(12,2)`; conversions must stay exact across parsing, writes and threshold math — T2, T3, T6.
9. `shared_preferences` remains a direct dependency in `pubspec.yaml` only because one S13 widget test (`test/features/movements/presentation/movements_flow_test.dart`) imports it for `SharedPreferences.setMockInitialValues`; it is not used for business data.

## Open points

- Original budget notification passes the month as the budget name: `AndroidBudgetNotificationPort.kt` formats «Se alcanzó el %1$d%% del presupuesto de %2$s.» with `alert.month.toString()` (e.g. `2026-12`). Likely unintended; **not copied**: the delivered notification uses «mensual» or the category name and never the month (`BudgetAlertMessages`, commit `6b7af08`).
- Mixed voseo/tuteo in the original strings: voseo examples «Ingresá», «Seleccioná», «Volvé»; tuteo examples «Selecciona una categoría», «Intenta de nuevo», «Introduce un nombre», «Escribe un nombre», «Configura una meta», «Añade un límite». Decision applied: use voseo in the Flutter app.
- Unexplained black screenshot of the new app after inactivity on the physical phone: seen once on the Galaxy S25 Ultra; not reproduced with a known cause; remains unexplained.
- «Deshacer» failed once on the physical phone and could not be reproduced afterwards; the flow was hardened and covered with tests in `58433f2`.
- Real two-user isolation was not tested against the live Supabase project; only the throwaway PostgreSQL probe (18 assertions) and anonymous-write rejection were checked.
- Old app/local data was not migrated to Supabase.
- Repository-name conflict in the assignment text: general instructions say a different repository, section 5 asks for the URL of the same repository as stage 1; undecided by the human (`odd/tasks/agg-remote.md` S8).
- `shared_preferences` stays a direct dependency only because one S13 widget test imports it (`test/features/movements/presentation/movements_flow_test.dart`).
- Adaptive layout was visible in the original from the first inventory (`AggApp.kt` width size class, rail, wide two-pane screens) but was left out of the original scoping and was not recorded; the human surfaced it later and chose «Corregir el nombre y hacer el diseño adaptable» (S18, S19, L8).

## Log

L1 — human words (verbatim): «ya ingrese pero que es ese diseño horrible no seguiste el diseño de la app original»

L2 — human words (verbatim): «si la veo se parece mucho pero no está igual lo compare con la antigua que tengo en mi telefono puedes validar?»

L3 — human words (verbatim): «La aplicacion debe ser equivalente en funcionalidad y cumplir con los requisitos de la rúbrica»

L4 — human words (verbatim): «lo mismo debe ser equivalente a la vieja funcionalmente hablando adaptando a lo indicado en la rúbrica»

L5 — human answers to the three questions, as recorded: (1) equivalence — yes, the Flutter app must be functionally equivalent to the old Android app and validated against the old app on the human's phone (L2–L4); (2) rubric adaptation — adapt where the rubric requires something the original does not have (two master entities → categories and accounts, Supabase-only data, `numeric(12,2)`), recording each adaptation explicitly; (3) name at sign-up — for the «Hola, Danny» greeting, the human chose «Pedir nombre al registrarse».

L6 — bootstrap: created only `odd/tasks/agg-parity.md`; verified the original's facts read-only against `../AGG/` and corrected the handoff where it differed (greeting source, donut vs. top-4 legend, sign out/Cuentas absent from the original, all-time savings progress, notification month-as-name). Documentation only, read back instead of RED/GREEN, no commit.

L7 — T1–T12 delivered up to `7c4692a`; documentation read back against the repository (S3, S4, S13), no commit. Final clean-tree verification recorded: `flutter analyze` «No issues found!», `flutter test` 437 passed, `flutter build apk --debug` built (176 MB); physical-phone checks over USB on a Galaxy S25 Ultra (create/edit/delete/undo, history refresh, budgets, savings goal, categories, accounts rejection when in use, monthly summary, about, 80%/100% notifications and the Android 13 permission); `supabase/migrations/20261214_parity.sql` executed twice on throwaway PostgreSQL 16 with the 18-assertion probe `supabase/tests/parity_probe.sql` and applied once in the real project. Not verified: real two-user isolation against Supabase, cloud-backup restore, other devices/Android versions, UI test against the real service in CI; black screenshot remains unexplained; «Deshacer» once failed on the phone and could not be reproduced (hardened and tested in `58433f2`); old local data not migrated. S13 read-back: local store removed; `shared_preferences` only in a widget test import; backup rules exclude `FlutterSharedPreferences.xml` and `FlutterSecureStorage.xml`.

L8 — human answer to the later-surfaced adaptive layout and app name, exact option text quoted: «Corregir el nombre y hacer el diseño adaptable». Recorded as S18 and S19 with tasks T13–T19; the adaptive layout had been visible in the original from the first inventory but was left out of the original scoping and was not recorded.

L9 — T13–T18 delivered: `510472d` (launcher label «AGG», `test/android/launcher_label_test.dart`), `2bae9d4` (600 dp breakpoint, navigation rail at or above 600 dp), `dca45dc` (two-pane Home; wide Home legend overflow defect found by the full suite and fixed with a regression test for long names and large amounts before committing), `0bd4e97` (two-pane Presupuesto), `30befd0` (list-detail Más with 40/60 panes and two-column monthly summary; Categorías and Cuentas centred at max 720 dp), `d4ecec8` (Historial max 720 dp and transaction form max 560 dp, an adaptation beyond the original which has no wide branch there). Verification after these commits: `flutter analyze` «No issues found!», `flutter test` 534 passed (full suite, run by the parent). T19 left partial: not verified on a real device — the adaptive layout has not been seen on the physical phone in landscape or on a tablet, no real-device rotation test, the Home legend fix verified only by widget tests, and two-pane layouts checked only with test doubles. The adaptive layout was omitted from the first scoping and added after the human asked (kept in Open points). Documentation only, read back instead of RED/GREEN, no commit.
