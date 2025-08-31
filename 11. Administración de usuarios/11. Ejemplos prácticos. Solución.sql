--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- Contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Administración de usuarios
-- ************************************************************************************
-- Vistas útiles
SELECT * FROM ALL_USERS;
SELECT * FROM DBA_USERS ORDER BY USERNAME ASC;

-- 1.1 Creando un usuario con parámetros de configuración mínimos
-- Intentar crear una conexión con el usuario creado
CREATE USER user_abd IDENTIFIED BY root;
-- Nota: si la instrucción anterior muestra el error ORA-65096: nombre de usuario o rol común no válido
-- Ejecutar la siguiente instrucción
ALTER SESSION SET "_ORACLE_SCRIPT"=true;  

-- Iniciar sesión con el usuario creado (el procedimiento fallará porque se necesita asignar el permiso CREATE SESSION)

-- 1.1.1 Otorgar el rol CONNECT al usuario creado en el punto 1.1 e iniciar sesión con el usuario creado
GRANT CONNECT TO user_abd;

-- 1.2 Eliminando un usuario
DROP USER user_abd;

-- 1.2. Crear el tablespace "TS_ADMIN", con un datafile de 10MB, sin capacidad de autoextenderse,
-- Crear al usuario "admin_abd" y asignar como tablespace por defecto "TS_ADMIN" tablespace temporal "TEMP"
-- Asignar los permisos para conectarse a la base de datos y crear recursos.
CREATE SMALLFILE TABLESPACE TS_ADMIN
DATAFILE 'C:\Oracle23ai\oradata\FREE\abd\TS_ADMIN.DBF'
SIZE 10M;
-- Creando usuario
CREATE USER admin_abd 
IDENTIFIED BY root
DEFAULT TABLESPACE TS_ADMIN
TEMPORARY TABLESPACE TEMP;

-- Asignando permisos para conectarse a la base de datos
GRANT CONNECT TO admin_abd;

-- Iniciar una sesión con el usuario "admin_abd" y crear la siguiente tabla (el procedimiento fallará)
CREATE TABLE PRODUCTO(
	id INT PRIMARY KEY,
	nombre VARCHAR2(50)  NOT NULL,
	descripcion VARCHAR2(50) NULL,
	precio_unidad FLOAT NOT NULL
);

-- Asignado permisos para crear objetos
GRANT RESOURCE TO admin_abd;

-- 1.3  desde la conexión del usuario "admin_abd", crear la siguiente tabla (el procedimiento fallará)
CREATE TABLE PRODUCTO(
	id INT PRIMARY KEY,
	nombre VARCHAR2(50)  NOT NULL,
	descripcion VARCHAR2(50) NULL,
	precio_unidad FLOAT NOT NULL
);

-- Con el usuario "admin_abd", intentar insertar datos a la table PRODUCTO
INSERT INTO PRODUCTO VALUES (1,'Sirope de regaliz','1 - latas 1 kg',10.00);
INSERT INTO PRODUCTO VALUES (2,'Mermelada de grosellas de la abuela','12 - bot. 550 ml',25.00);
COMMIT;
-- La operación falla porque el usuario no posee una cuota de escritura en el tablespace asignado.

-- 1.5 Modificar al usuario "admin_abd" asignando una cuota de 2 MB en el tablespace "TS_ADMIN"
ALTER USER admin_abd QUOTA 1M ON TS_ADMIN;
-- Nota 1: ALTER USER admin_abd QUOTA UNLIMITED ON TS_ADMIN;

-- 1.6 Ver las cuotas de espacio de cada usuario
SELECT * FROM DBA_TS_QUOTAS;

-- Con el usuario "admin_abd", intentar insertar datos a la table PRODUCTO
INSERT INTO PRODUCTO VALUES (1,'Sirope de regaliz','1 - latas 1 kg',10.00);
INSERT INTO PRODUCTO VALUES (2,'Mermelada de grosellas de la abuela','12 - bot. 550 ml',25.00);
COMMIT;
-- La operación funciona porque un usuario no necesita privilegios para poder realizar operaciones DML sobre objetos que se encuentran en su esquema.


-- 1.7 Bloqueando usuarios
ALTER USER adminbd ACCOUNT LOCK;
SELECT * FROM DBA_USERS ORDER BY USERNAME ASC;
ALTER USER adminbd PASSWORD EXPIRE;
ALTER USER adminbd ACCOUNT UNLOCK;
ALTER USER adminbd IDENTIFIED BY root;

-- 1.8 Borrando usuario
DROP USER abd2021; -- error
DROP USER abd2021 CASCADE;
DROP TABLESPACE TS_ADMIN INCLUDING CONTENTS AND DATAFILES;
