--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- Correspondencia: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 3. Redo log files
-- ************************************************************************************
-- 3.1 Vistas útiles
SELECT * FROM v$log;
-- Grupos: Indica el grupo al que pertenece el redo log, idealmente se deberían tener replicados
--      En este momento solo se dispone de un redo log por grupo
-- Thread: tiene relación con la instancia a la que pertenecen los redo log
-- Status: indica cual es redo log CURRENT, ACTIVE o INACTIVE
SELECT * FROM v$logfile;
-- Esta vista permite comprobar los archivos redo log

-- 3.2 Forzando el proceso Log switch
ALTER SYSTEM SWITCH LOGFILE; 
-- Se debe tener cuidado con este comando, no se debería abusar de su uso porque el proceso
-- ya trabaja de forma natural
SELECT * FROM v$log;

-- 3.3 Agrengando Data file a un grupo
ALTER DATABASE ADD LOGFILE MEMBER '/opt/oracle/oradata/FREE/abd/REDO01-B.LOG' TO GROUP 1;
ALTER DATABASE ADD LOGFILE MEMBER '/opt/oracle/oradata/FREE/abd/REDO02-B.LOG' TO GROUP 2;
ALTER DATABASE ADD LOGFILE MEMBER '/opt/oracle/oradata/FREE/abd/REDO03-B.LOG' TO GROUP 3;
-- verificando cambios
SELECT * FROM v$logfile;
-- El estado "INVALID" cambiará cuando exista un Switch log
ALTER SYSTEM SWITCH LOGFILE; 
SELECT * FROM v$log;
SELECT * FROM v$logfile;

--3.4 Agregando grupos
ALTER DATABASE ADD LOGFILE GROUP 4 
    ('/opt/oracle/oradata/FREE/abd/REDO04-A.LOG',
     '/opt/oracle/oradata/FREE/abd/REDO04-B.LOG') SIZE 200M;
-- Verificando
SELECT * FROM v$log;
SELECT * FROM v$logfile;
-- El nuevo grupo debería tener secuencia 0 y el estado en UNUSED
-- Los archivos redo log del grupo recién creado deberían estar en estado INVALID
-- Forzando Switch log
ALTER SYSTEM SWITCH LOGFILE; 
SELECT * FROM v$log;

-- 3.4 Borrando redo log de un grupo
-- Antes se debe validar que el grupo no se encuentre en estado "CURRENT"
SELECT * FROM v$log;
-- Forzar Switch log si es necesario
ALTER SYSTEM SWITCH LOGFILE; 
-- Borrando redo log
ALTER DATABASE DROP LOGFILE MEMBER '/opt/oracle/oradata/FREE/abd/REDO04-B.LOG';
-- verificando
SELECT * FROM v$log;
SELECT * FROM v$logfile;
-- Intentando borrar el otro redo log del grupo 4
ALTER DATABASE DROP LOGFILE MEMBER '/opt/oracle/oradata/FREE/abd/REDO04-A.LOG'; -- Falla
-- no es posible borrar el último miembro redo log de un grupo

-- 3.5 Borrando grupo redo log
ALTER DATABASE DROP LOGFILE GROUP 4;
-- verificando
SELECT * FROM v$log;
SELECT * FROM v$logfile;


-- ************************************************************************************
-- 3. Archive log files
-- ************************************************************************************
-- 3.1 Vistas útiles
SELECT * FROM V$DATABASE;
SHOW PARAMETER LOG_ARCHIVE_DEST;

-- 3.2 Definiendo directorio de archive log
/*
1. Abrir consola de Ubuntu y aplicar el siguiente comando para entrar a la consola del contenedor:
	docker exec -it oracle23ai bash

2. Navegar hacia el siguiente directorio:
	cd /opt/oracle/oradata/FREE/abd/

3. Crear carpeta en este directorio
	mkdir ARCHLOG
	
4. Salir sql plus 
	EXIT
	
5. Crear una coneoxión con SQL Plus en la consola de Ubuntu
	docker exec -it oracle23ai sqlplus sys/root as sysdba
	
6. Definir directorio para almacenar los Archived Log Files
	ALTER SYSTEM SET LOG_ARCHIVE_DEST_1='LOCATION=/opt/oracle/oradata/FREE/abd/ARCHLOG';
	
7. verificando el destino
	SHOW PARAMETER LOG_ARCHIVE_DEST;

8. Detener la base de datos: 
	SHUTDOWN IMMEDIATE;
	
9. iniciar la base de datos en modo MOUNT: 
	STARTUP MOUNT;
	
10.	Cambiar el modo de la base de datos 
	ALTER DATABASE ARCHIVELOG;
	
11. Habilitar el servicio de Oracle
	ALTER DATABASE OPEN;
	
12. Verificando el modo configurado en la base de datos
	SELECT * FROM V$DATABASE;
	
13. Cambiando el redo log activo para verificar si se crea un archive log
	SELECT * FROM v$log;
	ALTER SYSTEM SWITCH LOGFILE;
	
14. Salir de SQL Plus
	EXIT;

*/
