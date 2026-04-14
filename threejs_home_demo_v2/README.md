# Three.js Home Demo V2

Demo nueva e independiente de `threejs_home_demo`, creada sin modificar `API_TFG_Py3.12.10` ni `FitrstAppFlutter`.

## Objetivo

Representar la estructura real de la app original:

- `TaskListItem`
  - `id`
  - `name`
  - `description`
  - `color`
  - `container_type`
  - `tasks`
- `TaskItem`
  - `id`
  - `title`
  - `description`
  - `color`
  - `completed`
  - `content`
  - `reminder_at`
  - `pos_x`
  - `pos_y`
  - `pos_z`
  - `task_list_id`

## Como abrirla

```powershell
cd C:\Users\accPc\Desktop\TFG_APP\threejs_home_demo_v2
py -m http.server 8080
```

Luego:

```text
http://localhost:8080
```

## Notas

- La demo usa `assets/models/avatartest.glb`.
- Las tareas se crean desde un `JSON` para respetar la forma real de datos.
- Al pulsar un avatar se abre su lista con los campos de tarea reales.
