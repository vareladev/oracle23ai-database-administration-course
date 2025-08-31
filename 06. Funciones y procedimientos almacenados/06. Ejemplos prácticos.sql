--****************************************************
-- Administración de bases de datos
-- Autor: Erick Varela
-- Contacto: evarela@uca.edu.sv
-- Version: 1.0
--****************************************************

--****************************************************
-- Funciones
--****************************************************
-- Sintaxis básica de las funciones
/*
CREATE OR REPLACE FUNCTION <nombre_funcion> 
	(param1 TYPE, param2 TYPE, ...)
RETURN TYPE
AS 
	-- Variable declaration area
BEGIN
	-- Function body
END;
*/

--****************************************************
-- 6.1  Crear una función que reciba como parámetro un numero entero mayor a cero
--      La función retornará un número aleatorio entre 1 y el número ingresado.

-- Seleccionar un numero aleatorio en un rango de 1 a 10
SELECT round(dbms_random.VALUE() * (10 - 1)) + 1 aleatorio FROM dual;

-- Creando función 

-- ejecutando una función

-- eliminando funcion 


--****************************************************
-- 6.2. Funciones escalares. 
--      Crear una función que reciba el id de una factura 
--      y retorne el total de la factura

-- 	Creando la consulta que se necesita para poder realizar la tarea

-- Creando función

-- ejecutando función

-- ejecutando función para complementar la información de una tabla


--****************************************************
-- 6.3. Funciones tipo tabla.
--      Crear una función que retorne el detalle de cada factura, 
--      el resultado debe mostrar el nombre del cliente, 
--      del vendedor y el total de cada factura.
   
-- 	Creando la consulta que se necesita para poder realizar la tarea
       
--  Creando un objeto para contener cada fila de la tabla 

-- Creando una colección para contener los objetos de tipo fila

-- Ejecutando función

--****************************************************
-- Procedimientos almacenados
--****************************************************
-- Sintaxis básica de los procedimientos almacenados
/*
CREATE OR REPLACE PROCEDURE <nombre> 
	(param1 IN|OUT TYPE, param2 IN|OUT TYPE...)
IS 
	-- Variable declaration area
BEGIN
	-- Function body area
EXCEPTION 
	-- Exception management area
END;
*/

--****************************************************
--  6.4.    Crear un procedimiento almacenado que reciba como parámetro un numero entero mayor a cero. 
--          Debe mostrar en consola un número aleatorio entre 1 y el número ingresado.

-- Seleccionar un numero aleatorio en un rango de 1 a 10
SELECT round(dbms_random.VALUE() * (10 - 1)) + 1 aleatorio FROM dual;

-- Creando procedimiento almacenado

-- Ejecutando procedimiento almacenado
-- SET SERVEROUTPUT ON;

-- Eliminando procedimiento

-- 6.5.     Crear un procedimiento almacenado con 3 parámetros, el primero (de entrada)
--          es un número entre 1 y 12 que representa un mes del año, el segundo parámetro
--          (salida) almacenará un id de empleado, y el tercer (salida) almacenará el calculo de ventas. 
--          El procedimiento calculará las ventas realizadas por cada empleado durante el mes definido en el primer parámetro
--          y retornará el id del empleado con mayores ventas y el total ventido

-- Creando consulta que calcula ventas por empleado

-- Creando procedimiento




