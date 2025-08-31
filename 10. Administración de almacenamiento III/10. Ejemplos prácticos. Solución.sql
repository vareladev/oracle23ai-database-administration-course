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
SELECT * FROM v$log;

-- 3.3 Agrengando Data file a un grupo
ALTER DATABASE ADD LOGFILE MEMBER 'C:\Oracle23ai\oradata\FREE\abd\REDO01-B.LOG' TO GROUP 1;
ALTER DATABASE ADD LOGFILE MEMBER 'C:\Oracle23ai\oradata\FREE\abd\REDO02-B.LOG' TO GROUP 2;
ALTER DATABASE ADD LOGFILE MEMBER 'C:\Oracle23ai\oradata\FREE\abd\REDO03-B.LOG' TO GROUP 3;
-- verificando cambios
SELECT * FROM v$logfile;
-- El estado "INVALID" cambiará cuando exista un Switch log
ALTER SYSTEM SWITCH LOGFILE; 
SELECT * FROM v$log;
SELECT * FROM v$logfile;

--3.4 Agregando grupos
ALTER DATABASE ADD LOGFILE GROUP 4 
    ('C:\Oracle23ai\oradata\FREE\abd\REDO04-A.LOG',
     'C:\Oracle23ai\oradata\FREE\abd\REDO04-B.LOG') SIZE 200M;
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
ALTER DATABASE DROP LOGFILE MEMBER 'C:\Oracle23ai\oradata\FREE\abd\REDO04-B.LOG';
-- verificando
SELECT * FROM v$log;
SELECT * FROM v$logfile;
-- Intentando borrar el otro redo log del grupo 4
ALTER DATABASE DROP LOGFILE MEMBER 'C:\Oracle23ai\oradata\FREE\abd\REDO04-A.LOG'; -- Falla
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
-- Crear una nueva carpeta llamada 'ARCHLOG' en el directorio 'C:\Oracle23ai\oradata\FREE\abd\'
ALTER SYSTEM SET LOG_ARCHIVE_DEST_1='LOCATION=C:\Oracle23ai\oradata\FREE\abd\ARCHLOG\';
-- verificando el destino
SHOW PARAMETER LOG_ARCHIVE_DEST;

-- 3.3 Configurando base de datos en modo ARCHIVELOG
-- NOTA: el proceso se debe realizar en SQL PLUS
/* 	
	1. Iniciar sesión en SQL plus
	2. Detener la base de datos: SHUTDOWN IMMEDIATE;
	3. iniciar la base de datos en modo MOUNT: STARTUP MOUNT;
	6. ALTER DATABASE ARCHIVELOG;
	7. ALTER DATABASE OPEN;
	7. SELECT * FROM V$DATABASE;
-- Cambiando el redo log activo para verificar si se crea un archive log
	8. SELECT * FROM v$log;
	9. ALTER SYSTEM SWITCH LOGFILE;
*/
