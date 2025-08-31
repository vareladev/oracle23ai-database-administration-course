--****************************************************
-- Administración de bases de datos: introducción
-- Autor: Erick Varela
-- Correspondencia: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

/*
SQL en Oracle 
Comentario de línea
*/

--Creando tablas
CREATE TABLE materia(
    codigo INT PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL,
    uv INT DEFAULT 4
);

INSERT INTO materia (codigo, nombre, uv) VALUES(1010, 'Bases de datos II',4);
INSERT INTO materia (codigo, nombre, uv) VALUES(1011, 'Programacion web',5);
INSERT INTO materia (codigo, nombre, uv) VALUES(1009, 'Bases de datos',4);
INSERT INTO materia (codigo, nombre, uv) VALUES(1008, 'Programación orientada a objetos',5);

--seleccionando datos
SELECT codigo, nombre, uv FROM materia;
--opcionalmente
SELECT * FROM materia;

--actualizando datos
UPDATE materia SET nombre = 'Administración de bases de datos'
WHERE codigo = 1010;

--llaves foraneas
CREATE TABLE evaluacion(
  ident INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre VARCHAR2(50),
  codigo_materia INT
);

ALTER TABLE evaluacion ADD FOREIGN KEY (codigo_materia) REFERENCES materia(codigo);

--eliminando datos
DELETE FROM materia WHERE codigo = 1008;
SELECT * FROM materia;
COMMIT




--Tabla DUAL
--Definición
/*Tabla de soporte, creada al momento de instalar Oracle.
Pertenece al diccionario de datos por lo tanto, es propiedad del usuario SYS.*/

SELECT *  FROM dual;

--Utilidad
--Mostrar datos
SELECT 1 FROM DUAL;

--Calcular operaciones aritmeticas
SELECT (2+3)/2 FROM dual;

--Mostrar el usuario conectado
SELECT USER FROM dual;

--Mostrar fechas
SELECT SYSDATE FROM dual;