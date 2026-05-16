# Detalle de la refactorizacion de auth y home

## Objetivo

Este cambio se hizo para cumplir estos puntos sin romper la API publica actual:

- Crear una capa reutilizable para auth.
- Separar `home_pantalla.dart` en piezas con responsabilidades claras.
- Mantener `HomePage`, `LoginPage`, `RegistroPage` y las rutas/endpoints actuales.
- Centralizar claves repetidas como `token` y `auth_dark_mode`.
- Sustituir `withOpacity` por `withValues(alpha: ...)` de forma mecanica y segura.
- Revisar assets no usados sin borrarlos todavia.

## Resumen rapido

Se ha hecho una refactorizacion estructural, no un cambio funcional grande.

La idea principal fue mover duplicacion a modulos reutilizables y dejar la logica mas facil de mantener:

- Auth ahora tiene una capa UI comun.
- Home ya no concentra todo en un unico fichero gigante.
- Las claves de storage y los paths de endpoints quedaron centralizados.
- El logo de login ya no depende de un string suelto y pasa por constantes.
- Los `withOpacity` encontrados en `lib/` se reemplazaron por `withValues`.

## Archivos nuevos

### Capa compartida de auth

Se creo:

- `lib/auth/auth_ui.dart`

Este fichero concentra la base visual reutilizable para las pantallas de autenticacion.

Incluye:

- `AuthPalette`
- `authLightPalette`
- `authDarkPalette`
- `authPaletteFor(bool isDarkMode)`
- `AuthScreenFrame`
- `AuthCard`
- `AuthInput`
- `AuthPrimaryButton`
- `AuthThemeButton`
- `AuthMessageBox`

### Por que se creo esta capa

Antes, `login_pantalla.dart` y `registro_pantalla.dart` repetian casi todo:

- gradientes
- circulos decorativos
- tarjeta con blur
- estilos de inputs
- boton principal
- boton de tema
- cajas de error/exito

Eso hacia mas dificil mantener consistencia y mas facil introducir divergencias visuales entre login y registro.

Con esta capa:

- el look & feel de auth vive en un solo sitio
- cambiar colores o espaciados sera mas barato
- login y registro quedan mas pequenos y enfocados en su flujo

## Configuracion centralizada nueva

Se crearon estos ficheros:

- `lib/config/app_storage_keys.dart`
- `lib/config/api_routes.dart`
- `lib/config/app_assets.dart`

### `app_storage_keys.dart`

Se centralizaron:

- `AppStorageKeys.token`
- `AppStorageKeys.authDarkMode`

### Por que

Antes habia strings repetidos en varios puntos:

- `"token"`
- `"auth_dark_mode"`

Eso es fragil porque:

- aumenta el riesgo de typos
- dificulta cambios futuros
- obliga a recordar donde se usa cada clave

Ahora las lecturas y escrituras a `SharedPreferences` apuntan a una sola fuente de verdad.

### `api_routes.dart`

Se centralizaron los paths:

- `/login`
- `/register`
- `/colors`
- `/task-lists`
- `/tasks`

Tambien se anadieron helpers:

- `taskListById(int id)`
- `tasksByTaskList(int taskListId)`
- `taskById(int id)`

### Por que

El objetivo aqui fue mantener exactamente los endpoints actuales, pero evitar strings repartidos por pantallas y servicios.

Esto ayuda a:

- mantener consistencia
- dejar mas claro que la ruta publica no ha cambiado
- hacer futuras modificaciones en un solo sitio

### `app_assets.dart`

Se centralizaron rutas de assets conocidas:

- `AppAssets.authLogo`
- `AppAssets.appIcon`
- `AppAssets.altAuthLogo`
- `AppAssets.monoJaja`
- `AppAssets.logoColor1`

### Por que

Esto se anadio por dos motivos:

1. evitar strings sueltos de assets
2. dejar trazabilidad del inventario de assets revisado

Ademas, el login ahora usa `AppAssets.authLogo`, que apunta a `assets/iconowapo2.png`.

## Archivos modificados

### `lib/main.dart`

Cambios:

- sigue usando `AuthThemeController`
- ahora consulta `AppStorageKeys.token`

### Por que

El chequeo de sesion inicial ya no depende de un literal repetido.

### `lib/auth_theme_controller.dart`

Cambios:

- `preferenceKey` ahora apunta a `AppStorageKeys.authDarkMode`

### Por que

Se mantiene el nombre publico `preferenceKey`, pero su valor ya no queda duplicado en bruto.

### `lib/services/task_api_service.dart`

Cambios:

- el token se lee con `AppStorageKeys.token`
- los endpoints se construyen con `ApiRoutes`

### Por que

Esto reduce acoplamiento entre strings y servicio HTTP, y deja claro que `/task-lists` y `/tasks` se conservaron.

### `lib/pages/login_pantalla.dart`

Cambios:

- se reescribio para usar la capa compartida de auth
- ahora usa `AuthScreenFrame`
- usa `AuthInput`
- usa `AuthPrimaryButton`
- usa `AuthMessageBox`
- usa `AppAssets.authLogo`
- guarda token con `AppStorageKeys.token`
- hace login contra `ApiRoutes.login`

### Por que

La pagina de login tenia mucha UI duplicada con registro.

Ahora:

- la vista queda mas simple
- la logica de login sigue donde toca
- el estilo deja de estar replicado
- el logo deja de depender de un string disperso

### `lib/pages/registro_pantalla.dart`

Cambios:

- se reescribio para usar la misma capa de auth
- ahora comparte fondo, tarjeta, inputs, boton principal, boton de tema y caja de mensaje
- llama a `ApiRoutes.register`

### Por que

Mismo criterio que en login: reducir duplicacion y garantizar consistencia visual.

### `lib/pages/home_pantalla.dart`

Cambios:

- paso de ser un fichero monolitico a ser el coordinador principal de la pantalla
- mantiene `HomePage`
- mantiene el wiring general con `ThreeHomeScene`
- mantiene el flujo de logout, carga, seleccion y panel lateral

### Por que

El fichero era demasiado grande y mezclaba:

- constantes
- colores
- helpers
- dialogs
- widgets de tarjetas
- widgets del panel
- coordinacion general de estado

Eso hacia muy dificil entender que parte tocar sin riesgo.

## Nueva separacion interna de Home

Se creo la carpeta:

- `lib/pages/home/`

Con estos ficheros:

- `home_constants.dart`
- `home_helpers.dart`
- `home_dialogs.dart`
- `home_cards.dart`
- `home_panel.dart`

### `home_constants.dart`

Contiene:

- `_ColorChoice`
- `_fallbackColors`
- mapas de tipos, labels e iconos
- getters de colores y estado visual

### Por que

Aqui se agrupo lo mas estable y declarativo:

- colores base
- tipos de contenedor
- accesos visuales repetidos

Es la pieza mas cercana a "constantes de colores/tipos" que pedias.

### `home_helpers.dart`

Contiene helpers de:

- errores
- snackbars
- labels de tipo
- labels de color
- busqueda de listas/tareas
- conversion a hex para la escena
- formateo de fecha
- seleccion de fecha y hora
- dialog wrapper para bloquear interaccion con la escena

### Por que

Separo la logica de apoyo de los widgets.

Esto mejora:

- legibilidad
- reuso interno
- facilidad de testear mentalmente cada responsabilidad

### `home_dialogs.dart`

Contiene:

- decoracion de inputs para dialogs
- label helper
- editor modal base
- dialogo de crear/editar contenedor
- dialogo de crear/editar tarea
- confirmacion de borrado
- widgets auxiliares de esos dialogs

### Por que

Los dialogs mezclaban mucho codigo declarativo de UI con reglas de negocio ligeras.

Al agruparlos:

- el flujo de edicion queda encapsulado
- `home_pantalla.dart` no queda contaminado con cientos de lineas modales

### `home_cards.dart`

Contiene:

- menu de tarea
- tarjeta de nota
- tarjeta de recordatorio
- tarjeta de tarea
- widget base `_card`

### Por que

Las tarjetas son una familia visual propia y merecian quedar separadas del panel que las contiene.

### `home_panel.dart`

Contiene:

- estado vacio / error / mensaje
- chips superiores
- chip de hint
- panel lateral
- contenido del panel
- boton de tema del home
- layout desktop
- layout compacto

### Por que

Este fichero agrupa la composicion visual de la experiencia principal del home, sin mezclarla con dialogs o helpers.

## Sustitucion de `withOpacity`

Se reemplazaron los usos localizados de `withOpacity` por `withValues(alpha: ...)`.

El objetivo fue que el cambio fuera:

- mecanico
- acotado
- facil de revisar

Se hizo porque `withValues` es la API pedida y deja el codigo alineado con la direccion actual que querias seguir.

## Que se ha mantenido igual a proposito

No se han cambiado estos contratos publicos:

- `HomePage`
- `LoginPage`
- `RegistroPage`
- `/login`
- `/register`
- `/task-lists`
- `/tasks`

Esto fue intencional para que la refactorizacion no arrastre cambios colaterales sobre navegacion o backend.

## Revision de assets no usados

Se reviso el inventario de `assets/` y no se borro nada.

### Hallazgos actuales

Usado de forma clara tras la refactorizacion:

- `assets/iconowapo2.png`

Declarados o presentes, pero sin referencia clara de uso en runtime desde el codigo revisado:

- `assets/icono.png`
- `assets/iconowapo.png`
- `assets/monojaja.png`
- `assets/logo_color_1.png`

### Observacion importante

`assets/logo_color_1.png` existe en disco, pero no estaba declarado en `pubspec.yaml` cuando se hizo esta revision.

### Por que no se borraron

Porque pediste revisarlos, pero no eliminarlos todavia.

La idea es dejar primero documentado que existen y luego decidir con seguridad si:

- se reutilizan
- se documentan
- se quitan mas adelante

## Estado de verificacion

Se intento lanzar formateo para los ficheros tocados, pero la ejecucion quedo interrumpida antes de terminar.

Por eso, en este punto:

- la refactorizacion estructural esta hecha
- la documentacion de motivos esta hecha
- pero sigue siendo recomendable ejecutar despues:

```bash
dart format lib
flutter analyze
```

## Riesgos o puntos a revisar despues

- Confirmar que todos los ficheros nuevos quedaron correctamente formateados.
- Confirmar que las sentencias `part` y `part of` compilan bien en el proyecto.
- Verificar si quieres mantener los textos en ASCII o restaurar tildes y signos invertidos despues de estabilizar la estructura.
- Decidir el destino final de los assets no usados.

## Conclusiones

La refactorizacion se hizo para bajar complejidad accidental:

- menos duplicacion en auth
- menos volumen en `home_pantalla.dart`
- menos strings magicos
- mas puntos centrales de mantenimiento

La funcionalidad buscada se mantuvo, pero la estructura interna quedo mucho mas preparada para seguir iterando sin que cada cambio obligue a tocar pantallas gigantes o repetir estilo en varios sitios.
