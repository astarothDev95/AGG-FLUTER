# AGG Flutter Android — migration plan and local movement flow

Objective: migrate AGG into a Flutter Android app (Clean Architecture + MVVM) whose first flow registers and queries a movement tied to an account and a category. Branch: `feature/agg-android`.
Delivery: this document is the specification subagents read by reference; parent owns commits. Test runner: `flutter analyze`, `flutter test`, `flutter build apk --debug`.

## Specs

S1 — Migration plan document
- User words: "Guardá el plan de migración de AGG en docs/PLAN.md".
- Acceptance: `docs/PLAN.md` exists and contains the AGG migration plan.
- Assumption: the only plan input observed in the repository at bootstrap is `Trabajo_Autonomo_Flutter_API.docx` (untracked, repository root). No other source was named by the user.
- Check: read back `docs/PLAN.md`; no automated check applies to prose.

S2 — Android app and first local flow
- User words: "iniciá la app Flutter para Android con Clean Architecture y MVVM, usando provider, ChangeNotifier y go_router. El primer flujo previsto es registrar y consultar un movimiento asociado a una cuenta y una categoría. Dejá la autenticación y los datos remotos para la etapa siguiente, sin simularlos como si ya funcionaran."
- Acceptance:
  - A Flutter project targeting Android.
  - Clean Architecture layering (domain / data / presentation) with MVVM presentation state through `provider` + `ChangeNotifier`, and navigation through `go_router`.
  - One flow that registers a movement and queries the registered movements; each movement is associated with an account and a category.
  - Authentication and remote data are out of this stage; nothing may present them as working (no simulated success, no stub service that pretends to sync).
  - Derived from the user words: this stage persists locally only, because remote data is deferred.
- Open decision (not theirs to settle here; for the parent/human): the local persistence mechanism and the movement/account/category field set were not named by the user.
- Check: focused unit/widget tests for register + query over the public interface, plus the S3 commands.

S3 — Base verification
- User words: "Verificá la base con flutter analyze, flutter test y flutter build apk --debug."
- Acceptance: the three commands run from the repository root and pass; each observed result is reported with its exact command.
- Check: `flutter analyze`, `flutter test`, `flutter build apk --debug`.

## Tasks

- T1 | S1 | inline | status: done | commit: 9933986 — write `docs/PLAN.md` with the AGG migration plan.
- T2 | S2, S3 | delegated | status: done | commit: e8d7646 — scaffold the Android Flutter app (Clean Architecture + MVVM, `provider`, `ChangeNotifier`, `go_router`), implement the register/query movement flow with account and category kept local, leave authentication and remote data out, then run `flutter analyze`, `flutter test`, `flutter build apk --debug`.

Delivered state (records, not new claims): local stage only. Movement = amount (`double`), date
(`DateTime`), account (`String`), category (`String`). Local persistence = `shared_preferences`
JSON list under key `agg_movements_v1`. No auth, session, network or remote service exists.
Verification observed at T2: `flutter analyze` clean; `flutter test` 18 passed;
`flutter build apk --debug` produced `build/app/outputs/flutter-apk/app-debug.apk`, built after
`android --no-metrics sdk install 'ndk/28.2.13676358'`. No device or emulator run.

## Log

L1 — user request (verbatim):

> Guardá el plan de migración de AGG en docs/PLAN.md e iniciá la app Flutter para Android con Clean Architecture y MVVM, usando provider, ChangeNotifier y go_router. El primer flujo previsto es registrar y consultar un movimiento asociado a una cuenta y una categoría. Dejá la autenticación y los datos remotos para la etapa siguiente, sin simularlos como si ya funcionaran. Verificá la base con flutter analyze, flutter test y flutter build apk --debug.

L2 — bootstrap: created only `odd/tasks/agg-android.md` in an empty repository (branch `feature/agg-android`, no commits yet; `Trabajo_Autonomo_Flutter_API.docx` untracked). Documentation only, read back instead of RED/GREEN, no commit. Next: T1, then T2.

L3 — T1 done: `docs/PLAN.md` written in Spanish (migration plan, current local stage vs. future
remote stage, open decisions), committed as `9933986`.

L4 — T2 done: Flutter Android project `agg` with Clean Architecture + MVVM (`provider`,
`ChangeNotifier`, `go_router`), local register/query movement flow with amount, date, account and
category persisted as a JSON list in `shared_preferences` (key `agg_movements_v1`), no
authentication and no remote data. Committed as `e8d7646`. Observed verification:
`flutter analyze` clean, `flutter test` 18 passed, `flutter build apk --debug` built the debug APK
(after installing `ndk/28.2.13676358` with `android --no-metrics sdk install`). Not run on device
or emulator. Next: plan/log update only; remote stage (S2's deferred part per the DOCX) not started.
