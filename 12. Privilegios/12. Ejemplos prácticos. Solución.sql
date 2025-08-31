--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- Contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Administración de privilegios
-- ************************************************************************************

-- Vistas utiles
SELECT * FROM DBA_SYS_PRIVS;
SELECT * FROM USER_SYS_PRIVS;
SELECT * FROM DBA_ROLE_PRIVS;


-- Creando tablespaces
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS_CLASE_11
DATAFILE 'C:\Oracle23ai\oradata\FREE\abd\DF_EMPLEADOS_CLASE_11.DBF'
SIZE 10M;

-- Creando dos usuarios: administrador y usuario

CREATE USER administrador 
IDENTIFIED BY root
DEFAULT TABLESPACE TS_EMPLEADOS_CLASE_11
QUOTA 5M ON TS_EMPLEADOS_CLASE_11;

CREATE USER usuario 
IDENTIFIED BY root
DEFAULT TABLESPACE TS_EMPLEADOS_CLASE_11
QUOTA 2M ON TS_EMPLEADOS_CLASE_11;


-- 1.1 Otorgar privilegios al usuario "administrador" para crear conexión,
--      con la capacidad de heredar el permiso
--      iniciar una nueva conexión con el usuario "administrador" y otorgar el permiso para crear conexión al usuario
--      "empleado"
GRANT CREATE SESSION TO administrador  WITH ADMIN OPTION;


-- 1.2 Otorgar el permiso CREATE TABLE al usuario "administrador" 
--  y crear la siguiente tabla:
/*CREATE TABLE PRODUCTO_CLASE_11(
    codigo INT,
    nombre VARCHAR2(20)
);*/

GRANT CREATE TABLE TO administrador;
-- Luego, desde el usuario "administrador", crear la table producto:
CREATE TABLE USUARIO.PRODUCTO_CLASE_11(
    codigo INT,
    nombre VARCHAR2(20)
);

-- Ahora, intentar crear una tabla en el esquema del usuario "USUARIO"
CREATE TABLE USUARIO.PRODUCTO_CLASE_11(
    codigo INT,
    nombre VARCHAR2(20)
); 
-- La instrucción fallará porque por defecto un usuario necesita permisos para poder crear objetivos en otros esquemas

-- 1.2.1 otorgar privilegio CREATE ANY TABLE, INSERT ANY TABLE, SELECT ANY TABLE al usuario "administrador"
GRANT CREATE ANY TABLE TO administrador;
GRANT INSERT ANY TABLE TO administrador;
GRANT SELECT ANY TABLE TO administrador;
-- ¿Que caráctisticas adquiere el usuario "administrador" con los privilegios anteriores?

-- Intentar crear una tabla en el esquema del usuario "USUARIO"
CREATE TABLE USUARIO.PRODUCTO_CLASE_11(
    codigo INT,
    nombre VARCHAR2(20)
); 

-- 1.2.2 revocando privilegios 
REVOKE CREATE ANY TABLE FROM administrador;
REVOKE INSERT ANY TABLE FROM administrador;
REVOKE SELECT ANY TABLE FROM administrador;

-- 1.3 Desde SYSTEM, otorgar permisos CREATE TABLE  al usuario "usuario"
GRANT CREATE TABLE TO usuario;

-- Crear el usuario "empleado" y otorgar el privilegio CREATE SESSION
CREATE USER empleado 
IDENTIFIED BY root
DEFAULT TABLESPACE TS_EMPLEADOS_CLASE_11
QUOTA 1M ON TS_EMPLEADOS_CLASE_11;

GRANT CREATE SESSION TO empleado;

-- En una conexión con el usuario "usuario, crear la siguientetabla
CREATE TABLE PRODUCTO(
	id INT PRIMARY KEY,
	nombre VARCHAR2(50)  NOT NULL,
	descripcion VARCHAR2(50) NULL,
	precio_unidad FLOAT NOT NULL
);
INSERT INTO PRODUCTO VALUES (1,'Sirope de regaliz','1 - latas 1 kg',10.00);
INSERT INTO PRODUCTO VALUES (2,'Mermelada de grosellas de la abuela','12 - bot. 550 ml',25.00);
INSERT INTO PRODUCTO VALUES (3,'Cuajada de judías','40 - paq. 100 g',23.25);
SELECT * FROM PRODUCTO;
COMMIT;


-- 1.4 Otorgar permisos al usuario "empleado"  para que pueda consultar la tabla USUARIO.PRODUCTO
GRANT SELECT ON USUARIO.PRODUCTO TO EMPLEADO;

/*
NOTA: una forma de otorgar todos los permisos sobre un objeto es con la opción GRANT ALL
GRANT ALL ON usuario.producto TO administrador;
REVOKE ALL ON usuario.producto FROM administrador;
*/

-- 1.4. Otorgar permisos al usuario "empleado" para que pueda actualizar las columnas
--      "descripcion" y "nombre" de la tabla empleado.PRODUCTO
-- 		Otorgar permiso al usuario "administrador" para que pueda actualiar la columna "precio_unidad"
GRANT SELECT ON USUARIO.PRODUCTO TO EMPLEADO;
GRANT UPDATE (descripcion, precio_unidad) ON USUARIO.PRODUCTO TO EMPLEADO; 
GRANT UDDATE (precio_unidad) ON USUARIO.PRODUCTO TO ADMINISTRADOR; 

