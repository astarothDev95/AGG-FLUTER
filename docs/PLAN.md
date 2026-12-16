# Plan de migración de AGG a Flutter para Android

Documento de planificación y estado. Describe la migración de AGG a una aplicación Flutter para
Android con Clean Architecture y MVVM, conserva el historial de la etapa local y documenta la etapa
remota entregada.

**Estado general:** la etapa local (fases F1–F3) quedó **entregada** y luego **reemplazada** por la
etapa remota (fase F4), que está **entregada**: la app es Flutter Android con Clean Architecture y
MVVM, autenticación Supabase, categorías y cuentas como entidades maestras, movimientos
transaccionales, presupuestos y una meta de ahorro en Supabase, todo con RLS. La última verificación
en árbol limpio es sobre el commit `7c4692a` (sección 9.3); las secciones 9 y 9.1–9.2 conservan el
historial de la etapa local. Cada sección indica qué etapa describe.

## 1. Contexto y fuentes

- **Solicitud del usuario (etapa local, histórica):** iniciar la app Flutter para Android con Clean
  Architecture y MVVM usando `provider`, `ChangeNotifier` y `go_router`; primer flujo: registrar y
  consultar un movimiento asociado a una cuenta y una categoría; dejar autenticación y datos
  remotos para la etapa siguiente, sin simularlos como si ya funcionaran.
- **Documento de la cátedra:** `Trabajo_Autonomo_Flutter_API.docx` (raíz del repositorio, sin
  versionar). Define el trabajo completo: aplicación Android con Flutter y datos remotos,
  autenticación real, dos entidades maestras y una transaccional, `go_router`, `provider` +
  `ChangeNotifier`, `ApiService` con `dio` (o SDK de Firebase/Supabase), y una rúbrica de
  evaluación. Se usa aquí **solo como contexto de la meta final**; no se copia como si fuera el
  alcance de esta etapa.
- **Rama de trabajo:** `feature/agg-android`. Commits de la etapa local: `9933986` (este plan, T1)
  y `e8d7646` (app Flutter Android y flujo local de movimientos, T2). Commits de la etapa remota y
  de paridad (2026-12): `1ac1e3b`, `deef745`, `c5c2e45`, `db2aae1`, `7f23c06`, `3381afc`,
  `d62180f`, `2916204`, `e0c7049`, `be876ce`, `5c3beb2`, `87ed253`, `e11409d`, `49e7e97`,
  `0b64172`, `b79185d`, `58433f2`, `cfa380b`, `e2765da`, `6b7af08` y `7c4692a` (retiro del almacén
  local y reglas de respaldo). El DOCX de la cátedra sigue sin versionar.

No existe en el repositorio el código de la aplicación nativa previa: la "migración" se ejecuta
como proyecto Flutter nuevo que reemplaza a esa app, no como conversión de fuentes existentes.

## 2. Objetivo de la migración

Reescribir AGG como aplicación Android en Dart/Flutter, organizada por funcionalidades y separando
presentación, dominio y datos, con el estado de la interfaz gestionado por ViewModels
(`ChangeNotifier`) entregados por `provider`, y la navegación centralizada en `go_router`.

La meta final (DOCX) es una app con autenticación real y datos servidos por un servicio remoto. La
etapa local construyó la base arquitectónica y el primer flujo de forma **local**, para no mezclar
la puesta a punto del esqueleto con la integración remota; después esa base local fue reemplazada
por la etapa remota entregada (sección 4.2).

## 3. Etapa local (histórica): alcance entregado y reemplazado

Contenido histórico de la etapa local (`e8d7646`), ya reemplazada: el almacén local fue retirado en
`7c4692a` (sección 5) y los datos de negocio viven solo en Supabase (sección 4.2). Lo que entregó:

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
- **Respaldo del dispositivo:** los movimientos quedan excluidos de la copia de seguridad en la nube
  y de la transferencia directa entre dispositivos, en todas las versiones de Android que cubre la
  app (histórico; estado actual en la sección 5.1).
- Estados de interfaz del flujo: carga, datos, vacío y error.

Fuera de alcance en esta etapa (no se implementa, no se simula):

- Registro de usuarios e inicio de sesión (Sign up / Sign in).
- Sesión, token, cierre de sesión y rutas protegidas por sesión.
- Cualquier servicio remoto: sin `dio`, sin Firebase/Supabase, sin llamadas de red.
- Sincronización, caché remota o "modo offline" como característica.
- Cualquier indicación en la interfaz de que existe persistencia remota o de que los datos se
  sincronizan. No se usan servicios o repositorios simulados que aparenten éxito remoto.

## 4. Etapa remota (F4): entregada

Requisitos del DOCX para la etapa siguiente. Quedaron implementados en la etapa remota y de paridad
(alcance en la sección 4.2, adaptaciones en la 4.3); la planificación histórica se conserva en la
sección 4.1.

- **Interfaz y navegación:** pantallas de registro (Sign up), inicio de sesión (Sign in), consulta
  de las dos entidades maestras, y registro y consulta de la entidad transaccional; `go_router` con
  rutas, paso de parámetros y restricción de pantallas que requieren sesión válida.
- **Autenticación y sesión:** autenticación real con Supabase; restauración de sesión con el token
  guardado de forma segura mediante `flutter_secure_storage` (nunca en `shared_preferences`, nunca
  en el repositorio); cierre de sesión.
- **Modelo y datos remotos:** dos entidades maestras (categorías y cuentas) y una transaccional
  (movimientos) relacionada con ambas; consulta de ambas maestras y registro y consulta de
  movimientos verificables en Supabase; acceso remoto centralizado en una abstracción sobre el SDK
  de Supabase con `Future`, `async/await`, JSON y manejo de errores.
- **Arquitectura:** repositorio como abstracción sobre el cliente remoto; el ViewModel nunca hace
  solicitudes remotas por sí mismo; las dependencias se le inyectan por `provider`.
- **Estado y errores:** estados de carga, datos, vacío y error en cada flujo relevante; aviso de
  fallos de red con opción de reintento.
- **Restricción de persistencia:** la versión final no implementa base de datos local ni
  sincronización diferida para datos de negocio. `shared_preferences` no guarda datos de negocio;
  el SDK lo usa para el verificador PKCE y el token de sesión vive en `flutter_secure_storage`.

### 4.1 Etapa remota (F4): planificación histórica registrada

La planificación de esta etapa vive en `odd/tasks/agg-remote.md`. Ese documento contiene los
requisitos de la cátedra citados textualmente (interfaz y navegación con rutas protegidas y
parámetros, autenticación y sesión, dos entidades maestras y una transaccional, servicio remoto sin
datos de negocio locales, Clean Architecture y MVVM, estados de interfaz), una tarea por línea con
su identificador, la especificación que cubre y su ruta de ejecución (`writer`/`verify`), y el
registro de decisiones. Este plan no duplica ese detalle: lo referencia.

- **Decisión de servicio (2026-12-07, tomada por el usuario):** **Supabase**, con la razón
  «Supabase (más rápido, sin backend propio)». Cierra la pregunta que quedaba abierta en el punto 3
  de la sección 6. El SDK oficial de Supabase queda detrás de la abstracción de servicio
  (`ApiService` equivalente) y del repositorio (secciones 4 y 7); la sesión se restaura desde
  almacenamiento seguro, nunca desde `shared_preferences`.
- **Deuda a retirar, no base a extender:** el almacén de datos de negocio en `shared_preferences`
  (`agg_movements_v1`) ya contradecía la restricción de la cátedra en la etapa entregada. Quedó
  **retirado** en el commit `7c4692a` (secciones 5 y 10); no se amplió, no se migró con
  sincronización diferida y no se convirtió en caché sin conexión.
- **Estado al planificar (histórico):** en ese momento no había implementación, ni migraciones SQL
  en el repositorio, ni cambios de `pubspec`, ni proyecto de Supabase creado. Ese estado quedó
  superado por la entrega descrita en la sección 4.2.

### 4.2 Alcance entregado en F4 y paridad

La etapa local fue reemplazada; el almacén local de movimientos ya no existe. La app entregada:

- Es Flutter para Android con Clean Architecture y MVVM, `provider`, `ChangeNotifier` y
  `go_router`.
- Tiene autenticación Supabase: registro (Sign up) con nombre, inicio de sesión (Sign in), cierre
  de sesión (Sign out), restauración de sesión desde `flutter_secure_storage` (token de acceso y
  refresco), rutas protegidas, estado de restauración y manejo de vencimiento de sesión.
- Tiene dos entidades maestras (**categorías** y **cuentas**), la entidad transaccional
  **movimientos** relacionada con ambas, **presupuestos** y **una meta de ahorro**, todo en Supabase
  con RLS por `auth.uid()`.
- Usa un shell de cuatro pestañas («Inicio», «Historial», «Presupuesto», «Más») con botón central
  elevado `+`; incluye Home, formulario de transacción, historial con eliminación diferida y
  «Deshacer», Presupuesto, Más (Resumen mensual, Categorías, Cuentas, Acerca de, Cerrar sesión) y
  alertas de presupuesto con notificaciones Android (canal «Alertas de presupuesto»,
  `POST_NOTIFICATIONS` en Android 13+).
- No guarda datos de negocio locales; las reglas de respaldo excluyen
  `sharedprefs:FlutterSharedPreferences.xml` y `sharedprefs:FlutterSecureStorage.xml` (sección 5.1).

### 4.3 Adaptaciones a la rúbrica registradas explícitamente

- **Categorías y cuentas como entidades maestras:** la app original no tiene cuentas (usa una base
  Room local sin autenticación); la rúbrica exige dos entidades maestras y relaciona la
  transaccional con ambas. Por eso el formulario gana selector de cuenta y «Más» gana «Cuentas».
- **Dinero `numeric(12,2)`:** la app original guarda centavos enteros; Supabase usa
  `numeric(12,2)` y la app intercambia texto decimal exacto con dos decimales, nunca `float`.
- **Datos solo en Supabase:** sin base de datos local de negocio, sin caché ni sincronización
  diferida; el SDK usa `shared_preferences` para el verificador PKCE y la sesión va en
  almacenamiento seguro.
- **Cierre de sesión y «Cuentas» son agregados de la rúbrica:** no existen en la app original; no
  se presentan como comportamiento original.
- **Voseo en todos los textos:** el original mezcla voseo y tuteo; la app Flutter usa voseo.
- **Mensaje de notificación:** no se copia el defecto del original que imprime el mes como nombre
  de presupuesto; la notificación usa «mensual» o el nombre de la categoría.
- **Diseño adaptable (S18, rúbrica):** el original usa un umbral de 600 dp (su clase de ancho
  Compact) y, a partir de ahí, riel de navegación y pantallas de dos paneles (Home, Presupuesto,
  Más como lista-detalle 40/60 y Resumen mensual en dos columnas). La app Flutter reproduce ese
  umbral y esas pantallas (`2bae9d4`, `dca45dc`, `0bd4e97`, `30befd0`). Donde el original no tiene
  rama ancha hay adaptaciones: Categorías y Cuentas quedan centradas con ancho máximo de 720 dp
  (`30befd0`), Historial con ancho máximo de 720 dp y el formulario de transacción con ancho
  máximo de 560 dp (`d4ecec8`). La comprobación manual en el Galaxy S25 Ultra en horizontal
  confirmó el riel, los dos paneles de Inicio, Presupuesto y Más (lista-detalle) y las columnas
  centradas de Historial y el formulario; el resto de pantallas y tamaños quedan sin verificar
  (sección 9.3). El diseño adaptable quedó fuera del primer relevamiento y se
  agregó después del pedido del humano (punto abierto y L8 de `odd/tasks/agg-parity.md`); el
  nombre de la aplicación se ajustó a «AGG» (`510472d`).

## 5. Transición entre etapas: la persistencia local fue retirada

La etapa local (`e8d7646`) guardaba los movimientos en el dispositivo, en `shared_preferences`,
porque todavía no existía servicio remoto. Eso contradecía la restricción del DOCX (nada de datos
de negocio locales) y quedó **reemplazado**: el almacén local (`agg_movements_v1`,
`MovementLocalDataSource`, `LocalMovementRepository` y su cableado en `main.dart`) se eliminó en
`7c4692a`.

Lo que se había preparado para el cambio (histórico):

- La lectura y escritura local vivían solo en `data` detrás del contrato `MovementRepository` de
  `domain`; los ViewModels y las vistas dependían del contrato, no de `shared_preferences`.
- La interfaz no anunciaba almacenamiento local ni existió un servicio simulado que aparentara
  éxito remoto.
- El retiro efectivo: reemplazo por los repositorios remotos, eliminación de las pruebas del
  almacén local y `shared_preferences` sin datos de negocio.

**Estado actual:** no hay almacén de negocio local. `shared_preferences` permanece como
dependencia directa de `pubspec.yaml` solo porque un test de widget de S13
(`test/features/movements/presentation/movements_flow_test.dart`) importa
`SharedPreferences.setMockInitialValues` para limpiar el verificador PKCE del SDK entre pruebas; no
guarda datos de negocio.

### 5.1 Respaldo y transferencia entre dispositivos

**Estado anterior a F5 (histórico, comprobado):** el manifiesto no declaraba
`android:fullBackupContent` ni `android:dataExtractionRules`, y `android:allowBackup` no estaba
definido, así que Android usaba su valor por defecto (`true`). Con esa configuración el archivo
`shared_prefs/FlutterSharedPreferences.xml`, que contenía la clave `agg_movements_v1`, entraba en la
copia en la nube y en la transferencia entre dispositivos.

**Configuración entregada en F5 (histórica, cuando el archivo contenía movimientos):**

| Versión de Android | Mecanismo | Archivo | Efecto |
| --- | --- | --- | --- |
| 11 (API 30) y anteriores | `android:fullBackupContent` | `android/app/src/main/res/xml/backup_rules.xml` | excluía `sharedpref:FlutterSharedPreferences.xml`; en estas versiones la copia en la nube y la transferencia usan el mismo mecanismo |
| 12 (API 31) y posteriores | `android:dataExtractionRules` | `android/app/src/main/res/xml/data_extraction_rules.xml` | excluía el mismo archivo en `<cloud-backup>` y en `<device-transfer>` |

**Estado actual (commit `7c4692a`, S13):** sin datos de negocio locales, las reglas excluyen dos
archivos en `<full-backup-content>` (Android 11 y anteriores) y en `<cloud-backup>` y
`<device-transfer>` (Android 12+):

- `sharedprefs:FlutterSharedPreferences.xml`: lo usa `supabase_flutter` para el verificador PKCE.
- `sharedprefs:FlutterSecureStorage.xml`: lo usa `flutter_secure_storage` para la sesión de
  Supabase (token de acceso y refresco).

`android:allowBackup` sigue con su valor por defecto (`true`): no se apaga el respaldo de toda la
app, se excluyen los archivos de autenticación. La copia de seguridad de Android trabaja por
archivo, no por clave; si en el futuro se guardan otras preferencias en esos archivos, quedan
excluidas por la regla.

**Comprobación de política:** `test/android/backup_policy_test.dart` lee los archivos reales de
`android/` y verifica las exclusiones actuales; se actualizó en `7c4692a`. La comprobación
empaquetada con `aapt2` de la sección 9.1 corresponde a la entrega histórica de F5.

## 6. Decisiones

El usuario no nombró estas decisiones; se listan con su estado real. La etapa local quedó
reemplazada por F4 (sección 4.2).

Resueltas en la etapa local (históricas, superadas por F4):

1. **Persistencia local:** `shared_preferences` con la lista de movimientos serializada como JSON
   bajo la clave `agg_movements_v1`. Suficiente para el flujo local; **inaceptable** como almacén
   de datos de negocio en la entrega final según el DOCX (sección 5). Retirada en `7c4692a`.
2. **Campos del movimiento:** importe (`double`), fecha (`DateTime`), cuenta (`String`) y categoría
   (`String`), con validación en el caso de uso (`InvalidMovementException`). Superada en F4:
   importe decimal exacto (`numeric(12,2)`) y cuenta/categoría como entidades maestras.

Resueltas en F4 y paridad:

3. **Proveedor remoto:** **resuelto** el 2026-12-07 por el usuario — **Supabase** («más rápido, sin
   backend propio»). Registrada en `odd/tasks/agg-remote.md` (S6) y en la sección 4.1.
4. **Entidades maestras:** resueltas como **categorías** y **cuentas** (S14); los **movimientos**
   son la entidad transaccional relacionada con ambas; hay **presupuestos** y **una meta de
   ahorro**.
5. **Moneda y datos adicionales:** importes `numeric(12,2)` con `check (amount > 0)` y texto
   decimal exacto de dos decimales en la app (S15); el movimiento tiene tipo, descripción opcional,
   cuenta, categoría y fecha; los umbrales de presupuesto usan aritmética entera exacta.
6. **Agregados de la rúbrica:** cierre de sesión y «Cuentas» (S11, S14); se documentan como
   agregados, no como comportamiento de la app original.
7. **Voseo:** todos los textos de la app Flutter usan voseo; el original mezclaba voseo y tuteo.
8. **Mensaje de notificación:** no se copia el defecto original (mes impreso como nombre de
   presupuesto); se usa «mensual» o el nombre de la categoría.

Punto abierto de la entrega:

9. **Nombre/URL del repositorio en el enunciado:** las instrucciones generales piden un repositorio
   diferente para el trabajo, mientras que la sección 5 pide la URL del mismo repositorio de la
   primera etapa; sigue sin decidirse con el usuario. No se inventa ni se escribe una URL.

## 7. Organización del código

Estructura **entregada**, por funcionalidad con las capas separadas (la estructura local de la
etapa anterior fue retirada en `7c4692a`):

```
lib/
  main.dart                  # arranque: Supabase.initialize con sesión en almacenamiento seguro
  app.dart                   # MaterialApp.router, MultiProvider, tema y router
  app_providers.dart         # inyección de ViewModels y repositorios remotos
  app_router.dart            # rutas, guardián de sesión, shell de 4 pestañas, subrutas de Más
  core/
    config/supabase_config.dart        # URL y clave por --dart-define, fuera del repo
    remote/{remote_client,remote_failure,supabase_remote_client}.dart
  features/
    accounts/{data,domain}             # entidad maestra cuenta
    alerts/{data,domain}               # alertas de presupuesto y notificaciones Android
    auth/{data,domain,presentation}    # sesión Supabase en almacenamiento seguro
    budgets/{data,domain,presentation} # presupuestos y meta de ahorro
    categories/{data,domain}           # entidad maestra categoría
    finance/domain                     # reglas y cálculos exactos (dinero, dashboard, alertas)
    history/{domain,presentation}      # historial, filtros y eliminación diferida
    home/{domain,presentation}         # Home
    more/{domain,presentation}         # Resumen mensual, Categorías, Cuentas, Acerca de
    movements/{data,domain}            # movimientos remotos
    shell/presentation                 # shell de 4 pestañas y pestaña Más
    transactions/{domain,presentation} # formulario de transacción
  ui/                                  # tema, marca y barra de la identidad AGG
```

Reglas de dependencia respetadas: `presentation` → `domain`; `data` → `domain`; `domain` sin
dependencias de Flutter ni de `data`. Los ViewModels (`ChangeNotifier` entregados por `provider`)
dependen de casos de uso y contratos; `main.dart`/`app.dart` son la raíz de composición y el único
lugar que conoce Supabase; `go_router` centraliza rutas y el guardián de sesión; no hay almacén
local de datos de negocio.

## 8. Fases de trabajo

| Fase | Contenido | Estado |
| --- | --- | --- |
| F0 | Especificación de la tarea y este plan de migración | **Entregada** — `9933986`; prosa, sin prueba automática (Especificación S1) |
| F1 | Esqueleto del proyecto Flutter Android, `go_router`, `provider`, tema y estructura de capas | **Entregada** — `e8d7646` |
| F2 | Flujo local de movimientos: movimiento con cuenta y categoría, registro y consulta, ViewModels y estados | **Entregada** — `e8d7646` (persistencia `shared_preferences`/JSON; retirada en `7c4692a`) |
| F3 | Pruebas del flujo por la interfaz pública y verificación base | **Entregada** — 18 pruebas; resultados históricos en la sección 9 |
| F4 | Autenticación real, servicio remoto, entidades maestras, sesión protegida, presupuestos, meta de ahorro y retiro de la persistencia local de negocio | **Entregada** — commits `1ac1e3b`, `deef745`, `c5c2e45`, `be876ce`, `5c3beb2`, `87ed253`, `e11409d`, `49e7e97`, `0b64172`, `b79185d`, `58433f2`, `cfa380b`, `e2765da`, `6b7af08`, `7c4692a`; servicio: Supabase |
| F5 | Respaldo: exclusión de los archivos de autenticación de la copia en la nube y de la transferencia entre dispositivos | **Entregada** — reglas de respaldo por versión de Android actualizadas en `7c4692a` (sección 5.1); prueba de política actualizada |
| F6 | Paridad funcional con la app original y adaptaciones de rúbrica (`odd/tasks/agg-parity.md`) | **Entregada** — migración `2916204`, dominio `e0c7049`, commits de paridad hasta `7c4692a`; verificación final en la sección 9.3 |
| F7 | Diseño adaptable y nombre de la app (`odd/tasks/agg-parity.md` S18, S19, T13–T19) | **Implementada, verificada parcialmente en dispositivo** — commits `510472d` (rótulo «AGG»), `2bae9d4` (umbral 600 dp y riel de navegación), `dca45dc` (Home de dos paneles), `0bd4e97` (Presupuesto de dos paneles), `30befd0` (Más lista-detalle y Resumen mensual en dos columnas; Categorías y Cuentas con ancho máximo 720 dp), `d4ecec8` (Historial 720 dp y formulario 560 dp); `flutter analyze` «No issues found!» y `flutter test` 534 aprobadas; comprobación manual en el teléfono físico en horizontal registrada en la sección 9.3 (riel, dos paneles de Inicio, Presupuesto y Más lista-detalle, columnas centradas de Historial y formulario); quedan pendientes la tablet y los puntos no verificados de T19/9.3 |

## 9. Verificación de la etapa local (histórica)

Comandos ejecutados desde la raíz del repositorio al entregar T2, con su resultado observado. El
estado final de verificación está en la sección 9.3:

| Comando | Resultado observado |
| --- | --- |
| `flutter analyze` | Sin hallazgos (análisis limpio). |
| `flutter test` | 18 pruebas, todas aprobadas. |
| `flutter build apk --debug` | APK de depuración generado (`build/app/outputs/flutter-apk/app-debug.apk`). |

Notas de esa ejecución:

- El build requirió instalar el NDK antes de compilar, con
  `android --no-metrics sdk install 'ndk/28.2.13676358'`; el build se ejecutó después de esa
  instalación.
- La verificación de T2 fue de análisis, pruebas y compilación: no incluyó ejecución en dispositivo
  ni en emulador. La ejecución manual en emulador figura en la sección 9.2.

Estos resultados corresponden a la entrega registrada en `e8d7646`; actualizar este documento no
los volvió a ejecutar.

### 9.1 Verificación de la configuración de respaldo (F5)

Comandos ejecutados desde la raíz del repositorio al entregar este cambio, con su resultado
observado:

| Comando | Resultado observado |
| --- | --- |
| `flutter test test/android/backup_policy_test.dart` | 4 pruebas de la política de respaldo aprobadas. Antes de implementar (RED): 3 fallaban porque el manifiesto no declaraba los atributos y faltaban los dos archivos de reglas. |
| `flutter analyze` | Sin hallazgos. |
| `flutter test` | 25 pruebas, todas aprobadas. |
| `flutter build apk --debug` | APK de depuración generado (`build/app/outputs/flutter-apk/app-debug.apk`). |
| `"$LOCALAPPDATA/Android/Sdk/build-tools/36.0.0/aapt2.exe" dump xmltree --file AndroidManifest.xml build/app/outputs/flutter-apk/app-debug.apk` | El manifiesto empaquetado declara `fullBackupContent=@0x7f100000` y `dataExtractionRules=@0x7f100001`. |
| `"$LOCALAPPDATA/Android/Sdk/build-tools/36.0.0/aapt2.exe" dump resources build/app/outputs/flutter-apk/app-debug.apk` | Los recursos se resuelven a `xml/backup_rules` (0x7f100000) y `xml/data_extraction_rules` (0x7f100001), ambos presentes en el APK. |
| `"$LOCALAPPDATA/Android/Sdk/build-tools/36.0.0/aapt2.exe" dump xmltree --file res/xml/backup_rules.xml …` y `--file res/xml/data_extraction_rules.xml …` | En el APK, `path="FlutterSharedPreferences.xml"` con `domain="sharedpref"` aparece en `full-backup-content`, en `cloud-backup` y en `device-transfer`. |
| `grep` sobre `build/app/intermediates/merged_manifests/debug/processDebugManifest/AndroidManifest.xml` | Ambos atributos están en el manifiesto fusionado; `android:allowBackup` sigue sin declararse (valor por defecto `true`). |

Las pruebas de `test/android/backup_policy_test.dart` leen los archivos reales de `android/` y
resuelven el nombre del archivo de preferencias desde el paquete `shared_preferences_android`
instalado (`.dart_tool/package_config.json`), para que la exclusión apunte al archivo que la app
escribe de verdad y no a un nombre copiado a mano en el test. En `7c4692a` la prueba se amplió a
`FlutterSecureStorage.xml`; el volcado `aapt2` registrado arriba corresponde a la verificación
histórica de F5.

### 9.2 Ejecución en emulador (registrada)

Prueba manual en el emulador `medium_phone`: se registró un movimiento de **123,45** con cuenta
**Efectivo** y categoría **Comida**; se detuvo la app a la fuerza (`force-stop`) y se volvió a abrir;
la consulta mostró **exactamente una fila, con los mismos datos**. Es una ejecución previa,
registrada aquí; actualizar este documento no la repitió.

### 9.3 Verificación de la etapa remota y de paridad (commit `7c4692a`)

Verificación final en árbol limpio sobre el commit `7c4692a`, con su resultado observado:

| Comando | Resultado observado |
| --- | --- |
| `flutter analyze` | «No issues found!». |
| `flutter test` | 437 pruebas, todas aprobadas. |
| `flutter build apk --debug` | APK de depuración generado (176 MB). |

Comprobaciones manuales en dispositivo físico (Galaxy S25 Ultra por USB):

- Alta, edición, eliminación y «Deshacer» de transacciones; refresco del historial tras guardar.
- Presupuestos y meta de ahorro; categorías; rechazo al eliminar una cuenta en uso; resumen
  mensual; «Acerca de».
- Notificaciones de presupuesto al 80 % y 100 % y solicitud del permiso de notificaciones en
  Android 13+.

Migración remota:

- `supabase/migrations/20261214_parity.sql` se ejecutó dos veces sobre un PostgreSQL 16 descartable
  con la sonda de 18 aserciones `supabase/tests/parity_probe.sql`, y se aplicó una vez en el
  proyecto real desde el SQL Editor.

Verificación posterior del diseño adaptable (commits `510472d`–`d4ecec8`), resultado observado:

| Comando | Resultado observado |
| --- | --- |
| `flutter analyze` | «No issues found!». |
| `flutter test` | 534 pruebas, todas aprobadas (suite completa). |

Esta actualización documental no repitió esos comandos. La prueba del rótulo del lanzador está
en `test/android/launcher_label_test.dart` (`510472d`). Un defecto real de desbordamiento en la
leyenda de Home ancha, detectado por la suite completa, se corrigió antes de confirmar `dca45dc`
con una prueba de regresión (nombres largos e importes grandes).

Comprobación manual del diseño adaptable en el teléfono físico (Galaxy S25 Ultra, APK instalado
compilado desde `d4ecec8`), por USB: en vertical no hay cambios y se mantiene la barra inferior;
en horizontal aparece el riel de navegación a la izquierda («+» arriba y las cuatro secciones),
Inicio muestra dos paneles (balance e ingresos/gastos a la izquierda, gráfico por categoría y
«Resumen del mes» a la derecha, cada uno con desplazamiento), Presupuesto muestra dos paneles
(presupuesto mensual a la izquierda con 90 % de progreso, meta de ahorro a la derecha), Más
muestra lista-detalle (menú a la izquierda y «Resumen mensual» en el panel de detalle con selector
de mes, balance, ingresos y gastos), Historial queda en columna centrada y el formulario de
transacción queda en columna centrada con los mosaicos de categorías rápidas en una fila. La
evidencia visual son capturas para Inicio, Más y el formulario; para Presupuesto e Historial la
evidencia es el árbol de elementos en pantalla. El ajuste de rotación del teléfono se restauró
después a vertical con rotación automática desactivada.

**No verificado (registrado tal cual):**

- Aislamiento real entre dos usuarios contra el proyecto Supabase real: solo se probó la sonda en
  PostgreSQL y el rechazo de escrituras anónimas.
- Restauración desde una copia de seguridad en la nube.
- Otras versiones de Android u otros dispositivos distintos del Galaxy S25 Ultra.
- La pantalla negra vista una vez en el teléfono tras inactividad sigue sin explicación: se hizo
  un intento de reproducción posterior (app dejada 2 minutos en segundo plano y reabierta con
  capturas a 1 y 6 segundos): se renderizó normalmente, capturas de 164 KB, y no se reprodujo;
  el caso original (app abierta e inactiva en primer plano) no se intentó, por lo que sigue sin
  explicación.
- «Deshacer» falló una vez en el teléfono y no se pudo reproducir después; se endureció y quedó
  cubierto con pruebas (`58433f2`).
- Los datos locales de la app anterior no se migraron a Supabase.
- No hay prueba de interfaz contra el servicio real en CI (las pruebas usan dobles).
- El diseño adaptable sigue sin verificar en una tablet o en otro tamaño de pantalla distinto del
  Galaxy S25 Ultra; en el teléfono físico en horizontal no se verificaron el tema claro, Categorías
  y Cuentas como páginas anchas independientes en el dispositivo, la ruta independiente de Resumen
  mensual ancha en el dispositivo, el uso del teclado en horizontal en el dispositivo ni el
  Presupuesto de dos paneles con las filas de «Por categoría» visibles (quedaban por debajo del
  pliegue).
- La corrección del desbordamiento en la leyenda de Home ancha sigue verificada solo con pruebas de
  widget (nombres largos e importes grandes); los diseños de dos paneles y las columnas centradas
  se comprobaron a mano en el teléfono físico en horizontal (párrafo anterior).

## 10. Riesgos y puntos abiertos (estado actual)

Retirados con la etapa remota: el almacén local de negocio (`7c4692a`), el uso de
`shared_preferences` para datos de negocio y la falta de cuenta/categoría como entidades maestras.

Puntos abiertos:

- **Aislamiento multiusuario no verificado contra el proyecto real:** solo se probó la sonda en
  PostgreSQL y el rechazo de escrituras anónimas; no se ejecutó una prueba real de dos usuarios
  contra Supabase.
- **Respaldo no verificado de extremo a extremo:** no se restauró desde una copia en la nube; la
  política se comprueba de forma estática sobre los archivos y pruebas.
- **Otros dispositivos y versiones:** las pruebas manuales se hicieron solo en un Galaxy S25 Ultra
  por USB; no se probó en otras versiones de Android ni en otros equipos.
- **Pantalla negra sin explicación:** se vio una vez en el teléfono tras inactividad y no se
  reprodujo con causa conocida.
- **«Deshacer» falló una vez en el teléfono:** no se pudo reproducir después; el caso se endureció
  y quedó cubierto con pruebas (`58433f2`).
- **Datos locales anteriores:** los datos de la app anterior no se migraron a Supabase.
- **Sin prueba de interfaz contra el servicio real en CI:** las pruebas usan dobles; no hay CI que
  ejecute la UI contra Supabase.
- **Conflicto de repositorio en el enunciado:** las instrucciones generales piden un repositorio
  diferente y la sección 5 pide la URL del mismo repositorio de la primera etapa; queda sin
  decidir por el humano. No se escribe una URL inventada.
- **`shared_preferences` como dependencia directa:** se mantiene en `pubspec.yaml` solo porque un
  test de widget de S13 (`test/features/movements/presentation/movements_flow_test.dart`) importa
  `SharedPreferences.setMockInitialValues`; no se usa para datos de negocio.
- **Voseo/tuteo mezclado en el original:** decisión aplicada: voseo en todos los textos de la app
  Flutter.
- **Entorno de compilación Android:** el build depende del SDK/NDK instalados. En la entrega local
  se necesitó instalar `ndk/28.2.13676358`; en una máquina distinta puede faltar y el build fallará
  hasta instalarlo. Un fallo de entorno se reporta como tal, no como éxito.
- **URL y clave de Supabase fuera del repositorio:** se pasan con `--dart-define` en la compilación
  (`SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`); no se escriben valores en el repositorio ni en la
  documentación.

## 11. Cómo ejecutar

Desde la raíz del repositorio:

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug \
  --dart-define=SUPABASE_URL=<tu-url> \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<tu-clave-publicable>
```

Los valores reales de URL y clave publicable no se guardan en el repositorio: se pasan en la
compilación con `--dart-define` (aquí solo hay marcadores de posición).

Base remota:

1. Aplicar una vez `supabase/migrations/20261214_parity.sql` en el SQL Editor de Supabase.
2. Verificar la migración sobre un PostgreSQL descartable con
   `supabase/tests/parity_probe.sql`, usando el comando Docker de su encabezado
   (`postgres:16-alpine`, montaje de solo lectura del repositorio y `psql` con
   `ON_ERROR_STOP=1`); en Git Bash de Windows se usa el montaje con ruta Windows y un puerto libre
   indicado allí.
