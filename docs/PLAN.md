# Plan de migración de AGG a Flutter para Android

Documento de planificación. Describe la migración de AGG a una aplicación Flutter para Android
con Clean Architecture y MVVM, y separa explícitamente **lo que corresponde a la etapa actual**
del trabajo **previsto para la etapa siguiente**.

**Estado general:** la etapa local (fases F1–F3) está **entregada** y verificada con los comandos de la
sección 9. La etapa de autenticación y datos remotos (fase F4) **no está iniciada**. Cada sección
indica a qué etapa pertenece lo descrito.

## 1. Contexto y fuentes

- **Solicitud del usuario (etapa actual):** iniciar la app Flutter para Android con Clean
  Architecture y MVVM usando `provider`, `ChangeNotifier` y `go_router`; primer flujo: registrar y
  consultar un movimiento asociado a una cuenta y una categoría; dejar autenticación y datos
  remotos para la etapa siguiente, sin simularlos como si ya funcionaran.
- **Documento de la cátedra:** `Trabajo_Autonomo_Flutter_API.docx` (raíz del repositorio, sin
  versionar). Define el trabajo completo: aplicación Android con Flutter y datos remotos,
  autenticación real, dos entidades maestras y una transaccional, `go_router`, `provider` +
  `ChangeNotifier`, `ApiService` con `dio` (o SDK de Firebase/Supabase), y una rúbrica de
  evaluación. Se usa aquí **solo como contexto de la meta final**; no se copia como si fuera el
  alcance de esta etapa.
- **Rama de trabajo:** `feature/agg-android`. Commits de la etapa: `9933986` (este plan, T1) y
  `e8d7646` (app Flutter Android y flujo local de movimientos, T2). El DOCX de la cátedra sigue sin
  versionar.

No existe en el repositorio el código de la aplicación nativa previa: la "migración" se ejecuta
como proyecto Flutter nuevo que reemplaza a esa app, no como conversión de fuentes existentes.

## 2. Objetivo de la migración

Reescribir AGG como aplicación Android en Dart/Flutter, organizada por funcionalidades y separando
presentación, dominio y datos, con el estado de la interfaz gestionado por ViewModels
(`ChangeNotifier`) entregados por `provider`, y la navegación centralizada en `go_router`.

La meta final (DOCX) es una app con autenticación real y datos servidos por un servicio remoto. La
etapa entregada construyó la base arquitectónica y el primer flujo de forma **local**, para no
mezclar la puesta a punto del esqueleto con la integración remota.

## 3. Etapa actual: alcance entregado (local)

Esta etapa está implementada y verificada (commit `e8d7646`). Lo que entrega:

- Proyecto Flutter `agg` con destino Android (`android/` presente, `pubspec.yaml` con `go_router`,
  `provider` y `shared_preferences`).
- Capas de Clean Architecture: `domain` (entidad `Movement`, contrato `MovementRepository`,
  `RegisterMovementUseCase`, `GetMovementsUseCase`, `InvalidMovementException`), `data`
  (`LocalMovementRepository`, `MovementLocalDataSource`, `MovementModel`) y `presentation`
  (`MovementsViewModel`, `RegisterMovementViewModel`, páginas de consulta y de registro).
- MVVM en presentación: ViewModels como `ChangeNotifier`, entregados por `provider`
  (`MultiProvider` en `lib/app.dart`); las vistas leen estado y llaman acciones, no acceden al
  almacenamiento.
- Navegación con `go_router`: rutas `/` (consulta) y `/registrar` (registro).
- Flujo funcional: registrar un movimiento y consultar los movimientos registrados.
- Modelo del movimiento: **importe** (`double`), **fecha** (`DateTime`), **cuenta** (texto) y
  **categoría** (texto).
- Persistencia **local** mediante `shared_preferences`: una lista JSON de movimientos bajo la clave
  `agg_movements_v1`. Un contenido guardado ilegible produce el mensaje de error
  «No se pudieron leer los movimientos guardados.»
- Estados de interfaz del flujo: carga, datos, vacío y error.

Fuera de alcance en esta etapa (no se implementa, no se simula):

- Registro de usuarios e inicio de sesión (Sign up / Sign in).
- Sesión, token, cierre de sesión y rutas protegidas por sesión.
- Cualquier servicio remoto: sin `dio`, sin Firebase/Supabase, sin llamadas de red.
- Sincronización, caché remota o "modo offline" como característica.
- Cualquier indicación en la interfaz de que existe persistencia remota o de que los datos se
  sincronizan. No se usan servicios o repositorios simulados que aparenten éxito remoto.

## 4. Trabajo previsto para la etapa siguiente (según el DOCX)

Se documenta aquí para que la etapa actual no cierre puertas y para no confundirlo con lo ya
hecho. **Ninguno de estos puntos está implementado**: no hay autenticación, ni sesión, ni servicio
remoto, ni llamadas de red en el código entregado.

- **Interfaz y navegación:** pantallas mínimas de registro, inicio de sesión, consulta de las dos
  entidades maestras, y registro y consulta de la entidad transaccional; `go_router` con rutas,
  paso de parámetros y restricción de pantallas que requieren sesión válida.
- **Autenticación y sesión:** autenticación real con API REST + JWT, Firebase o Supabase;
  restauración de sesión con el token guardado de forma segura mediante `flutter_secure_storage`
  (nunca en `shared_preferences`, nunca en el repositorio); cierre de sesión.
- **Modelo y datos remotos:** al menos dos entidades maestras y una transaccional relacionada con
  ambas; consulta de ambas maestras y registro y consulta de transacciones verificables en el
  servicio remoto; `ApiService` centralizado (con `dio` en la opción REST, con `Future`,
  `async/await`, JSON, encabezados de autenticación y manejo de errores HTTP).
  En lo entregado, cuenta y categoría son **campos de texto** del movimiento, no entidades
  maestras consultables: convertirlas en las dos entidades maestras es trabajo de esta fase.
- **Arquitectura:** repositorio como abstracción sobre `ApiService` o el SDK remoto; el ViewModel
  nunca hace solicitudes remotas por sí mismo, las dependencias se le inyectan por `provider`.
- **Estado y errores:** estados de carga, datos, vacío y error en cada flujo relevante; aviso de
  fallos de red con opción de reintento.
- **Restricción de persistencia:** la versión final **no** implementa base de datos local ni
  sincronización diferida para datos de negocio. `shared_preferences` queda limitado a
  preferencias no críticas (por ejemplo el tema visual).

## 5. Transición entre etapas: la persistencia local actual es provisional

La etapa entregada guarda los movimientos en el dispositivo, en `shared_preferences`, porque
todavía no existe servicio remoto. Esto **no** es la arquitectura final y contradeciría la
restricción del DOCX (nada de datos de negocio locales) si se mantuviera en la entrega final. Lo
que ya está preparado para el cambio:

- La lectura y escritura local viven solo en `data` (`MovementLocalDataSource` +
  `LocalMovementRepository`) detrás del contrato `MovementRepository` de `domain`; los ViewModels
  y las vistas dependen del contrato, no de `shared_preferences`.
- La interfaz no anuncia almacenamiento local: no hay textos de "guardado sin conexión" ni
  "sincronizado", y no existe servicio simulado que aparente éxito remoto.
- Pendiente en la etapa siguiente: retirar `shared_preferences` como almacén de datos de negocio,
  reemplazar la implementación del repositorio por la remota y dejar `shared_preferences` solo para
  preferencias no críticas.

## 6. Decisiones

El usuario no nombró estas decisiones; se listan con su estado real.

Resueltas al entregar la etapa local (vigentes mientras dure esta etapa, revisables en F4):

1. **Persistencia local:** `shared_preferences` con la lista de movimientos serializada como JSON
   bajo la clave `agg_movements_v1`. Suficiente para el flujo local; **inaceptable** como almacén
   de datos de negocio en la entrega final según el DOCX (sección 5).
2. **Campos del movimiento:** importe (`double`), fecha (`DateTime`), cuenta (`String`) y categoría
   (`String`), con validación de importe/cuenta/categoría en el caso de uso
   (`InvalidMovementException`).

Siguen abiertas (bloquean parte de F4, no de la etapa entregada):

3. **Proveedor remoto** de la etapa siguiente (REST propio + `dio`, Firebase o Supabase) y su
   modelo de datos.
4. **Entidades maestras:** atributos y relaciones de cuenta y categoría cuando dejen de ser texto
   plano; operaciones exigidas por el DOCX (consulta de ambas maestras).
5. **Moneda y datos adicionales** del movimiento (tipo, nota, identificadores) y su validación.

## 7. Organización del código

Estructura **entregada**, por funcionalidad con las tres capas separadas:

```
lib/
  main.dart                  # arranque: construye SharedPreferences y el repositorio local
  app.dart                   # MaterialApp.router, MultiProvider (provider), rutas go_router
  features/
    movements/
      domain/
        entities/movement.dart
        failures/invalid_movement_exception.dart
        repositories/movement_repository.dart
        use_cases/{register,get}_movements_use_case.dart
      data/
        models/movement_model.dart
        datasources/movement_local_data_source.dart   # shared_preferences + JSON
        repositories/local_movement_repository.dart
      presentation/
        pages/{movements,register_movement}_page.dart
        view_models/{movements,register_movement}_view_model.dart
```

Reglas de dependencia respetadas: `presentation` → `domain`; `data` → `domain`; `domain` sin
dependencias de Flutter ni de `data`. Los ViewModels dependen de casos de uso de `domain`; solo
`main.dart` conoce la implementación concreta del repositorio. F4 añade `data/remote` (ApiService +
repositorio remoto) sin tocar `presentation`.

## 8. Fases de trabajo

| Fase | Contenido | Estado |
| --- | --- | --- |
| F0 | Especificación de la tarea y este plan de migración | **Entregada** — `9933986`; prosa, sin prueba automática (Especificación S1) |
| F1 | Esqueleto del proyecto Flutter Android, `go_router`, `provider`, tema y estructura de capas | **Entregada** — `e8d7646` |
| F2 | Flujo local de movimientos: movimiento con cuenta y categoría, registro y consulta, ViewModels y estados | **Entregada** — `e8d7646` (persistencia `shared_preferences`/JSON) |
| F3 | Pruebas del flujo por la interfaz pública y verificación base | **Entregada** — 18 pruebas; resultados en la sección 9 |
| F4 | Etapa siguiente: autenticación real, servicio remoto, entidades maestras, sesión protegida y retiro de la persistencia local de negocio | **No iniciada** |

## 9. Verificación de la etapa local

Comandos ejecutados desde la raíz del repositorio al entregar T2, con su resultado observado:

| Comando | Resultado observado |
| --- | --- |
| `flutter analyze` | Sin hallazgos (análisis limpio). |
| `flutter test` | 18 pruebas, todas aprobadas. |
| `flutter build apk --debug` | APK de depuración generado (`build/app/outputs/flutter-apk/app-debug.apk`). |

Notas de esa ejecución:

- El build requirió instalar el NDK antes de compilar, con
  `android --no-metrics sdk install 'ndk/28.2.13676358'`; el build se ejecutó después de esa
  instalación.
- **No se ejecutó la app en un dispositivo ni en un emulador**: la comprobación es de análisis,
  pruebas y compilación, no una prueba manual del flujo en Android.

Estos resultados corresponden a la entrega registrada en `e8d7646`; actualizar este documento no
los volvió a ejecutar.

## 10. Riesgos y puntos de atención

- **Persistencia local vs. requisito final:** si la implementación local sobrevive a la etapa
  siguiente, incumple la restricción del DOCX (sin base de datos local de datos de negocio).
- **Aparentar funciones inexistentes:** cualquier texto, estado o servicio simulado que sugiera
  autenticación, sincronización o datos remotos es un incumplimiento explícito de la solicitud.
- **Fuga de capas:** si una vista o un ViewModel accede directamente al almacenamiento o al futuro
  `ApiService`, la migración a remoto deja de ser un cambio localizado.
- **`shared_preferences` con datos de negocio:** es la deuda principal de la etapa entregada
  frente al DOCX. Si F4 no la retira, la entrega final incumple la restricción de "sin datos de
  negocio locales".
- **Cuenta y categoría como texto:** hoy no existen como entidades maestras consultables, que es
  un requisito explícito de la rúbrica; F4 debe introducirlas.
- **Sin ejecución en dispositivo:** el flujo está cubierto por pruebas y compila, pero no se
  verificó manualmente en Android (formularios, navegación, teclado, orientación).
- **Entorno de compilación Android:** el build depende del SDK/NDK instalados. En la entrega se
  necesitó instalar `ndk/28.2.13676358`; en una máquina distinta puede faltar y el build fallará
  hasta instalarlo. Un fallo de entorno se reporta como tal, no como éxito.
