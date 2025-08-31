--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Auditoría
-- ************************************************************************************

-- 1.1 Verificar el estado del parámetro AUDIT TRAIL
show parameter audit;
/*
Posibles valores:
- none:	Auditoría desactivada.
- db:	Auditoría activada y guarda los registros en la tabla SYS.AUD$ (tablespace SYSTEM por defecto).
- os:	Auditoría activada, con todos los registros guardados directamente en el sistema operativo, en un directorio y archivos concretos.
- xml:	Auditoría activada, los sucesos será escritos en ficheros XML del sistema operativo.
*/
-- En caso de modificar es posible hacerlo con la siguiente instrucción
--Modificar el valor del parámetro
ALTER SYSTEM SET audit_trail=db SCOPE=SPFILE;
-- Nota: Para poder ejecutar los cambios es necesario reiniciar el proceso de la base de datos esto se logra desde SQL plus:
SHUTDOWN;
STARTUP;

-- 1.2 Auditando conexiones
-- 1.2.1 Crear el usuario "userabd"
ALTER SESSION SET "_ORACLE_SCRIPT"=true;

CREATE USER userabd
    IDENTIFIED BY root
    DEFAULT TABLESPACE USERS
    QUOTA UNLIMITED ON USERS
    TEMPORARY TABLESPACE TEMP;
    
CREATE USER usrventas
    IDENTIFIED BY root
    DEFAULT TABLESPACE USERS
    QUOTA UNLIMITED ON USERS
    TEMPORARY TABLESPACE TEMP;
    
-- Activando auditoría sobre el usuario "userabd"
AUDIT SESSION BY userabd;
-- Intentar crear una conexión con el usuario "userabd" (fallará por falta de permisos)

-- Con el usuario SYS realizar la siguiente consulta:
SELECT Username, userhost, extended_timestamp, action_name 
FROM dba_audit_session 
WHERE username='USERABD'
ORDER BY extended_timestamp ASC;

SELECT username, extended_timestamp, action_name, comment_text, priv_used
FROM dba_audit_trail 
WHERE username='USERABD'
ORDER BY extended_timestamp ASC; 

-- Otorgar permisos a los usuarios "userabd" y "usrventas" y luego iniciar una conexión
GRANT CREATE SESSION TO userabd;
GRANT CREATE TABLE TO userabd;
GRANT CREATE VIEW TO userabd;

GRANT CREATE SESSION TO usrventas;

-- Con el usuario SYS realizar la siguiente consulta:
SELECT Username, userhost, extended_timestamp, action_name 
FROM dba_audit_session 
WHERE username='USERABD'
ORDER BY extended_timestamp ASC;

SELECT username, extended_timestamp, action_name, comment_text, priv_used
FROM dba_audit_trail 
WHERE username='USERABD'
ORDER BY extended_timestamp ASC; 

-- 1.3 Auditando instrucciones DDL:
-- Activando auditoría de instrucciones DDL sobre el usuario "userabd"
AUDIT CREATE TABLE BY userabd;
AUDIT CREATE VIEW BY userabd;

-- En una conexión con el usuario "userabad" crear la siguiente tabla:
CREATE TABLE PRODUCTO(
	id INT PRIMARY KEY,
	nombre VARCHAR2(50)  NOT NULL,
	descripcion VARCHAR2(50) NULL,
	precio_unidad FLOAT NOT NULL
);

INSERT INTO PRODUCTO VALUES (1,'Sirope de regaliz','1 - latas 1 kg',10.00);
INSERT INTO PRODUCTO VALUES (2,'Mermelada de grosellas de la abuela','12 - bot. 550 ml',25.00);
INSERT INTO PRODUCTO VALUES (3,'Cuajada de judías','40 - paq. 100 g',23.25);
INSERT INTO PRODUCTO VALUES (4,'Cordero Alice Springs','20 - latas 1 kg',39.00);
INSERT INTO PRODUCTO VALUES (5,'Queso Mascarpone Fabioli','12 - paq. 100 g',32.00);
INSERT INTO PRODUCTO VALUES (6,'Salmón ahumado Gravad','12 - paq. 500 g',32.00);
INSERT INTO PRODUCTO VALUES (7,'Chocolate holandés','10 paq.',12.75);
INSERT INTO PRODUCTO VALUES (8,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (9,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (10,'Salsa verde original Frankfurter','12 cajas',12.00);

CREATE VIEW productos_alimenticios AS
SELECT * FROM producto;

-- Con el usuario SYS realizar la siguiente consulta:
SELECT OBJ_NAME, ACTION_NAME, OS_USERNAME, PRIV_USED, USERNAME, USERHOST, TIMESTAMP, OWNER, EXTENDED_TIMESTAMP, SCN
FROM DBA_AUDIT_OBJECT
WHERE OWNER='USERABD';

-- 1.4 Auditando instrucciones DML:
-- Otorgar permisos al usuario "usrventas" de acceder a la tabla producto
GRANT INSERT, UPDATE, DELETE ON userabd.producto TO usrventas;
GRANT SELECT ON userabd.productos_alimenticios TO usrventas;

-- Auditando table producto
AUDIT SELECT, INSERT, DELETE, UPDATE ON USERABD.producto
BY ACCESS
WHENEVER SUCCESSFUL;

AUDIT SELECT, INSERT, DELETE, UPDATE ON USERABD.producto
BY ACCESS
WHENEVER NOT SUCCESSFUL;

AUDIT SELECT ON USERABD.productos_alimenticios
BY ACCESS
WHENEVER SUCCESSFUL;

-- Iniciar sesión con el usuario "usrventas" y realizar algunas acciones sobre la tabla producto
SELECT * FROM USERABD.producto; -- Falla
SELECT * FROM USERABD.productos_alimenticios;

DELETE FROM USERABD.producto; 

-- Verificar el resultado en:
SELECT OBJ_NAME, ACTION_NAME, RETURNCODE, OS_USERNAME, PRIV_USED, USERNAME, USERHOST, TIMESTAMP, OWNER, EXTENDED_TIMESTAMP, SCN
FROM DBA_AUDIT_OBJECT
WHERE OWNER='USERABD'
ORDER BY EXTENDED_TIMESTAMP ASC;

-- 1.4 Auditoría en formato XML
-- Verificar el valor del parámetro AUDIT
show parameter audit;

-- Modificar el valor del parámetro
ALTER SYSTEM SET audit_trail=xml SCOPE=SPFILE;
show parameter audit;

--SQL Plus: reiniciar la base
shutdown immediate;
startup;

-- Conectarse con los usuarios "userabd" y "usrventas" y realizar algunas acciones sobre la table PRODUCTO

-- limpiando el registro de auditoría
DELETE FROM AUD$;


