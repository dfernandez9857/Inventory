CREATE OR ALTER PROCEDURE dbo.usp_MovInventario_ObtenerTodos
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @MovementType VARCHAR(2) = NULL,
    @DocumentNumber VARCHAR(50) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 OR @PageSize < 1
        THROW 50002, 'Los parámetros de paginación no son válidos.', 1;

    IF @EndDate IS NOT NULL
       AND @StartDate IS NOT NULL
       AND @EndDate < @StartDate
        THROW 50003, 'La fecha final no puede ser menor que la fecha inicial.', 1;

    SELECT
        COD_CIA AS CompanyCode,
        COMPANIA_VENTA_3 AS SalesCompanyCode,
        ALMACEN_VENTA AS SalesWarehouseCode,
        TIPO_MOVIMIENTO AS MovementType,
        TIPO_DOCUMENTO AS DocumentType,
        NRO_DOCUMENTO AS DocumentNumber,
        COD_ITEM_2 AS ItemCode,
        PROVEEDOR AS Supplier,
        ALMACEN_DESTINO AS DestinationWarehouse,
        CANTIDAD AS Quantity,
        FECHA_TRANSACCION AS TransactionDate,
        DOC_REF_1 AS ReferenceDocument1,
        DOC_REF_2 AS ReferenceDocument2,
        DOC_REF_3 AS ReferenceDocument3,
        DOC_REF_4 AS ReferenceDocument4,
        DOC_REF_5 AS ReferenceDocument5
    FROM dbo.MOV_INVENTARIO
    WHERE
        (@StartDate IS NULL OR FECHA_TRANSACCION >= @StartDate)
        AND (@EndDate IS NULL OR FECHA_TRANSACCION <= @EndDate)
        AND (@MovementType IS NULL OR TIPO_MOVIMIENTO = @MovementType)
        AND (@DocumentNumber IS NULL OR NRO_DOCUMENTO = @DocumentNumber)
    ORDER BY
        COD_CIA,
        COMPANIA_VENTA_3,
        ALMACEN_VENTA,
        TIPO_MOVIMIENTO,
        TIPO_DOCUMENTO,
        NRO_DOCUMENTO,
        COD_ITEM_2
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(*)
    FROM dbo.MOV_INVENTARIO
    WHERE
        (@StartDate IS NULL OR FECHA_TRANSACCION >= @StartDate)
        AND (@EndDate IS NULL OR FECHA_TRANSACCION <= @EndDate)
        AND (@MovementType IS NULL OR TIPO_MOVIMIENTO = @MovementType)
        AND (@DocumentNumber IS NULL OR NRO_DOCUMENTO = @DocumentNumber);
END;
GO