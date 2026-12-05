# src/ — estructura para partir `index.html` (PLAN-MIG-CAL-01 §5)

**Estado:** carpetas creadas, **vacías a propósito**. La app publicada sigue siendo el `index.html` de la raíz; nada de aquí se carga todavía.
La idea es mover el código por tandas pequeñas, sin cambiar lo que ve la usuaria, y generar `index.html` con un paso de empaquetado.

## Reglas
1. **Un movimiento por versión**: cada tanda mueve un bloque, regenera `index.html` y se prueba en el simulador (`ENTORNO DE PRUEBA`). Si el resultado no es idéntico en comportamiento, se revierte.
2. **Sin framework nuevo** y sin dependencias de ejecución: el resultado sigue siendo un solo archivo estático para GitHub Pages y para el Service Worker.
3. **Sin secretos** en ninguna carpeta (el repositorio es público).
4. Una dependencia nueva (empaquetador, pruebas) requiere ADR y aprobación, según el manual de desarrollo.

## Mapa: de dónde sale cada carpeta (líneas aproximadas de `index.html` en cs-v122)

| Carpeta | Contenido | Hoy en `index.html` |
|---|---|---|
| `estilos/` | Variables, temas claro/oscuro, componentes, versión PC | CSS, líneas 16–341 y bloques `v19`, `v34` |
| `nucleo/` | Utilidades, tabla AQL, catálogos, estado global | 707–740 |
| `servicios/api/` | Llamadas al Apps Script, cola sin conexión, sesión | 882–1038 y `v105` |
| `servicios/pdf/` | PDF por formato, imágenes para WhatsApp, visor | 1761–2264, `v25`–`v27` |
| `servicios/excel/` | «Completar mi Excel», carpeta de guardado, descargas | `v112`–`v116` (3625–4550) |
| `servicios/avisos/` | Alerta al supervisor, notificaciones, novedades | `v92`, `v122` (4597–fin) |
| `formatos/` | Un archivo por formato: Auditoría Final, Proceso, Corte, Segundas, Muestra, Telas, Avíos | 740–824 y 1331–1760 |
| `supervisor/` | Pendientes de firma, firma guardada, paquete de firma | `v29`–`v31`, `v19` |
| `admin/` | Una sección por archivo: inicio, tablero, reportes, asistencia, tiempos, equipo, rutas | 825–1038, 1196–1330, 4575–4596 |

## Orden sugerido (de menor a mayor riesgo)
1. `estilos/` (solo CSS; verificable a ojo).
2. `servicios/avisos/` y `servicios/excel/` (ya están aislados en bloques con comentario `vNN`).
3. `servicios/pdf/`.
4. `admin/` por sección.
5. `formatos/` (lo que más cambia con la propuesta de UX: `PROPUESTA-UX-UI.md`, cambios 2.1 y 2.2).

## Empaquetado (por decidir)
Opción mínima: un script que concatena los archivos en orden y reemplaza marcadores en una plantilla, sin transpilar. Opción con herramienta (esbuild, Vite): más cómoda pero agrega una dependencia → ADR. Se decide cuando se mueva la primera tanda.