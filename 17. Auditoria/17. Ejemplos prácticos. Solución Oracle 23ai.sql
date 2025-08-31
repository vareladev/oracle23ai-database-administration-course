--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Auditoría
-- ************************************************************************************

-- 1.1 En Oracle Database 23ai, la auditoría unificada (Unified Auditing) esta habilitada por defecto. Para verificarlo, puedes consultar la vista V$OPTION:
SELECT VALUE FROM V$OPTION WHERE PARAMETER = 'Unified Auditing';

-- 1.2 Auditando conexiones
-- 1.2.1 Crear el usuario "userabd"
ALTER SESSION SET "_ORACLE_SCRIPT"=true;

CREATE USER admin17
    IDENTIFIED BY root
    DEFAULT TABLESPACE USERS
    QUOTA UNLIMITED ON USERS
    TEMPORARY TABLESPACE TEMP;
    
CREATE USER operador17
    IDENTIFIED BY root
    DEFAULT TABLESPACE USERS
    QUOTA UNLIMITED ON USERS
    TEMPORARY TABLESPACE TEMP;
    
-- Creando una política para auditar las conexiones a la base de datos
CREATE AUDIT POLICY aud_session
ACTIONS LOGON, LOGOFF;
-- LOGON audita los inicios de sesión de userabd.
-- LOGOFF audita las desconexiones de userabd.

-- Aplicando la politica al usuario admin17
AUDIT POLICY aud_session BY admin17;

-- Para verificar si las políticas aplicadas a un usuario es posible utilizar la siguiente consulta:
SELECT *
FROM AUDIT_UNIFIED_ENABLED_POLICIES
WHERE entity_name = 'ADMIN17';

-- Intentar crear una conexión con el usuario "admin17" (fallará por falta de permisos)

-- Con el usuario SYS realizar la siguiente consulta:
SELECT EVENT_TIMESTAMP, DBUSERNAME, ACTION_NAME, OBJECT_NAME, UNIFIED_AUDIT_POLICIES
FROM UNIFIED_AUDIT_TRAIL
WHERE DBUSERNAME = 'ADMIN17'
  AND (ACTION_NAME = 'LOGON' OR ACTION_NAME = 'LOGOFF')
ORDER BY EVENT_TIMESTAMP DESC;

-- Otorgar permisos a los usuarios "admin17" y "operador17" y luego iniciar una conexión
GRANT CREATE SESSION TO admin17;
GRANT CREATE TABLE TO admin17;
GRANT CREATE VIEW TO admin17;

GRANT CREATE SESSION TO operador17;

-- Crear una conexión con el usuario "admin17" y verificar el registro de auditoria
SELECT EVENT_TIMESTAMP, DBUSERNAME, ACTION_NAME, OBJECT_NAME, UNIFIED_AUDIT_POLICIES
FROM UNIFIED_AUDIT_TRAIL
WHERE DBUSERNAME = 'ADMIN17'
  AND (ACTION_NAME = 'LOGON' OR ACTION_NAME = 'LOGOFF')
ORDER BY EVENT_TIMESTAMP DESC;
  

-- 1.3 Auditando instrucciones DDL:
-- Activando auditoría de instrucciones DDL sobre el usuario "admin17"
-- Se tiene 3 casos:
-- 1. Es posible crear dos politicas
/*CREATE AUDIT POLICY aud_admin17_create_table
ACTIONS CREATE TABLE;
CREATE AUDIT POLICY aud_admin17_create_view
ACTIONS CREATE VIEW;*/

--2. Crear una politica unificada con los dos criterios nuevos
/*CREATE AUDIT POLICY audit_admin17_create_table_create_view
ACTIONS CREATE TABLE, CREATE VIEW;*/

--3. Agregar los nuevos criterios a la politica previamente creada 
/*CREATE AUDIT POLICY aud_admin17
ADD ACTIONS CREATE TABLE, CREATE VIEW;*/

-- Aplicar la politica para CREATE TABLE y CREATE VIEW utilizando el metodo 2
-- Asignar política al usuario "admin17"
CREATE AUDIT POLICY audit_admin17_create_table_create_view
ACTIONS CREATE TABLE, CREATE VIEW;

AUDIT POLICY audit_admin17_create_table_create_view BY admin17;


-- Iniciar una conexión con el usuario "admin17" crear la tabla "VENTAS" y la vista "VENTAS_ENERO_23":
CREATE TABLE VENTAS (
    id INT PRIMARY KEY,
    producto VARCHAR2(50),
    cantidad INT,
    precio_unitario NUMBER(10, 2),
    fecha_venta DATE
);

INSERT INTO VENTAS VALUES (1, 'Laptop', 2, 1000.00, TO_DATE('2023-01-15', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (2, 'Mouse', 5, 20.00, TO_DATE('2023-01-16', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (3, 'Keyboard', 3, 30.00, TO_DATE('2023-01-17', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (4, 'Monitor', 1, 200.00, TO_DATE('2023-01-18', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (5, 'Printer', 2, 150.00, TO_DATE('2023-01-19', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (6, 'Tablet', 4, 300.00, TO_DATE('2023-01-20', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (7, 'Smartphone', 6, 500.00, TO_DATE('2023-01-21', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (8, 'Laptop', 1, 1200.00, TO_DATE('2023-01-22', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (9, 'Mouse', 10, 18.00, TO_DATE('2023-01-23', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (10, 'Keyboard', 5, 25.00, TO_DATE('2023-01-24', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (11, 'Monitor', 2, 180.00, TO_DATE('2023-01-25', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (12, 'Printer', 1, 170.00, TO_DATE('2023-01-26', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (13, 'Tablet', 3, 280.00, TO_DATE('2023-01-27', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (14, 'Smartphone', 4, 520.00, TO_DATE('2023-01-28', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (15, 'Laptop', 2, 1150.00, TO_DATE('2023-01-29', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (16, 'Mouse', 8, 22.00, TO_DATE('2023-01-30', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (17, 'Keyboard', 6, 35.00, TO_DATE('2023-01-31', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (18, 'Monitor', 1, 250.00, TO_DATE('2023-02-01', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (19, 'Printer', 3, 160.00, TO_DATE('2023-02-02', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (20, 'Tablet', 2, 310.00, TO_DATE('2023-02-03', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (21, 'Smartphone', 5, 480.00, TO_DATE('2023-02-04', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (22, 'Laptop', 3, 1100.00, TO_DATE('2023-02-05', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (23, 'Mouse', 12, 19.00, TO_DATE('2023-02-06', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (24, 'Keyboard', 4, 28.00, TO_DATE('2023-02-07', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (25, 'Monitor', 3, 210.00, TO_DATE('2023-02-08', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (26, 'Printer', 1, 155.00, TO_DATE('2023-02-09', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (27, 'Tablet', 5, 320.00, TO_DATE('2023-02-10', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (28, 'Smartphone', 7, 490.00, TO_DATE('2023-02-11', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (29, 'Laptop', 1, 1300.00, TO_DATE('2023-02-12', 'YYYY-MM-DD'));
INSERT INTO VENTAS VALUES (30, 'Mouse', 15, 17.00, TO_DATE('2023-02-13', 'YYYY-MM-DD'));
COMMIT;

CREATE VIEW VENTAS_ENERO_23 AS
SELECT * FROM VENTAS 
WHERE EXTRACT(MONTH FROM fecha_venta) = 1
    AND EXTRACT(YEAR FROM fecha_venta) = 2023;
	

-- Con el usuario SYS realizar la siguiente consulta:
SELECT EVENT_TIMESTAMP, DBUSERNAME, ACTION_NAME, OBJECT_NAME, UNIFIED_AUDIT_POLICIES
FROM UNIFIED_AUDIT_TRAIL
WHERE DBUSERNAME = 'ADMIN17'
ORDER BY EVENT_TIMESTAMP DESC;


-- Cambiar la política "audit_admin17_create_table_create_view" para que audite DROP TABLE Y DROP VIEW
-- Renombrar la politica a "audit_admin17_ddl"
NOAUDIT POLICY audit_admin17_create_table_create_view BY admin17;

DROP AUDIT POLICY audit_admin17_create_table_create_view;

CREATE AUDIT POLICY audit_admin17_ddl
ACTIONS CREATE TABLE, CREATE VIEW, DROP TABLE, DROP VIEW;

AUDIT POLICY audit_admin17_ddl BY admin17;

SELECT POLICY_NAME, AUDIT_OPTION
FROM AUDIT_UNIFIED_POLICIES
WHERE POLICY_NAME = 'AUDIT_ADMIN17_DDL';

-- 1.4 Auditando instrucciones DML:
-- Otorgar permisos al usuario "operador" de acceder a la tabla producto
GRANT SELECT, INSERT, UPDATE, DELETE ON ADMIN17.VENTAS TO OPERADOR17;
GRANT SELECT ON ADMIN17.VENTAS_ENERO_23 TO OPERADOR17;

-- Auditando table producto
CREATE AUDIT POLICY aud_dml_on_admin17ventas
ACTIONS SELECT, INSERT, DELETE, UPDATE
ON ADMIN17.VENTAS;

CREATE AUDIT POLICY aud_select_on_admin17view
ACTIONS SELECT
ON ADMIN17.VENTAS_ENERO_23;

AUDIT POLICY aud_dml_on_admin17ventas BY operador17;
AUDIT POLICY aud_select_on_admin17view BY operador17;

-- Iniciar sesión con el usuario "operador" y realizar algunas acciones sobre la tabla ventas y la vista ventas_enero_23
SELECT * FROM ADMIN17.VENTAS;
SELECT * FROM ADMIN17.VENTAS_ENERO_23;

INSERT INTO ADMIN17.VENTAS VALUES (31, 'Laptop', 2, 1000.00, TO_DATE('2023-03-01', 'YYYY-MM-DD'));
DELETE FROM ADMIN17.VENTAS WHERE ID = 31;
COMMIT;

-- Verificar el resultado en:
SELECT EVENT_TIMESTAMP, DBUSERNAME, ACTION_NAME, OBJECT_NAME, UNIFIED_AUDIT_POLICIES
FROM UNIFIED_AUDIT_TRAIL
WHERE DBUSERNAME = 'OPERADOR17'
  AND (OBJECT_NAME = 'VENTAS' OR OBJECT_NAME = 'VENTAS_ENERO_23')
ORDER BY EVENT_TIMESTAMP DESC;


-- Auditando todos los accesos a un objeto
AUDIT POLICY aud_dml_on_admin17ventas;

SELECT EVENT_TIMESTAMP, DBUSERNAME, ACTION_NAME, OBJECT_NAME, UNIFIED_AUDIT_POLICIES
FROM UNIFIED_AUDIT_TRAIL
WHERE OBJECT_NAME = 'VENTAS'
ORDER BY EVENT_TIMESTAMP DESC;

