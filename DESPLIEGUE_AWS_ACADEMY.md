# Despliegue de la app en AWS Academy

Esta guía está pensada para el proyecto actual de este repositorio:

- `Frontend`: Flutter Web en `FitrstAppFlutter/flutter_application_1`
- `Backend`: FastAPI en `API_TFG_Py3.12.10`
- `Entorno objetivo`: AWS Academy Learner Lab

La estrategia recomendada para este código es:

- `Frontend`: AWS Amplify con despliegue manual por `.zip`
- `Backend`: Amazon EC2
- `HTTPS para la API`: Amazon CloudFront delante de EC2
- `Base de datos inicial`: SQLite en la propia EC2

## 1. Arquitectura final

El flujo esperado es este:

1. El usuario abre la web publicada en Amplify.
2. La app Flutter hace peticiones a una URL pública HTTPS de la API.
3. CloudFront recibe esas peticiones HTTPS y las reenvía a la EC2 por HTTP.
4. En EC2 corre FastAPI con `uvicorn`.
5. FastAPI usa `SQLite` mediante el archivo `app.db`.

## 2. Por qué hace falta desplegar también el backend

La versión actual del frontend web usa `localhost` como URL base para la API.

Archivo:

- `FitrstAppFlutter/flutter_application_1/lib/config/api.dart`

Situación actual:

- Web: `http://localhost:8000`
- Android emulador: `http://10.0.2.2:8000`
- Otros casos: `http://localhost:8000`

Esto funciona en local, pero falla en producción porque:

1. `localhost` desde el navegador del usuario no apunta a tu ordenador.
2. Amplify sirve el frontend por `HTTPS`.
3. Un frontend en `HTTPS` no debería llamar a una API en `HTTP` por bloqueo de `mixed content`.

## 3. Estado actual del backend

Tu backend ya está bastante preparado para un despliegue sencillo:

- Punto de entrada FastAPI: `API_TFG_Py3.12.10/app/main.py`
- Arranque de esquema automático: `ensure_schema()`
- Configuración por variables de entorno: `API_TFG_Py3.12.10/app/core/config.py`
- Base de datos por defecto: `sqlite:///./app.db`

Eso permite arrancar una primera versión en EC2 sin añadir MySQL ni RDS.

## 4. Requisitos previos

Antes de empezar, comprueba en AWS Academy que tienes acceso a:

- `AWS Amplify`
- `EC2`
- `CloudFront`

Opcionalmente:

- `IAM` para revisar permisos
- `CloudWatch` si quieres revisar logs más tarde

En tu equipo local necesitas:

- `Flutter`
- `Python 3`
- acceso al código actual

## 5. Despliegue del frontend en Amplify

### 5.1. Generar el build web

Abre una terminal en:

```bash
FitrstAppFlutter/flutter_application_1
```

Ejecuta:

```bash
flutter build web
```

Flutter generará los archivos listos para publicar en:

```bash
build/web
```

### 5.2. Crear el `.zip` correcto

No comprimas la carpeta `build/web` entera como carpeta superior.

Haz esto:

1. Entra en `build/web`
2. Selecciona todo su contenido
3. Cópialo a una carpeta vacía temporal
4. Comprime esa carpeta o su contenido en un `.zip`

Al abrir el `.zip`, en la raíz deben verse directamente archivos como:

- `index.html`
- `flutter_bootstrap.js`
- `assets/`
- `canvaskit/`

Si al abrir el `.zip` aparece primero otra carpeta tipo `build/` o `web/`, el empaquetado no es el correcto.

### 5.3. Subir la app a Amplify

En la consola de AWS:

1. Abre `AWS Amplify`
2. Pulsa `Create new app`
3. Elige `Deploy without Git`
4. Como método, elige `Drag and drop`
5. Pon un nombre, por ejemplo `flutter-web-app`
6. Pon una branch, por ejemplo `production`
7. Sube el `.zip`
8. Pulsa `Save and deploy`

Amplify generará una URL pública similar a:

```text
https://main.xxxxx.amplifyapp.com
```

Guarda esa URL. La necesitarás para:

- `CORS` del backend
- pruebas finales

## 6. Despliegue del backend FastAPI en EC2

### 6.1. Crear la instancia

En `EC2`, crea una instancia con algo simple:

- `AMI`: Ubuntu Server
- `Tipo`: una opción básica del lab, por ejemplo `t2.micro` o la permitida
- `Key pair`: crea una si no tienes una

Grupo de seguridad:

- permitir `SSH` puerto `22` desde tu IP
- permitir `HTTP` puerto `80` si luego usas proxy
- permitir `Custom TCP` puerto `8000` temporalmente para pruebas

Si quieres minimizar exposición, el puerto `8000` puede dejarse abierto solo mientras verificas el arranque.

### 6.2. Conectarte por SSH

Desde tu equipo:

```bash
ssh -i TU_CLAVE.pem ubuntu@IP_PUBLICA_EC2
```

En Windows también puedes usar `PowerShell` o `PuTTY`.

### 6.3. Instalar Python y dependencias del sistema

En la EC2:

```bash
sudo apt update
sudo apt install -y python3 python3-venv python3-pip
```

### 6.4. Subir el backend a la EC2

Sube la carpeta `API_TFG_Py3.12.10` a la instancia.

Puedes usar `scp`, por ejemplo:

```bash
scp -i TU_CLAVE.pem -r API_TFG_Py3.12.10 ubuntu@IP_PUBLICA_EC2:/home/ubuntu/
```

### 6.5. Crear entorno virtual e instalar dependencias

En la EC2:

```bash
cd /home/ubuntu/API_TFG_Py3.12.10
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
```

### 6.6. Crear el archivo `.env`

En `/home/ubuntu/API_TFG_Py3.12.10/.env`:

```env
APP_ENV=production
SECRET_KEY=pon_aqui_un_secreto_largo_y_unico
DATABASE_URL=sqlite:///./app.db
ACCESS_TOKEN_EXPIRE_MINUTES=30
BACKEND_CORS_ORIGINS=https://main.xxxxx.amplifyapp.com
ALLOW_ALL_CORS_ORIGINS=false
```

Notas:

- `SECRET_KEY` no debe quedarse en `change-me`
- para una primera versión, `SQLite` es suficiente

- `BACKEND_CORS_ORIGINS` debe apuntar al dominio real de Amplify

### 6.7. Arrancar FastAPI manualmente

Desde la carpeta del backend:

```bash
source venv/bin/activate
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Prueba en el navegador:

```text
http://IP_PUBLICA_EC2:8000/
```

Respuesta esperada:

```json
{"status":"ok"}
```

Si esto funciona, la API está viva.

## 7. Dejar FastAPI corriendo como servicio

Para que la API no dependa de una terminal abierta, usa `systemd`.

### 7.1. Crear el servicio

Crea este archivo:

```text
/etc/systemd/system/fastapi-tfg.service
```

Contenido:

```ini
[Unit]
Description=FastAPI TFG
After=network.target

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu/API_TFG_Py3.12.10
Environment="PATH=/home/ubuntu/API_TFG_Py3.12.10/venv/bin"
ExecStart=/home/ubuntu/API_TFG_Py3.12.10/venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000
Restart=always

[Install]
WantedBy=multi-user.target
```

### 7.2. Activarlo

```bash
sudo systemctl daemon-reload
sudo systemctl enable fastapi-tfg
sudo systemctl start fastapi-tfg
sudo systemctl status fastapi-tfg
```

Ver logs:

```bash
journalctl -u fastapi-tfg -f
```

## 8. HTTPS para la API con CloudFront

Como el frontend está en `HTTPS`, la API también debe exponerse por `HTTPS`.

### 8.1. Crear la distribución

En `CloudFront`:

1. `Create distribution`
2. `Origin domain`: usa la IP pública o el DNS público de la EC2
3. `Viewer protocol policy`: `Redirect HTTP to HTTPS`
4. `Origin protocol policy`: `HTTP only`

CloudFront te dará una URL como:

```text
https://dxxxxxxxxxxxxx.cloudfront.net
```

Esa será la URL pública del backend.

### 8.2. Probar la API por CloudFront

Prueba en el navegador:

```text
https://dxxxxxxxxxxxxx.cloudfront.net/
```

Deberías recibir:

```json
{"status":"ok"}
```

Si falla aquí pero no en EC2, revisa:

- seguridad de la EC2
- origen de CloudFront
- puerto `8000`

## 9. Ajustes necesarios en el código antes de la publicación final

## 9.1. Cambiar la URL base del frontend

Archivo:

- `FitrstAppFlutter/flutter_application_1/lib/config/api.dart`

Debes sustituir el valor web actual por la URL HTTPS pública de CloudFront.

Ejemplo:

```dart
import 'package:flutter/foundation.dart';
import 'dart:io';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return "https://dxxxxxxxxxxxxx.cloudfront.net";
    }

    if (Platform.isAndroid) {
      return "http://10.0.2.2:8000";
    }

    return "http://localhost:8000";
  }
}
```

## 9.2. Ajustar CORS en FastAPI

Archivo:

- `API_TFG_Py3.12.10/.env`

La API ya queda preparada para leer CORS desde variables de entorno, asi que no
hace falta editar `app/main.py` para cada despliegue.

Configuracion recomendada en produccion:

```env
APP_ENV=production
BACKEND_CORS_ORIGINS=https://main.xxxxx.amplifyapp.com
ALLOW_ALL_CORS_ORIGINS=false
```

En desarrollo local puedes dejar `BACKEND_CORS_ORIGINS` vacio, porque la API
acepta automaticamente origenes `localhost` y `127.0.0.1` con cualquier puerto.

Si cambias el `.env`, reinicia el servicio:

```bash
sudo systemctl restart fastapi-tfg
```

## 10. Reconstruir y volver a publicar el frontend

Una vez cambiada la URL base del frontend:

```bash
cd FitrstAppFlutter/flutter_application_1
flutter build web
```

Vuelve a:

1. crear el `.zip` con el contenido correcto de `build/web`
2. subirlo a `Amplify`

## 11. Validación final

Haz estas comprobaciones:

1. La URL de Amplify carga la pantalla de login.
2. El registro funciona.
3. El login funciona.
4. Se crean listas de tareas.
5. Se crean tareas.
6. Al recargar la web, los datos siguen existiendo.

Si todo está bien, el despliegue básico está completo.

## 12. Problemas habituales

### 12.1. La web carga pero no hace login

Posibles causas:

- `baseUrl` sigue apuntando a `localhost`
- la API no responde
- `CloudFront` no llega al origen
- CORS mal configurado

### 12.2. Error de `mixed content`

Causa:

- frontend en `HTTPS`
- backend en `HTTP`

Solución:

- usar la URL `HTTPS` de CloudFront en `api.dart`

### 12.3. Amplify muestra pantalla en blanco

Posibles causas:

- `.zip` mal creado
- se comprimió la carpeta incorrecta
- falta `index.html` en la raíz del `.zip`

### 12.4. FastAPI no arranca

Revisar:

```bash
journalctl -u fastapi-tfg -f
```

Y comprobar:

- dependencias instaladas
- `.env` presente
- ruta correcta del `WorkingDirectory`

### 12.5. La API responde en EC2 pero no por CloudFront

Revisar:

- origen configurado en CloudFront
- puerto `8000`
- reglas del grupo de seguridad

## 13. Mejoras recomendables más adelante

La guía anterior sirve para una primera publicación funcional. Más adelante, sería recomendable:

- mover la base de datos de `SQLite` a `RDS MySQL` o `PostgreSQL`
- poner `Nginx` en EC2 como reverse proxy
- restringir aún más `CORS`
- usar dominio propio
- automatizar despliegues

## 14. Resumen corto

La versión mínima y práctica con tu código actual es:

1. Publicar Flutter Web en Amplify con `.zip`
2. Subir FastAPI a EC2
3. Arrancarlo con `uvicorn`
4. Dejarlo persistente con `systemd`
5. Exponerlo por `HTTPS` con CloudFront
6. Cambiar `api.dart` para usar la URL pública
7. Ajustar `CORS`
8. Rehacer el build web y volver a subirlo

Con eso, tu app queda accesible públicamente desde AWS Academy sin rehacer la arquitectura del proyecto.
