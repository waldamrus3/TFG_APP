# Memoria Tecnica del TFG

## Datos generales

- Titulo del proyecto: `Aplicacion multiplataforma para la gestion visual de tareas con Flutter, FastAPI y entorno 3D web`
- Alumno/a: `[Completar]`
- Titulacion: `[Completar]`
- Universidad/Centro: `[Completar]`
- Tutor/a academico/a: `[Completar]`
- Curso academico: `2025-2026`
- Fecha de entrega: `[Completar]`

## Resumen

Este Trabajo de Fin de Grado presenta el diseno, desarrollo y despliegue de una aplicacion orientada a la gestion personal de tareas mediante una interfaz multiplataforma y una experiencia de usuario diferenciada. La solucion combina un cliente desarrollado en Flutter con una API REST implementada en FastAPI, persistencia mediante SQLAlchemy y una capa visual 3D en la version web apoyada en Three.js.

El objetivo principal del proyecto ha sido construir una herramienta de productividad que no se limite a la representacion clasica en listas, sino que introduzca una capa espacial y visual basada en contenedores 3D interactivos. Cada contenedor agrupa elementos de distinto tipo, como tareas, recordatorios y notas, y puede seleccionarse desde una escena tridimensional integrada dentro de la propia aplicacion web.

Desde el punto de vista tecnico, el sistema incluye autenticacion de usuarios mediante JWT, almacenamiento persistente, control de sesiones, configuracion mediante variables de entorno, compatibilidad con SQLite y MySQL, y una arquitectura desacoplada que facilita la evolucion del producto. La propuesta se complementa con una estrategia de despliegue sobre AWS Academy, utilizando Amplify para el cliente web y EC2 para el servidor.

El resultado es una aplicacion funcional, extensible y alineada con los objetivos de un TFG de desarrollo de software, al integrar cliente, servidor, base de datos, seguridad, despliegue y una capa de interaccion avanzada.

## Palabras clave

`Flutter`, `FastAPI`, `Three.js`, `JWT`, `SQLite`, `SQLAlchemy`, `AWS`, `gestion de tareas`, `aplicacion web`, `TFG`

## 1. Introduccion

La gestion de tareas es una necesidad habitual tanto en el ambito academico como en el profesional. Existen muchas aplicaciones que resuelven este problema desde una perspectiva tradicional, normalmente basada en listas, formularios y pantallas convencionales. Sin embargo, una parte importante de estas soluciones ofrece experiencias muy similares entre si y con poca diferenciacion en la forma de explorar la informacion.

Este proyecto parte de la idea de que la productividad personal tambien puede beneficiarse de interfaces mas visuales, espaciales e inmersivas. Bajo esa premisa se ha desarrollado una aplicacion que permite registrar usuarios, iniciar sesion y gestionar contenedores de informacion que pueden representar listas de tareas, recordatorios o notas. La particularidad del proyecto reside en que, en su version web, dichos contenedores se representan mediante avatares 3D interactivos dentro de una escena renderizada con Three.js e integrada en Flutter.

La aplicacion no se limita al desarrollo del cliente visual. Tambien incorpora un servidor propio, una capa de persistencia, control de acceso, configuracion para entornos de desarrollo y produccion, y una propuesta de despliegue en la nube. Por tanto, el trabajo aborda el ciclo completo de construccion de una aplicacion software moderna.

## 2. Contexto y justificacion

El desarrollo de este TFG se justifica por la combinacion de tres necesidades:

1. Aplicar conocimientos de ingenieria del software en un proyecto completo y realista.
2. Construir una aplicacion multiplataforma con arquitectura cliente-servidor.
3. Explorar nuevas formas de interaccion visual aplicadas a la organizacion personal.

La propuesta tiene valor academico porque integra tecnologias actuales del ecosistema de desarrollo de aplicaciones, y tiene valor practico porque resuelve un caso de uso reconocible: organizar tareas y contenidos personales. Ademas, la inclusion de una escena 3D web aporta un componente innovador que diferencia el proyecto respecto a una aplicacion CRUD convencional.

## 3. Objetivos

### 3.1. Objetivo general

Desarrollar una aplicacion multiplataforma de gestion de tareas con autenticacion de usuarios, persistencia de datos, arquitectura cliente-servidor y una interfaz web enriquecida con un entorno 3D interactivo.

### 3.2. Objetivos especificos

1. Implementar un sistema de autenticacion con registro, login y control de sesion.
2. Desarrollar una API REST segura y mantenible para gestionar usuarios, contenedores y tareas.
3. Crear un cliente en Flutter compatible con web y otras plataformas soportadas por Flutter.
4. Modelar los datos necesarios para soportar listas de tareas, recordatorios y notas.
5. Incorporar una experiencia visual 3D en la pantalla principal de la version web.
6. Mantener una separacion clara entre logica de negocio, presentacion y acceso a datos.
7. Preparar el sistema para su despliegue en la nube.
8. Documentar la solucion de forma suficiente para su mantenimiento y evolucion.

## 4. Alcance del proyecto

El alcance funcional del proyecto incluye:

- Registro de nuevos usuarios.
- Inicio y cierre de sesion.
- Persistencia del token de autenticacion en cliente.
- Creacion, consulta, edicion y eliminacion de contenedores.
- Gestion de tres tipos de contenedor:
  - `task_list` para tareas.
  - `reminder` para recordatorios.
  - `notes` para notas.
- Creacion, edicion y eliminacion de elementos dentro de cada contenedor.
- Seleccion visual de contenedores desde una escena 3D en Flutter Web.
- Cambio entre modo claro y modo oscuro.
- Configuracion del servidor mediante variables de entorno.
- Estrategia de despliegue en AWS Academy.

Quedan fuera del alcance actual:

- Notificaciones push o recordatorios del sistema operativo.
- Trabajo colaborativo multiusuario sobre el mismo contenedor.
- Recuperacion de contrasena por correo.
- Panel de administracion.
- Suite automatizada completa de pruebas.
- Sincronizacion offline avanzada.

## 5. Metodologia de trabajo

El desarrollo se ha abordado con un enfoque iterativo e incremental. En lugar de construir el sistema en una unica fase cerrada, se ha evolucionado progresivamente mediante mejoras funcionales y refactorizaciones estructurales.

Las evidencias presentes en el repositorio muestran al menos las siguientes iteraciones:

- Una fase inicial centrada en la API, autenticacion y gestion basica de tareas.
- Una fase de integracion 3D en la pantalla principal documentada entre el `14/04/2026` y el `16/04/2026`.
- Una fase de ampliacion y refinado de la experiencia 3D documentada entre el `30/04/2026` y el `11/05/2026`.
- Una fase de refactorizacion de las capas de autenticacion y `home`, orientada a mejorar mantenibilidad, reutilizacion y organizacion interna.
- Una fase de preparacion del despliegue en AWS Academy con cliente web en Amplify y servidor en EC2.

Este enfoque ha permitido mantener una base funcional mientras se introducian mejoras graduales en arquitectura, interfaz y despliegue.

## 6. Analisis de requisitos

### 6.1. Requisitos funcionales

Los requisitos funcionales identificados para el sistema son los siguientes:

- RF-01. El sistema debe permitir registrar un nuevo usuario con nombre, correo y contrasena.
- RF-02. El sistema debe permitir iniciar sesion con usuario y contrasena.
- RF-03. El sistema debe generar un token de acceso tras la autenticacion correcta.
- RF-04. El sistema debe permitir consultar los datos del usuario autenticado.
- RF-05. El sistema debe permitir cerrar sesion.
- RF-06. El sistema debe permitir crear contenedores de trabajo.
- RF-07. El sistema debe permitir editar contenedores existentes.
- RF-08. El sistema debe permitir eliminar contenedores junto con su contenido asociado.
- RF-09. El sistema debe permitir listar los contenedores del usuario autenticado.
- RF-10. El sistema debe permitir crear tareas dentro de un contenedor.
- RF-11. El sistema debe permitir editar tareas.
- RF-12. El sistema debe permitir eliminar tareas.
- RF-13. El sistema debe permitir marcar tareas como completadas o pendientes.
- RF-14. El sistema debe permitir gestionar recordatorios con fecha y hora.
- RF-15. El sistema debe permitir gestionar notas de texto.
- RF-16. El sistema debe proporcionar una paleta de colores reutilizable.
- RF-17. La version web debe representar los contenedores como avatares 3D interactivos.
- RF-18. La seleccion de un avatar debe mostrar el contenido del contenedor asociado.
- RF-19. La aplicacion debe mantener el modo visual claro/oscuro elegido por el usuario.
- RF-20. El sistema debe mantener la sesion mientras exista un token valido en el cliente.

### 6.2. Requisitos no funcionales

- RNF-01. La aplicacion debe ser multiplataforma desde el cliente Flutter.
- RNF-02. La API debe seguir una estructura REST sencilla y consistente.
- RNF-03. La persistencia debe poder funcionar al menos con SQLite y quedar preparada para MySQL.
- RNF-04. Las contrasenas no deben almacenarse en texto plano.
- RNF-05. El acceso a operaciones protegidas debe requerir autenticacion.
- RNF-06. La configuracion del entorno no debe depender de cambios directos en el codigo.
- RNF-07. La interfaz debe responder de forma adaptable en escritorio y pantallas compactas.
- RNF-08. El sistema debe ser mantenible y modular.
- RNF-09. Debe existir una ruta clara de despliegue en entorno cloud.
- RNF-10. La version web debe integrar la escena 3D sin romper el ciclo de vida de Flutter.

## 7. Tecnologias utilizadas

### 7.1. Cliente

- `Flutter`
- `Dart`
- `http`
- `shared_preferences`
- `HtmlElementView` para integracion web especifica

### 7.2. Servidor

- `Python 3.12`
- `FastAPI`
- `Uvicorn`
- `SQLAlchemy`
- `Pydantic`
- `python-jose`
- `passlib[bcrypt]`
- `python-dotenv`

### 7.3. Base de datos

- `SQLite` como base por defecto
- compatibilidad prevista con `MySQL` mediante `PyMySQL`

### 7.4. Capa 3D

- `Three.js`
- `OrbitControls`
- `GLTFLoader`
- `SkeletonUtils`
- modelos `GLB` para avatar y entorno

### 7.5. Despliegue

- `AWS Amplify` para el cliente web
- `Amazon EC2` para la API FastAPI
- `Amazon CloudFront` para exposicion HTTPS del servidor

## 8. Arquitectura del sistema

La arquitectura sigue un modelo cliente-servidor desacoplado:

```mermaid
flowchart LR
    U[Usuario] --> F[Flutter App]
    F -->|HTTP/JSON + JWT| A[FastAPI]
    A --> O[SQLAlchemy ORM]
    O --> D[(SQLite / MySQL)]
    F -->|Integracion web| T[Three.js]
```

### 8.1. Vision general

El cliente Flutter es responsable de la experiencia de usuario, la navegacion y la comunicacion con la API. El servidor FastAPI centraliza autenticacion, reglas de negocio y acceso a datos. La base de datos persiste usuarios, contenedores, tareas, catalogo de colores y tokens revocados. En la version web, una capa adicional basada en Three.js representa visualmente los contenedores como avatares dentro de una escena 3D.

### 8.2. Separacion por capas

En el servidor pueden distinguirse estas capas:

- `api/routes`: define los endpoints HTTP.
- `schemas`: valida y serializa la entrada/salida.
- `crud`: encapsula operaciones sobre datos.
- `db`: contiene modelos, motor, sesion y migraciones basicas.
- `core`: contiene configuracion y seguridad.

En el cliente se distinguen:

- `pages`: pantallas principales.
- `services`: acceso a la API.
- `models`: representacion local de datos.
- `config`: rutas, assets y claves compartidas.
- `widgets`: componentes reutilizables e integracion 3D.

## 9. Estructura del proyecto

La organizacion principal del repositorio es la siguiente:

```text
TFG_APP/
|-- API_TFG_Py3.12.10/
|   |-- app/
|   |   |-- api/routes/
|   |   |-- core/
|   |   |-- crud/
|   |   |-- db/
|   |   `-- schemas/
|   |-- requirements.txt
|   `-- README.md
|-- FitrstAppFlutter/flutter_application_1/
|   |-- lib/
|   |   |-- auth/
|   |   |-- config/
|   |   |-- models/
|   |   |-- pages/
|   |   |-- services/
|   |   `-- widgets/
|   |-- web/
|   |   |-- models/
|   |   `-- three_home_scene.js
|   |-- pubspec.yaml
|   `-- documentos tecnicos auxiliares
`-- DESPLIEGUE_AWS_ACADEMY.md
```

## 10. Diseno funcional de la aplicacion

### 10.1. Flujo de autenticacion

El usuario accede inicialmente a una pantalla de login. Si no dispone de cuenta, puede navegar a la pantalla de registro. Tras autenticarse correctamente, el servidor devuelve un token JWT que se almacena en `SharedPreferences`. En aperturas posteriores, la aplicacion consulta si existe un token para decidir si debe entrar directamente en `HomePage` o volver a mostrar `LoginPage`.

### 10.2. Flujo de gestion de contenedores

Una vez dentro de la aplicacion, el usuario puede crear contenedores de tres tipos:

- Lista de tareas.
- Recordatorios.
- Bloc de notas.

Cada contenedor tiene nombre, color y tipo. En la version web, esos contenedores aparecen representados como avatares en la escena 3D. Al seleccionar uno, se muestra su contenido en un panel contextual.

### 10.3. Flujo de gestion de elementos internos

Cada contenedor admite elementos con comportamiento adaptado a su tipo:

- En `task_list`, las entradas se tratan como tareas tradicionales y pueden marcarse como completadas.
- En `reminder`, cada entrada requiere fecha y hora de recordatorio.
- En `notes`, el elemento se interpreta como una nota libre de texto.

El servidor normaliza y valida estos comportamientos para evitar datos inconsistentes.

## 11. Diseno de la interfaz de usuario

### 11.1. Pantallas de autenticacion

Las pantallas de login y registro comparten un sistema visual reutilizable definido en `lib/auth/auth_ui.dart`. Esta capa encapsula:

- paletas de color para modo claro y oscuro;
- contenedores base de autenticacion;
- inputs reutilizables;
- boton principal;
- mensajes de error o exito;
- boton de alternancia de tema.

Esta decision reduce duplicacion y mejora la coherencia visual entre flujos de acceso.

### 11.2. Pantalla principal

La pantalla `home` se ha modularizado para separar responsabilidades:

- `home_constants.dart`
- `home_helpers.dart`
- `home_dialogs.dart`
- `home_cards.dart`
- `home_panel.dart`

Esta organizacion reduce el acoplamiento y permite evolucionar la pantalla principal sin concentrar toda la logica en un unico fichero monolitico.

### 11.3. Diseno adaptativo

La interfaz principal adapta su disposicion segun el ancho disponible:

- En escritorio muestra un panel lateral derecho para el contenedor seleccionado.
- En pantallas mas compactas utiliza un panel inferior adaptado.

Esto permite aprovechar mejor el espacio sin perder funcionalidad en distintos formatos.

## 12. Integracion 3D en Flutter Web

Uno de los elementos mas diferenciales del proyecto es la incorporacion de una escena 3D interactiva en la version web.

### 12.1. Enfoque tecnico

Flutter Web no renderiza Three.js de forma nativa dentro de su arbol de widgets, por lo que se ha utilizado un enfoque de puente:

1. Flutter registra una vista HTML mediante `HtmlElementView`.
2. Esa vista crea un `DivElement` que actua como host de la escena.
3. Un script JavaScript externo (`web/three_home_scene.js`) expone la API global `window.threeHomeScene`.
4. Flutter llama a metodos de inicializacion, actualizacion y liberacion de recursos.
5. Three.js emite eventos personalizados para comunicar selecciones de vuelta a Flutter.

### 12.2. Funcionalidades 3D implementadas

Segun la documentacion de cambios incluida en el proyecto, la escena 3D soporta:

- representacion de contenedores como avatares 3D;
- carga de modelos GLB para avatar y entorno;
- etiquetas superiores con el nombre del contenedor;
- patrulla autonoma de avatares;
- reproduccion de animaciones embebidas en el modelo;
- deteccion del suelo mediante raycasting;
- contencion dentro del entorno transitable;
- seleccion precisa mediante collider invisible;
- foco automatico de camara sobre el avatar seleccionado;
- bloqueo de interaccion con la escena cuando el usuario opera sobre paneles o dialogos;
- coloreado de la ropa del avatar segun el color del contenedor.

### 12.3. Compatibilidad y alternativa de respaldo

La integracion 3D esta orientada principalmente a web. Para otras plataformas se mantiene un `stub` que evita romper la compilacion en entornos donde la escena HTML/JavaScript no esta disponible.

## 13. Diseno e implementacion del servidor

### 13.1. API REST

La API expone endpoints relacionados con autenticacion y gestion de datos:

- `POST /register`
- `POST /login`
- `GET /me`
- `POST /logout`
- `GET /colors`
- `GET /task-lists`
- `POST /task-lists`
- `PUT /task-lists/{id}`
- `DELETE /task-lists/{id}`
- `GET /tasks`
- `POST /tasks`
- `POST /task-lists/{id}/tasks`
- `PUT /tasks/{id}`
- `DELETE /tasks/{id}`
- `GET /world`

### 13.2. Seguridad

La seguridad se apoya en varios mecanismos:

- hash de contrasenas mediante `bcrypt` a traves de `passlib`;
- generacion de tokens JWT con `python-jose`;
- expiracion temporal del token;
- inclusion de identificador `jti` en cada token;
- lista de tokens revocados para soportar logout invalido;
- dependencia `OAuth2PasswordBearer` para proteger endpoints.

### 13.3. Configuracion

La clase `Settings` centraliza la configuracion del servidor a traves de variables de entorno:

- `APP_ENV`
- `SECRET_KEY`
- `DATABASE_URL`
- `ACCESS_TOKEN_EXPIRE_MINUTES`
- `BACKEND_CORS_ORIGINS`
- `ALLOW_ALL_CORS_ORIGINS`
- `BACKEND_CORS_ORIGIN_REGEX`

Esto permite adaptar el comportamiento del sistema a desarrollo o produccion sin modificar el codigo fuente.

### 13.4. Gestion de CORS

El servidor incorpora `CORSMiddleware` y ajusta automaticamente sus origenes permitidos. En desarrollo admite `localhost` y `127.0.0.1`, mientras que en produccion obliga a definir origenes concretos si no se permite todo. Esta decision es importante para el despliegue del cliente web en un dominio distinto al del servidor.

## 14. Diseno de la base de datos

### 14.1. Modelo conceptual

El sistema se articula sobre cinco entidades principales:

- `UserDB`
- `ColorDB`
- `TaskListDB`
- `TaskDB`
- `RevokedTokenDB`

### 14.2. Relaciones principales

```mermaid
erDiagram
    UserDB ||--o{ TaskListDB : owns
    UserDB ||--o{ TaskDB : owns
    ColorDB ||--o{ TaskListDB : colors
    ColorDB ||--o{ TaskDB : colors
    TaskListDB ||--o{ TaskDB : contains
    RevokedTokenDB {
        int id
        string jti
        datetime expires_at
    }
```

### 14.3. Descripcion de tablas

#### Tabla `users`

- `id`
- `username`
- `email`
- `password_hash`

#### Tabla `colors`

- `id`
- `name`

#### Tabla `task_lists`

- `id`
- `name`
- `color_id`
- `container_type`
- `owner_id`

#### Tabla `tasks`

- `id`
- `title`
- `color_id`
- `completed`
- `reminder_at`
- `content`
- `owner_id`
- `task_list_id`

#### Tabla `revoked_tokens`

- `id`
- `jti`
- `expires_at`

### 14.4. Catalogo de colores

El sistema incorpora un catalogo cerrado de colores persistido en base de datos. Entre ellos figuran `orange`, `blue`, `red`, `green`, `yellow`, `purple`, `teal`, `pink`, `cyan`, `lime`, `indigo`, `brown`, `gray` y `black`. Esta decision homogeniza la experiencia visual entre cliente, servidor y escena 3D.

### 14.5. Migracion y compatibilidad hacia atras

El servidor incluye una funcion `ensure_schema()` que crea el esquema y realiza adaptaciones basicas si detecta estructuras antiguas. Entre las acciones contempladas estan:

- crear tablas faltantes;
- anadir columnas nuevas si no existen;
- poblar el catalogo de colores;
- migrar colores heredados al nuevo modelo basado en `color_id`;
- crear indices;
- asociar tareas antiguas sin contenedor a una lista por defecto llamada `Mis tareas`.

Aunque no sustituye a una herramienta formal de migraciones como Alembic, esta estrategia resulta suficiente para el alcance actual del proyecto y simplifica la puesta en marcha.

## 15. Implementacion del cliente

### 15.1. Entrada principal y sesion

El archivo `lib/main.dart` inicializa Flutter, lee preferencias locales y decide la pantalla inicial segun exista o no un token almacenado. Esta comprobacion permite mantener la sesion del usuario entre reinicios de la aplicacion.

### 15.2. Servicios de acceso a API

El cliente desacopla la logica de interfaz de la comunicacion HTTP mediante dos servicios:

- `AuthService`, responsable de registro y login.
- `TaskApiService`, responsable de colores, contenedores y tareas.

Ambos servicios encapsulan:

- construccion de URLs;
- cabeceras HTTP;
- parseo de errores;
- serializacion y deserializacion JSON.

### 15.3. Modelos de datos del cliente

Los modelos principales del cliente son:

- `ColorOption`
- `TaskItem`
- `TaskListItem`

Estos modelos permiten transformar la respuesta JSON de la API en estructuras tipadas dentro de Dart, lo que mejora legibilidad y reduce errores.

### 15.4. Configuracion centralizada

Se han centralizado elementos repetidos en varios ficheros:

- rutas de API en `api_routes.dart`;
- claves de almacenamiento local en `app_storage_keys.dart`;
- rutas de assets en `app_assets.dart`.

Esta decision reduce el uso de cadenas literales dispersas y facilita el mantenimiento.

## 16. Reglas de negocio relevantes

El proyecto no solo implementa operaciones CRUD, sino que incorpora reglas de negocio concretas:

- el nombre de usuario no puede duplicarse;
- el correo electronico no puede duplicarse;
- una tarea normal debe tener titulo obligatorio;
- un recordatorio debe tener titulo y fecha/hora;
- una nota no puede quedar vacia;
- al crear una tarea sin contenedor explicito, el sistema puede asociarla a `Mis tareas`;
- solo el propietario puede acceder a sus contenedores y tareas;
- el logout invalida el token mediante revocacion.

Estas reglas se aplican mayoritariamente en la capa del servidor, lo que evita depender unicamente de validaciones del cliente.

## 17. Seguridad y privacidad

La seguridad se ha tratado desde una perspectiva proporcional al alcance del proyecto:

- Las contrasenas se almacenan hasheadas y no en texto plano.
- Los endpoints protegidos exigen token Bearer.
- Los tokens incluyen expiracion.
- Existe revocacion de tokens para el cierre de sesion.
- La configuracion sensible, como `SECRET_KEY`, se extrae a variables de entorno.
- En produccion se exige configurar CORS de forma explicita.

Desde el punto de vista de privacidad, el sistema trata datos de identificacion basicos: nombre de usuario, correo y contenido personal introducido por cada usuario. De cara a una evolucion real del producto, seria recomendable ampliar la memoria con una seccion especifica sobre cumplimiento normativo y politicas de tratamiento de datos.

## 18. Despliegue

### 18.1. Estrategia seleccionada

Segun la guia `DESPLIEGUE_AWS_ACADEMY.md`, la estrategia de despliegue definida es:

- cliente Flutter Web en `AWS Amplify`;
- API FastAPI en `Amazon EC2`;
- exposicion HTTPS del servidor mediante `CloudFront`;
- base de datos inicial `SQLite` dentro de la instancia EC2.

### 18.2. Motivos de la eleccion

Esta estrategia responde a varios criterios:

- compatibilidad con el entorno `AWS Academy Learner Lab`;
- simplicidad de puesta en produccion;
- bajo coste de entrada;
- facilidad de demostracion para un entorno academico.

### 18.3. Consideraciones tecnicas de produccion

Para que la aplicacion funcione fuera del entorno local deben resolverse estos aspectos:

- sustituir `localhost` por la URL publica del servidor en `lib/config/api.dart`;
- configurar correctamente `BACKEND_CORS_ORIGINS`;
- definir una `SECRET_KEY` real;
- exponer la API por HTTPS para evitar problemas de `mixed content`.

## 19. Pruebas y validacion

### 19.1. Enfoque de validacion

El repositorio no incorpora actualmente una suite completa de pruebas automatizadas, por lo que la validacion del proyecto se ha apoyado principalmente en:

- pruebas funcionales manuales;
- validacion de flujos completos entre cliente y servidor;
- comprobaciones de carga local y despliegue;
- regresion funcional tras refactorizaciones.

### 19.2. Casos de prueba relevantes

Los casos de prueba funcional mas importantes para el proyecto son:

1. Registro correcto de un usuario nuevo.
2. Rechazo de registro duplicado por nombre de usuario o correo.
3. Login correcto con credenciales validas.
4. Rechazo de login con credenciales incorrectas.
5. Acceso a pantalla principal cuando existe token en cliente.
6. Creacion de contenedor de tipo lista.
7. Creacion de contenedor de tipo recordatorio.
8. Creacion de contenedor de tipo nota.
9. Alta, edicion y borrado de tareas.
10. Marcado de tarea como completada.
11. Alta y validacion de recordatorios con fecha.
12. Alta y edicion de notas.
13. Seleccion de avatar 3D y apertura del panel asociado.
14. Deseleccion al pulsar fuera del avatar.
15. Persistencia de datos tras recargar la aplicacion.

### 19.3. Limitaciones actuales de las pruebas

Como linea de mejora, seria deseable incorporar:

- pruebas unitarias del servidor;
- pruebas de integracion sobre endpoints;
- pruebas de widgets en Flutter;
- pruebas end-to-end para los flujos clave;
- automatizacion en un pipeline CI/CD.

## 20. Refactorizaciones y mejora de mantenibilidad

El proyecto no solo ha crecido en funcionalidades, sino que tambien ha mejorado internamente su estructura.

Entre las refactorizaciones mas relevantes destacan:

- creacion de una capa reutilizable para UI de autenticacion;
- division de la pantalla `home` en modulos especializados;
- centralizacion de assets, claves de almacenamiento y rutas de API;
- sustitucion mecanica de llamadas visuales para modernizar la capa Flutter;
- revision de assets disponibles y reduccion de dependencias dispersas.

Estas mejoras no cambian el comportamiento funcional principal, pero si aumentan la mantenibilidad, claridad del codigo y facilidad de evolucion del proyecto.

## 21. Viabilidad tecnica y economica

### 21.1. Viabilidad tecnica

La viabilidad tecnica del proyecto es alta porque:

- las tecnologias utilizadas son maduras y ampliamente documentadas;
- Flutter permite reutilizar una base comun para distintas plataformas;
- FastAPI simplifica el desarrollo rapido de APIs tipadas;
- SQLAlchemy facilita la persistencia desacoplada;
- Three.js dispone de un ecosistema solido para escenas 3D web;
- AWS Academy proporciona un entorno suficiente para demostracion y despliegue academico.

### 21.2. Viabilidad economica

El coste directo del proyecto es reducido, especialmente en un contexto academico:

| Concepto | Estimacion |
|---|---:|
| IDE y herramientas de desarrollo | 0 EUR |
| Flutter / Dart | 0 EUR |
| Python / FastAPI / SQLAlchemy | 0 EUR |
| Three.js | 0 EUR |
| AWS Academy Learner Lab | 0 EUR en contexto academico |
| Tiempo de desarrollo | `[Completar con horas reales]` |

Si se quisiera valorar economicamente el tiempo invertido, se podria anadir una estimacion a partir de horas de desarrollo multiplicadas por una tarifa media de perfil junior o tecnico en practicas.

## 22. Riesgos detectados

Durante el desarrollo y de cara a una evolucion futura se identifican varios riesgos:

- dependencia del flujo 3D web para la experiencia diferencial principal;
- ausencia de una suite automatizada de pruebas;
- uso de `SQLite` en despliegues iniciales, adecuado para demo pero no ideal para escalado;
- configuracion manual de despliegue;
- necesidad de verificar licencias de algunos modelos 3D si la aplicacion evolucionara a un producto comercial.

## 23. Resultados obtenidos

El proyecto alcanza los objetivos fundamentales planteados:

- existe una aplicacion funcional con autenticacion y persistencia;
- se ha implementado una API REST propia y estructurada;
- la gestion de tareas, recordatorios y notas esta operativa;
- la interfaz web incorpora una escena 3D integrada con la logica de negocio;
- el proyecto dispone de documentacion de despliegue en AWS;
- la arquitectura es suficientemente modular para seguir creciendo.

El resultado final no es un simple prototipo visual, sino un sistema software completo con cliente, servidor, datos, seguridad y despliegue.

## 24. Conclusiones

Este TFG demuestra la capacidad de integrar distintas tecnologias y paradigmas en una unica solucion coherente. A nivel tecnico, el proyecto combina desarrollo cliente-servidor, persistencia de datos, autenticacion, modularizacion del codigo y despliegue cloud. A nivel de experiencia de usuario, aporta una aproximacion diferenciada al organizar la informacion mediante una escena tridimensional interactiva.

Uno de los principales logros del trabajo ha sido trasladar una idea visual poco habitual al terreno de una aplicacion funcional real. La integracion entre Flutter y Three.js representa un reto tecnico adicional respecto a un CRUD convencional, y aporta valor diferencial al proyecto.

Ademas, el sistema ha evolucionado no solo en funcionalidad, sino tambien en calidad estructural. Las refactorizaciones realizadas mejoran la mantenibilidad y dejan una base mas robusta para futuras ampliaciones.

En conjunto, el proyecto cumple adecuadamente con los objetivos de un Trabajo de Fin de Grado orientado al desarrollo de software, al ofrecer una solucion completa, tecnicamente consistente y con margen real de continuidad.

## 25. Lineas futuras

Como trabajo futuro, se proponen las siguientes mejoras:

1. Migrar la base de datos a `PostgreSQL` o `RDS MySQL`.
2. Incorporar pruebas automatizadas unitarias, de integracion y end-to-end.
3. Implementar recuperacion de contrasena y verificacion por correo.
4. Anadir notificaciones reales para recordatorios.
5. Mejorar la observabilidad mediante logs estructurados y metricas.
6. Incorporar perfiles de usuario y personalizacion adicional del avatar.
7. Anadir sincronizacion offline y resolucion de conflictos.
8. Automatizar el despliegue con CI/CD.

## 26. Bibliografia y referencias

### 26.1. Referencias tecnicas externas

- Documentacion oficial de Flutter.
- Documentacion oficial de Dart.
- Documentacion oficial de FastAPI.
- Documentacion oficial de SQLAlchemy.
- Documentacion oficial de Three.js.
- Documentacion oficial de AWS Amplify, EC2 y CloudFront.

### 26.2. Referencias internas del proyecto

- `API_TFG_Py3.12.10/README.md`
- `DESPLIEGUE_AWS_ACADEMY.md`
- `FitrstAppFlutter/flutter_application_1/DETALLE_REFACTOR_AUTH_HOME.md`
- `FitrstAppFlutter/flutter_application_1/LOG_CAMBIOS_HOME_3D.md`
- `FitrstAppFlutter/flutter_application_1/LOG_CAMBIOS_HOME_3D_ANADIDOS.md`

## 27. Anexo A. Endpoints principales

| Metodo | Endpoint | Descripcion |
|---|---|---|
| POST | `/register` | Registro de usuario |
| POST | `/login` | Inicio de sesion |
| GET | `/me` | Consulta del usuario autenticado |
| POST | `/logout` | Revocacion del token actual |
| GET | `/colors` | Catalogo de colores |
| GET | `/task-lists` | Listado de contenedores |
| POST | `/task-lists` | Creacion de contenedor |
| PUT | `/task-lists/{id}` | Edicion de contenedor |
| DELETE | `/task-lists/{id}` | Eliminacion de contenedor |
| GET | `/tasks` | Listado global de tareas del usuario |
| POST | `/tasks` | Creacion de tarea con lista por defecto si aplica |
| POST | `/task-lists/{id}/tasks` | Creacion de tarea dentro de un contenedor |
| PUT | `/tasks/{id}` | Edicion de tarea |
| DELETE | `/tasks/{id}` | Eliminacion de tarea |
| GET | `/world` | Vista agregada de contenedores y tareas |

## 28. Anexo B. Variables de entorno del servidor

| Variable | Funcion |
|---|---|
| `APP_ENV` | Define el entorno (`development` o `production`) |
| `SECRET_KEY` | Clave usada para firmar JWT |
| `DATABASE_URL` | Cadena de conexion a la base de datos |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Tiempo de vida del token |
| `BACKEND_CORS_ORIGINS` | Lista de origenes permitidos para CORS |
| `ALLOW_ALL_CORS_ORIGINS` | Permite todos los origenes si se activa |
| `BACKEND_CORS_ORIGIN_REGEX` | Patron regex para origenes permitidos |

## 29. Anexo C. Observaciones para la entrega final

Antes de entregar la memoria conviene personalizar estos elementos:

1. Sustituir los campos `[Completar]` por los datos academicos reales.
2. Ajustar el titulo del proyecto al nombre exacto que figure en la matricula del TFG.
3. Revisar si deseas mantener esta memoria como `memoria tecnica` o adaptarla al formato oficial del centro.
4. Anadir capturas de pantalla de:
   - login;
   - registro;
   - pantalla principal;
   - escena 3D;
   - panel de contenedor;
   - despliegue en AWS.
5. Incluir, si el centro lo exige, cronograma, presupuesto y bibliografia en el estilo formal solicitado.
