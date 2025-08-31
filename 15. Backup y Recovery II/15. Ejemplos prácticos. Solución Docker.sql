--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Backup y recuperación 
-- ************************************************************************************

-- 1.1 Configurando modo ARCHIVELOG
-- 1. Iniciar sesión con SYS en SQL plus
-- 2. Detener la base de datos: 
shutdown immediate;
-- 3. iniciar la base de datos en modo MOUNT: 3
startup mount;
-- 5. ver el estado de archive log y cambiar el modo de trabajo 
ARCHIVE LOG LIST;
ALTER DATABASE ARCHIVELOG;
-- 7. Abrir la base de datos
ALTER DATABASE OPEN;
-- 9. ver el estado de archive log: 
ARCHIVE LOG LIST;

	
-- 1.2 FAST RECOVERY AREA
/*
1. Iniciar el contenedor y abrir una terminal de Ubuntu.

2. En la terminal de Ubuntu, entrar al bash del contenedor.
	docker exec -it oracle23ai bash

3. En Bash, navegar hasta el directorio '/opt/oracle/oradata/FREE/'
	cd /opt/oracle/oradata/FREE/
	
4. Si no se ha creado aún, crear una carpeta llamada "FRA"
	mkdir FRA

5. Salir de bash
	exit
	
6. Abrir SQL Plus e iniciar sesión:
	docker exec -it oracle23ai sqlplus sys/root as sysdba
	
7. Definir la ruta y el espacio reservado para la FRA
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE = 10G;
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST = '/opt/oracle/oradata/FREE/FRA';

-- 7. Verificar el estado de la FAST RECOVERY AREA: 
show parameter db_recovery;
*/


-- 1.3 RMAN
-- Conectarse a RMAN:
rman target sys@FREE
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

-- 1.4 Creando backup completo 
-- Conectarse a RMAN: 
rman target sys@backup
-- Crear backup completo
backup database;
-- Comando LIST:
LIST BACKUP SUMMARY; 
LIST BACKUP;
LIST BACKUP BY FILE;



-- 1.5 Backups parciales
-- 1.5.1 creando backup de un TABLESPACE
-- Conectarse a SQL Developer y crear el siguiente TABLESPACE
CREATE SMALLFILE TABLESPACE TS_RMAN_ADMIN
DATAFILE '/opt/oracle/oradata/FREE/abd/DF_RMAN_ADMIN.DBF'
SIZE 10M;

CREATE TABLE PRODUCTO(
	id INT PRIMARY KEY,
	nombre VARCHAR2(50)  NOT NULL,
	descripcion VARCHAR2(50) NULL,
	precio_unidad FLOAT NOT NULL
)
TABLESPACE TS_RMAN_ADMIN;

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
COMMIT;

-- Conectarse a RMAN: 
rman target sys@backup
-- Crear backup de un tablespace especifico
backup tablespace TS_RMAN_ADMIN;

-- 1.5.2 creando backup del CONTROLFILE
-- Conectarse a RMAN: 
rman target sys@backup
-- Mostrando la configuración persistente: 
SHOW ALL;
-- Realizando backup: 
backup current controlfile;

-- 1.5.3 creando backup del ARCHIVE LOG
-- Conectarse a RMAN: 
rman target sys@backup
-- Realizar backup: 
backup archivelog all;
-- Opcional para hacer backup completo incluyendo los archivelogs: backup database plus archivelog;

-- 1.6 Backups incrementales
-- Conectarse a RMAN: 
rman target sys@backup
-- Crear backup completo en modo incremental
backup incremental level 0 database;
-- Verificar las propiedades del backup realizado
LIST BACKUP;
-- Crear un nuevo usuario, asignar como escritura por defecto el TABLESPACE TS_CLASERMAN y crear el modelo de datos de reserva de vuelos. Insertar datos.

-- Crear backup diferencial
backup incremental level 1 database;
-- Verificar las propiedades del backup realizado
LIST BACKUP;
-- Insertar mas filas en la tabla reserva
-- Crear backup  acumulativo
backup incremental level 1 cumulative database;

-- Borrar un backup: 
DELETE BACKUPSET N; -- donde N es el identificador del backup


report obsolete;

delete obsolete;