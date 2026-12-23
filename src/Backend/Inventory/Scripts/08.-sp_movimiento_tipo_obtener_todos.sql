CREATE OR ALTER PROCEDURE dbo.usp_MovimientoTipo_ObtenerTodos
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        CODIGO AS Code,
        NOMBRE AS Name,
        ACTIVO AS IsActive
    FROM dbo.MOVIMIENTO_TIPO
    WHERE ACTIVO = 1
    ORDER BY NOMBRE;
END;