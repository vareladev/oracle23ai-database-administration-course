

-- Soy un comentario de línea :D

/*
Soy un comentario 
de bloque
*/

-- Creando tablas
DROP TABLE dep__;
CREATE TABLE dep__ ( --departamento
    id INT PRIMARY KEY,
    nombre VARCHAR2(40) NOT NULL 
);

-- Insertando datos
INSERT INTO dep__ VALUES(1, 'Recursos humanos');
INSERT INTO dep__ VALUES(2, 'Ventas');

SELECT id, nombre FROM dep__;
SELECT * FROM dep__;


UPDATE dep__ SET nombre = 'Recursos Humanos' WHERE id = 1;

DELETE FROM dep__ WHERE id = 2;

-- Llaves foráneas
CREATE TABLE empleado2 (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR2(50),
    id_departamento INT
);

ALTER TABLE empleado2 ADD FOREIGN KEY (id_departamento) REFERENCES dep__(id);

INSERT INTO empleado2 (nombre, id_departamento)
VALUES('Erick Varela', 1);

SELECT * FROM empleado2;

COMMIT;