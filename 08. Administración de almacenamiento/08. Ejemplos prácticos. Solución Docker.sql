--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- Correspondencia: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- 1. Vistas útiles
SELECT * FROM DBA_TABLESPACES;
SELECT * FROM DBA_DATA_FILES;
SELECT * FROM DBA_TEMP_FILES;
SELECT * FROM V$DATAFILE;
SELECT * FROM V$TEMPFILE;
SELECT * FROM DBA_FREE_SPACE;

--/////////////////////////////////////////////////
8/*
NOTA: Para crear directorio /abd/ en una implementacion basada en docker, seguir los siguientes pasos:
1. Iniciar el contenedor de Oracle23ai en Docker. Esperar a que el estado de la base de datos sea "healthy".
2. En la consola de ubuntu, acceder al contenedor a través de bash:

docker exec -it oracle23ai bash

3. Navegar hacia el directorio principal de la instancia de base de datos

cd /opt/oracle/oradata/FREE/

4. Crear directorio:

mkdir dba 

5. Salir de bash

exit 


*/

-- 2. Creando tablespace
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS
DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO.DBF'
SIZE 10M;
-- Comprobar en el directorio que en efecto, se ha creado el archivo

-- 2.1. Borrando tablespace
DROP TABLESPACE TS_EMPLEADOS;
   
-- 3. Creando tablespace con múltiples datafiles
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS
DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO_1.DBF' SIZE 10M,
'/opt/oracle/oradata/FREE/abd/DF_EMPLEADO_2.DBF' SIZE 5M;

-- 3.1 Modificando el tamaño de un tablespace
-- 3.1.1    Creando un nuevo datafile
ALTER TABLESPACE TS_EMPLEADOS
ADD DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO_3.DBF' SIZE 10M;
SELECT * FROM DBA_DATA_FILES;

-- 3.1.2    Agregando datafiles creados previamente
ALTER TABLESPACE TS_EMPLEADOS
ADD DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO.DBF';
SELECT * FROM DBA_DATA_FILES;

-- 3.1.3    Modificando el tamaño de un datafile
ALTER DATABASE DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO_3.DBF' RESIZE 15M;
SELECT * FROM DBA_DATA_FILES;

DROP TABLESPACE TS_EMPLEADOS
   INCLUDING CONTENTS AND DATAFILES;
   
-- 4. Administrando extensiones y segmentos: AUTOALLOCATE
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS
DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO.DBF'
SIZE 10M
EXTENT MANAGEMENT LOCAL AUTOALLOCATE; 
-- Opcion por defecto
-- posibles extensiones: 64K, 1M, 8M, 64M
-- Alternativa: crear TB con tamaño fijo: EXTENT LOCAL UNIFORM SIZE xM

CREATE TABLE EMP__ (
    id INT PRIMARY KEY,
    nombre VARCHAR2(50)
)
TABLESPACE TS_EMPLEADOS
STORAGE (INITIAL 100K);
-- Para elegir el tamaño de la extensión se elige la de menor valor entre dos posibles opciones
-- Para esta tabla se necesitarán 2 extensiones de 64K. 2*64k=128K

SELECT * FROM DBA_SEGMENTS WHERE SEGMENT_NAME = 'EMP__';
-- Se han creado 2 extensiones
-- Se han creado 16 bloques porque cada bloque tiene 8K, 8K*2extensiones=16bloques
SELECT * FROM DBA_EXTENTS WHERE SEGMENT_NAME = 'EMP__';

DROP TABLE EMP__;
DROP TABLESPACE TS_EMPLEADOS
   INCLUDING CONTENTS AND DATAFILES;
   
-- 5. Administrando extensiones y segmentos: UNIFORM
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS
DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO.DBF'
SIZE 10M
EXTENT MANAGEMENT LOCAL UNIFORM SIZE 1M; 

CREATE TABLE EMP__ (
    id INT PRIMARY KEY,
    nombre VARCHAR2(50)
)
TABLESPACE TS_EMPLEADOS
STORAGE (INITIAL 100K);

SELECT * FROM DBA_SEGMENTS WHERE SEGMENT_NAME = 'EMP__';
SELECT * FROM DBA_EXTENTS WHERE SEGMENT_NAME = 'EMP__';

DROP TABLE EMP__;
DROP TABLESPACE TS_EMPLEADOS
   INCLUDING CONTENTS AND DATAFILES;
   
-- 6. Modificando el estado de un tablespace
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS
DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO.DBF'
SIZE 10M;

CREATE TABLE EMP__ (
    id INT PRIMARY KEY,
    nombre VARCHAR2(50)
)
TABLESPACE TS_EMPLEADOS;

INSERT INTO EMP__ VALUES (1, 'Margaret Summers');
SELECT * FROM EMP__;

-- 6.1 Modo READ ONLY
ALTER TABLESPACE TS_EMPLEADOS READ ONLY;
SELECT * FROM EMP__;
INSERT INTO EMP__ VALUES (2, 'Lilly Mcgee'); --error
UPDATE EMP__ SET nombre = 'Margaret Summers H.' WHERE id = 1; --error

-- 6.1 Modo READ WRITE
ALTER TABLESPACE TS_EMPLEADOS READ WRITE;

-- 6.2 Modo OFFLINE
ALTER TABLESPACE TS_EMPLEADOS OFFLINE NORMAL;
COMMIT; 
SELECT * FROM EMP__; -- error

-- 6. Modo Online
ALTER TABLESPACE TS_EMPLEADOS ONLINE;
DROP TABLESPACE TS_EMPLEADOS
   INCLUDING CONTENTS AND DATAFILES;

-- 7. Tablespaces autoextendibles
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS
DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO.DBF'
SIZE 1M
AUTOEXTEND ON NEXT 1M
MAXSIZE 100M; -- por defecto: no autoextendibles

CREATE TABLE EMP__ (
    nombre CHAR(256)
)
TABLESPACE TS_EMPLEADOS;

BEGIN
    FOR i IN 1..3072 LOOP
        INSERT INTO EMP__ VALUES ('empleado');
    END LOOP;
END;

-- 7.1  Modificando configuración del datafile
ALTER DATABASE DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO.DBF' AUTOEXTEND OFF;
-- Volver a ejecutar el loop ¿que sucede?

DROP TABLESPACE TS_EMPLEADOS
   INCLUDING CONTENTS AND DATAFILES;

-- NOTA es posible reducir el tamaño de un datafile, siempre que tenga espacio disponible.
ALTER TABLESPACE TS_EMPLEADOS
ADD DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO_1.DBF' SIZE 10M;

ALTER DATABASE DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO_1.DBF' RESIZE 5M;
ALTER DATABASE DATAFILE '/opt/oracle/oradata/FREE/abd/DF_EMPLEADO_1.DBF' RESIZE 512K; --falla


-- 8. Tarea: 
--      1. Investigar como mover un datafile a otro directorio
--      2. Investigar como renombrar un datafile

--9. Tablespaces temporales



