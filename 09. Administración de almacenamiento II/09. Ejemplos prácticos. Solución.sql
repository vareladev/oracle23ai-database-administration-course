--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- Contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
/*
9.2, 9.3. Realizar un proceso de multiplexación de controlfiles para asegurar una gestión adecuada de estos archivos. Explorar las pasos para poder incluir un nuevo control file en el entorno de Oracle Database.
*/
-- Vistas útiles
SELECT * FROM V$CONTROLFILE;
SELECT * FROM V$DATABASE;

/*
Procedimiento para crear un nuevo control file
1. Abrir SQL Plus e iniciar sesión:
	Usuario: SYS AS SYSDBA 
	Contraseña: <Ingresar contraseña de administrador>
	
2. Crear un archivo PFILE a partir del archivo SPFILE de Oracle:
	CREATE PFILE='C:\Oracle23ai\oradata\FREE\abd\init.ora' FROM SPFILE;
	
3. Apagar la instancia de base de datos
	SHUTDOWN IMMEDIATE;

4. Copiar manualmente un archivo control file, pegar el archivo en la carpeta "/abd/". Renombrar el archivo copiado como 'ABDCONTROL01.CTL'

5. Abrir con un editor de texto el archivo PFILE creado en el paso 2, y agregar la ruta del nuevo control file.
	"*.control_files='C:\Oracle\oradata\ORCL\control01.ctl','C:\Oracle\oradata\ORCL\control02.ctl','C:\Oracle\oradata\ORCL\seccion01\controlfile_backup\ABDCONTROL01.CTL'"

6. Probar la configuración, para ello, iniciar la base de datos utilizando el archivo PFILE. 
	STARTUP PFILE='C:\Oracle23ai\oradata\FREE\abd\init.ora';

7. Si la base de datos inicia sin problemas, la configuración ha sido aplicada correctamente, es posible verificar la configuración con la siguiente instrucción:
	SHOW PARAMETER CONTROL;

8. Apagar la instancia de base de datos
	SHUTDOWN IMMEDIATE;
	
9. Actualizar el archivo SPFILE a partir del archivo PFILE creado en el paso 2.
	CREATE SPFILE FROM PFILE='C:\Oracle23ai\oradata\FREE\abd\init.ora';
	
10. Apagar la instancia de base de datos
	SHUTDOWN IMMEDIATE;
	
11. Iniciar la base de datos
	STARTUP;

*/


-- ************************************************************************************
-- 9.4. Realizar algunas operaciones básicas para gestionar un tablespace UNDO

-- 9.4.1. Mostrando datos generales del tablespace UNDO
SHOW PARAMETERS UNDO;
-- undo_management AUTO, antiguamente se hacía manual y era una tarea dificil para el administrador
-- undo_retention: Tiempo minimo que un dato se almacenará en UNDO
-- undo_tablespace: tablespace definido como UNDO

-- Mostrando lista de tablespaces y verificando el tablespace UNDO
SELECT * FROM DBA_TABLESPACES;

-- 9.4.2. Creando un tablespace UNDO
CREATE UNDO TABLESPACE ABD_UNDO 
DATAFILE 'C:\Oracle23ai\oradata\FREE\abd\ABD_UNDO.DBF'
SIZE 64M AUTOEXTEND ON NEXT 8M MAXSIZE 256M;
.
SELECT * FROM DBA_TABLESPACES;

-- 9.4.3. Seleccionando otro tablespace UNDO
ALTER SYSTEM SET UNDO_TABLESPACE=ABD_UNDO SCOPE=BOTH;
/*
NOTA:
El parámetro SCOPE especifica cómo y dónde se aplicará el cambio. Puede tener tres posibles valores:

MEMORY: Aplica el cambio solo en la instancia actual, lo que significa que cuando la instancia se reinicie, la configuración se perderá.
SPFILE: Guarda el cambio en el archivo de parámetros de la base de datos (SPFILE), por lo que se aplicará cuando se reinicie la base de datos.
BOTH: Aplica el cambio de inmediato en la memoria y también lo guarda en el archivo SPFILE, por lo que será persistente después de reiniciar la base de datos.
*/

-- 9.4.4. Configurando la retención
ALTER SYSTEM SET UNDO_RETENTION=1200;
SHOW PARAMETERS UNDO;
-- Configurando la retención de datos eliminados hasta 20 minutos
-- Se debe tener cuidado con esta configuración 
-- el tipo de configuración por defecto no garantiza que se cumpla el tiempo porque
-- Oracle prioriza la ejecución de consultas CRUD sobre el proceso de almacenamiento UNDO

-- 9.4.5. Configurando el tablespace UNDO para que se garantice el tiempo de almacenamiento de datos eliminados
ALTER TABLESPACE ABD_UNDO RETENTION GUARANTEE; 
SHOW PARAMETERS UNDO;
-- Esta configuración prioriza el tiempo de almacenamiento, si nos quedamos sin espacio
-- y se realiza una consulta que actualiza datos, la consulta fallará

-- 9.4.6. Eliminando un tablespace UNDO
SELECT * FROM DBA_TABLESPACES;
ALTER SYSTEM SET UNDO_TABLESPACE=UNDOTBS1 SCOPE=BOTH;
ALTER SYSTEM SET UNDO_RETENTION=900;
ALTER TABLESPACE ABD_UNDO RETENTION NOGUARANTEE; 
DROP TABLESPACE ABD_UNDO INCLUDING CONTENTS AND DATAFILES;
SHOW PARAMETERS UNDO;

