-- =========================================================
-- Sistema de emision de licencias en Guatemala
-- Script DDL - Oracle (compatible con SQL Developer Data Modeler)
-- =========================================================

-- Limpieza previa (opcional, útil si vuelves a correr el script)
-- DROP TABLE PAGO CASCADE CONSTRAINTS;
-- DROP TABLE RENOVACION CASCADE CONSTRAINTS;
-- DROP TABLE CARTA_PADRE_TUTOR CASCADE CONSTRAINTS;
-- DROP TABLE EXAMEN_LICENCIA CASCADE CONSTRAINTS;
-- DROP TABLE LICENCIA CASCADE CONSTRAINTS;
-- DROP TABLE TARIFA_RENOVACION CASCADE CONSTRAINTS;
-- DROP TABLE TIPO_EXAMEN CASCADE CONSTRAINTS;
-- DROP TABLE TIPO_LICENCIA CASCADE CONSTRAINTS;
-- DROP TABLE PERSONA CASCADE CONSTRAINTS;

-- =========================================================
-- 1. Tablas catalogo / sin dependencias
-- =========================================================

CREATE TABLE PERSONA (
    persona_id          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    primer_nombre       VARCHAR2(50)  NOT NULL,
    segundo_nombre      VARCHAR2(50),
    primer_apellido     VARCHAR2(50)  NOT NULL,
    segundo_apellido    VARCHAR2(50),
    fecha_nacimiento    DATE          NOT NULL,
    dpi                 VARCHAR2(13)  NOT NULL,
    direccion           VARCHAR2(150),
    telefono            VARCHAR2(15),
    CONSTRAINT uq_persona_dpi UNIQUE (dpi)
);

CREATE TABLE TIPO_LICENCIA (
    tipo_licencia_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo              VARCHAR2(2)   NOT NULL,   -- A, B, C, M
    descripcion         VARCHAR2(100) NOT NULL,
    edad_minima         NUMBER(2)     NOT NULL,
    CONSTRAINT uq_tipo_licencia_codigo UNIQUE (codigo)
);

CREATE TABLE TIPO_EXAMEN (
    tipo_examen_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre              VARCHAR2(30)  NOT NULL,   -- Teorico, Practico, Vista
    CONSTRAINT uq_tipo_examen_nombre UNIQUE (nombre)
);

CREATE TABLE TARIFA_RENOVACION (
    anios               NUMBER(1)     PRIMARY KEY,
    monto               NUMBER(8,2)   NOT NULL,
    CONSTRAINT ck_tarifa_anios CHECK (anios BETWEEN 1 AND 5)
);

-- =========================================================
-- 2. Tablas con dependencias
-- =========================================================

CREATE TABLE LICENCIA (
    licencia_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    persona_id          NUMBER        NOT NULL,
    tipo_licencia_id    NUMBER        NOT NULL,
    fecha_emision       DATE          NOT NULL,
    fecha_vencimiento   DATE          NOT NULL,
    estado              VARCHAR2(15)  DEFAULT 'VIGENTE' NOT NULL,
    CONSTRAINT ck_licencia_estado CHECK (estado IN ('VIGENTE','VENCIDA','SUSPENDIDA')),
    CONSTRAINT fk_licencia_persona FOREIGN KEY (persona_id)
        REFERENCES PERSONA (persona_id),
    CONSTRAINT fk_licencia_tipo FOREIGN KEY (tipo_licencia_id)
        REFERENCES TIPO_LICENCIA (tipo_licencia_id)
);

CREATE TABLE EXAMEN_LICENCIA (
    examen_licencia_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    licencia_id         NUMBER        NOT NULL,
    tipo_examen_id      NUMBER        NOT NULL,
    fecha_examen        DATE          NOT NULL,
    resultado           VARCHAR2(10)  NOT NULL,
    CONSTRAINT ck_examen_resultado CHECK (resultado IN ('APROBADO','REPROBADO')),
    CONSTRAINT fk_examen_licencia FOREIGN KEY (licencia_id)
        REFERENCES LICENCIA (licencia_id),
    CONSTRAINT fk_examen_tipo FOREIGN KEY (tipo_examen_id)
        REFERENCES TIPO_EXAMEN (tipo_examen_id)
);

CREATE TABLE CARTA_PADRE_TUTOR (
    carta_id            NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    licencia_id         NUMBER        NOT NULL,
    nombre_tutor        VARCHAR2(100) NOT NULL,
    dpi_tutor           VARCHAR2(13)  NOT NULL,
    parentesco          VARCHAR2(20)  NOT NULL,
    CONSTRAINT uq_carta_licencia UNIQUE (licencia_id),
    CONSTRAINT fk_carta_licencia FOREIGN KEY (licencia_id)
        REFERENCES LICENCIA (licencia_id)
);

CREATE TABLE RENOVACION (
    renovacion_id            NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    licencia_id              NUMBER      NOT NULL,
    anios_renovados          NUMBER(1)   NOT NULL,
    fecha_renovacion         DATE        NOT NULL,
    fecha_vencimiento_nueva  DATE        NOT NULL,
    CONSTRAINT fk_renovacion_licencia FOREIGN KEY (licencia_id)
        REFERENCES LICENCIA (licencia_id),
    CONSTRAINT fk_renovacion_tarifa FOREIGN KEY (anios_renovados)
        REFERENCES TARIFA_RENOVACION (anios)
);

CREATE TABLE PAGO (
    pago_id             NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    renovacion_id       NUMBER        NOT NULL,
    monto               NUMBER(8,2)   NOT NULL,
    fecha_pago          DATE          NOT NULL,
    metodo_pago         VARCHAR2(20)  NOT NULL,
    CONSTRAINT uq_pago_renovacion UNIQUE (renovacion_id),
    CONSTRAINT fk_pago_renovacion FOREIGN KEY (renovacion_id)
        REFERENCES RENOVACION (renovacion_id)
);

-- =========================================================
-- 3. Datos de prueba
-- =========================================================

-- Catalogos
INSERT INTO TIPO_LICENCIA (codigo, descripcion, edad_minima) VALUES ('A', 'Motocicletas de baja cilindrada', 16);
INSERT INTO TIPO_LICENCIA (codigo, descripcion, edad_minima) VALUES ('B', 'Vehiculos particulares livianos', 18);
INSERT INTO TIPO_LICENCIA (codigo, descripcion, edad_minima) VALUES ('C', 'Vehiculos pesados', 21);
INSERT INTO TIPO_LICENCIA (codigo, descripcion, edad_minima) VALUES ('M', 'Motocicletas', 16);

INSERT INTO TIPO_EXAMEN (nombre) VALUES ('Teorico');
INSERT INTO TIPO_EXAMEN (nombre) VALUES ('Practico');
INSERT INTO TIPO_EXAMEN (nombre) VALUES ('Vista');

INSERT INTO TARIFA_RENOVACION (anios, monto) VALUES (1, 60.00);
INSERT INTO TARIFA_RENOVACION (anios, monto) VALUES (2, 110.00);
INSERT INTO TARIFA_RENOVACION (anios, monto) VALUES (3, 155.00);
INSERT INTO TARIFA_RENOVACION (anios, monto) VALUES (4, 195.00);
INSERT INTO TARIFA_RENOVACION (anios, monto) VALUES (5, 230.00);

-- Personas
INSERT INTO PERSONA (primer_nombre, primer_apellido, fecha_nacimiento, dpi, direccion, telefono)
VALUES ('Ana', 'Lopez', DATE '2001-03-15', '1234567890101', 'Zona 1, Guatemala', '55512345');

INSERT INTO PERSONA (primer_nombre, primer_apellido, fecha_nacimiento, dpi, direccion, telefono)
VALUES ('Carlos', 'Ramirez', DATE '2009-07-22', '2345678901202', 'Zona 5, Guatemala', '55598765');

-- Licencias
INSERT INTO LICENCIA (persona_id, tipo_licencia_id, fecha_emision, fecha_vencimiento, estado)
VALUES (1, 2, DATE '2024-03-15', DATE '2025-03-15', 'VIGENTE');

INSERT INTO LICENCIA (persona_id, tipo_licencia_id, fecha_emision, fecha_vencimiento, estado)
VALUES (2, 1, DATE '2025-07-22', DATE '2026-07-22', 'VIGENTE');

-- Examenes
INSERT INTO EXAMEN_LICENCIA (licencia_id, tipo_examen_id, fecha_examen, resultado) VALUES (1, 1, DATE '2024-03-10', 'APROBADO');
INSERT INTO EXAMEN_LICENCIA (licencia_id, tipo_examen_id, fecha_examen, resultado) VALUES (1, 2, DATE '2024-03-12', 'APROBADO');
INSERT INTO EXAMEN_LICENCIA (licencia_id, tipo_examen_id, fecha_examen, resultado) VALUES (1, 3, DATE '2024-03-13', 'APROBADO');
INSERT INTO EXAMEN_LICENCIA (licencia_id, tipo_examen_id, fecha_examen, resultado) VALUES (2, 1, DATE '2025-07-18', 'APROBADO');
INSERT INTO EXAMEN_LICENCIA (licencia_id, tipo_examen_id, fecha_examen, resultado) VALUES (2, 2, DATE '2025-07-19', 'APROBADO');
INSERT INTO EXAMEN_LICENCIA (licencia_id, tipo_examen_id, fecha_examen, resultado) VALUES (2, 3, DATE '2025-07-20', 'APROBADO');

-- Carta de padre/tutor (Carlos es menor de edad)
INSERT INTO CARTA_PADRE_TUTOR (licencia_id, nombre_tutor, dpi_tutor, parentesco)
VALUES (2, 'Maria Ramirez', '3456789012303', 'Madre');

-- Renovacion + pago
INSERT INTO RENOVACION (licencia_id, anios_renovados, fecha_renovacion, fecha_vencimiento_nueva)
VALUES (1, 3, DATE '2025-03-01', DATE '2028-03-15');

INSERT INTO PAGO (renovacion_id, monto, fecha_pago, metodo_pago)
VALUES (1, 155.00, DATE '2025-03-01', 'Tarjeta');

COMMIT;

-- =========================================================
-- 4. Consultas de prueba
-- =========================================================

-- 4.1 Licencias vigentes con datos del titular
SELECT l.licencia_id, p.primer_nombre, p.primer_apellido, tl.codigo AS tipo_licencia,
       l.fecha_emision, l.fecha_vencimiento, l.estado
FROM LICENCIA l
JOIN PERSONA p ON p.persona_id = l.persona_id
JOIN TIPO_LICENCIA tl ON tl.tipo_licencia_id = l.tipo_licencia_id
WHERE l.estado = 'VIGENTE';

-- 4.2 Examenes aprobados por licencia
SELECT l.licencia_id, te.nombre AS tipo_examen, e.fecha_examen, e.resultado
FROM EXAMEN_LICENCIA e
JOIN LICENCIA l ON l.licencia_id = e.licencia_id
JOIN TIPO_EXAMEN te ON te.tipo_examen_id = e.tipo_examen_id
ORDER BY l.licencia_id, te.nombre;

-- 4.3 Licencias que pertenecen a menores de edad (tienen carta de tutor)
SELECT p.primer_nombre, p.primer_apellido, c.nombre_tutor, c.parentesco
FROM CARTA_PADRE_TUTOR c
JOIN LICENCIA l ON l.licencia_id = c.licencia_id
JOIN PERSONA p ON p.persona_id = l.persona_id;

-- 4.4 Historial de renovaciones con su pago
SELECT r.renovacion_id, l.licencia_id, r.anios_renovados,
       r.fecha_renovacion, r.fecha_vencimiento_nueva, pg.monto, pg.metodo_pago
FROM RENOVACION r
JOIN LICENCIA l ON l.licencia_id = r.licencia_id
JOIN PAGO pg ON pg.renovacion_id = r.renovacion_id;

-- 4.5 Total recaudado por metodo de pago
SELECT metodo_pago, SUM(monto) AS total_recaudado
FROM PAGO
GROUP BY metodo_pago;
