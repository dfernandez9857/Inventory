CREATE OR ALTER PROCEDURE dbo.usp_Stock_ObtenerTodos
    @CompanyCode VARCHAR(5) = NULL,
    @SalesCompanyCode VARCHAR(5) = NULL,
    @WarehouseCode VARCHAR(50) = NULL,
    @ItemCode VARCHAR(50) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 OR @PageSize < 1
        THROW 50022, 'Los parámetros de paginación no son válidos.', 1;

    SELECT
        COD_CIA AS CompanyCode,
        COMPANIA_VENTA_3 AS SalesCompanyCode,
        ALMACEN AS WarehouseCode,
        COD_ITEM AS ItemCode,
        STOCK_ACTUAL AS CurrentStock
    FROM dbo.STOCK_ALMACEN
    WHERE
        (@CompanyCode IS NULL OR COD_CIA = @CompanyCode)
        AND (@SalesCompanyCode IS NULL OR COMPANIA_VENTA_3 = @SalesCompanyCode)
        AND (@WarehouseCode IS NULL OR ALMACEN = @WarehouseCode)
        AND (@ItemCode IS NULL OR COD_ITEM = @ItemCode)
    ORDER BY
        COD_CIA,
        COMPANIA_VENTA_3,
        ALMACEN,
        COD_ITEM
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(*)
    FROM dbo.STOCK_ALMACEN
    WHERE
        (@CompanyCode IS NULL OR COD_CIA = @CompanyCode)
        AND (@SalesCompanyCode IS NULL OR COMPANIA_VENTA_3 = @SalesCompanyCode)
        AND (@WarehouseCode IS NULL OR ALMACEN = @WarehouseCode)
        AND (@ItemCode IS NULL OR COD_ITEM = @ItemCode);
END;
GO