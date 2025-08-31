--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- Correspondencia: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

-- ************************************************************************************
-- 1. Administración de privilegios
-- ************************************************************************************
-- Creando tablespaces
CREATE SMALLFILE TABLESPACE TS_EMPLEADOS_CLASE_13
DATAFILE 'C:\Oracle23ai\oradata\FREE\abd\DF_EMPLEADOS_CLASE_13.DBF'
SIZE 10M;

-- Creando dos usuarios
CREATE USER administrador
    IDENTIFIED BY root
    DEFAULT TABLESPACE TS_EMPLEADOS_CLASE_13
    TEMPORARY TABLESPACE TEMP
    QUOTA 1M ON TS_EMPLEADOS_CLASE_13;
	
CREATE USER empleado
    IDENTIFIED BY root
    DEFAULT TABLESPACE TS_EMPLEADOS_CLASE_13
    TEMPORARY TABLESPACE TEMP
    QUOTA 1M ON TS_EMPLEADOS_CLASE_13;


-- Privilegios ADMINISTRADOR 
GRANT CONNECT TO administrador WITH ADMIN OPTION;
GRANT SELECT ON empleado.producto TO administrador;
GRANT UPDATE (nombre, descripcion) ON empleado.producto TO administrador;

-- Privilegios EMPLEADO
GRANT CREATE SESSION TO empleado;
GRANT CREATE TABLE TO empleado;

-- ************************************************************************************
-- 2. Administración de roles
-- ************************************************************************************

-- 2.1 vistas útiles
SELECT * FROM DBA_ROLES;

-- 2.2 Creando rol para el administrador
CREATE ROLE rol_admin;
CREATE ROLE rol_empleado;

-- 2.3 Asignando privilegios al rol
GRANT CONNECT TO rol_admin;
GRANT SELECT ON empleado.producto TO rol_admin;
GRANT UPDATE (nombre, descripcion) ON empleado.producto TO rol_admin;

GRANT CREATE SESSION TO rol_empleado;
GRANT CREATE TABLE TO rol_empleado;

-- 2.4 Asignando rol al usuario "administrador"
GRANT rol_admin TO administrador;
GRANT rol_empleado TO empleado;

-- Verificando acciones


-- ************************************************************************************
-- 3. Administración de perfiles
-- ************************************************************************************
-- 3.1 vistas útiles
SELECT * FROM V$PARAMETER;
SELECT * FROM DBA_PROFILES;
-- En caso de tener la necesidad de editar este parámetro:
ALTER SYSTEM SET RESOURCE_LIMIT = TRUE;
-- Nota: si la instrucción anterior muestra el error ORA-65096: nombre de usuario o rol común no válido
-- Ejecutar la siguiente instrucción
ALTER SESSION SET "_ORACLE_SCRIPT"=true;  

-- 3.2 Creando perfiles con parámeteros de tipo KERNEL
CREATE PROFILE prueba LIMIT
SESSIONS_PER_USER 1
CONNECT_TIME 2;

-- 3.2.1 Modificando un perfil
ALTER PROFILE prueba LIMIT IDLE_TIME 1;
SELECT * FROM DBA_PROFILES WHERE PROFILE = 'PRUEBA';

-- 3.2.2 Eliminando un perfil
DROP PROFILE prueba;

-- 3.4 Crear el perfile "perfil_admin" y configurar algunos parámetros de KERNEL
-- Crear un usuario con los parámetros opcionales por defecto, otorgar permisos para conectarse a la base
-- de datos y crear recursos
CREATE PROFILE perfil_admin LIMIT
SESSIONS_PER_USER 1
CONNECT_TIME 2
IDLE_TIME 1;

ALTER USER ADMINISTRADOR PROFILE perfil_admin;
    

-- 3.5 Perfiles con parámetros de PASSWORD.
-- Modificar el perfil "perfil_admin" con algunos parámetros de tipo PASSWORD
ALTER PROFILE perfil_admin LIMIT
    FAILED_LOGIN_ATTEMPTS 3
    PASSWORD_LOCK_TIME 1/1440
    PASSWORD_LIFE_TIME 90 -- Nota: este parámetro se define en días
    PASSWORD_GRACE_TIME 30 -- Nota: este parámetro se define en 
    PASSWORD_REUSE_TIME 30
    PASSWORD_REUSE_MAX 1;
    
-- 3.5.1 Realizar 3 conexiones fallidas con el usuario "ADMINISTRADOR" y verificar el efecto
SELECT * FROM DBA_USERS WHERE username='ADMINISTRADOR';
ALTER USER ADMINISTRADOR ACCOUNT UNLOCK;

-- 3.6 parámetro PASSWORD_VERIFY_FUNCTION 
CREATE OR REPLACE FUNCTION password_check (
    username VARCHAR2,
    password VARCHAR2,
    old_password VARCHAR2
)
RETURN BOOLEAN 
IS
BEGIN
    -- Validar que la contraseña tenga al menos 10 caracteres
    IF LENGTH (password)< 10 THEN
        RAISE_APPLICATION_ERROR (-20001, 'La contraseña debe contener al menos 10 caracteres para ser válidad');
    END IF;

    -- Validar que la contraseña tenga al menos un número
    IF NOT REGEXP_LIKE (password, '[0-9]') THEN
        RAISE_APPLICATION_ERROR (-20002, 'La contraseña debe contener al menos 1 digito entre 0 y 9');
    END IF;
    
    -- Validar que la contraseña tenga al menos una letra mayuscula
    IF NOT REGEXP_LIKE (password, '[A-Z]') THEN
        RAISE_APPLICATION_ERROR (-20003, 'La contraseña debe contener al menos 1 letra mayuscula');
    END IF;
    
    -- Validar que la contraseña tenga al menos una letra mayuscula
    IF NOT REGEXP_LIKE (password, '[a-z]') THEN
        RAISE_APPLICATION_ERROR (-20004, 'La contraseña debe contener al menos 1 letra minuscula');
    END IF;
    
    RETURN TRUE;
END;



ALTER PROFILE perfil_admin LIMIT
    PASSWORD_VERIFY_FUNCTION password_check;
    
-- Borrando perfil
DROP PROFILE desarrollo;-- falla
DROP PROFILE desarrollo CASCADE;
DROP USER desarrollador CASCADE;


