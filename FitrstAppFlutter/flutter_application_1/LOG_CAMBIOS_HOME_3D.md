# Log de Cambios e Implementaciones

Periodo de trabajo: 14/04/2026 - 16/04/2026

## Objetivo general

Se ha rediseñado la pantalla `home` de la aplicacion Flutter web para sustituir la presentacion tradicional de contenedores por una experiencia visual 3D basada en `Three.js`, con avatares interactivos, apertura de contenido al hacer clic y soporte para un entorno personalizado.

## Cambios implementados

### 1. Integracion de entorno 3D en la pantalla Home

- Se incorporo una escena 3D en la `home` mediante un puente entre Flutter web y `Three.js`.
- Se empleo una arquitectura con `HtmlElementView` para renderizar la escena web dentro de Flutter.
- Se definio una API JavaScript expuesta como `window.threeHomeScene` con operaciones de inicializacion, actualizacion y liberacion de recursos.
- Se adapto la carga de la escena para funcionar de forma robusta con el ciclo de vida de Flutter web.

Archivos implicados:
- `lib/widgets/three_home_scene.dart`
- `lib/widgets/three_home_scene_web.dart`
- `lib/widgets/three_home_scene_stub.dart`
- `web/index.html`
- `web/three_home_scene.js`

### 2. Sustitucion de contenedores por avatares 3D interactivos

- Los contenedores de la pantalla `home` pasaron a representarse como avatares 3D dentro de la escena.
- Se uso el modelo `web/models/avatartest.glb` como avatar base o placeholder visual.
- Cada avatar recibe informacion del contenedor asociado: identificador, nombre, tipo, color y numero de elementos.
- Se mantuvo la seleccion por clic para enlazar el avatar con el contenedor real de la aplicacion.

Archivos implicados:
- `web/models/avatartest.glb`
- `web/three_home_scene.js`
- `lib/pages/home_pantalla.dart`

### 3. Apertura del contenido del contenedor al hacer clic

- Al pulsar un avatar dentro de la escena, se selecciona su contenedor y se abre una ventana modal con su contenido.
- La ventana muestra nombre, tipo, descripcion y lista de elementos del contenedor.
- Se mantuvo la posibilidad de crear nuevos elementos desde esa ventana.
- La interaccion entre la escena web y Flutter se resolvio mediante eventos personalizados y paso de datos serializados.

Archivos implicados:
- `lib/pages/home_pantalla.dart`
- `lib/widgets/three_home_scene_web.dart`
- `web/three_home_scene.js`

### 4. Alineacion tecnica con el ejemplo `threejs_home_demo`

- Se tomo como referencia el enfoque del demo `threejs_home_demo`.
- Se cambio la carga de `Three.js` en la app principal para usar modulos ES, igual que el demo, en lugar de depender de `window.THREE` como global clasico.
- Se configuraron imports modulares para `three`, `OrbitControls`, `GLTFLoader` y `SkeletonUtils`.
- Esta decision mejoro la compatibilidad con la ejecucion de Flutter web y evito los fallos de inicializacion que impedian ver la escena.

Archivos implicados:
- `threejs_home_demo/index.html`
- `threejs_home_demo/app.js`
- `web/index.html`
- `web/three_home_scene.js`

### 5. Correccion de la inicializacion de la escena en Flutter web

- Se detecto que la escena podia intentar inicializarse antes de que el `host` HTML estuviera listo.
- Se anadieron reintentos controlados en la capa Flutter web para asegurar que la escena se monte cuando el contenedor ya existe en el DOM.
- Se mejoro la trazabilidad de errores durante la carga de la escena.

Archivos implicados:
- `lib/widgets/three_home_scene_web.dart`
- `web/three_home_scene.js`

### 6. Ajuste del comportamiento de los avatares

- Se elimino el efecto de flotacion vertical de los avatares.
- Se elimino la orbita continua alrededor del centro de la escena.
- Los avatares quedaron fijados en posiciones estables dentro del entorno 3D.
- Se mantuvo la interaccion por clic y los indicadores visuales de seleccion.

Archivo implicado:
- `web/three_home_scene.js`

### 7. Eliminacion del objeto decorativo central

- Se elimino la figura central de tipo `TorusKnot` que actuaba como elemento puramente decorativo.
- El objetivo fue dejar la composicion visual centrada en los avatares y en el entorno.

Archivo implicado:
- `web/three_home_scene.js`

### 8. Sustitucion del suelo procedural por un entorno/modelo personalizado

- Se elimino el suelo generado por geometria (`platform`) y el anillo luminoso (`ring`) que formaban la base anterior.
- Se incorporo el modelo `web/models/cabin_woods_copy.glb` como nuevo entorno 3D.
- Se implemento una normalizacion automatica de escala, centrado y apoyo al suelo para facilitar la integracion del modelo.
- Se mantuvo la gestion de sombras y recepcion de luz sobre el nuevo entorno.
- La carga del entorno se realiza de forma asincrona y segura respecto al ciclo de vida de la escena.

Archivos implicados:
- `web/models/cabin_woods_copy.glb`
- `web/three_home_scene.js`

### 9. Mejora de UX en la creacion y edicion de contenedores

- Se sustituyo la eleccion manual del color por texto por un selector visual de colores.
- Se anadio una lista de colores predefinidos compatibles con el sistema actual.
- Se anadio una previsualizacion del color elegido en el propio formulario.
- La persistencia sigue guardando los nombres de color soportados por la aplicacion, asegurando compatibilidad con la logica existente.

Archivo implicado:
- `lib/pages/home_pantalla.dart`

## Resumen funcional final

La pantalla `home` de la aplicacion web dispone ahora de:

- una escena 3D integrada dentro de Flutter
- avatares 3D clicables asociados a cada contenedor
- apertura de contenido del contenedor mediante ventana modal
- entorno 3D personalizado cargado desde un modelo `.glb`
- avatares estaticos, sin flotacion ni orbita
- eliminacion del elemento decorativo central
- selector visual de color para los contenedores

## Modelos y assets utilizados

- `web/models/avatartest.glb`: modelo base para los avatares
- `web/models/cabin_woods_copy.glb`: modelo del entorno/plataforma personalizada

## Consideraciones tecnicas

- La experiencia 3D esta orientada a Flutter web.
- La integracion depende del renderizado web y de la carga del script `web/three_home_scene.js`.
- La escena 3D se sincroniza con los datos de contenedores obtenidos desde la API existente.
- La version `stub` se mantiene como fallback para plataformas no web.

## Estado actual

- Integracion 3D operativa en `home`
- Avatares interactivos operativos
- Entorno personalizado integrado
- Flujo de seleccion y apertura de contenedor operativo
- Mejora visual del formulario de color implementada

