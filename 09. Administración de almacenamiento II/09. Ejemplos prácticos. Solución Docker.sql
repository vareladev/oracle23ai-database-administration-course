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
Procedimiento para crear una copia manual de un  controlfile

1. Abrir la terminal de Linux y acceder al usuario root: 
	sudo su 

2. Abrir SQL Plus e iniciar sesión:
	docker exec -it oracle23ai sqlplus sys/root as sysdba
	
3. Apagar la instancia de base de datos
	SHUTDOWN IMMEDIATE;
	
4. Salir sql plus 
	EXIT;
	
5. En la terminal de Ubuntu, entrar al bash del contenedor.
	docker exec -it oracle23ai bash
	
6. En Bash, navegar hasta el directorio '/opt/oracle/oradata/FREE/'
	cd /opt/oracle/oradata/FREE/
	
7. Si no se ha creado aún, crear una carpeta llamada "abd"
	mkdir abd

8. Copiar manualmente el archivo 'control01.ctl' disponible en '/opt/oracle/oradata/FREE/' en otro directorio. Renombrar el archivo copiado como 'control01dkr.ctl'
	cp control01.ctl ./abd/control01dkr.ctl
	
9. Salir de bash
	exit
	
10. Abrir SQL Plus e iniciar sesión:
	docker exec -it oracle23ai sqlplus sys/root as sysdba

11. Iniciar el motor de base de datos
	STARTUP;
	
*/

/*

Procedimiento para agregar un control file al entorno de Oracle

1. En SQL Plus con una conexión con el usuario SYS iniciada, crear un archivo PFILE a partir del archivo SPFILE de Oracle:
	CREATE PFILE='/opt/oracle/oradata/FREE/abd/init.ora' FROM SPFILE;
	
2. Apagar la instancia de base de datos
	SHUTDOWN IMMEDIATE;
	
3. Salir sql plus 
	EXIT;
	
4. En la terminal de Ubuntu, entrar al bash del contenedor.
	docker exec -it oracle23ai bash
	
5. En Bash, navegar hasta el directorio '/opt/oracle/oradata/FREE/abd/'
	cd /opt/oracle/oradata/FREE/abd/
	
6. Abrir el archivo 'init.ora' con el comando cat
	cat init.ora
	
7. Copiar en el portapapeles todo el contenido y pegarlos en un editor de texto

8. Editar la sección de control files disponibles, agregando el control file copiado anteriormente, por ejemplo:

*.control_files='/opt/oracle/oradata/FREE/control01.ctl','/opt/oracle/oradata/FREE/control02.ctl','/opt/oracle/oradata/FREE/abd/control01dkr.ctl'

9. Crear un nuevo archivo con el comando 'cat'
	cat > 'init2.ora'

9. Copiar en el portapapeles todo el contenido del editor de texto con los cambios implementados y pegarlo en el archivo creado con cat 

10. salir de cat con la combinación de teclado Ctrl+D

11. Salir del bash
	exit

12. Abrir SQL Plus e iniciar sesión:
	docker exec -it oracle23ai sqlplus sys/root as sysdba
	
13. Probar la configuración, para ello, iniciar la base de datos utilizando el archivo PFILE. 
	STARTUP PFILE='/opt/oracle/oradata/FREE/abd/init2.ora';
	
14. Si la base de datos inicia sin problemas, la configuración ha sido aplicada correctamente, es posible verificar la configuración con la siguiente instrucción:
	SHOW PARAMETER CONTROL;

15. Apagar la instancia de base de datos
	SHUTDOWN IMMEDIATE;
	
16. Actualizar el archivo SPFILE a partir del archivo PFILE creado en el paso 2.
	CREATE SPFILE FROM PFILE='/opt/oracle/oradata/FREE/abd/init2.ora';
	
17. Apagar la instancia de base de datos
	SHUTDOWN IMMEDIATE;
	
18. Iniciar la base de datos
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
DATAFILE '/opt/oracle/oradata/FREE/abd/ABD_UNDO.DBF'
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



