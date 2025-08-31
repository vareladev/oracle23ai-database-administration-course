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

-- iniciar una conexión y crear la siguiente tabla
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
-- Ubicación del archivo:
-- "C:\Oracle23ai\diag\rdbms\free\free\trace\alert_free.log"
-- En Docker, la ruta del archivo es: /opt/Oracle23ai/diag/rdbms/free/free/trace/alert_free.log
-- en SQL PLUS ejecutar: startup;
-- ir al archivo "alert_backup.log" y verificar los cambios
-- En SQL Developer: iniciar una nueva conexión con system y verificar los datos creados anteriormente.

-- 1.2 Backup en frio modo NOARCHIVELOG
-- 1.2.1 Consultas útiles
ARCHIVE LOG LIST;
SELECT log_mode FROM v$database;
-- Verificar que la base de datos se encuentre en modo NOARCHIVELOG

-- abrir SQL PLUS e iniciar una conexión con SYS
-- SHUTDOWN IMMEDIATE;
-- Ir a "C:\Oracle23ai\" y crear un directorio llamado "orabackup"
-- Ir a "C:\Oracle23ai\" y copiar manualmente todo el contenido en la carpeta "oradata". Tambien, es importante copiar TODOS los archivos que hayamos creado fuera del directorio oradata, de lo contrario el proceso de recuperación fallará.
-- Iniciar la base de datos: STARTUP;

-- ir a la conexión en SQL Developer e insertar el siguiente contenido en la tabla creada previamente:
INSERT INTO PRODUCTO VALUES (6,'Salmón ahumado Gravad','12 - paq. 500 g',32.00);
INSERT INTO PRODUCTO VALUES (7,'Chocolate holandés','10 paq.',12.75);
INSERT INTO PRODUCTO VALUES (8,'Manzanas secas Manjimup','50 - paq. 300 g',53.00);
INSERT INTO PRODUCTO VALUES (9,'Bollos de pan de Wimmer','20 bolsas x 4 porc.',33.25);
INSERT INTO PRODUCTO VALUES (10,'Salsa verde original Frankfurter','12 cajas',12.00);
COMMIT

-- Ir al sistema de archivos y borrar dos datafiles
-- Esperar a que el gestor detecte los errores, notar que por el modo de funcionamiento de Oracle, que almacena los cambios en memoria, el fallo no se detectará inmediatamente, es posible generar la detección del fallo, dando una vuelta al ciclo de trabajo de los redo log files con la instrucción ALTER SYSTEM SWITCH LOGFILE; 
-- En SQL plus:
-- SHUTDOWN IMMEDIATE;
-- SHUTDOWN ABORT;
-- Luego, eliminar todos los directorios manualmente
-- Copiar los directorios desde la carpeta "orabackup" hacia "oradata"
-- STARTUP;

