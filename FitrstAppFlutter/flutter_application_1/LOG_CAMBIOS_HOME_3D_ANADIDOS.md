# Log de Cambios Home 3D - Anadidos Recientes

Periodo de trabajo: 30/04/2026 - 11/05/2026

## Objetivo

Documentar los cambios adicionales realizados sobre la pantalla `home` 3D despues del log principal, centrados en:

- mejora del formulario de contenedores
- cambio del flujo de apertura de contenedores
- seleccion y deseleccion de avatares
- comportamiento del panel lateral de contenido
- compatibilidad de eventos entre Flutter web y `Three.js`
- movimiento autonomo de avatares
- reproduccion de animaciones del modelo 3D
- deteccion de suelo y limites del entorno
- refinado visual de avatares y etiquetas
- nueva logica de seleccion precisa sobre el avatar
- foco de camara sobre el avatar seleccionado
- gestos contextuales del avatar seleccionado
- coloreado de ropa segun el color del contenedor

## Cambios implementados

### 1. Simplificacion del formulario de contenedores

- Se elimino el campo `Descripcion` del dialogo de creacion y edicion de contenedores.
- El color del contenedor paso de seleccion visual por chips a un desplegable (`DropdownButtonFormField`).

Archivo implicado:
- `lib/pages/home_pantalla.dart`

### 2. Sustitucion de la ventana modal por un panel contextual

- Se elimino el flujo principal de apertura del contenedor mediante ventana modal al pulsar un avatar.
- El contenido del contenedor seleccionado pasa a mostrarse en un panel lateral derecho en escritorio.
- En pantallas mas estrechas, el mismo contenido aparece en un panel inferior adaptado al layout.
- El panel incluye acciones para:
  - crear un nuevo elemento
  - editar el contenedor
  - eliminar el contenedor
- El contenido interno del contenedor se muestra dentro del propio panel, manteniendo la edicion de tareas/notas/recordatorios.

Archivo implicado:
- `lib/pages/home_pantalla.dart`

### 3. Eliminacion del menu general de contenedores

- Se elimino el boton de menu situado junto al boton de cerrar sesion.
- Se retiro el acceso principal al listado global de contenedores desde la barra superior.
- La navegacion pasa a estar centrada en seleccionar directamente los avatares de la escena 3D.

Archivo implicado:
- `lib/pages/home_pantalla.dart`

### 4. Cambio del modelo de seleccion inicial

- Se elimino la seleccion automatica del primer contenedor al cargar la pantalla.
- Ahora no se muestra ningun panel de datos hasta que el usuario pulsa un avatar.
- Si el contenedor seleccionado deja de existir tras una recarga de datos, la seleccion se limpia.

Archivo implicado:
- `lib/pages/home_pantalla.dart`

### 5. Deseleccion al pulsar fuera de los avatares

- Se anadio soporte para cerrar el panel si el usuario hace clic en un punto de la escena que no corresponde a un avatar.
- La escena JavaScript emite un evento con `containerId: null`.
- Flutter interpreta ese valor nulo como una deseleccion y limpia el contenedor abierto.

Archivos implicados:
- `web/three_home_scene.js`
- `lib/widgets/three_home_scene_web.dart`
- `lib/widgets/three_home_scene_stub.dart`
- `lib/pages/home_pantalla.dart`

### 6. Desaparicion completa del panel cuando no hay seleccion

- El panel del contenedor deja de renderizarse si no hay ningun avatar seleccionado.
- En escritorio desaparece por completo la columna derecha.
- En movil desaparece el panel inferior completo.
- El resultado visual es que solo queda la escena y la capa informativa hasta que se selecciona un avatar.

Archivo implicado:
- `lib/pages/home_pantalla.dart`

### 7. Correccion de compatibilidad en eventos web

- Se adapto la lectura del `CustomEvent` enviado desde `Three.js` para soportar mejor el formato recibido en Flutter web.
- Se elimino la dependencia de `dart:js_util` y se resolvio el acceso al detalle del evento usando `dart:js`.
- Esta correccion mejora la fiabilidad de la seleccion y deseleccion de avatares.

Archivo implicado:
- `lib/widgets/three_home_scene_web.dart`

### 8. Bloqueo de cierres al interactuar con la propia ventana

- Se detecto que en Flutter web la escena podia seguir recibiendo clics incluso cuando el usuario pulsaba dentro del panel de datos.
- Se anadio una bandera de bloqueo de interaccion entre Flutter y `Three.js`.
- Mientras el puntero esta sobre el panel, la escena ignora clics y deja de reaccionar a esa interaccion.
- Con esto, pulsar dentro del panel ya no cierra el contenedor por error.

Archivos implicados:
- `lib/pages/home_pantalla.dart`
- `lib/widgets/three_home_scene_web.dart`
- `lib/widgets/three_home_scene_stub.dart`
- `web/three_home_scene.js`

### 9. Incorporacion de animaciones del avatar GLB

- La carga del avatar se amplio para conservar no solo `gltf.scene`, sino tambien `gltf.animations`.
- Se implemento un controlador de animacion con `THREE.AnimationMixer`.
- La escena intenta detectar automaticamente clips de tipo `walk`, `run`, `jog`, `move` o `locomotion`.
- Tambien intenta detectar clips de reposo como `idle`, `breath`, `stand` o `rest`.
- Si el modelo solo trae un clip util, ese clip puede seguir utilizandose como animacion principal.

Archivo implicado:
- `web/three_home_scene.js`

### 10. Movimiento autonomo de los avatares por el entorno

- Cada avatar paso a tener un pequeno estado interno de movimiento con:
  - posicion actual
  - punto ancla de referencia
  - destino temporal
  - velocidad
  - radio maximo de paseo
  - temporizador de espera entre desplazamientos
- Los avatares eligen destinos aleatorios cercanos a su zona base y se desplazan de forma continua hacia ellos.
- La orientacion del avatar se interpola suavemente para que gire hacia la direccion del desplazamiento.
- La animacion de caminar se activa al moverse y se suaviza al volver al estado de reposo.

Archivo implicado:
- `web/three_home_scene.js`

### 11. Deteccion de suelo y contencion dentro del entorno 3D

- Se incorporo un sistema de raycast vertical contra el entorno para obtener la altura real del suelo bajo cada avatar.
- El muestreo del suelo filtra superficies validas segun la normal de la cara para evitar apoyarse sobre zonas no transitables.
- Se genera una estructura de navegacion basica a partir del modelo del entorno:
  - `bounds` globales
  - `walkableMeshes`
  - altura maxima de sondeo
- Antes de avanzar, cada avatar verifica que el siguiente punto:
  - sigue dentro de los limites permitidos
  - tiene suelo valido bajo sus pies
- Con esto se evita que el avatar atraviese el terreno, se hunda o siga avanzando hacia el vacio del borde.

Archivo implicado:
- `web/three_home_scene.js`

### 12. Ajuste del tamano base de los avatares

- Se reajusto la normalizacion de escala del modelo 3D del avatar para hacerlo mas pequeno dentro del entorno.
- El escalado sigue calculandose de forma automatica a partir del tamano real del `.glb`, pero con un factor base mas reducido.
- Esto facilita integrar nuevos modelos sin rehacer manualmente toda la escena.

Archivo implicado:
- `web/three_home_scene.js`

### 13. Eliminacion de la plataforma circular bajo los avatares

- Se elimino la base cilindrica decorativa situada debajo de cada avatar.
- Se elimino tambien el aro luminoso circular asociado a esa base.
- Tras retirar esos elementos, se recoloco el modelo del avatar para que siguiera apoyado visualmente sobre el suelo del entorno.

Archivo implicado:
- `web/three_home_scene.js`

### 14. Simplificacion de la etiqueta superior del avatar

- Se elimino la caja de texto decorativa que aparecia sobre el avatar.
- Se elimino el subtitulo adicional con tipo de contenedor y numero de items.
- La etiqueta superior paso a mostrar unicamente el nombre del contenedor como sprite de texto sencillo.
- Con ello se reduce ruido visual y se refuerza la lectura directa del nombre.

Archivo implicado:
- `web/three_home_scene.js`

### 15. Mejora de la deteccion de clic sobre el avatar

- Se detecto que el clic recaia con mas facilidad sobre elementos auxiliares como la etiqueta superior o las esferas orbitando.
- Se marco la etiqueta como elemento no seleccionable.
- Se marcaron tambien las esferas orbitando como elementos no seleccionables.
- Se anadio un `selectionCollider` invisible con forma de capsula alrededor de cada avatar.
- El raycast de seleccion prioriza ahora ese colisionador invisible antes que cualquier otro mesh hijo.
- La posicion del puntero se actualiza tanto en `pointermove` como en `click`, mejorando la fiabilidad del picking.

Archivo implicado:
- `web/three_home_scene.js`

### 16. Bloqueo del avatar seleccionado mientras su contenedor permanece abierto

- Al abrir el contenedor de un avatar, ese avatar concreto deja de patrullar temporalmente.
- Se cancela su destino actual y permanece en su posicion alcanzada en ese momento.
- Mientras esta seleccionado, su movimiento autonomo queda suspendido hasta que el contenedor se cierra o se deselecciona.
- La animacion vuelve a un estado de reposo mientras el contenedor permanece abierto.

Archivo implicado:
- `web/three_home_scene.js`

### 17. Eliminacion del cambio de tamano al seleccionar

- Se elimino el efecto de escalado que hacia crecer el avatar al seleccionarlo.
- Con ello el avatar mantiene su tamano visual estable al abrir el contenedor.
- Esto evita desplazamientos aparentes o sensacion de salto al hacer clic.

Archivo implicado:
- `web/three_home_scene.js`

### 18. Correccion del reseteo de posicion al seleccionar un avatar

- Se detecto que al cambiar `selectedContainerId`, Flutter seguia enviando actualizaciones a la escena.
- La escena reconstruia todos los avatares aunque la lista de contenedores no hubiese cambiado.
- Eso provocaba que el avatar seleccionado reapareciera en su posicion inicial.
- Se soluciono guardando una firma del contenido de `lists` y reconstruyendo la escena solo cuando realmente cambian los datos de contenedores.
- Gracias a ello, seleccionar un avatar ya no reinicia su posicion dentro del entorno.

Archivo implicado:
- `web/three_home_scene.js`

### 19. Foco de camara sobre el avatar seleccionado

- Al seleccionar un avatar, la camara deja de mantenerse en el encuadre general y transiciona suavemente hacia una vista cercana del avatar.
- Durante ese foco, el objetivo de `OrbitControls` se interpola para mantener el encuadre centrado en el avatar.
- Al deseleccionar, la camara recupera suavemente la posicion y el `target` que tenia antes de entrar en modo foco.
- Mientras el foco esta activo, se bloquean la rotacion y el zoom manuales para evitar que el encuadre contextual se rompa.

Archivo implicado:
- `web/three_home_scene.js`

### 20. Orientacion del avatar seleccionado hacia la camara

- El avatar seleccionado sigue quedando inmovil mientras su contenedor permanece abierto.
- Ademas de detener su patrulla, ahora gira suavemente para mirar hacia la camara durante el modo foco.
- Esto hace que la seleccion se perciba mas intencional y mejora la lectura del personaje dentro de la escena.

Archivo implicado:
- `web/three_home_scene.js`

### 21. Reproduccion periodica de la animacion `waving`

- El sistema de animacion del avatar se amplio para detectar clips compatibles con nombres como `wave`, `waving`, `hello` o `greet`.
- Si el modelo dispone de uno de esos clips, el avatar seleccionado puede ejecutarlo de forma puntual mientras permanece enfocado.
- La animacion se lanza de forma periodica con pausas aleatorias entre repeticiones para evitar un comportamiento mecanico.
- Al deseleccionar el avatar, cualquier reproduccion activa de `waving` se cancela y el temporizador se reinicia.

Archivo implicado:
- `web/three_home_scene.js`

### 22. Eliminacion del resaltado visual de seleccion

- Se mantuvo la seleccion logica del avatar, pero se eliminaron los cambios visuales de resaltado asociados a esa seleccion.
- El halo, el pedestal y la intensidad emisiva de los materiales ya no cambian al hacer clic sobre un avatar.
- Con esto se conserva el foco de camara y la logica de seleccion sin alterar el aspecto base del conjunto de avatares.

Archivo implicado:
- `web/three_home_scene.js`

### 23. Sustitucion del modelo de avatar por `avatarMeshRopa.glb`

- La escena paso a usar un nuevo modelo llamado `web/models/avatarMeshRopa.glb`.
- Este modelo incorpora un material especifico llamado `shirt`, pensado para variar el color de la ropa segun el contenedor.
- El cambio se realizo manteniendo la misma logica general de clonacion, animacion y posicionamiento de avatares.

Archivos implicados:
- `web/models/avatarMeshRopa.glb`
- `web/three_home_scene.js`

### 24. Coloreado de la ropa del avatar segun el color del contenedor

- Se anadio una logica especifica para localizar el material `shirt` dentro de cada clon del avatar.
- Antes de aplicar el color, los materiales del mesh se clonan por avatar para evitar que varios personajes compartan el mismo estado visual.
- El material `shirt` recibe el color del contenedor asociado, de modo que cada avatar puede mostrar una prenda coherente con su contenedor.
- El resto de materiales del modelo mantiene su comportamiento original salvo el tinte emisivo ya existente.

Archivo implicado:
- `web/three_home_scene.js`

### 25. Unificacion de la altura de la etiqueta superior del avatar

- La posicion vertical del texto sobre el avatar estaba repetida en dos puntos distintos del codigo: al crear el avatar y al recrear la etiqueta tras un cambio de nombre.
- Se sustituyo ese valor duplicado por una constante unica `AVATAR_LABEL_Y`.
- Ahora cualquier ajuste futuro de la altura del texto se realiza desde un unico punto, reduciendo riesgo de inconsistencias.

Archivo implicado:
- `web/three_home_scene.js`

## Resumen funcional actual

La `home` 3D dispone ahora de:

- seleccion de contenedores desde avatares 3D
- panel contextual para ver y editar el contenedor seleccionado
- cierre del panel al pulsar fuera de los avatares
- mantenimiento del panel abierto al interactuar dentro de el
- desaparicion total del panel si no existe seleccion activa
- formulario de contenedores simplificado
- avatares con movimiento autonomo de patrulla
- soporte de animaciones embebidas en el modelo `.glb`
- ajuste automatico al suelo del entorno
- contencion basica para evitar salidas del area transitable
- seleccion precisa apoyada en un colisionador invisible
- bloqueo del avatar seleccionado mientras su contenedor esta abierto
- etiquetas superiores reducidas al nombre del contenedor
- eliminacion de la plataforma circular bajo los avatares
- foco automatico de camara sobre el avatar seleccionado
- retorno suave de camara al deseleccionar
- giro del avatar seleccionado hacia la camara
- animacion contextual `waving` cuando el modelo la soporta
- ropa del avatar coloreada segun el color del contenedor

## Archivos modificados en esta ampliacion

- `lib/pages/home_pantalla.dart`
- `lib/widgets/three_home_scene_web.dart`
- `lib/widgets/three_home_scene_stub.dart`
- `web/three_home_scene.js`
- `web/models/avatarMeshRopa.glb`

## Estado actual

- Seleccion de avatar operativa
- Deseleccion operativa
- Panel contextual operativo
- Bloqueo de cierre accidental sobre el panel operativo
- Formulario de contenedores simplificado y adaptado
- Movimiento autonomo de avatares operativo
- Carga de animaciones de avatar operativa
- Deteccion de suelo operativa
- Seleccion por clic centrada en el avatar operativo
- Congelacion del avatar seleccionado operativa
- Eliminacion del reseteo de posicion al seleccionar operativa
- Foco de camara contextual operativo
- Retorno de camara al deseleccionar operativo
- Giro del avatar seleccionado hacia camara operativo
- Disparo periodico de `waving` operativo si el modelo aporta ese clip
- Coloreado del material `shirt` segun contenedor operativo
