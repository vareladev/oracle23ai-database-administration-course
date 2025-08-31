--****************************************************
-- Administracion de bases de datos
-- Autor: Erick Varela
-- Contacto: evarela@uca.edu.sv
-- Version: 1.3
--****************************************************

-----------------------------------------------------------
--  Ejemplo 5.1. Comentarios  

-- Soy un comentario de línea :D

/*
Soy un comentario 
de bloque
*/

-- Creando tablas
CREATE TABLE departamento ( 
    id INT PRIMARY KEY,
    nombre VARCHAR2(40) NOT NULL 
);

-----------------------------------------------------------
--  5.2. Explorando el proceso CRUD sobre los datos

-- Insertando datos
INSERT INTO dep__ VALUES(1, 'Recursos humanos');
INSERT INTO dep__ VALUES(2, 'Ventas');

-- Consultando datos
SELECT id, nombre FROM dep__;
SELECT * FROM dep__;

-- Actualizando datos
UPDATE dep__ SET nombre = 'Recursos Humanos' WHERE id = 1;

-- Eliminando datos
DELETE FROM dep__ WHERE id = 2;

-----------------------------------------------------------
--  5.3. Definiendo llaves foráneas
CREATE TABLE empleado (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR2(50),
    id_departamento INT
);

ALTER TABLE empleado2 ADD FOREIGN KEY (id_departamento) REFERENCES dep__(id);

INSERT INTO empleado2 (nombre, id_departamento)
VALUES('Erick Varela', 1);

SELECT * FROM empleado2;

-----------------------------------------------------------
--  5.4. Visualizando datos en SQL plus

-----------------------------------------------------------
--  5.5. Confirmando cambios
COMMIT;

-----------------------------------------------------------
--  5.6. Declaración de variables: explícita, implícita y constantes

DECLARE
    fecha_Contrato date; 
    puesto varchar2(80) := 'Salesman';
    empleado_activo boolean; 
    proporcion_bono constant number(3,2) := 1.5;
BEGIN 
    DBMS_OUTPUT.PUT_LINE(proporcion_bono);
END;

-----------------------------------------------------------
--  5.7. Salida Estándar

--  Opción 1: 
--  set serveroutput off;
--  Opción 2:
--  Ir a ver > Salida DBMS > click en el "más" y conectar.

-----------------------------------------------------------
--  5.8. Estructuras de control de flujo
--  5.8.1. Instrucción IF básica
DECLARE
	nota DECIMAL(4,2) := 5.01;
BEGIN
	IF nota > 6.0 THEN
		DBMS_OUTPUT.PUT_LINE('Aprobado'||nota);
	ELSE
		DBMS_OUTPUT.PUT_LINE('Reprobado');
	END IF;
END;
   
--  5.8.2. Instrucción IF/ELSIF
DECLARE
	nota CHAR(1);
BEGIN
	nota := 'A';
	IF nota = 'A' THEN
		DBMS_OUTPUT.PUT_LINE('Excelente');
	ELSIF nota = 'B' THEN
		DBMS_OUTPUT.PUT_LINE('Muy bien');
	ELSIF nota = 'C' THEN
		DBMS_OUTPUT.PUT_LINE('Bien');
	ELSIF nota = 'D' THEN
		DBMS_OUTPUT. PUT_LINE('deficiente');
	ELSIF nota = 'F' THEN
		DBMS_OUTPUT.PUT_LINE('Muy deficiente');
	ELSE
		DBMS_OUTPUT.PUT_LINE('Formato no permitido');
	END IF;
END;

--  5.8.3. Instrucción CASE 
DECLARE
	nota CHAR(1);
BEGIN
	nota := &nota;
    CASE nota  
		WHEN 'A' THEN
			DBMS_OUTPUT.PUT_LINE('Excelente');
		WHEN 'B' THEN
			DBMS_OUTPUT.PUT_LINE('Muy bien');
		WHEN 'C' THEN
			DBMS_OUTPUT.PUT_LINE('Bien');
		WHEN 'D' THEN
			DBMS_OUTPUT. PUT_LINE('deficiente');
		WHEN 'F' THEN
			DBMS_OUTPUT.PUT_LINE('Muy deficiente');
		ELSE
			DBMS_OUTPUT.PUT_LINE('Formato no permitido');
	END CASE;
END;

--  5.8.4. Instrucción LOOP
DECLARE
	x NUMBER := 0;
BEGIN
	LOOP
        x := x + 1;
		DBMS_OUTPUT.PUT_LINE ('LOOP:  x = ' || x);
		IF x > 4 THEN
			EXIT;
		END IF;
    END LOOP;
END;

--  5.8.5. Estructura CONTINUE/BREAK
DECLARE
	x NUMBER := 0;
BEGIN
	LOOP
        x := x + 1;
        IF x = 2 THEN
            CONTINUE;
        END IF;
		DBMS_OUTPUT.PUT_LINE ('LOOP:  x = ' || x);
		IF x > 4 THEN
			EXIT;
		END IF;
    END LOOP;
END;

--  5.8.6. Estructura CONTINUE/BREAK WHEN
DECLARE
	x NUMBER := 0;
BEGIN
	LOOP
        x := x + 1;
        CONTINUE WHEN x = 2;
		DBMS_OUTPUT.PUT_LINE ('LOOP:  x = ' || x);
		EXIT WHEN x > 4;
    END LOOP;
END;

--  5.8.7. Instrucción WHILE
DECLARE
	x NUMBER := 0;
BEGIN
	WHILE x <= 4 LOOP
        x := x + 1;
        CONTINUE WHEN x = 2;
		DBMS_OUTPUT.PUT_LINE ('LOOP:  x = ' || x);
    END LOOP;
END;

--  5.8.8. Instruccion FOR
BEGIN
	FOR x IN 1..5 LOOP
        CONTINUE WHEN x = 2;
		DBMS_OUTPUT.PUT_LINE ('LOOP:  x = ' || x);
    END LOOP;
END;