-- =====================================================================
--  REVISIÓN DE MOLDES  ·  SA-AC-PR-09.01
--  Base de datos para guardar los reportes del formato Revisión de Moldes
--  de la app Calidad Samitex.
--
--  Motor: PostgreSQL 12 o superior.
--  Se eligió Postgres porque es el que ya usa el SIG SAMITEX (Flask +
--  Postgres, red interna), de donde salió el submódulo 5.1 «Calidad de
--  Moldes» que este formato replica. Así los reportes del celular caen
--  en el mismo motor que el resto del sistema.
--
--  Qué hace este script: crea el esquema, las tablas, el catálogo de
--  tipos de defecto, las reglas del proceso y dos vistas para el tablero.
--  Se puede correr dos veces sin romper nada (todo es IF NOT EXISTS).
--  No borra nada. No toca ninguna otra tabla del SIG.
--
--  Lo que NO hace: no sube los reportes. Eso es el paso siguiente, y hay
--  que decidir si los manda la app, el servidor de Apps Script o una
--  carga desde la hoja de cálculo.
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS calidad;

-- ---------------------------------------------------------------------
-- 1. Catálogo de tipos de defecto
--    OJO: es una ayuda, no una lista cerrada. En la app la auditora puede
--    escribir cualquier otro tipo, así que la tabla de hallazgos NO tiene
--    clave foránea contra este catálogo: solo sirve para el autocompletado
--    y para agrupar en el tablero. Los siete primeros son los que trajo el
--    módulo desde el SIG.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS calidad.tipo_defecto_molde (
  tipo        text PRIMARY KEY,
  activo      boolean NOT NULL DEFAULT true,
  creado_en   timestamptz NOT NULL DEFAULT now()
);

INSERT INTO calidad.tipo_defecto_molde (tipo) VALUES
  ('Piquetes'),
  ('Entretela'),
  ('Mal escalado'),
  ('Medidas fuera de tolerancia'),
  ('Pieza faltante'),
  ('Adaptación de variante'),
  ('Forro / basta')
ON CONFLICT (tipo) DO NOTHING;

-- ---------------------------------------------------------------------
-- 2. Cabecera del reporte
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS calidad.revision_molde (
  -- id tal cual lo genera la app, para poder cruzarlo con el PDF del Drive
  id                  text PRIMARY KEY,

  -- datos de la revisión (los campos del formulario, en el mismo orden)
  requerimiento       text,
  prenda              text,
  articulo            text,
  cliente             text,
  responsable_molde   text,
  fecha               date        NOT NULL,
  auditor             text        NOT NULL,
  auditor_dni         text,

  -- el cronómetro. Son horas del reloj del celular: en planta puede no
  -- haber señal, así que no se puede confiar en la hora del servidor.
  inicio              timestamptz,
  fin                 timestamptz,
  duracion_segundos   integer GENERATED ALWAYS AS (
                        CASE WHEN inicio IS NOT NULL AND fin IS NOT NULL AND fin > inicio
                             THEN EXTRACT(EPOCH FROM (fin - inicio))::integer
                        END) STORED,

  -- resultado: solo estos dos, como en el proceso
  resultado           text        NOT NULL,

  -- las cuatro líneas de observaciones del formato
  observaciones       text[]      NOT NULL DEFAULT '{}',

  -- V°B° de la jefatura, que en la app se da aparte y después
  vb_en               timestamptz,
  vb_dni              text,
  vb_nombre           text,

  -- de qué formato salió, para cuando cambie la versión del documento
  codigo_formato      text        NOT NULL DEFAULT 'SA-AC-PR-09.01',
  version_formato     text        NOT NULL DEFAULT 'V.01',

  -- trazabilidad de la fila, no del reporte
  origen              text        NOT NULL DEFAULT 'app',
  creado_en           timestamptz NOT NULL DEFAULT now(),
  actualizado_en      timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT revision_molde_resultado_ck
    CHECK (resultado IN ('APROBADO','RECHAZADO')),
  CONSTRAINT revision_molde_tiempo_ck
    CHECK (inicio IS NULL OR fin IS NULL OR fin > inicio),
  CONSTRAINT revision_molde_obs_ck
    CHECK (array_length(observaciones, 1) IS NULL OR array_length(observaciones, 1) <= 4),
  CONSTRAINT revision_molde_origen_ck
    CHECK (origen IN ('app','sig','carga'))
);

COMMENT ON TABLE  calidad.revision_molde IS
  'Cabecera del reporte SA-AC-PR-09.01, Revisión de Moldes.';
COMMENT ON COLUMN calidad.revision_molde.inicio IS
  'Hora del reloj del celular de la auditora, no del servidor.';
COMMENT ON COLUMN calidad.revision_molde.vb_en IS
  'Cuándo dio el V°B° la jefatura. Vacío mientras no lo haya dado.';

-- ---------------------------------------------------------------------
-- 3. Hallazgos  (la tabla del formato: hasta 15 filas por reporte)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS calidad.revision_molde_hallazgo (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  revision_id   text    NOT NULL
                  REFERENCES calidad.revision_molde(id) ON DELETE CASCADE,
  nro           smallint NOT NULL,
  tipo          text    NOT NULL,
  variante      text,
  descripcion   text    NOT NULL,

  CONSTRAINT hallazgo_nro_ck    CHECK (nro BETWEEN 1 AND 15),
  CONSTRAINT hallazgo_tipo_ck   CHECK (btrim(tipo) <> ''),
  CONSTRAINT hallazgo_desc_ck   CHECK (btrim(descripcion) <> ''),
  CONSTRAINT hallazgo_unico     UNIQUE (revision_id, nro)
);

COMMENT ON COLUMN calidad.revision_molde_hallazgo.tipo IS
  'Sin clave foránea a propósito: la auditora puede escribir un tipo que no esté en el catálogo.';

-- ---------------------------------------------------------------------
-- 4. Fotos  (hasta 8: las piezas del molde y los hallazgos)
--    Se guarda el id del archivo en Drive, no la imagen.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS calidad.revision_molde_foto (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  revision_id   text    NOT NULL
                  REFERENCES calidad.revision_molde(id) ON DELETE CASCADE,
  orden         smallint NOT NULL,
  drive_id      text    NOT NULL,

  CONSTRAINT foto_orden_ck CHECK (orden BETWEEN 1 AND 8),
  CONSTRAINT foto_unica    UNIQUE (revision_id, orden)
);

-- ---------------------------------------------------------------------
-- 5. Las reglas del proceso
--    Son las mismas que valida la app, repetidas aquí para que la base no
--    acepte un reporte incoherente aunque entre por otra vía.
--      · un RECHAZADO necesita al menos un hallazgo
--      · un APROBADO no lleva ninguno
--    Va como trigger y no como CHECK porque mira dos tablas a la vez.
--    Se dispara al final de la transacción (CONSTRAINT TRIGGER DEFERRABLE),
--    así la cabecera se puede insertar antes que sus hallazgos.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION calidad.revision_molde_coherente()
RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_id text;
  v_res text;
  v_n integer;
BEGIN
  v_id := COALESCE(NEW.revision_id, NEW.id);

  SELECT resultado INTO v_res
    FROM calidad.revision_molde WHERE id = v_id;
  IF v_res IS NULL THEN          -- la cabecera se borró en la misma transacción
    RETURN NULL;
  END IF;

  SELECT count(*) INTO v_n
    FROM calidad.revision_molde_hallazgo WHERE revision_id = v_id;

  IF v_res = 'RECHAZADO' AND v_n = 0 THEN
    RAISE EXCEPTION
      'El reporte % está RECHAZADO y no tiene ningún hallazgo. Un molde rechazado necesita al menos uno.', v_id;
  END IF;

  IF v_res = 'APROBADO' AND v_n > 0 THEN
    RAISE EXCEPTION
      'El reporte % está APROBADO pero tiene % hallazgo(s). Un molde aprobado no lleva ninguno.', v_id, v_n;
  END IF;

  RETURN NULL;
END $$;

DROP TRIGGER IF EXISTS revision_molde_coherente_cab ON calidad.revision_molde;
CREATE CONSTRAINT TRIGGER revision_molde_coherente_cab
  AFTER INSERT OR UPDATE ON calidad.revision_molde
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW EXECUTE FUNCTION calidad.revision_molde_coherente();

DROP TRIGGER IF EXISTS revision_molde_coherente_hz ON calidad.revision_molde_hallazgo;
CREATE CONSTRAINT TRIGGER revision_molde_coherente_hz
  AFTER INSERT OR UPDATE OR DELETE ON calidad.revision_molde_hallazgo
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW EXECUTE FUNCTION calidad.revision_molde_coherente();

-- actualizado_en, al vuelo
CREATE OR REPLACE FUNCTION calidad.toca_actualizado_en()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.actualizado_en := now();
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS revision_molde_touch ON calidad.revision_molde;
CREATE TRIGGER revision_molde_touch
  BEFORE UPDATE ON calidad.revision_molde
  FOR EACH ROW EXECUTE FUNCTION calidad.toca_actualizado_en();

-- ---------------------------------------------------------------------
-- 6. Índices para lo que de verdad se consulta
-- ---------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS revision_molde_fecha_ix
  ON calidad.revision_molde (fecha DESC);
CREATE INDEX IF NOT EXISTS revision_molde_auditor_ix
  ON calidad.revision_molde (auditor, fecha DESC);
CREATE INDEX IF NOT EXISTS revision_molde_cliente_ix
  ON calidad.revision_molde (cliente, fecha DESC);
CREATE INDEX IF NOT EXISTS revision_molde_sin_vb_ix
  ON calidad.revision_molde (fecha DESC) WHERE vb_en IS NULL;
CREATE INDEX IF NOT EXISTS hallazgo_tipo_ix
  ON calidad.revision_molde_hallazgo (tipo);

-- ---------------------------------------------------------------------
-- 7. Vistas para el tablero
-- ---------------------------------------------------------------------

-- 7.1  Una fila por reporte, con lo que se mira de un vistazo
CREATE OR REPLACE VIEW calidad.v_revision_molde AS
SELECT r.id,
       r.fecha,
       r.cliente,
       r.requerimiento,
       r.prenda,
       r.articulo,
       r.auditor,
       r.responsable_molde,
       r.resultado,
       r.duracion_segundos,
       round(r.duracion_segundos / 60.0, 1) AS minutos,
       (SELECT count(*) FROM calidad.revision_molde_hallazgo h
         WHERE h.revision_id = r.id)        AS hallazgos,
       (r.vb_en IS NOT NULL)                AS tiene_vb,
       r.vb_nombre
  FROM calidad.revision_molde r;

-- 7.2  Qué defecto aparece más, que es la pregunta de siempre
CREATE OR REPLACE VIEW calidad.v_defecto_molde_frecuencia AS
SELECT h.tipo,
       count(*)                                  AS veces,
       count(DISTINCT h.revision_id)             AS reportes,
       min(r.fecha)                              AS desde,
       max(r.fecha)                              AS hasta
  FROM calidad.revision_molde_hallazgo h
  JOIN calidad.revision_molde r ON r.id = h.revision_id
 GROUP BY h.tipo
 ORDER BY veces DESC;

-- =====================================================================
--  Ejemplo de cómo entra un reporte. Los dos INSERT van en la MISMA
--  transacción: el trigger comprueba al hacer COMMIT, no antes.
-- =====================================================================
-- BEGIN;
-- INSERT INTO calidad.revision_molde
--   (id, requerimiento, prenda, articulo, cliente, responsable_molde,
--    fecha, auditor, inicio, fin, resultado, observaciones)
-- VALUES
--   ('R-0001','REQ.050-2026','PP-SXI375 SACO CAB.II','SXI375','SAT',
--    'JOSE LUIS ROMERO','2026-12-14','JAZMIN CUELLO VARGAS',
--    '2026-12-14 17:24-05','2026-12-14 18:06-05','RECHAZADO',
--    ARRAY['Se devuelve a patronaje.']);
--
-- INSERT INTO calidad.revision_molde_hallazgo (revision_id, nro, tipo, variante, descripcion)
-- VALUES ('R-0001',1,'Adaptación de variante','SAC020','PECHO +4CM'),
--        ('R-0001',2,'Mal escalado','SAC022','LARGO DE MANGA +1.5CM Y LE DIO -1.5CM');
-- COMMIT;
