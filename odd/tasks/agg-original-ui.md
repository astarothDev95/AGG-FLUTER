# AGG Flutter — original Android UI identity
Objective: apply the existing Android AGG identity to the Flutter app without changing behavior. Branch: current working branch. Every task below is `commit: pending`; parent owns commits.

## Specs

S1 — Original Android AGG design identity in Flutter
- User words (verbatim): «ya ingrese pero que es ese diseño horrible no seguiste el diseño de la app original»
- Acceptance: the Flutter UI (shared theme and assets, access screens, home/navigation and movements screens) adopts the existing Android AGG app identity — palette, typography, shapes, logo/iconography and layout character — instead of the generic Material look; the original Android AGG app is the reference for that identity.
- Check: read back and visual verification of each screen against the original Android AGG identity; widget tests for the theme and key screens.

S2 — Correction without behavior change
- User words (verbatim): «corrige pues»
- Acceptance: the visual correction leaves behavior unchanged — routes, session guard, authentication, movement register/query and their states keep the same observable behavior and validation.
- Check: existing tests stay green; focused tests and visual verification confirm only presentation changed.

## Tasks

- T1 | S1, S2 | route: writer | status: done | commit: db2aae1 — adopt the original Android AGG identity in shared theme/assets and access screens (restore, sign in, sign up), keeping their behavior and states unchanged.
- T2 | S1, S2 | route: writer | status: done | commit: 7f23c06 — apply the same identity to home/navigation and movements screens (list, register), keeping routes, guard and flow behavior unchanged.
- T3 | S1, S2 | route: writer | status: done | commit: pending — verify visual alignment with the original Android AGG app and add/keep tests proving behavior is preserved; run the project's verification commands.

## Log

L1 — human report (verbatim): «ya ingrese pero que es ese diseño horrible no seguiste el diseño de la app original»

L2 — human correction (verbatim): «corrige pues»

L3 — bootstrap: created only `odd/tasks/agg-original-ui.md`; documentation only, read back instead of RED/GREEN, no commit.

L4 — T1 registrado: commit `db2aae1`. T2 portado a la identidad original (cabecera de marca, tarjeta verde con visibilidad, métricas y gráfico por categoría con datos reales, estado vacío honesto, barra inferior con alta central, filas con insignia y formulario estilizado); `flutter analyze` sin issues y `flutter test` con 123 pruebas en verde; commit pendiente del padre.

L5 — T2 registrado: commit `7f23c06`. T3 evidencia: la versión anterior (`7f23c06`) restauraba el inicio autenticado tras iniciar sesión; la captura real del emulador mostró el defecto de contraste «Movimientos por categoría» en blanco sobre fondo casi blanco, causado por los estilos sobrescritos del tema sin color explícito (la tipografía localizada no hereda `DefaultTextStyle`); se fijó `onSurface` en esos estilos preservando el texto contrastante de la tarjeta verde (`onPrimary`) y el modo oscuro, y se ocultó el banner DEBUG en ambas ramas de `MaterialApp`. Pruebas nuevas en `test/ui/agg_contrast_banner_test.dart` y `test/ui/agg_theme_text_resolution_test.dart` (RED antes del arreglo, GREEN después); `flutter analyze` sin issues y `flutter test` con 128 pruebas en verde. Sin datos privados en la evidencia. Commit pendiente del padre.
