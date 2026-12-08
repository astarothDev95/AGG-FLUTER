# Plan de migración de AGG a Flutter para Android

Documento de planificación. Describe la migración de AGG a una aplicación Flutter para Android
con Clean Architecture y MVVM, y separa explícitamente **lo que corresponde a la etapa actual**
del trabajo **previsto para la etapa siguiente**.

Este documento es un plan: nada de lo aquí descrito se declara implementado ni verificado.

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
- **Rama de trabajo:** `feature/agg-android`. El repositorio no tiene commits al momento de
  escribir este plan; el único contenido inicial es este documento, la especificación de la tarea
  y el DOCX de la cátedra.

No existe en el repositorio el código de la aplicación nativa previa: la "migración" se ejecuta
como proyecto Flutter nuevo que reemplaza a esa app, no como conversión de fuentes existentes.

## 2. Objetivo de la migración

Reescribir AGG como aplicación Android en Dart/Flutter, organizada por funcionalidades y separando
presentación, dominio y datos, con el estado de la interfaz gestionado por ViewModels
(`ChangeNotifier`) entregados por `provider`, y la navegación centralizada en `go_router`.

La meta final (DOCX) es una app con autenticación real y datos servidos por un servicio remoto. La
etapa actual construye la base arquitectónica y el primer flujo de forma **local**, para no mezclar
la puesta a punto del esqueleto con la integración remota.

## 3. Alcance de la etapa actual (lo que se construye ahora)

Incluido:

- Proyecto Flutter con destino Android.
- Capas de Clean Architecture: `domain` (entidades, contratos de repositorio, casos de uso cuando
  aporten reglas), `data` (implementación de repositorios, fuente de datos) y `presentation`
  (pantallas/widgets + ViewModels).
- MVVM en presentación: `ChangeNotifier` como ViewModel, `provider` para entregar dependencias y
  refrescar la interfaz; las vistas reciben estado y acciones, no hacen persistencia directa.
- Navegación con `go_router`.
- Un flujo funcional: **registrar** un movimiento y **consultar** los movimientos registrados, con
  cada movimiento asociado a una **cuenta** y una **categoría**.
- Persistencia **local**, porque los datos remotos están diferidos en esta etapa.
- Estados de interfaz del flujo: carga, datos, vacío y error de validación.

Fuera de alcance en esta etapa (no se implementa, no se simula):

- Registro de usuarios e inicio de sesión (Sign up / Sign in).
- Sesión, token, cierre de sesión y rutas protegidas por sesión.
- Cualquier servicio remoto: sin `dio`, sin Firebase/Supabase, sin llamadas de red.
- Sincronización, caché remota o "modo offline" como característica.
- Cualquier indicación en la interfaz de que existe persistencia remota o de que los datos se
  sincronizan. No se usan servicios o repositorios simulados que aparenten éxito remoto.

## 4. Trabajo previsto para la etapa siguiente (según el DOCX)

Se documenta aquí para que la etapa actual no cierre puertas y para no confundirlo con lo ya
hecho. Ninguno de estos puntos está implementado.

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
- **Arquitectura:** repositorio como abstracción sobre `ApiService` o el SDK remoto; el ViewModel
  nunca hace solicitudes remotas por sí mismo, las dependencias se le inyectan por `provider`.
- **Estado y errores:** estados de carga, datos, vacío y error en cada flujo relevante; aviso de
  fallos de red con opción de reintento.
- **Restricción de persistencia:** la versión final **no** implementa base de datos local ni
  sincronización diferida para datos de negocio. `shared_preferences` queda limitado a
  preferencias no críticas (por ejemplo el tema visual).

## 5. Transición entre etapas: la persistencia local actual es provisional

La etapa actual guarda los movimientos en el dispositivo porque todavía no existe servicio
remoto. Esto **no** es la arquitectura final y contradice la restricción del DOCX si se mantuviera
en la entrega final. Por lo tanto:

- La implementación local se concentra detrás del contrato de repositorio de `domain`, de modo que
  sustituirla por una implementación remota sea un cambio en `data` y en el cableado de
  dependencias, no en las vistas ni en los ViewModels.
- La interfaz no anuncia almacenamiento local como funcionalidad (sin textos del tipo "guardado
  sin conexión" ni "sincronizado").
- En la etapa siguiente, la implementación local del repositorio se retira o se deja de usar; los
  datos de negocio pasan a leerse y escribirse contra el servicio remoto.

## 6. Decisiones pendientes (no las define esta etapa)

Estas decisiones no fueron indicadas por el usuario y no se resuelven en este plan; requieren
definición antes o durante la implementación:

1. **Mecanismo de persistencia local** de la etapa actual (por ejemplo: repositorio en memoria,
   `shared_preferences`, `sqflite`/Drift). Condiciona pruebas y durabilidad entre reinicios, y su
   descarte en la etapa siguiente.
2. **Conjunto de campos** de movimiento, cuenta y categoría (importe, moneda, fecha, tipo, nota,
   identificadores, etc.) y validaciones asociadas.
3. **Proveedor remoto** de la etapa siguiente (REST propio + `dio`, Firebase o Supabase) y su
   modelo de datos.
4. **Tema y denominación funcional** de AGG en la interfaz: el DOCX permite retomar la app previa o
   elegir un tema nuevo; no hay fuentes de la app nativa en el repositorio para heredar nombres.

## 7. Organización propuesta del código

Estructura por funcionalidades, con las tres capas separadas dentro de cada una:

```
lib/
  core/                     # router, tema, utilidades compartidas, inyección de dependencias
  features/
    movimientos/
      domain/               # entidades Movimiento/Cuenta/Categoria, contratos de repositorio, casos de uso
      data/                 # implementación del repositorio y su fuente de datos (local en esta etapa)
      presentation/         # ViewModels (ChangeNotifier) + pantallas y widgets
```

Reglas de dependencia: `presentation` → `domain`; `data` → `domain`; `domain` sin dependencias de
Flutter ni de `data`. El ViewModel depende de contratos de `domain`, nunca de implementaciones de
`data` ni del mecanismo de persistencia.

## 8. Fases de trabajo

| Fase | Contenido | Estado |
| --- | --- | --- |
| F0 | Especificación de la tarea y este plan de migración | Documento escrito; su contenido no se valida con pruebas automáticas (Especificación S1) |
| F1 | Esqueleto del proyecto Flutter Android, `go_router`, `provider`, tema y estructura de capas | Previsto |
| F2 | Flujo local de movimientos: entidades cuenta/categoría/movimiento, registro y consulta, ViewModel y estados | Previsto |
| F3 | Pruebas del flujo (registro y consulta por la interfaz pública) y verificación base | Previsto |
| F4 | Etapa siguiente: autenticación real, servicio remoto, sesión protegida y retiro de la persistencia local de negocio | Fuera de esta etapa |

## 9. Verificación prevista

Los comandos de verificación base de la etapa son, ejecutados desde la raíz del repositorio:

```
flutter analyze
flutter test
flutter build apk --debug
```

Estado: **pendientes de ejecución**. Al escribir este plan no existe aún el proyecto Flutter ni su
código, por lo que no hay resultados que reportar y no se afirma que pasen. Cuando se ejecuten, se
reportará cada resultado junto con su comando exacto; una prueba o análisis fallido se reporta como
fallo, no se omite.

## 10. Riesgos y puntos de atención

- **Persistencia local vs. requisito final:** si la implementación local sobrevive a la etapa
  siguiente, incumple la restricción del DOCX (sin base de datos local de datos de negocio).
- **Aparentar funciones inexistentes:** cualquier texto, estado o servicio simulado que sugiera
  autenticación, sincronización o datos remotos es un incumplimiento explícito de la solicitud.
- **Fuga de capas:** si una vista o un ViewModel accede directamente al almacenamiento o al futuro
  `ApiService`, la migración a remoto deja de ser un cambio localizado.
- **Alcance no definido:** el conjunto de campos y el mecanismo de persistencia (sección 6) siguen
  abiertos; asumirlos en silencio produce retrabajo en la etapa siguiente.
- **Entorno de compilación Android:** `flutter build apk --debug` depende del SDK/NDK y del
  toolchain instalados en la máquina; un fallo de entorno se reportará como tal, con su salida,
  sin presentarlo como éxito.
