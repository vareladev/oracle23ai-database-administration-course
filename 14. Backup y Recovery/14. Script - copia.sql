--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Backup y recuperación 
-- ************************************************************************************


-- 1.1 Recuperación automática de falla de instancia
-- Ir al asistente de configuración de base de datos
-- Crear nueva base de datos
-- Verificar los cambios en el sistema de archivos
-- Abrir el archivo "C:\Oracle\diag\rdbms\backup\backup\trace\alert_backup.log" y explicar brevemente el contenido.
-- En Docker, la ruta del archivo es: /opt/oracle/diag/rdbms/orclcdb/ORCLCDB/trace/alert_ORCLCDB.log
-- Ir SQL Developer e iniciar sesión con el usuario SYSTEM
-- Crear un usuario
ALTER SESSION SET "_ORACLE_SCRIPT"=true;  
CREATE USER usuarioabd 
	IDENTIFIED BY root
	DEFAULT TABLESPACE users
	TEMPORARY TABLESPACE temp
	QUOTA UNLIMITED ON users;
	
GRANT CREATE SESSION TO usuarioabd;
GRANT CREATE TABLE TO usuarioabd;

-- Cerrar la conexión con el usuario SYSTEM e iniciar una conexión con "usuarioabd"
-- Crear la siguiente tabla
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
COMMIT;
INSERT INTO PRODUCTO VALUES (6,'Salmón ahumado Gravad','12 - paq. 500 g',32.00);
INSERT INTO PRODUCTO VALUES (7,'Chocolate holandés','10 paq.',12.75);
INSERT INTO PRODUCTO VALUES (8,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (9,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (10,'Salsa verde original Frankfurter','12 cajas',12.00);



-- Ir a SQL PLUS
-- Iniciar sesión con SYS y ejecutar: shutdown abort;
-- en simultáneo abrir el archivo "alert_backup.log" y verificar los cambios
-- en SQL PLUS ejecutar: startup;
-- ir al archivo "alert_backup.log" y verificar los cambios
-- En SQL Developer: iniciar una nueva conexión con system y verificar los datos creados anteriormente.

-- 1.2 Backup en frio
-- 1.2.1 Consultas útiles
ARCHIVE LOG LIST;
SELECT log_mode FROM v$database;

-- abrir SQL PLUS e iniciar una conexión con SYS
-- SHUTDOWN IMMEDIATE;
-- Ir a "C:\Oracle\" y crear un directorio llamado "orabackup"
-- Ir a "C:\Oracle\" y copiar manualmente todo el contenido en la carpeta "oradata\backup" y "fast_recovery_area"
-- STARTUP;

-- Crear una conexión con el usuario "usuarioabd"
-- Insertar el siguiente contenido:
INSERT INTO PRODUCTO VALUES (6,'Salmón ahumado Gravad','12 - paq. 500 g',32.00);
INSERT INTO PRODUCTO VALUES (7,'Chocolate holandés','10 paq.',12.75);
INSERT INTO PRODUCTO VALUES (8,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (9,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (10,'Salsa verde original Frankfurter','12 cajas',12.00);
COMMIT

-- Ir al sistema de archivos y borrar dos datafiles
-- CONNECT SYS AS SYSDBA
-- Intentar crear una nueva tabla
-- SHUTDOWN IMMEDIATE;
-- SHUTDOWN ABORT;
-- Eliminar todos los directorios manualmente
-- Copiar los directorios desde la carpeta "orabackup" hacia "oradata\backup" y "fast_recovery_area" respectivamente
-- STARTUP;


ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE = NULL;
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST =  NULL;

-- 1.3 Configurando modo NOARCHIVELOG
-- NOTA: el proceso se debe realizar en SQL PLUS
/* 	1. Iniciar sesión en SQL plus
	2. Detener la base de datos: shutdown immediate;
	3. iniciar la base de datos en modo MOUNT: startup mount;
	4. ALTER DATABASE ARCHIVELOG;
	5. ver el estado de archive log: ARCHIVE LOG LIST;
	6. ALTER DATABASE ARCHIVELOG;
	7. ALTER DATABASE OPEN;
	7. SELECT * FROM V$DATABASE;
-- Cambiando el redo log activo para verificar si se crea un archive log
	8. SELECT * FROM v$log;
	9. ALTER SYSTEM SWITCH LOGFILE;*/
	
-- 1.4 FAST RECOVERY AREA
-- Verificar disponiblidad del directorio FAST RECOVERY AREA
-- show parameter db_recovery;
-- Activar directorio FAST RECOVERY AREA
-- Dirigirse al directorio 'C:\Oracle\oradata\ORCL\' y crear manualmente una carpeta llamada "fast_recovery_area"
-- En Docker, la ruta del directorio podria ser: /opt/oracle/ y crear manualmente una carpeta llamada "fast_recovery_area"
-- ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE = 10G;
-- ALTER SYSTEM SET DB_RECOVERY_FILE_DEST = 'C:\Oracle\oradata\ORCL\fast_recovery_area';
-- Docker: ALTER SYSTEM SET DB_RECOVERY_FILE_DEST = '/opt/oracle/fast_recovery_area';
-- show parameter db_recovery;


-- 1.5 RMAN
-- Conectarse a RMAN:
target sys@orcl
-- Mostrando la configuración persistente
SHOW ALL;
-- Es posible mostrar el valor de una elemento de configuración
show DEFAULT DEVICE TYPE
-- Mostrar la lista de parámetros de RMAN configurados desde SQL PLUS
SELECT * FROM V$RMAN_CONFIGURATION; -- no debería mostrar nada
-- Modificando un parámetros
CONFIGURE CONTROLFILE AUTOBACKUP OFF;
-- Mostrar la lista de parámetros de RMAN configurados desde SQL PLUS
SELECT * FROM V$RMAN_CONFIGURATION; 
-- Asignando valor por defecto a parámetros de RMAN 
CONFIGURE CONTROLFILE AUTOBACKUP CLEAR;


