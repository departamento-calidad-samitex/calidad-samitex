# Calidad Samitex — Documentación técnica

App web instalable (PWA) del Departamento de Calidad de Samitex S.A. para registrar, firmar y conservar los reportes de calidad que antes se llenaban en papel.

- **App publicada:** https://departamento-calidad-samitex.github.io/calidad-samitex/
- **Acceso de administradoras:** misma dirección con `?admin` (no compartir).
- **Autora:** Karina Uscubilca Aguilar · Departamento de Calidad Samitex.
- **Versión actual de la app:** ver `APP_VER` en `index.html` (al 07/12/2026: `cs-v133`).

---

## 1. Arquitectura

La app tiene tres partes, todas en la nube:

| Parte | Dónde vive | Qué hace |
|---|---|---|
| **Cliente (esta app)** | Este repositorio, publicado con GitHub Pages | Pantallas, formularios, armado del PDF en el celular, funcionamiento sin señal |
| **Servidor** | Google Apps Script, proyecto «Auditoría Final» (`Código.gs`), publicado como Aplicación web | Guarda reportes, fotos, firmas y PDF; usuarios, permisos, V°B°, correos |
| **Datos** | Google Drive de la cuenta dueña del script | Hoja «Auditoría Final · Samitex · Datos» y carpetas PDF, Fotos y Firmas |

El cliente llama al servidor con la URL que está en `config.js` (`window.AF_API`).

> El código del servidor **no** está en este repositorio porque el repositorio es público. Se edita en script.google.com.

---

## 2. Archivos del repositorio

| Archivo | Para qué sirve |
|---|---|
| `index.html` | **Toda la app** en un solo archivo: estilos, pantallas, los 7 formatos, PDF, firmas, reportes, tablero, asistencia, equipo |
| `sw.js` | Service worker: guarda la app en el equipo, la abre al instante y funciona sin señal. La constante `VERSION` debe coincidir con `APP_VER` |
| `config.js` | URL del servidor de Apps Script |
| `manifest.webmanifest` / `admin.webmanifest` | Instalación como app (auditoras / administradoras) |
| `icon-*.png` | Íconos de la app |
| `Reporte.html` | Vista suelta de reporte (versión anterior) |

---

## 3. Formatos (módulos)

Definidos en `const MODULOS` y `const FORMS` dentro de `index.html`.

| Clave | Formato | Código | Firma de supervisora | Llenado automático desde el programa de costura |
|---|---|---|---|---|
| `af` | Auditoría Final | SA-AC-PR-05.01 | Sí | OF → cliente, artículo, color, descripción, línea |
| `proceso` | Auditoría de Proceso | SA-AC-PR-07.01 | Sí | OF → cliente, artículo, color, descripción, línea (Pantalones, Sacos, Camisas, Reproceso, Acabado) |
| `corte` | Auditoría de Corte (camisería / sacos, sacón, blazer, chaleco / pantalón y falda) | SA-AC-PR-03.01 / .02 / .03 | No (valida Gerencia de Producción) | O.F/OC → cliente, artículo, color, descripción |
| `segundas` | Reporte de Segundas | SA-AC-PR.02.01 | No | O/C de cada fila → artículo, marca, color |
| `muestra` | Primera Muestra | SA-AC-PR-08.01 | No | O/C → cliente, artículo, color, descripción |
| `telas` | Auditoría de Telas | SA-AC-PR-01.01 | No | — (la O/C es del material) |
| `avios` | Auditoría de Avíos | SA-AC-PR-002.02 | No | — (la O/C es del material) |

Todos los PDF llevan el encabezado estándar: Elaborado por Karina Uscubilca · Revisado por Maribel Ludeña · Aprobado por José Luis Rodríguez.

---

## 4. Roles

| Rol | Ingreso | Qué puede hacer |
|---|---|---|
| Auditora | DNI + contraseña (luego PIN o huella) | Llena formatos según su permiso por formato, marca asistencia, envía a firma |
| Supervisora de producción | PIN | Firma o devuelve sus hojas (Final y Proceso) |
| Jefatura de Planta | PIN | V°B° de planta |
| Gerencia de Producción | PIN | Valida Auditoría de Corte |
| Jefatura de Calidad | DNI + contraseña | Ve todo y da V°B° de Calidad |
| Invitado / Almacén | PIN | Solo ve y descarga PDF según permisos |
| Administradora | Código de administradora (`?admin`) | Usuarios, roles, clientes, programa de costura, reportes, V°B° |
| Administradora principal | Código propio | Además: corregir, eliminar, V°B° múltiple, agregar administradoras |

Permisos por formato: `E` ingreso, `L` visualizador, `LE` ambos (columna PERMISOS de la hoja AUDITORES).

---

## 5. Flujo de un reporte

1. La auditora llena el formato. El borrador se guarda en el equipo mientras trabaja.
2. Al tocar **Guardar reporte**, el celular arma el PDF y lo deja en cola; la app dice «listo» y envía por detrás (`v105`). Sin señal, se envía solo al volver.
3. El servidor guarda la fila en REPORTES y en la hoja del formato, el PDF en Drive, y pone el correo en cola (se envía cada 5 min con el activador `correoCola`).
4. Final y Proceso: **Enviar a firma** → la supervisora firma o devuelve. Si la responsable firmó en el recuadro del formato al llenarlo, cuenta como firmado (`v111`).
5. Jefatura de Calidad o la administradora principal da el **V°B°** (uno por uno o varios a la vez). Cada firma rehace el PDF.

---

## 6. Cómo está organizado `index.html`

- Primero va la base de la app (estado `S`, funciones `call`/`apiX`, formularios, PDF).
- Cada mejora posterior se agregó como **un bloque marcado** con un comentario `/* ================= vNN: descripción */`. Los bloques nuevos se insertan antes del marcador `/* ================= v83: la administradora principal corrige`.
- La mayoría de los bloques **envuelven** una función existente (por ejemplo `firmaPill`, `renderMF`, `call`) en lugar de reescribirla.
- `const NOVEDADES=[...]` lista los cambios de cada versión que ven las usuarias.

Bloques recientes importantes:

| Versión | Cambio |
|---|---|
| v98 | **Sincronización con Excel de la PC en pausa** (dañaba los archivos; no reactivar sin rediseño) |
| v99 | Campos de fecha: se puede escribir el año completo |
| v100 | Programa de costura guardado en el equipo (localStorage + IndexedDB) |
| v101 | Línea en Proceso como lista de 5 opciones |
| v103 | Actualización automática sin perder datos |
| v104 | La app abre al instante desde la copia guardada |
| v105 | Guardar y firmar sin esperar (envío en segundo plano) |
| v106 | OF, artículo y color visibles en Reportes |
| v107 / v110 / v111 | Avisos de firma de supervisora (solo Final y Proceso; firma en el recuadro cuenta) |
| v108 / v109 | V°B° múltiple y V°B° sin dejar esperando |
| v112 / v114 | Tarjeta «Descargar datos para Excel» (CSV por formato); cola de reportes fuera del navegador |
| v115 | **Completar mi Excel**: la administradora elige su libro Excel y la app le da una copia con los reportes que faltan. Parchea solo el XML necesario dentro del ZIP (JSZip); nunca reescribe el libro original ni usa ExcelJS para escribir. Tablas dinámicas, gráficos, segmentadores y vínculos se conservan intactos. Formatos soportados: Segundas, Telas, Avíos |
| v166 | **Revision de Moldes, sin firmas en la app.** Karina, sobre la tarjeta entera: «que no vaya esto en Revision de Moldes». La v165 habia dejado solo la firma `A`; ahora se quita la seccion `firmas` completa de `FORMS.moldes`, y la comprobacion de `firmaA` del guardado (`index.html`, el `miss.push` de «firma del auditor» en el envio de modulos) se condiciona a `f.mod!=="moldes"`. **Se deja a proposito** `qSig` del PDF con sus tres columnas —AUDITOR DE CALIDAD, RESPONSABLE DEL MOLDE y JEFE DE ASEG. DE LA CALIDAD— para que queden las lineas donde firmar a mano mientras no exista el formato oficial. Los otros siete formatos siguen exigiendo la firma |
| v165 | **En Revision de Moldes firma solo la auditora, por ahora.** Karina, senalando la pantalla: «eliminar ese mientras tanto hasta que se realize un formato», y al preguntarle cual, los dos. Se quitan el recuadro de firma `T` («Responsable del molde») filtrando la seccion `firmas` de `FORMS.moldes` a solo `A`, y la tarjeta «Firma de supervisor» (`#mfSup`) ocultando su `.card` desde un envoltorio de `renderMF` cuando `S.mf.mod==="moldes"`; si el borrador traia un supervisor elegido se deja en «No enviar a firma». No hizo falta tocar la validacion porque `firmaT` nunca fue obligatoria, ni el render de firmas porque ya trae `if($("mf"+k))`. **Se deja a proposito** el campo de texto `resp` en los datos y la columna RESPONSABLE DEL MOLDE del PDF (`qSig`), para que quede la linea donde firmar a mano. **Y la administradora guarda sin cronometrar**: las dos comprobaciones de `mIni` / `mFin` del `submit` de `#mfForm` quedan envueltas en `if(!S.admin)`. Se edito ahi en vez de envolver porque ese listener corre en fase de captura sobre `#mfForm` y un listener nuevo se registraria despues, asi que no habria llegado a tiempo; la alternativa era rellenar `mIni`/`mFin` con la hora actual, y eso habria inventado un dato. Con el cronometro sin arrancar `mldDur` da 0 y el reporte sale con TIEMPO DE REVISION en «—». `mldCard` envuelta para avisarselo en la tarjeta. Las auditoras no cambian |
| v164 | **La administradora asigna quien da cada V°B°.** La v146 dejo que una auditora con «Poder de firmar» viera la bandeja de firmas, pero el servidor le entregaba **todos** los reportes sin V°B° de los ultimos 120 dias, de todas las auditoras (`audFirmasPend` filtraba solo por `!o.vb && o.ts >= desde`). Karina eligio acotarlo a lo que ella asigne. **Servidor** (Codigo.gs, guardado el 14/12/2026, hay copia del original en `Z:\2026\MEMORIA\procesos\codigo-gs-original-firma-vb.md`): nuevo almacen `VB_AUT` en ScriptProperties, compacto (`{idReporte:{d:dni,t:cuando}}`) porque una propiedad no pasa de 9 KB y `setVbAuts_` suelta las mas viejas al llegar a 8000 caracteres; `adminAsignarVB(t,id,dni)` solo para la administradora principal, que comprueba que la auditora este activa y tenga `PUEDE FIRMAR`, y con `dni` vacio quita la asignacion; `reportes_` cuelga `o.vbaut`; `audFirmasPend` devuelve todo a la Jefatura de Calidad y solo lo asignado a las demas; y `audVB` —que hasta ahora **rechazaba a cualquiera que no fuera jefatura**, asi que el poder de firmar no llegaba a servir— ahora acepta tambien a quien tenga el reporte asignado. **App**: `autCtl` y `autPill` envueltos para poner «Asignar V°B° a…», «Quitar V°B° asignado» y la etiqueta de a quien se le asigno, al lado de «Autorizar correccion», con el mismo patron de `abrirAut` |
| v163 | **La «Cant. de corte» tambien se llena sola.** El bloque de muestreo de Auditoria de Corte tiene dos cifras, `cc` («Cant. de corte») y `lote` («Lote auditado»), y el plan llenaba solo el lote. La «Cantidad por OF» del cronograma es justo la de corte, asi que `plcCantCorte` la escribe en `cc` y avisa de lo que decia antes, igual que el lote desde la v154. No se hizo metiendo `cc` en `PLC_FORM` porque esa lista escribe en el **primer** campo que encuentra y hacen falta los dos. El programa de costura tambien pone `cc` al dia junto al lote (`ponL`), y `PRG_LAB` gana su etiqueta. Al cambiar la cantidad, el plan de muestreo AQL se recalcula solo, que era el motivo de pedirlo |
| v162 | **El nombre del material va tambien a la prenda.** Karina: «en prenda va ir lo que va en el pdf como nombre del material», y al preguntarle donde, «en los dos». En Auditoria de Corte al «Tipo de prenda» (`tp`; la descripcion sigue teniendo su propio campo) y en Revision de Moldes a «Prenda». Lo hace `plcMaterialAPrenda`, que se ejecuta **antes** que el resto de `plcAplicar` para que el programa de costura no se le adelante, y **solo escribe si el campo esta vacio**. Se probo primero poniendolo en `PLC_FORM` como `desc:["desc","prenda"]` y se deshizo: ese camino escribe aunque el campo tenga algo, asi que habria borrado una prenda escrita a mano. Comprobado que escribir CASACA a mano y luego el requerimiento deja CASACA |
| v161 | **Por que no se llena la prenda.** Karina probo la v160: el requerimiento ya entraba, la prenda no, y la ficha no decia nada. La prenda no esta en el cronograma de corte, sale del programa de costura buscando por la OF del plan, asi que puede faltar por dos motivos muy distintos y callarse no ayuda: `plcPorQueFalta` lo dice en la ficha, o «la OF no esta en el programa de costura» o «esta pero sin la prenda, de esa OF trae: …», con lo que si tiene. Y la causa probable del caso real: `progParse` exigia que la cabecera se llamara **exactamente** como `PRG_COL` (`PRENDA`, `COLOR`), asi que «TIPO DE PRENDA» o «COLOR DE TELA» no entraban. Ahora, solo para las columnas que no casaron exacto y nunca para `OF`, vale que la cabecera **contenga** el nombre. Cuidado con eso: en la primera version «CANT. PEDIDO» se colaba como `pe` (Pedido), asi que la segunda pasada salta las columnas ya asignadas. Como el Excel se interpreta al subirlo, esto solo tiene efecto al volver a subir el programa de costura |
| v160 | **Que se complete todo lo que se pueda.** Karina subio el cronograma (la v158 ya lo dejaba entrar), escribio el articulo en Revision de Moldes y se llenaron cliente y articulo, pero no el requerimiento ni la prenda. Dos causas distintas. **El requerimiento** lo trae el plan como «Pedido» y se veia en la ficha, pero `req` no estaba en `PLC_FORM`, la lista de campos que de verdad se escriben: se veia y no se ponia. **La prenda y el color** no estan en el cronograma de corte, pero si en el programa de costura, y el plan trae la OF: `plcDesdePrograma` encadena los dos, busca esa OF con `progBuscar` y rellena por `PLC_DELPRG` (prenda→`prenda`/`tp`, color→`color`, cliente, articulo, pedido→`req`, linea). Solo rellena lo que este **vacio**, asi que nunca pisa lo que escribio la auditora ni lo que ya puso el plan, y la ficha verde anade una linea diciendo que vino del programa. Lo que sigue a mano porque no esta en ninguna de las dos fuentes: responsable del molde, entalle, composicion, tallas y proveedor |
| v159 | **El libro de hojas en todas las auditorias.** Hasta aqui solo Proceso, Corte y Segundas permitian varias hojas abiertas; Karina lo pidio para todas. Se anaden Telas, Avios, Primera Muestra y Moldes a `LIBMODS` con la misma maquinaria. Lo delicado no es el libro sino el arranque: `libReady` ya se habia ejecutado sobre los tres de siempre, asi que el bloque repite para los nuevos el mismo recorrido (leer idb, leer el indice `libro_<mod>`, recuperar `mfp_<id>`) **y migra el borrador suelto `mf_<mod>` a primera hoja**, que es lo que evita que una auditora pierda lo que tenia a medias. Lo propio de cada formato es solo el nombre de la pestana (`LIB_NOM`: Telas y Avios por N° de ingreso o guia, Muestra por O/C, Moldes por requerimiento) y lo que hereda la hoja nueva (`LIB_HER`: cliente y proveedor, o responsable). El nombre se muestra tal como se escribio, sin `title()`, para no convertir PXI476 en Pxi476. `libKey` y `libVacia` son `const` y no se pueden envolver: `libKey` solo mira OF y articulo, asi que en estos formatos avisaria de hojas repetidas que no lo son y ese aviso se quita envolviendo `libBarRender`; `libVacia` no conoce sus campos de cabecera, asi que una hoja con solo la cabecera llena se cierra sin pedir confirmacion (las tablas, fotos y dibujos si la protegen) |
| v158 | **Los programas en su propia pestana, pantalla completa en PC, y el tope que no dejaba subir el cronograma.** Las tarjetas del programa de costura y del plan de corte estaban en Inicio, encima de los procesos; ahora viven en una pestana «Programas» (`v-prog`, solo administradoras, la ultima de `tabsFor`, es decir a la derecha). No se reescribieron: `progsRender` mueve `#prgCard` a la seccion nueva y llama a los render originales con `S.tab` fingido, y un envoltorio impide que se repinten en Inicio. En pantallas de 1100 px o mas, `main.wrap` deja de tener `max-width` y la app usa todo el ancho. **Y lo importante:** Karina subio el cronograma de 57 filas y le salio «no cabe junto al programa de costura (98 681 caracteres, el tope seguro son 45 000)». Ese tope me lo habia inventado yo pensando en el limite de 50 000 de una celda de Google Sheets, pero el programa de costura el solo ya ocupa unos 85 000 y se guarda bien todos los dias, asi que el limite real es otro: ahora `PLC_TOPE` son 160 000. Ademas `plcAdelgaza` quita del guardado las fechas, el semaforo y las observaciones (`PLC_FUERA`), que no llenan ningun campo del formato y son lo que mas ocupa: una fila pasa de 663 a 376 caracteres. Y tras subir se comprueba que el programa de costura no se haya quedado sin OF (`plcProgOk`), avisando que lo vuelva a subir si eso pasara |
| v157 | **El aviso de la subida del plan de corte se perdia.** `plcCardRender` reescribe el `innerHTML` de la tarjeta, y la tarjeta se vuelve a dibujar sola dentro del propio flujo de subida (`progCargar` llama a `progCardRender`, que llama a `plcCardRender`): el `#plcSt` al que apuntaba la funcion quedaba desconectado y todo lo que se escribiera despues era invisible. Karina subio el cronograma y no vio **ningun** mensaje. Ahora el texto vive en `PLC_MSG` y `plcMsg()` lo guarda y lo repinta; `plcCardRender` lo restaura al redibujar. Los mensajes finales (los que no acaban en «…») abren ademas una ventana, para que no se puedan pasar por alto. Se avisa tambien al elegir el archivo, con su nombre y tamano. **El plan se guarda ademas en el equipo** (`ls` clave `af_plan`) antes de subirlo, y `plcFuente()` lo usa si el servidor no devuelve `corte`: asi el plan funciona en el equipo que lo subio y se distingue «no se guardo» de «la funcion esta rota». La tarjeta marca «solo en este equipo» en ese caso |
| v156 | **El plan de corte se sube en Excel o en PDF.** El cronograma de corte sale del sistema en PDF, no en Excel, asi que el mismo boton acepta los dos y `plcSubir` reparte segun la extension. El PDF se lee con pdf.js desde CDN (`pdfjsCargar`, mismo patron que SheetJS): se sacan los textos con su posicion pagina a pagina, se agrupan en renglones por altura y las columnas salen de las **cabeceras, por nombre y no por posicion** (`PLC_PDF_REGLA`, cada campo se usa una vez y las fechas van cayendo en su turno). Hacia falta: el cronograma de noviembre trae 10 columnas (con Observaciones, sin Estatus ni Semaforo) y el de diciembre 12. El nombre original de cada columna se guarda en `corte.lab` y es el que se muestra en la ficha, asi que las etiquetas siempre son las del archivo. Dos detalles que costaron: la frontera entre columnas va **a mitad de camino entre dos cabeceras**, porque el texto va centrado y un cliente largo empieza mas a la izquierda que su propia cabecera; y las celdas de dos renglones dejan una linea **encima** de su fila y otra debajo, asi que cada renglon suelto se asigna a la fila mas cercana (<22 pt) y se unen ordenados de arriba abajo. `PLC_FORM` dice que campos se escriben en el formato (cliente, articulo, material, color, cantidad → `cant` o `lote`); el estatus, las fechas y el semaforo solo se ven en la ficha. Probado contra los cronogramas reales de noviembre (107 filas, 7 paginas) y diciembre (55 filas, 3 paginas) |
| v155 | **Plan de corte**, para Auditoria de Corte y Revision de Moldes, montado igual que el programa de costura: el Excel se lee **en la app** con SheetJS (`plcParse`), no en el servidor. `PLC_COL` lleva los sinonimos de cada columna; la hoja vale si tiene al menos un campo de busqueda (`PLC_LLAVE` = OF, requerimiento, N° de corte, articulo) y una columna que aportar, y la cabecera se busca en las primeras 20 filas. Si no encuentra nada, la subida **dice que cabeceras vio**, para poder ampliar `PLC_COL` sin adivinar. **Se guarda sin tocar el servidor**: va dentro del mismo JSON del programa, bajo la clave `corte`, por `adminGuardarPrograma`; `progSubir` queda envuelto para que subir el programa de costura no borre el plan, y la subida comprueba despues (`progCargar(true)`) que el servidor devolvio la clave, avisando si no. Guarda tambien contra el tope de 45 000 caracteres antes de subir, para no dejar el programa a medias. Al escribir en cualquier campo de busqueda (`input` con 420 ms de espera, o al dibujarse el formato) se busca por ese campo o por todos (`plcBuscar`), sale la ficha `.plcInfo` y se llenan los demas campos. **El programa de costura manda**: lo que haya puesto el (`prgPuesto`) no se pisa; lo escrito a mano si se pisa pero se avisa con los dos valores. `PLC_BUSY` evita que los eventos que dispara al llenar se retroalimenten |
| v154 | **El «Lote auditado» también lo manda el Excel.** En la v152 lo deje sin forzar, porque lo decide la auditora y pisarlo le borraria su numero con solo tocar la OF; Karina decidio que mande el Excel igual que el cliente. Ahora `ponL` pisa siempre `lote` y `cant` con la cantidad de la OF, y cuando pisa un valor que no habia puesto el programa (`_prgCa`) lo anota en `cam`, asi que sale el aviso `prgAvisoCam` nombrando el campo: «Lote auditado decia 80 y ahora dice 500». Para eso los dos avisos (`prgAvisoCam` y `prgAvisoDif`) se pintan ahora **despues** del bloque de cantidades, no antes. Si la auditora audito otra cantidad, la reescribe encima y se queda, porque el programa solo actua al tocar la OF |
| v153 | **Revisar y corregir el cliente de los reportes ya enviados** (solo administradoras). Boton en Reportes, debajo del subtitulo. `pcDice(r)` saca de `progBuscar(r.of)` el cliente que dice el programa, aplicando la regla «MARCA» → `MARCA_DEF`; `pcMal()` devuelve los reportes de `HIS` cuyo `cli` no coincide. El dialogo los lista con fecha, formato, OF, auditora y si tienen V°B°, con casilla por reporte. `pcCorregirUno(r,bien)` corrige por **el mismo camino que «Corregir reporte»**: arma el formulario igual que `abrirMF(mod,rec)`, pone `S.mfEdit`/`S.mfSrc` para que `mfRecord` marque `esCorreccion` y `imgsDe` traiga de Drive las firmas, el V°B° y las fotos, conserva `vb` y `geo` del original, rehace el PDF con `pdfDe` y guarda con `guardarReporte` **con el mismo id**. Las fotos no se reenvian: viajan en `fotosKeep`, igual que en una correccion normal. Auditoria Final va por `editRecord` y otro record, asi que se lista aparte para corregirla a mano. Hace falta porque hasta la v152 el cliente heredado de la hoja anterior se archivaba mal (ver v151) |
| v152 | **El Excel manda: cliente y cantidad.** Decision de Karina sobre la v151: el programa de costura es la fuente de verdad, asi que el **cliente** se pisa siempre (`MANDA={cli:1}` en `progAplicar`), tambien sobre lo escrito a mano; cuando cambia algo que habia, se avisa con `prgAvisoCam` («Cliente decia X y ahora dice Y»). Para los otros cuatro campos (articulo, color, descripcion, linea) sigue la regla de la v151: se refresca lo que puso el programa y lo escrito a mano se respeta con aviso (`prgAvisoDif`). Si el Excel trae la palabra «MARCA» como cliente, se pone `MARCA_DEF` (JOHN HOLDEN), igual que en Segundas desde la v142. **Cantidad:** «Cant. total» (`c.cant`) se pone al dia siempre con `x.ca`, en todos los formatos; «Lote auditado» (`c.lote`) **no**, porque lo decide la auditora: solo se rellena si esta vacio o si lo habia puesto el programa, controlado con `_prgCa = {of, v}`. Antes, ambos se llenaban solo si estaban vacios, asi que al cambiar de OF la cantidad se quedaba en la de la OF anterior |
| v151 | **El cliente se quedaba pegado de la hoja anterior del libro.** `libNueva` copia del sheet anterior `["cli","planta"]` en Proceso (`["cli","prov"]` en Corte) para no reescribirlo cada vez, y `progAplicar` solo rellenaba el campo **si estaba vacio**. Resultado: hoja nueva con el cliente heredado + OF distinta = el reporte se archivaba con el cliente equivocado (visto en vivo: OF 10871, cliente JOHN HOLDEN heredado, cuando el programa decia MINISTERIO DE JUSTICIA Y DERECHOS HUMANOS). Lo mismo al cambiar la OF dentro de la misma hoja. Ahora el formulario recuerda en `_prg = {of, v:{…}}` **que valores puso el programa y para que OF**; al escribir otra OF, lo que puso el programa se reemplaza y lo escrito a mano no se toca: se avisa en rojo con los dos valores (`prgAvisoDif`). `libNueva` hereda tambien `_prg`, que es lo que permite corregir lo heredado. Afecta a los cinco campos del programa: cliente, articulo, color, descripcion y linea, en los formatos de libro y en Auditoria Final |
| v150 | **Arreglo urgente: los formatos salian en blanco (regresion de la v148).** `blankMF` crea `obs:{}` — un **objeto**, no una lista. La v148 metio `(f.obs||[]).reduce(...)` en la rama `obs` de `renderMF`, que sobre un objeto lanza `TypeError: (f.obs || []).reduce is not a function`. Como esa rama esta dentro del bucle que arma `#mfBody`, el error tumbaba **todo** el render: la auditora veia la cabecera, «Firma de supervisor» y «Guardar reporte», y nada mas. Afecto a los seis formatos con seccion `obs` (telas, avios, corte, muestra, proceso, moldes); Segundas no la tiene y Auditoria Final usa `renderObs` aparte, asi que se salvaron. Arreglado con `obsArr(o)`, que normaliza objeto o lista a lista, usado en `renderMF`, en `pagContinuacion` y en `pdfMoldes`. **Por que no lo cazaron las pruebas de la v148:** todas asignaban `f.obs=[...]` a mano antes de renderizar, asi que nunca se probo el estado real de un formulario recien abierto. Desde ahora, probar siempre desde `blankMF(mod)` tal cual |
| v149 | **La hoja propia del PDF de Revision de Moldes.** `paginasDe` no tenia rama para `moldes`, asi que caia en el `else` final (`pdfMuestra`) y el reporte se imprimia con la hoja de Primera Muestra: cabecera equivocada, tablas de Evaluacion y Medidas vacias y ningun hallazgo. Venia de la v136. `pdfMoldes` arma su hoja con los mismos bloques del formulario: `qHead` + titulo, `qInf` con requerimiento / prenda / articulo / cliente / fecha / auditor / responsable, una fila con inicio, fin y `mldReloj(mldDur(f))`, la tabla de 15 hallazgos (N°, tipo, variante, que se encontro), 4 lineas de observaciones, la casilla MOLDE APROBADO / RECHAZADO con el total de hallazgos, y `qSig` con auditor, responsable del molde y V°B° de Jefatura. Se enchufa envolviendo `paginasDe`, y sigue pasando por `pagContinuacion`, asi que del hallazgo 16 en adelante salen en la hoja de continuacion de la v148. `CUPO.moldes` vuelve a su valor real (`hz:15, obs:4`), deshaciendo el parche `hz:0`. **Los moldes ya guardados conservan su PDF malo en Drive**: `bajarPdf` descarga el archivado (`descargarPdf`), no lo rehace. Se corrige al dar V°B° o al corregir el reporte |
| v148 | **Sin tope de filas ni de observaciones.** Las tablas tenian un cupo fijo (`FORMS`: 29 prendas de segunda, 25 rollos, 19 avances, 12 defectos de corte, 18 items, 19+9 de muestra, 15 hallazgos) y al llegar a el desaparecia el boton «Agregar fila»; las observaciones eran un numero fijo de lineas sin boton. Ahora el boton nunca se va: en `renderMF` se quito el `Math.min(max,…)` de las tablas y las observaciones crecen con `f.no`, con un «Agregar observacion»; Auditoria Final, que tiene su propia lista (`renderObs` / `S.form.obs`), lleva el mismo boton. **El PDF no deforma el formato aprobado:** la hoja 1 sigue imprimiendo exactamente las filas del papel, y lo que pase del cupo va a una **HOJA DE CONTINUACION** que `pagContinuacion` arma al final (misma cabecera `qHead`, filas numeradas donde quedo la anterior). Los cupos reales de cada hoja estan en `CUPO`, que **no** se lee de `FORMS` porque algunas hojas imprimen mas lineas de las que el formulario ofrece (Proceso: 7 observaciones impresas contra 5 en pantalla) |
| v148 (hallazgo) | **El PDF de Revision de Moldes sale con la hoja de Primera Muestra.** `paginasDe` no tiene rama para `moldes`, asi que cae en el `else` final (`pdfMuestra`): el reporte se imprime con la cabecera y las tablas de Primera Muestra y **los hallazgos no aparecen**. Viene de la v136. Como parche, `CUPO.moldes.hz` es 0, asi que todos los hallazgos salen en la hoja de continuacion y al menos no se pierden. Falta escribir `pdfMoldes` y enchufarlo en `paginasDe` |
| v147 | **Artículo en Revisión de Moldes.** Faltaba el campo. Se añadió `["art","Artículo"]` a `FORMS.moldes`, entre Prenda y Cliente, con la misma clave `art` que ya usan Corte, Muestra y Proceso. Al ser la cabecera genérica, sale solo en el PDF (`mfRecord` recorre los `campos`), viaja al servidor dentro del reporte y entra en el filtro de Artículo/color/OF de la v139. Moldes no está en `LIBMODS`, así que no toca el nombre de las hojas del libro. Lo que **no** cubre: si la hoja de Moldes del servidor no tiene columna ARTÍCULO, el dato queda en el reporte y en el PDF pero no en esa columna del Excel |
| v146 | **Poder de firmar para auditoras, bien hecho.** La v145 levantaba `S.jef` «solo mientras corría `cargarVBAud`» y lo restauraba en el `finally`. No funciona: la función es `async`, y `renderHome` la llama sin esperarla, así que el resto del render ocurre con el `S.jef` prestado. Resultado comprobado en el sitio publicado: a la auditora con firma se le ocultaba `#procList`, el subtítulo decía «Jefatura de Calidad» y se le abría `bvCard`. Ahora `cargarVBAud` se **reescribe entera** en el bloque v146 —misma lógica, sin el `&& S.jef` en la guarda— y no se toca `S.jef` en ningún momento. `VBA` se comparte entre bloques `<script>` porque un `let` de nivel superior vive en el ámbito léxico global |
| v145 | **Poder de firmar para auditoras (defectuoso, corregido en v146).** `adminFirmante` y el botón «Poder de firmar (V°B°)» existían desde hace versiones, pero `cargarVBAud` exigía `S.firma && S.jef`, así que la tarjeta «Firmas pendientes (V°B°)» solo salía para Jefatura de Calidad y el ajuste no hacía nada en una auditora |
| v145 | **Revisión de Moldes en la pantalla de la PC.** La revisión de moldes se hace sentada en una computadora, no en el celular de planta, y el formulario se estiraba en una sola columna de 1116 px. A partir de 1000 px: las tarjetas van de dos en dos (`grid` con `dense`, y clase `ancha` para cronometro, hallazgos, fotos y firmas), los campos de tres en tres, y los hallazgos como tabla con una linea por hallazgo y el encabezado una sola vez (`.mrow ~ .mrow .fld>span{display:none}`). Solo afecta a Moldes, por `#mfBody[data-mod="moldes"]`, y solo en pantalla ancha. El `display:grid` lleva `!important` porque `#mfBody` trae un `style` en la propia etiqueta. Alto del formulario: de 2087 a 1680 px |
| v145 | **Equipo y accesos cabe en una pantalla.** Cada persona ocupaba una tarjeta enorme con rol, clave, firma, lineas y permisos desplegados. Ahora `eqCompactar` envuelve a `renderTeam`: deja que el render original arme las tarjetas, las guarda en `#eqHold` (oculto) y pinta en su lugar grupos por cargo con una fila por persona. Al tocar una fila, `eqAbrir` **mueve** esa tarjeta (no la clona) a un `.okdlg` que se cuelga **dentro de `#teamList`**, para que sigan funcionando los siete listeners delegados que ya habia (`data-a`, `data-cargo`, `data-linsave`, `data-firm`, `data-pmsave`, `data-delaud`, `data-clv`). Como `main.wrap` tiene `z-index:1` y la barra de arriba 20, mientras la ventana esta abierta se le sube el `z-index` a 70 y se restaura al cerrar. Cierra con «Listo», Escape, tocando fuera o con la flecha de atras (`pushState`), y se cierra sola al cambiar de seccion (`go`). Si la lista se redibuja con la ventana abierta, se vuelve a abrir en la misma persona. Los grupos plegados se recuerdan en `eqCerr` |
| v144 | **La fecha se pone al dia sola.** Se subian reportes con la fecha de dias anteriores. Venia por tres caminos: el `keep` tras guardar (la hoja siguiente heredaba la fecha del reporte enviado), el borrador guardado en el celular y las hojas del libro abiertas varios dias. Los tres pasan por `loadForm` o `renderMF`, asi que `fechaAlDia` lo corrige ahi: si la fecha es anterior a hoy se pone la de hoy, se avisa con un toast (uno cada 5 s, no en cada repintado) y en Proceso se actualiza tambien la hora. **No** se toca al corregir un reporte guardado (`S.editing` / `S.mfEdit`) ni una fecha puesta por delante a proposito |
| v143 | **Donde diga «MARCA», dice JOHN HOLDEN.** La v142 lo arregla al escribir, pero los reportes ya guardados seguian diciendo «MARCA». `marcaFix` los corrige al llegar, enganchado en `call` para `adminReportes`, `misReportes`, `verModulo`, `invReportes` y las listas de supervision, mas `pdfDe` por si el reporte llega por otro camino. Solo cambia el valor exacto «MARCA»: `PIERRE CARDIN` y `MARCA PROPIA` quedan intactos, y una marca vacia sigue vacia (no se inventa dato). El PDF ya archivado en Drive se rehace al corregir el reporte o al darle el V°B° |
| v142 | **La marca ya viene puesta: JOHN HOLDEN.** En Segundas la marca se tecleaba a mano y llego a imprimirse la palabra «MARCA» en un reporte. Ahora `autoFila` la pone sola en cuanto la fila tiene algun otro dato, y solo si esta vacia: nunca pisa una marca escrita ni llena filas vacias. El campo lleva `list="dlMarca"` para elegir otra. Solo afecta a Segundas |
| v141 | **Menos idas al servidor, que es lo que hacia esperar.** Medido: cada ida y vuelta al servidor cuesta de 1,4 a 2,7 s aunque no haga nada, mientras que armar una hoja del PDF en el telefono toma 0,2 s. Tu firma se guarda en memoria media hora (no en el telefono: es una firma), asi que se pide una vez y no en cada reporte; tras un V°B° ya no se llama a `cargarHist`, se repinta y basta (si se firmaron varios seguidos si recarga); y el mismo PDF no se vuelve a pedir. La administradora abre el PDF directo desde Drive con `r.pdfId` |
| v140 | **Preparado el aviso con la app cerrada, y el boton de avisos ya no desaparece.** El boton se ocultaba si el permiso no era `default`, asi que a quien toco «Bloquear» le desaparecia para siempre; ahora sigue visible y explica como desbloquearlo, con una nota debajo que dice en que estado esta ese telefono. Ademas cada telefono se apunta a Web Push (`pushManager.subscribe`) y manda su direccion al servidor con `guardarPush`. **Falta el lado del servidor**: ver la seccion «Avisos con la app cerrada» |
| v139 | **Las pestañas de formato ya no se esconden, y filtro por artículo, color, OF, proveedor y marca con el total de lo filtrado.** Antes, en Reportes, una pestaña cuyo contador llegaba a cero se ocultaba (`hiOrden`, regla `/\(0\)$/`), así que al filtrar desaparecían Segundas, Proceso o Auditoría Final y no había cómo volver a ellas; ahora se quedan a la vista apagadas (clase `.cero`) si ese formato tiene reportes, y la lista explica que ninguno coincide. Debajo de «Filtros» hay cinco campos encadenados (la OF es `input` con `datalist`: se escribe entera o en parte —coincidencia por «contiene»— o se elige de la lista; los otros cuatro son `select`) que leen tanto la cabecera (`f.c`) como las líneas de las tablas (`f.t`), y encima de la lista una tarjeta con el total de lo filtrado: reportes, prendas de segunda, prendas auditadas, prendas cortadas, prendas en proceso, metros de tela y avíos. Las cantidades suman solo las líneas que coinciden. Entra por `hfAplicar`, así que pestañas, subtítulo y lista cuentan igual |
| v138 | **Elegir la carpeta ya no te echa atrás.** Al elegir «Carpeta de guardado» salía un aviso de Chrome: «no puede abrir esta carpeta porque contiene archivos del sistema». No es un fallo de la app: el navegador no deja a ninguna página entrar en la raíz de un disco, en Windows, Archivos de programa, AppData ni en la carpeta del perfil (`C:\Users\<usuario>`), y ese aviso lo pinta el propio cuadro del navegador, al que la app no tiene acceso. Tres medidas: `showDirectoryPicker` y `showOpenFilePicker` se envuelven para pasar `startIn:"documents"`, así el cuadro abre en una carpeta permitida (con `id`, el navegador recuerda la última y `startIn` deja de estorbar); una nota bajo cada botón dice qué carpetas no sirven, **antes** de intentarlo; y el `catch` de los dos selectores pasa por `carpetaAviso()`, que distingue cerrar el cuadro (calla), rechazo del navegador (`SecurityError` / `NotAllowedError`: explica cuáles valen) y cualquier otro fallo (lo nombra) |
| v137 | **El Tablero toma lo que faltaba de los tableros de escritorio** (`Tablero_Auditoria_Samitex`, `_Telas`, `_Segundas`, `_Segundas_vs_Auditoria`, `_TR_Bulk`, en `Desktop\INFORME\DASH`). Tres cosas, no más: los gráficos en rejilla de dos columnas desde 760 px (en el celular siguen de uno en uno); el detalle con pestañas **Rechazadas · Aprobadas · Todas** y la celda de estado en rojo; y **⬇ PDF**, que captura `#v-dash` con html2canvas y lo pagina en A4 con cabecera (título, periodo y los filtros puestos escritos). Lo demás de aquellos tableros ya estaba en la app y no se duplicó: KPIs, lectura rápida, el valor sobre cada barra (`vl:`), el rojo al pasar el umbral y tocar una barra para filtrar. **El 3D se dejó fuera a propósito**: three.js pesa y la app se descarga entera en cada teléfono. Dos detalles de implementación que conviene no deshacer: las pestañas trabajan sobre la tabla ya pintada con un `MutationObserver`, porque las funciones `dx*` viven dentro de un bloque cerrado y no se pueden envolver desde fuera; y la captura limpia la copia en `onclone` en vez de ocultar con CSS, porque `color-mix()` se computa como `color(srgb …)` y html2canvas no sabe leerlo — ocultar no basta, hay que quitar los elementos |
| v136 | **Formato nuevo: Revisión de Moldes**, traído del submódulo 5.1 «Calidad de Moldes» del SIG SAMITEX (Flask + Postgres, red interna), que no llega al celular. Se replica sobre el formulario genérico: `MODULOS.moldes` + `FORMS.moldes` (campos, tabla de hallazgos, resultado, fotos, observaciones, firmas). Se conservan las reglas del proceso: solo Aprobado o Rechazado; un Rechazado exige al menos un hallazgo; un Aprobado no lleva ninguno; cada hallazgo necesita tipo y descripción; la revisión se inicia con la foto de las piezas y se finaliza, y el tiempo queda en el reporte. Cambios respecto al original, a propósito: el tiempo lo marca el reloj del celular (en planta puede no haber señal), y no hay anulación ni ✓ «corregido», porque aquí un reporte enviado no se edita. Los tipos de defecto son una ayuda con autocompletado, no una lista cerrada. **El servidor tiene que aceptar `mod:"moldes"` y darle su pestaña**, igual que a los otros siete; si no, el guardado devolverá el mensaje del servidor |
| v135 | **La administradora elige a quién le suena la alerta**, persona por persona. En Equipo, bajo los roles de cada una: «Avisarle en el teléfono cuando tenga reportes pendientes» (Sí / No), que se guarda al elegir. Viaja como la clave `aviso` dentro de los permisos de esa persona (hoja AUDITORES, columna PERMISOS), por el mismo canal `adminPermisos` que los roles por formato; **el servidor debe conservar esa clave como conserva las demás**, y si no lo hace la pantalla lo dice en vez de fingir que guardó. Va fuera del grupo «Rol por formato» a propósito, porque «Aplicar a todos los formatos» escribe en todos los `[data-pm]` de la tarjeta. Sin ajuste puesto se avisa: nadie se queda sin enterarse por algo que nunca se tocó. Lo respetan tanto la alerta del supervisor (v125) como la de quien aprueba (v134), a través de `avisoOn()` |
| v134 | **La alerta de pendientes también para quien aprueba**. La v125 solo se encendía con `S.sup && !S.admin`, así que administradora, Jefatura de Calidad, Jefatura de Planta y Gerencia de Producción nunca recibían aviso de lo suyo. Misma mecánica (banner, sonido, vibración, notificación) con la lista de cada rol: `adminVBPend` «por aprobar», `audFirmasPend` «por aprobar», `jpPendientes` «por firmar», `gpPendientes` «por validar». El bloque se inhibe para el supervisor, de quien sigue encargándose la v125, para no avisar dos veces. El botón «Activar avisos en este teléfono» aparece ahora en la tarjeta de cada rol. El aviso con la app cerrada sigue necesitando el servidor push |
| v133 | **La tabla «Datos» tambien en Auditoria Final**: la v130 se la habia dejado solo a Telas, Avios y Segundas. La tarjeta salio de `#dxBox` a `#dxTblCard`, que cuelga de `#v-dash` y no se esconde nunca, y se llena desde `dxCargarTabla()` para los cuatro formatos (`hojas.FINAL` para Auditoria Final). Tambien se llena al ENTRAR al Tablero, no solo al pulsar la pestana. Al cambiar de formato se limpia la busqueda. |
| v132 | **Arreglo de la v129**: en Auditoria Final no aparecia la lista de auditoras (en los demas formatos si). Enganchar `loadForm()` no bastaba: al restaurar la sesion guardada, `loadForm()` corre **antes** de que `S.admin` pase a true, el enganche se salia sin montar nada y despues nadie volvia a llamarlo. Ahora tambien se monta al abrir la vista (`go("form")`). |
| v131 | Detalle del tablero: con un mes al 100 % de rechazo la etiqueta de la barra quedaba cortada (`layout.padding.top`). |
| v130 | **El Excel dentro del portal**: el Tablero tiene un selector de formato (Auditoria Final, Telas, Avios, Segundas). Cada formato muestra KPIs, % de rechazo por mes, defectos mas repetidos y rechazo por proveedor o procedencia, y debajo la hoja DATA tal cual (mismas columnas, mismo orden) con buscador. Los datos salen de `adminExcelHojas`, la misma llamada que usa «Completar mi Excel», y se calculan en el navegador: **no hace falta tocar `Codigo.gs`**. Auditoria Final se queda igual que antes. |
| v129 | **Carga de auditorias en papel**: cuando entra la administradora, el campo «Auditor» deja de ser texto libre y pasa a ser una lista con las auditoras registradas (`adminAuditores`), en Auditoria Final y en los seis formatos. Se mantiene «Otra (escribir)» para alguien ya no registrado. El `<input>` original no se reemplaza, se oculta, porque `loadForm()` sigue escribiendo en `$("fAud").value`. El reporte viaja con `origen` (`app`/`papel`) y `digitadoPor`; **el servidor todavia no guarda esas columnas** (falta en `Codigo.gs`). Para las auditoras no cambia nada: el campo sigue de solo lectura con su propio nombre. |
| v128 | **Foto con la app de cámara del celular**: se quitó `capture="environment"` de `#fFoto` y `#mfFoto`, así el celular ofrece «Cámara / Galería / Archivos» (las auditoras pedían usar su cámara, la del navegador no tiene zoom ni flash). `#asisFoto` conserva `capture="user"` a propósito: forzar la cámara frontal es el control del selfie de asistencia. `shrink()` sigue bajando el lado mayor a 1024 px y ahora baja la calidad por pasos (.72 → .42) hasta que la foto no pase de ~220 KB. Medido: una foto de 12 MP de ruido puro (11,7 MB, peor caso imposible) queda en 205 KB; una foto normal, en ~14 KB. |
| v127 | **Seguridad de sesión**: al cerrar sesión de administradora se limpia el estado en memoria (antes la siguiente auditora veía el panel de administración sin recargar) y se retira el aviso «Novedades». Origen: pruebas de `PRUEBAS-APP` (BUG-001, BUG-002 y BUG-004); además el resumen de faltantes se anuncia a lectores de pantalla y cada campo marcado queda enlazado a su mensaje. |
| v126 | **Formularios**: lo que falta al guardar se marca en rojo en su propio campo con su mensaje (todo junto, firma incluida) y la pantalla sube al primero (Auditoría Final y los demás formatos); el botón de firma dice «Guardar mi firma»; «Salir de mi cuenta» sale del final de Auditoría Final y queda solo en Inicio. Origen: `PROPUESTA-UX-UI.md` (F1, F2, F3, F5). |
| v125 | **Auditoría Final**: casilla «Revisión al 100 %» (la muestra pasa a ser el lote, sale en el PDF y en las tarjetas; campo `r100` del registro; no sustituye las observaciones). **Enviar a firma**: si la línea tiene supervisores asignados, viene preseleccionado «Cualquier supervisor de la línea» (Auditoría Final y Proceso; `supTocado` respeta «No enviar a firma»). **Supervisores**: banner rojo, sonido, vibración y notificación local cuando llegan reportes por firmar (revisa cada minuto); `sw.js` ya maneja `push` y `notificationclick`. El aviso con la app cerrada y el envío a varios destinatarios requieren cambios en `Código.gs` (ver `PLAN-ALERTAS-PUSH.md`) |
| v124 | **Almacén**: el cambio de rol a Almacén o Invitado se aplica al abrir la app (sin asistencia y solo sus clientes); un almacén puede ver varios clientes (Global Sourcing ve GLOBAL SOURCING y DONATELLI). Publicado en `main`. |
| v123 | **Almacén e Invitados sin asistencia**: no ven la tarjeta para marcar y no salen en Asistencia ni en Horarios de ingreso. Publicado en `main`. |
| v122 | **Segundas**: al escribir la O/C 10822 se autollenan marca GLOBAL SOURCING y color NEGRO y se elige artículo (3TNVD001 lote 92 / 3TNVD002 lote 307), con la cantidad total. Publicado en `main`. |
| v121 | «Completar mi Excel»: si el servidor aún no tiene reportes del formato (hoy **Telas** y **Avíos** en producción) muestra «Todavía no hay reportes…» en lugar de «El libro ya está completo» |
| v120 | «Completar mi Excel» comprueba que el servidor entregue las columnas de la clave del formato; si faltan (hoy **Segundas**: faltan OF, NOMBRE DEFECTO y SEGUNDA — el servidor trae una fila por talla con columnas COSTURA/TELAS/MANCHA…, el libro una fila por defecto) avisa y no escribe nada. Auditoría Final sí coincide con el servidor |
| v119 | «Completar mi Excel»: al cambiar el formato (o con «Elegir otro libro») vuelve el botón «Elegir Excel»; antes quedaba oculto tras un resultado |
| v118 | **Cada sección de la administradora tiene su propio link**: `?admin#/inicio`, `#/tablero`, `#/reportes`, `#/asistencia`, `#/tiempos` (solo la principal) y `#/equipo`. Atrás/adelante, recargar y cambiar el `#` a mano llevan a la sección (el manejador de «Atrás» llama a `rutaManual()`). Además `…/admin` y `…/admin/tablero` redirigen a `?admin#/tablero` (script al inicio del `<head>` y `404.html` para GitHub Pages). Con la sesión cerrada la sección pedida se abre al ingresar (previsto en el código; **sin probar** todavía). El simulador sirve `/admin/<sección>` |
| v117 | «Completar mi Excel» soporta **Auditoría Final** (libro `PLANTA Y SERVICIOS EXTERNOS`, hoja `DATA`, `Tabla2`). Ese libro trae filas en blanco ya preparadas al final de la tabla: se escribe primero en ellas y solo se agrega debajo si no alcanzan (config `filaReal` del formato). Lo mismo en **Segundas** (1 172 filas en blanco entre la 4163 y la 5334, con solo AÑO y fórmulas) y **Telas** (de la ~1050 a la ~4373); antes los reportes nuevos caían debajo de esas filas vacías y «Ya estaban» las contaba como datos. Compara por clave natural (fecha, OF, artículo, color, N° de auditoría, lote) porque no tiene «ID APP». Las celdas vacías nuevas conservan el formato de la fila modelo. Probado en simulador con Excel real; la clave está por confirmar con Calidad |
| v116 | Carpeta de guardado (showDirectoryPicker): los Excel completados se guardan sin ventana de «Guardar como» (solo Chrome/Edge de PC). Nunca sobrescribe: si el nombre existe guarda «(2)». Los rangos de formato condicional que terminan en la última fila de datos crecen con la tabla; los que llegan al final de la columna (1048576) no se tocan. Probado en simulador con Excel real (Segundas, Telas, Avíos): el libro abre sin reparar, conserva tablas dinámicas, gráficos y segmentadores, y al volver a procesar el resultado informa «el libro ya está completo». **Pendiente:** Corte y Primera Muestra (no tienen libro); probar «Elegir carpeta» en Chrome real; confirmar con artículos reales las columnas de fórmula (en el simulador dan `#N/D`/`#¡REF!` igual que el libro original). Detalle en `PLAN-EXCEL-COMPLETAR.md` (carpeta 13. CALIDAD) |

---

## 7. Cómo publicar un cambio

**App (cliente):**
1. Editar `index.html` (subir `APP_VER` y agregar la entrada en `NOVEDADES`).
2. Editar `sw.js`: misma versión en `const VERSION = 'cs-vNN'`.
3. Commit en `main`. GitHub Pages publica en 1–2 minutos y la app de cada equipo se actualiza sola.

**Servidor:**
1. Editar `Código.gs` en script.google.com y guardar.
2. Implementar → Administrar las implementaciones → editar → **Nueva versión** → Implementar. Sin esto los cambios no llegan a la app.
3. Toda función nueva que la app llame debe agregarse a la lista `API`.

---

## 8. Reglas que no se deben romper

- No escribir sobre archivos Excel de las usuarias (el incidente de v95 dejó archivos en 0 KB).
- No guardar PIN, contraseñas ni códigos en documentos ni en el repositorio.
- No compartir el link ni el código de administradoras.
- El modo prueba no debe enviar nada real.
- Una firma guardada solo la usa su dueña.
- Listas y opciones como desplegables.
- Cada versión nueva actualiza `APP_VER`, `NOVEDADES` y `sw.js`.

---

## 9. Pendientes sugeridos

- Separar `index.html` en un archivo por módulo (requiere plan y pruebas, la app está en uso diario).
- Rediseñar la sincronización con Excel sin reescribir archivos de las usuarias.
- Evaluar si el repositorio debe ser privado (ojo: GitHub Pages gratuito no publica repos privados).

---

## Avisos con la app cerrada: qué falta (desde v140)

Hoy la alerta llega **solo con la app abierta**: la propia app pregunta al servidor cada 60 s
y entonces muestra banner, pitido, vibración y notificación del sistema. Para que llegue con
la app cerrada —como un WhatsApp— hace falta que alguien **empuje** el aviso al teléfono.

Lo que ya está hecho (no hay que tocar la app):

- El teléfono pide el permiso y **se apunta** con `pushManager.subscribe` (`v140`).
- Manda su dirección al servidor llamando a **`guardarPush(token, json)`**.
- El `sw.js` ya recibe el aviso: el evento `push` muestra la notificación.
- Si el permiso ya estaba dado, el teléfono se apunta solo a los 4 segundos de abrir la app.

### 1. La clave pública, en `config.js`

```js
window.AF_VAPID = "<clave pública VAPID, en base64url>";
```

Es pública por diseño y puede ir en el repositorio. **La clave privada no**: se queda donde
se monte el envío. Mientras `AF_VAPID` no exista, nada falla: la app sigue avisando con la
app abierta y la nota bajo el botón lo dice.

### 2. `guardarPush` en `Código.gs`

Recibe el token de sesión y un JSON con la dirección del teléfono, y lo guarda junto a la
persona (una fila por teléfono: alguien puede tener celular y computadora).

```json
{ "endpoint": "https://fcm.googleapis.com/fcm/send/…",
  "p256dh": "…", "auth": "…",
  "ver": "cs-v140", "equipo": "…", "fecha": "2026-12-10T22:37:20.586Z" }
```

Debe responder `{ok:true}`. Si responde otra cosa, la app lo reintenta la próxima vez y la
nota bajo el botón avisa que el servidor todavía no la guarda.

### 3. Quién envía

Al guardar un reporte que deja a alguien con pendientes, hay que enviarle un Web Push a cada
dirección suya. Dos caminos:

- **Firebase Cloud Messaging**: Apps Script puede llamar a la API de FCM con una cuenta de
  servicio (firma RS256, que sí sabe hacer con `Utilities.computeRsaSha256Signature`).
- **Web Push directo (RFC 8291)**: necesita firmar el JWT de VAPID con **ES256**
  (ECDSA P-256), que las utilidades de Apps Script **no** traen. Haría falta una pieza
  intermedia (por ejemplo un Cloudflare Worker) o una implementación propia.

El cuerpo que entiende `sw.js` es: `{titulo, texto, tag}`. Si el aviso llega sin datos,
igual muestra el texto por defecto.

### Lo que no se puede resolver así

- **iPhone**: solo recibe avisos si la app está **instalada en la pantalla de inicio**
  (iOS 16.4 en adelante). En Safari con la pestaña suelta, no.
- Si la persona bloqueó los avisos, ningún servidor los hace llegar: tiene que
  desbloquearlos en los ajustes. Desde v140 el botón le dice cómo.
