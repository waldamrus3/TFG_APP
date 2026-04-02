# Three.js Home Demo

Demo aislada en la raiz del workspace para probar una `home` 3D con avatares clicables sin tocar `API_TFG_Py3.12.10` ni `FitrstAppFlutter`.

## Archivos

- `index.html`: estructura base
- `styles.css`: layout y panel lateral
- `app.js`: escena 3D, avatares interactivos y panel de detalle

## Como probarlo

Abre un servidor estatico desde `C:\Users\accPc\Desktop\TFG_APP\threejs_home_demo`.

Ejemplo con Python:

```powershell
python -m http.server 8080
```

Luego abre:

```text
http://localhost:8080
```

## Que demuestra

- Escena 3D con `three.js`
- Avatares seleccionables
- Apertura de una lista asociada al avatar
- Evento preparado para futura integracion con Flutter:
  - `window.dispatchEvent(new CustomEvent("avatar-selected", ...))`
  - `window.parent.postMessage({ type: "avatar-selected", payload: ... }, "*")`

## Siguiente paso cuando tengas assets reales

1. Crear `assets/models/`
2. Meter ahi tus `GLB`
3. Cambiar los avatares placeholder por `GLTFLoader`
4. Mapear cada avatar a un `taskListId`
5. Embeder esta demo luego en Flutter web o en `WebView`
