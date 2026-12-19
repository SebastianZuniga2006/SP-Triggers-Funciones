/*
-- SOBRE LA BASE DE DATOS BANCO 

1. Escriba un SP para registrar el pago de una mensualidad a un Préstamo que se realiza con el débito de la cuenta corriente del mismo cliente que tiene el préstamo. 
El SP recibe como parámetros el número de préstamo y el valor que se va a pagar (valor del dividendo o pago). 
El SP devuelve como parámetros de salida el valor del saldo del préstamo que queda luego del pago y el valor del saldo efectivo de la cuenta de la que se hace el débito.
- Verifique si existe el préstamo; si no existe Return 10. 
- Verifique si el cliente prestatario (quien tiene el préstamo) tiene una cuenta Corriente activa; si no la tiene Return 20. 
- Si encuentra la cuenta corriente, verifique que tiene el saldo suficiente para debitar el monto a pagar.
- Si el saldo es inferior al valor que debe pagar, quedando al menos $100 (para mantener la cuenta activa), Return 30. 
- Si el saldo es suficiente, ingresar el DETALLE_PRESTAMO considerando la fecha del sistema para fecha_pago y actualizar el préstamo correspondiente, restando del saldo el valor pagado del préstamo.  - Return 0

PROBAR EL SP con TRY-CATCH. 
Debe sacar un mensaje por cada código de retorno. 
Pruebe con el pago de $150 al préstamo número 3.

*/








/*
-- SOBRE LA BASE DE DATOS BANCO 

2. Escriba un SP que verifique si un préstamo ya ha sido cancelado.  Ingrese como parámetro el número del préstamo.
a)	Si no existe el número de préstamo emita el mensaje correspondiente y retorne un código. 
b)	Si el saldo es cero, verifique que la suma del campo VALOR de los registros de pago al préstamo, que constan en detalle_préstamo, sea igual al MONTO del préstamo. Si no lo es imprima un mensaje de “No coinciden los pagos con el monto total de préstamo”. Retorne un código 

Pruebe la ejecución del SP con un cliente que tenga una cuenta corriente y un préstamo. 

*/












-- TRIGGERS

/* 
-- SOBRE LA BASE DE DATOS PUBS 

1.	Escriba un trigger de UPDATE en la tabla TITTLES. Si se actualiza el campo ytd_sales, debe  verificar que el valor del campo royalty quede actualizado con el valor que corresponda según los rangos lorange, hirange de la tabla roysched. 
Tome en cuenta que lorange, hirange se refiere al número de unidades vendidas al año (ytd_sales) del libro.  
Pruebe el trigger. 

-- SOBRE LA BASE DE DATOS PEDIDOS 









2.	Escriba un TRIGGER para UPDATE de la tabla EMPLEADOS. Cuando se actualiza el campo REPORTA_A escribir un mensaje que indique, " El empleado (nombre y apellido del empleado)  ha cambiado de jefe directo:  
Jefe anterior fue: Nombre y apellido del jefe anterior.Jefe nuevo es: Nombre y apellido del nuevo Jefe.  

-- FUNCIONES CREADAS POR EL USUARIO 
      /* 
-- SOBRE LA BASE DE DATOS PUBS 
1.	Escriba una función de tabla en línea que muestre el job_desc y el número de empleados asociados a ese job_desc. La función recibe el job_id como parámetro.  

Pruebe la función.









2.	Escriba una función de tabla de múltiples instrucciones que recibe como parámetro el nombre de una editorial y devuelve una tabla que contiene la lista de libros publicados por la editorial con el total (en dinero) que ha representado la venta anual de cada libro. 

Pruebe la función








3.	Escriba una función escalar que muestre cuántos títulos de libros distintos ha vendido cada tienda. La función recibe como parámetro el id de la tienda. 

Prueba la función en un select que muestre el nombre de la tienda y el resultado de la función. 
