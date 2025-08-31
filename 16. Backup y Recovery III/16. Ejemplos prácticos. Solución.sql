--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Backup y recuperación 
-- ************************************************************************************

-- 	Antes de iniciar: 
LIST BACKUP SUMMARY; 
--	borrar backups y (delete backupset N;)
--	borrar tablespaces y usuarios
SELECT * FROM DBA_TABLESPACES;
SELECT * FROM all_users;

-- 1.1 Recuperación completa de la base de datos
-- Crear un tablespace y llenar con los siguientes datos
CREATE SMALLFILE TABLESPACE TS_RMAN_16
DATAFILE 'C:\Oracle23ai\oradata\FREE\abd\DF_RMAN_16.DBF'
SIZE 10M;

ALTER SESSION SET "_ORACLE_SCRIPT"=true;  
CREATE USER userabd 
	IDENTIFIED BY root
	DEFAULT TABLESPACE TS_RMAN_16
	TEMPORARY TABLESPACE temp
	QUOTA UNLIMITED ON TS_RMAN_16;
    
GRANT CREATE SESSION TO userabd;
GRANT CREATE TABLE TO userabd;

-- Iniciar sesión con el usuario "userabd" y crear la siguiente tabla:
CREATE TABLE PRODUCTO(
	id INT PRIMARY KEY,
	nombre VARCHAR2(50)  NOT NULL,
	descripcion VARCHAR2(50) NULL,
	precio_unidad FLOAT NOT NULL
);

INSERT INTO PRODUCTO VALUES (1,'Sirope de regaliz','1 - latas 1 kg',10.00);
INSERT INTO PRODUCTO VALUES (2,'Mermelada de grosellas de la abuela','12 - bot. 550 ml',25.00);
INSERT INTO PRODUCTO VALUES (3,'Cuajada de judías','40 - paq. 100 g',23.25);
COMMIT;

-- Conectarse a RMAN: 
rman target sys@free
-- Crear un backup completo:
backup database;
-- con el usuario  "userabd" insertar la siguiente información:
INSERT INTO PRODUCTO VALUES (4,'Cordero Alice Springs','20 - latas 1 kg',39.00);
INSERT INTO PRODUCTO VALUES (5,'Queso Mascarpone Fabioli','12 - paq. 100 g',32.00);
INSERT INTO PRODUCTO VALUES (6,'Salmón ahumado Gravad','12 - paq. 500 g',32.00);
INSERT INTO PRODUCTO VALUES (7,'Chocolate holandés','10 paq.',12.75);
COMMIT;
INSERT INTO PRODUCTO VALUES (8,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (9,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (10,'Salsa verde original Frankfurter','12 cajas',12.00);

-- Ir al sistema de archivos y borrar dos datafiles
-- Iniciar una conexión con SYS desde sql plus
SHUTDOWN IMMEDIATE;
SHUTDOWN ABORT;
-- Asegurarse de tener una conexión abierta con sys
CONNECT SYS AS SYSDBA
-- iniciar la base de datos en modo mount
STARTUP MOUNT;
-- Intentar abrir la base de datos:
ALTER DATABASE OPEN;
-- La instrucción fallará
-- Opcionalmente podemos deshabilitar los datafiles que causan problemas
alter database datafile <n> offline; -- donde "<n>" representa un id o ruta de un datafile 

-- Desconectarse e iniciar una conexión con RMAN: 
rman target sys@free
-- Iniciar el proceso de restauración
restore database;
-- Iniciar el proceso de recuperación
recover database;
-- ir a sqlplus e intentar abrir la base de datos
ALTER DATABASE OPEN;
-- iniciar una conexión con el usuario "userabd" y consultar los datos de la tabla PRODUCTO
SELECT * FROM producto;

-- 1.2 Recuperación de un tablespace
-- Conectarse a RMAN: 
rman target sys@free
-- Crear un backup del tablespace TS_RMAN_16:
backup tablespace TS_RMAN_16;
-- iniciar una conexión con el usuario "userabd"  e insertar los siguientes datos
INSERT INTO PRODUCTO VALUES (8,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (9,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (10,'Salsa verde original Frankfurter','12 cajas',12.00);
COMMIT;
SELECT * FROM producto;

-- Ir al directorio "C:\Oracle23ai\oradata\FREE\abd\" y borrar el archivo "DF_RMAN_16.DBF"
-- Ir a la conexión de "userabd" e insertar un dato más
INSERT INTO PRODUCTO VALUES (11,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
COMMIT;
-- Desconectarse con el usuario "userabd" e intentar volver a iniciar sesión
-- Ir a SQL PLUS e iniciar sesión con SYS
SYS AS SYSDBA;
SHUTDOWN IMMEDIATE;
SHUTDOWN ABORT;
STARTUP MOUNT;
-- La recuperación se puede hacer en este momento, pero es recomendable colocar el datafile offline e iniciar la base de datos
ALTER TABLESPACE TS_RMAN_16 OFFLINE; -- Falla
ALTER DATABASE DATAFILE 'C:\Oracle23ai\oradata\FREE\abd\DF_RMAN_16.DBF' OFFLINE;
ALTER DATABASE OPEN;
-- Conectarse a RMAN: 
rman target sys@backup
-- Iniciar el proceso de restauración del tablespace TS_CLASE14RMAN
restore tablespace TS_RMAN_16;
-- Iniciar el proceso de recuperación
recover tablespace TS_RMAN_16;
-- Colocando el datafile ONLINE
ALTER DATABASE DATAFILE 'C:\Oracle23ai\oradata\FREE\abd\DF_RMAN_16.DBF' ONLINE;
-- Iniciar una conexión con el usuario "userabd" y verificar los datos de la tabla producto

-- 1.3 Recuperación completa de la base de datos POINT-IN_TIME
-- En SQL PLUS, conectarse con el usuario SYS
Select sequence#,FIRST_CHANGE#,NEXT_CHANGE# from v$archived_log
-- Verificar la secuencia actual de redo log file
ARCHIVE LOG LIST;
-- Hacer un backup completo de la base de datos en RMAN
rman target sys@free;
backup database;
-- Iniciar una conexión con el usuario "userabd"  y borrar el contenido de la tabla producto
DELETE FROM producto;
COMMIT;
SELECT * FROM PRODUCTO;
-- En SQL Plus, provocar un cambio de REDO LOG FILE
ALTER SYSTEM SWITCH LOGFILE;
-- En la sesión del usuario "userabd" 
INSERT INTO PRODUCTO VALUES (11,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (12,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (13,'Salsa verde original Frankfurter','12 cajas',12.00);
COMMIT;
SELECT * FROM PRODUCTO;
-- En SQL Plus, apagar el motor y arrancar en modo mount;
shutdown immediate;
startup mount;
-- Conectarse a RMAN: 
rman target sys@backup
run
2> {
3> set until sequence=11;
4> restore database;
5> recover database;
6> }
-- En SQL Plus, apagar el motor y arrancar en modo mount;
ALTER DATABASE OPEN;-- falla
ALTER DATABASE OPEN RESETLOGS;
-- IMPORTANTE: los backups actuales son inválidos es prioridad hacer un backup completo
-- Verificar en la base de datos 
SELECT * FROM producto;

-- 1.4 Recuperación de la base de datos en un punto en el tiempo utilizando registros SCN
-- VER SCN actual
SELECT CURRENT_SCN FROM V$DATABASE; 

-- Iniciar una conexión con el usuario "userabd"  y borrar el contenido de la tabla producto
DELETE FROM producto;
COMMIT;
SELECT * FROM PRODUCTO;
-- Insertar alguno valores más 
INSERT INTO PRODUCTO VALUES (11,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (12,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (13,'Salsa verde original Frankfurter','12 cajas',12.00);
COMMIT;
SELECT * FROM PRODUCTO;




