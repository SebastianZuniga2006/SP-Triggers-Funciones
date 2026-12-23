/*
-- SOBRE LA BASE DE DATOS BANCO 

1. Escriba un SP para registrar el pago de una mensualidad a un Préstamo que se realiza con el débito de la cuenta corriente del mismo cliente que tiene el préstamo. 
El SP recibe como parámetros el número de préstamo y el valor que se va a pagar (valor del dividendo o pago). 
El SP devuelve como parámetros de salida el valor del saldo del préstamo que queda luego del pago y el valor del saldo efectivo de la cuenta de la que se hace el débito.
- Verifique si existe el préstamo; si no existe Return 10. 
- Verifique si el cliente prestatario (quien tiene el préstamo) tiene una cuenta Corriente activa; si no la tiene Return 20. 
- Si encuentra la cuenta corriente, verifique que tiene el saldo suficiente para debitar el monto a pagar.
- Si el saldo es inferior al valor que debe pagar, quedando al menos $100 (para mantener la cuenta activa), Return 30. 
- Si el saldo es suficiente, ingresar el DETALLE_PRESTAMO considerando la fecha del sistema para fecha_pago 
   y actualizar el préstamo correspondiente, restando del saldo el valor pagado del préstamo.  - Return 0

PROBAR EL SP con TRY-CATCH. 
Debe sacar un mensaje por cada código de retorno. 
Pruebe con el pago de $150 al préstamo número 3.

*/

USE BANCO
GO

SELECT * FROM ClientexCta
SELECT * FROM Cuentas
SELECT * FROM Detalle_Prestamo

DROP PROCEDURE SP_PAGO_PRESTAMO
GO
CREATE PROCEDURE SP_PAGO_PRESTAMO
@NUM_PRESTAMO INT,
@VALOR                MONEY,
@SALDO_PRESTAMO_NUEVO MONEY OUTPUT,
@SALDO_CUENTA_NUEVO   MONEY OUTPUT
AS
    BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM PRESTAMOS
        WHERE numPrestamo = @NUM_PRESTAMO)
        RETURN 10
    
    DECLARE @NUM_CUENTA INT
    SELECT TOP(1) @NUM_CUENTA =  C.NUMCTA FROM CUENTAS C
    JOIN ClientexCta CT
    ON C.numCta = CT.numCta
    JOIN Prestamos P
    ON P.codCliente = CT.codCliente
    WHERE numPrestamo = @NUM_PRESTAMO
    AND C.tipo = 'CORRIENTE'
    AND CT.activo = 1

    IF @NUM_CUENTA IS NULL
        RETURN 20
    
    DECLARE @MONTO_CUENTA MONEY
    SELECT @MONTO_CUENTA = SALDO_EFECTIVO FROM Cuentas
    WHERE numCta = @NUM_CUENTA

    BEGIN TRAN
    IF (@MONTO_CUENTA - @VALOR < 100)
        BEGIN
        ROLLBACK TRAN
        RETURN 30
        END
    ELSE
        BEGIN

        INSERT INTO Detalle_Prestamo (FECHA_PAGO, VALOR, NUMPRESTAMO)
        VALUES (GETDATE(), @VALOR, @NUM_PRESTAMO)

        UPDATE PRESTAMOS
        SET SALDO = SALDO - @VALOR
        WHERE numPrestamo = @NUM_PRESTAMO

        UPDATE CUENTAS
        SET saldo_Efectivo = saldo_Efectivo - @VALOR
        WHERE numCta = @NUM_CUENTA

        SELECT @SALDO_PRESTAMO_NUEVO = SALDO FROM Prestamos
        WHERE numPrestamo = @NUM_PRESTAMO

        SELECT @SALDO_CUENTA_NUEVO = saldo_Efectivo FROM CUENTAS
        WHERE numCta = @NUM_CUENTA

        COMMIT TRAN
        RETURN 0
        END
    END
GO

DECLARE @COD_RETORNO INT, @SALDO_PRESTAMO MONEY, @SALDO_CUENTA MONEY
BEGIN TRY
    EXEC @COD_RETORNO = SP_PAGO_PRESTAMO
    @NUM_PRESTAMO = 3,
    @VALOR = 150,
    @SALDO_PRESTAMO_NUEVO = @SALDO_PRESTAMO OUTPUT,
    @SALDO_CUENTA_NUEVO = @SALDO_CUENTA OUTPUT
    IF @COD_RETORNO = 0
        BEGIN
        PRINT 'PAGO REGISTRADO EXITOSAMENTE'
        SELECT @SALDO_PRESTAMO AS 'SALDO PENDIENTE POR PAGAR', @SALDO_CUENTA AS 'DINERO EN LA CUENTA'
        END
    ELSE
        BEGIN
        SELECT CASE @COD_RETORNO
        WHEN 10 THEN 'ERROR 10: EL PRESTAMO INDICADO NO EXISTE'
        WHEN 20 THEN 'ERROR 20: EL CLIENTE NO POSEE UNA CUENTA CORRIENTE ACTIVA'
        WHEN 30 THEN 'ERROR 30: EL MONTO INDICADO EXCEDE EL SALDO EFECTIVO DE LA CUENTA CORRIENTE'
        END
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRAN
    PRINT ERROR_MESSAGE()
END CATCH
 
/*
-- SOBRE LA BASE DE DATOS BANCO 

2. Escriba un SP que verifique si un préstamo ya ha sido cancelado.  Ingrese como parámetro el número del préstamo.
a)	Si no existe el número de préstamo emita el mensaje correspondiente y retorne un código. 
b)	Si el saldo es cero, verifique que la suma del campo VALOR de los registros de pago al préstamo, que constan en detalle_préstamo, sea igual al MONTO del préstamo. Si no lo es imprima un mensaje de “No coinciden los pagos con el monto total de préstamo”. Retorne un código 

Pruebe la ejecución del SP con un cliente que tenga una cuenta corriente y un préstamo. 

*/
SELECT * FROM Prestamos
SELECT * FROM Detalle_Prestamo
SELECT * FROM ClientexCta
SELECT * FROM Cuentas
GO
DROP PROCEDURE prestamo_cancelado
GO
CREATE PROCEDURE prestamo_cancelado @num_prestamo int
AS
BEGIN
    IF NOT EXISTS (SELECT numPrestamo FROM Prestamos WHERE numPrestamo = @num_prestamo)
    BEGIN
        PRINT('No existe un préstamo con el número ingresado')
        RETURN 0
    END
    DECLARE @saldo money, @monto money, @pagos money
    SELECT @saldo = saldo, @monto = monto FROM Prestamos WHERE numPrestamo = @num_prestamo
    IF @saldo = 0
    BEGIN
        SELECT @pagos = ISNULL(SUM(valor), 0) FROM Detalle_Prestamo WHERE numPrestamo = @num_prestamo
        IF @pagos <> @monto
        BEGIN
            PRINT('No coinciden los pagos con el monto total de préstamo')
            RETURN 1
        END

        PRINT('El préstamo ha sido cancelado')
        RETURN 2
    END
    PRINT('El préstamo todavía tiene saldo pendiente')
    RETURN 3 
END
GO

DECLARE @num_prestamo int, @retorno int

SELECT @num_prestamo = numPrestamo
FROM Prestamos p join Clientes c
on p.codCliente = c.codCliente
join ClientexCta cxc
on c.codCliente = cxc.codCliente
join Cuentas ct
on cxc.numCta = ct.numCta
WHERE tipo = 'Corriente'

EXEC @retorno = prestamo_cancelado @num_prestamo

IF @retorno = 0
    PRINT('Ingrese un número de préstamo válido')

IF @retorno = 1
    PRINT('Existe una inconsistencia en los pagos del préstamo')

IF @retorno = 2
    PRINT('El préstamo ' + convert(varchar(100), @num_prestamo) + ' ha sido cancelado')

IF @retorno = 3
    PRINT('El préstamo ' + convert(varchar(100), @num_prestamo)+ ' todavía tiene saldo pendiente')

-- TRIGGERS

/* 
-- SOBRE LA BASE DE DATOS PUBS 

1.	Escriba un trigger de UPDATE en la tabla TITTLES. Si se actualiza el campo ytd_sales, debe  verificar que el valor 
del campo royalty quede actualizado con el valor que corresponda según los rangos lorange, hirange de la tabla roysched. 
Tome en cuenta que lorange, hirange se refiere al número de unidades vendidas al año (ytd_sales) del libro.  
Pruebe el trigger. 
*/ 

USE pubs
GO

SELECT * FROM TITLES T
JOIN ROYSCHED R
ON T.title_id = R.title_id
SELECT * FROM roysched
SELECT * FROM titleauthor
SELECT * FROM SALES
GO
DROP TRIGGER UPD_YTD_SALES
GO
CREATE TRIGGER UPD_YTD_SALES
ON TITLES
FOR UPDATE
AS
    BEGIN
    IF UPDATE(YTD_SALES)
        BEGIN
        UPDATE T
        SET T.ROYALTY = R.ROYALTY
        FROM TITLES T
        JOIN roysched R
        ON T.title_id = R.title_id
        JOIN INSERTED I
        ON T.title_id = I.title_id
        WHERE I.ytd_sales BETWEEN R.lorange AND R.hirange
        AND I.royalty <> R.royalty
        END
    END
GO

DECLARE @VENTAS_NUEVAS_BU INT = 1000
UPDATE T
SET T.ytd_sales = T.YTD_SALES + @VENTAS_NUEVAS_BU
FROM TITLES T
WHERE title_id LIKE 'BU%'

SELECT * FROM TITLES T
GO

/* 2.	Escriba un TRIGGER para UPDATE de la tabla EMPLEADOS. Cuando se actualiza el campo REPORTA_A escribir un mensaje que indique, " El empleado (nombre y apellido del empleado)  ha cambiado de jefe directo:  
Jefe anterior fue: Nombre y apellido del jefe anterior.Jefe nuevo es: Nombre y apellido del nuevo Jefe.
*/
-- SOBRE LA BASE DE DATOS PEDIDOS 
USE PEDIDOS
GO
SELECT * FROM EMPLEADOS
EXEC SP_HELP EMPLEADOS
GO
DROP TRIGGER empleados_upd
GO
CREATE TRIGGER empleados_upd
ON EMPLEADOS
AFTER UPDATE
AS
BEGIN
    IF UPDATE(REPORTA_A)
    BEGIN
        DECLARE @mensaje varchar(max)

        SELECT @mensaje = STRING_AGG(
            CAST(
                'El empleado ' + RTRIM(i.NOMBRE) + ' ' + RTRIM(i.APELLIDO) +
                ' ha cambiado de jefe directo: ' +
                'Jefe anterior fue: ' +
                ISNULL(RTRIM(ja.NOMBRE) + ' ' + RTRIM(ja.APELLIDO), 'Sin jefe') +
                '. Jefe nuevo es: ' +
                ISNULL(RTRIM(jn.NOMBRE) + ' ' + RTRIM(jn.APELLIDO) + '.', 'Sin jefe.')
                AS varchar(max)
            ),
            CHAR(13) + CHAR(10)
        )
        FROM inserted i
        JOIN deleted d
            ON i.EMPLEADOID = d.EMPLEADOID
        LEFT JOIN EMPLEADOS ja
            ON d.REPORTA_A = ja.EMPLEADOID
        LEFT JOIN EMPLEADOS jn
            ON i.REPORTA_A = jn.EMPLEADOID

        PRINT @mensaje
    END
END
GO

UPDATE EMPLEADOS
SET REPORTA_A = 4
WHERE REPORTA_A = 3
GO

-- FUNCIONES CREADAS POR EL USUARIO 
/*      
-- SOBRE LA BASE DE DATOS PUBS 
1.	Escriba una función de tabla en línea que muestre el job_desc y el número de empleados asociados a ese job_desc. La función recibe el job_id como parámetro.  

Pruebe la función.
*/

USE PUBS 
GO
SELECT * FROM JOBS
SELECT * FROM employee
GO
CREATE FUNCTION EMP_JOB_DESC (@JOB_ID INT)
RETURNS TABLE
AS
    RETURN 
        (SELECT JOB_DESC, COUNT(*) AS 'NUM_EMPLEADOS' FROM EMPLOYEE E
        JOIN JOBS J
        ON E.job_id = J.job_id
        WHERE J.JOB_ID = @JOB_ID
        GROUP BY JOB_DESC)
GO
SELECT * FROM EMP_JOB_DESC(9)
GO

/* 2.	Escriba una función de tabla de múltiples instrucciones que recibe como parámetro el nombre de una editorial 
        y devuelve una tabla que contiene la lista de libros publicados por la editorial con el total (en dinero) que ha representado 
        la venta anual de cada libro. 

        Pruebe la función
*/

USE PUBS
GO
SELECT * FROM titles
EXEC sp_help titles
SELECT * FROM publishers
GO
CREATE FUNCTION libros_editorial (@nombre_editorial varchar(30))
RETURNS @libros TABLE (title_id tid, title varchar(80), type char(12), total_anual money)
AS
BEGIN
    INSERT @libros
    SELECT t.title_id, title, type, ytd_sales*price
    FROM titles t join publishers p
    on t.pub_id = p.pub_id
    WHERE pub_name = @nombre_editorial
    RETURN
END
GO

SELECT * FROM dbo.libros_editorial('New Moon Books')
GO

/* 3.	Escriba una función escalar que muestre cuántos títulos de libros distintos ha vendido cada tienda. La función recibe como parámetro el id de la tienda. 

Prueba la función en un select que muestre el nombre de la tienda y el resultado de la función. 
*/

SELECT * FROM titles
SELECT * FROM sales
GO
CREATE FUNCTION titulos_tienda (@id_tienda int)
RETURNS INT
AS
BEGIN
    DECLARE @num_libros int
    SELECT @num_libros = count(distinct t.title_id)
    FROM titles t join sales s
    on t.title_id = s.title_id
    WHERE stor_id = @id_tienda
    RETURN(@num_libros)
END
GO

SELECT stor_name, dbo.titulos_tienda(stor_id) AS titulos_vendidos
FROM stores