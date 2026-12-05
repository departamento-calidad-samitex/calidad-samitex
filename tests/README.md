# tests

Las pruebas de la app (plan, casos, datos, scripts Playwright, bugs y evidencias) viven en la carpeta compartida
`13. CALIDAD\PRUEBAS-APP\` (fuera de este repositorio, para no engordarlo con capturas):

- `00-PLAN-DE-PRUEBAS.md` · `01-CASOS-DE-PRUEBA.md` · `02-DATOS-DE-PRUEBA.md`
- `scripts\` (Python + Playwright; `LEEME.md` explica cómo correrlos)
- `bugs\` y `03-REGISTRO-DE-BUGS.md` · `04-REGISTRO-DE-EJECUCION.md`

Regla: antes de pasar un cambio a `staging`, correr la suite contra el simulador (`ENTORNO DE PRUEBA`) y dejar el resultado en `04-REGISTRO-DE-EJECUCION.md`.
Si en el futuro se quiere versionar los scripts junto al código, se mueven aquí sin cambios (`QA_FUENTE` ya permite apuntar a otra carpeta).
