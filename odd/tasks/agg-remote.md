# AGG Flutter Android — remote stage (F4): auth, Supabase, master and transactional data

Objective: plan the second stage of the AGG assignment — real authentication, session restore, two master entities and one transactional entity served by Supabase, with Clean Architecture + MVVM. Branch: `feature/agg-android`.
Status: **delivered** (second stage) — tasks T1–T8 and T10 completed, final verification on commit `7c4692a`; T9 inputs recorded in `docs/PLAN.md` (repository-URL conflict still pending human decision). No credentials in this document; the Supabase URL and publishable key are passed with `--dart-define` and never written in the repository.
Delivery: this document is the specification subagents read by reference; parent owns commits. Authoritative source of the quoted requirements: `Trabajo_Autonomo_Flutter_API.docx` (repository root, untracked), sections 1–5. Test runner: `flutter analyze`, `flutter test`, `flutter build apk --debug --dart-define=SUPABASE_URL=<tu-url> --dart-define=SUPABASE_PUBLISHABLE_KEY=<tu-clave-publicable>`.

## Specs

S1 — UI and navigation with protected routes
- Assignment text (section 1, verbatim):
  > •  Construir con widgets de Flutter las pantallas mínimas de registro (Sign up), inicio de sesión (Sign in), consulta de las dos entidades maestras, registro y consulta de la entidad transaccional. Añadir las pantallas que requiera el caso de uso elegido.
  > •  Usar go_router para definir rutas, pasar parámetros y restringir las pantallas que requieren una sesión válida. Aplicar una interfaz clara con componentes Material y formularios utilizables.
- Acceptance: sign up, sign in, both master queries, transaction register and transaction query screens built with Flutter Material widgets; `go_router` defines the routes, passes parameters and blocks the screens that require a valid session.
- Check: widget tests over the public interface for each route, plus a test proving an unauthenticated navigation attempt does not reach a protected screen.

S2 — Real authentication and session
- Assignment text (section 2, verbatim):
  > •  Implementar autenticación real mediante una API externa con JWT o mediante Firebase o Supabase. El registro y el inicio de sesión deben funcionar con el servicio elegido; los datos protegidos solo serán accesibles a usuarios autenticados.
  > •  Permitir cerrar sesión. El token necesario para restaurar la sesión puede guardarse de forma segura; no debe almacenarse en shared_preferences ni incluirse en el repositorio. Si se usa una API REST con JWT, emplear flutter_secure_storage para ese token.
- Acceptance: sign up, sign in and sign out work against the chosen service; protected data is reachable only by an authenticated user; the session is restored from a token kept in secure storage (`flutter_secure_storage`), never in `shared_preferences` and never in the repository.
- Check: tests proving the token is written to and read from secure storage only, plus a redirect test that an expired/absent session returns the user to sign in.

S3 — Two master entities and one transactional entity
- Assignment text (section 3, verbatim):
  > •  Definir al menos dos entidades maestras y una entidad transaccional relacionada con ambas. El grupo elegirá nombres, atributos, relaciones, roles y operaciones según su aplicación; las entidades podrán representarse como tablas o colecciones.
  > •  Demostrar como mínimo la consulta de ambas entidades maestras y el registro y consulta de transacciones reales. Las demás operaciones de creación, edición o eliminación se definirán y justificarán según el caso de uso.
- Acceptance: account and category become the two master entities (today both are plain text fields of the movement, see `docs/PLAN.md` section 4); the movement becomes the transactional entity related to an account and a category; both master queries are demonstrated and a movement can be registered and queried back from the remote service.
- Check: repository-level tests against the remote client double for both master queries and for movement register + query.

S4 — Remote service, no local business data
- Assignment text (section 3, verbatim):
  > •  Para una API REST, centralizar las solicitudes en un ApiService implementado con dio, usando Future, async/await, JSON, encabezados de autenticación y manejo de respuestas y errores HTTP. Con Firebase o Supabase se podrá emplear el SDK oficial correspondiente, conservando la separación entre servicio, repositorio y presentación.
  > •  La aplicación requerirá conexión para consultar y modificar datos. No implementará una base de datos local, sincronización diferida ni almacenamiento de datos de negocio para uso sin conexión. Deberá informar al usuario sobre los fallos de red y ofrecer una opción de reintento cuando corresponda.
- Acceptance: all remote access goes through one client abstraction (the `ApiService` equivalent over the Supabase SDK) that keeps the service/repository/presentation separation; no local business database, no deferred sync, no offline business storage; a network failure is shown to the user with a retry option.
- Check: tests asserting a network failure produces an error state with retry and that no business data is written to device storage.

S5 — Clean Architecture, MVVM and state
- Assignment text (section 4, verbatim):
  > •  Organizar el proyecto por funcionalidades y separar presentación, dominio (opcional) y datos mediante una aplicación práctica de Clean Architecture y MVVM. Las vistas recibirán estado y acciones; los ViewModels no harán solicitudes remotas directamente.
  > •  Usar provider y ChangeNotifier para entregar dependencias y actualizar la interfaz. Cada flujo relevante mostrará estados de carga, datos, vacío y error. Las dependencias se entregarán al ViewModel mediante Provider; el repositorio abstraerá ApiService o el SDK remoto.
  > •  Incorporar casos de uso cuando existan reglas de negocio o validaciones reutilizables y necesarias. Usar shared_preferences solo si se requieren preferencias no críticas, como el tema visual; nunca para datos de negocio ni tokens.
- Acceptance: ViewModels receive state and expose actions through `provider` + `ChangeNotifier`; no ViewModel performs a remote call itself; the repository abstracts the Supabase SDK; use cases exist where a business rule or reusable validation exists; every relevant flow shows loading, data, empty and error states.
- Check: tests that a ViewModel only talks to use cases/repository contracts, plus one state test per flow covering loading, data, empty and error.

S6 — Service decision: Supabase (human decision)
- Decision recorded 2026-12-07: the remote service is **Supabase**, chosen by the human with the reason «Supabase (más rápido, sin backend propio)».
- Basis in the assignment text (section 2 and section 3, verbatim): "mediante Firebase o Supabase" and "Con Firebase o Supabase se podrá emplear el SDK oficial correspondiente, conservando la separación entre servicio, repositorio y presentación."
- Consequences to keep: the official Supabase SDK sits behind the repository/client abstraction (S4, S5); the token/session handling stays in secure storage (S2); schema and row-level security are scoped to the authenticated user; the project URL and keys live outside the repository.
- Open decision, not settled here: Supabase project identifiers, table/column names, and whether the token used for restore is the Supabase session token persisted by `flutter_secure_storage`.
- Check: read back this document and `docs/PLAN.md`; no automated check applies to a decision record.

S7 — The `shared_preferences` business store contradicts the assignment and must be removed
- Assignment text (section 4 and section 3, verbatim): "Usar shared_preferences solo si se requieren preferencias no críticas, como el tema visual; nunca para datos de negocio ni tokens." and "No implementará una base de datos local, sincronización diferida ni almacenamiento de datos de negocio para uso sin conexión."
- Current state that contradicts it: `MovementLocalDataSource` + `LocalMovementRepository` persist the movement list as JSON in `shared_preferences` under key `agg_movements_v1` (`docs/PLAN.md` sections 3, 5 and 7).
- Acceptance: the local business store is deleted, not extended; the movement flow reads and writes the remote service only; `shared_preferences` remains at most for non-critical preferences (for example the visual theme). The backup exclusion added in F5 (`backup_rules.xml`, `data_extraction_rules.xml`) stops covering business data and is revisited when no business data remains in the preferences file.
- Check: a test asserting the preferences file holds no business key after the flow runs, plus `grep` evidence that no presentation or domain code depends on `shared_preferences`.

S8 — Second-stage deliverable document
- Assignment text (section 5, verbatim):
  > •  En el documento de la segunda etapa describir el tema, usuarios, pantallas, entidades y relaciones, operaciones elegidas, autenticación, servicio remoto, arquitectura y herramientas utilizadas. Incluir la URL del mismo repositorio de la primera etapa y evidencias del funcionamiento.
- Acceptance: the second-stage document describes theme, users, screens, entities and relations, chosen operations, authentication, remote service, architecture and tools, and includes the repository URL and evidence of the flow.
- Recorded conflict to resolve with the human (not decided here): the general instructions say "Para el trabajo colaborativo del código fuente deberá utilizar un repositorio diferente para este proyecto.", while this section asks for "la URL del mismo repositorio de la primera etapa".
- Check: read back the delivered document against the list above.

## Tasks

- T1 | S3, S6 | route: writer | status: done | commit: 1ac1e3b, 2916204 — Supabase schema and RLS policies for `accounts`, `categories` and `movements`, every row scoped to `auth.uid()`, later extended with `budgets`, `savings_goals`, typed categories/accounts/movements and per-user default seeding; `supabase/migrations/20261214_parity.sql` executed twice on throwaway PostgreSQL 16 with `supabase/tests/parity_probe.sql` (18 assertions) and applied once in the real project.
- T2 | S2, S6 | route: writer | status: done | commit: deef745, c5c2e45, be876ce — authentication and session over Supabase: sign up with name, sign in, sign out, session restore from `flutter_secure_storage`, expiry handling, and the `go_router` redirect guard that covers the protected routes of S1.
- T3 | S4, S6 | route: writer | status: done | commit: 1ac1e3b, 49e7e97 — remote client abstraction (the `ApiService` equivalent) over the Supabase SDK, injected through `provider` and wrapped by the repositories, so no ViewModel or view sees the SDK.
- T4 | S3 | route: writer | status: done | commit: 5c3beb2, 49e7e97 — master queries for the two entities (`accounts`, `categories`): domain entities, repository methods, use cases and list flows replacing the plain text fields.
- T5 | S3 | route: writer | status: done | commit: 1ac1e3b, 87ed253, 0b64172 — movement register, query, edit and delete against Supabase, related to an existing account and category, keeping amount/date validation in the use case.
- T6 | S7 | route: writer | status: done | commit: 7c4692a — removed the `shared_preferences` business store (`agg_movements_v1`, `MovementLocalDataSource`, `LocalMovementRepository` wiring in `main.dart`); backup rules now exclude `FlutterSharedPreferences.xml` and `FlutterSecureStorage.xml`; no business data remains on device storage.
- T7 | S4, S5 | route: writer | status: done | commit: e11409d, 0b64172, b79185d, cfa380b, e2765da — loading, data, empty and error states in each flow, with the network-failure notice and a retry action.
- T8 | S3, S4, S5 | route: writer | status: done | commit: tests across the delivered commits — tests with doubles for ViewModels, use cases and the repository over the remote client, never against a live service; final `flutter test` 437 passed on `7c4692a`.
- T9 | S8 | route: writer | status: partial | commit: pending — second-stage document inputs recorded in `docs/PLAN.md` (Spanish): theme, users, screens, entities and relations, operations, authentication, remote service, architecture, tools and evidence; the repository-URL conflict recorded in S8 remains undecided by the human (no URL written).
- T10 | S1, S2, S3, S4, S5 | route: verify | status: done | commit: 7c4692a (verification on that commit, no own commit) — clean tree: `flutter analyze` «No issues found!», `flutter test` 437 passed, `flutter build apk --debug` built (176 MB); tests cover protected routes without a session and absence of local business data; physical-phone checks on a Galaxy S25 Ultra over USB; not-verified list in `docs/PLAN.md` section 9.3.

Delivered state (recorded, supersedes the planning-time note): the SQL migration `supabase/migrations/20261214_parity.sql` and probe `supabase/tests/parity_probe.sql` are in the repository (`2916204`); `pubspec.yaml` now includes `supabase_flutter`, `flutter_secure_storage` and `flutter_local_notifications` (and keeps `shared_preferences` only for one S13 widget test); the real Supabase project received the migration once. No credentials are read or written in this document or the repository; URL and publishable key are passed with `--dart-define`.

## Log

L1 — human approval and service decision (2026-12-07): the human answered «dale que procede?» and chose, as the remote service, «Supabase (más rápido, sin backend propio)». Approval covers preparing the remote stage with Supabase, not implementing it.

L2 — planning request (2026-12-07): prepare the remote stage as documentation only — this file records the assignment requirements verbatim (S1–S8), the Supabase decision (S6) and the `shared_preferences` business-store debt (S7); `docs/PLAN.md` records the same decision and links here. Documentation only, read back instead of RED/GREEN, no commit.

L3 — second stage delivered (verification on `7c4692a`): `flutter analyze` «No issues found!», `flutter test` 437 passed, `flutter build apk --debug` built (176 MB); physical-phone checks over USB on a Galaxy S25 Ultra; `supabase/migrations/20261214_parity.sql` executed twice on throwaway PostgreSQL 16 with `supabase/tests/parity_probe.sql` (18 assertions) and applied once in the real project. Not verified: real two-user isolation against Supabase, cloud-backup restore, other devices/Android versions, UI test against the real service in CI; black screenshot unexplained; «Deshacer» once failed on the phone and could not be reproduced (hardened and tested, `58433f2`); old local data not migrated. T9 document inputs recorded in `docs/PLAN.md`; repository-URL conflict in S8 remains undecided. Documentation read back instead of RED/GREEN, no commit.
