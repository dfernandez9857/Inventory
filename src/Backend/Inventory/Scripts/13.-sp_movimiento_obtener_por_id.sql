CREATE OR ALTER PROCEDURE dbo.usp_MovInventario_ObtenerPorId
    @CompanyCode VARCHAR(5),
    @SalesCompanyCode VARCHAR(5),
    @SalesWarehouseCode VARCHAR(10),
    @MovementType VARCHAR(2),
    @DocumentType VARCHAR(2),
    @DocumentNumber VARCHAR(50),
    @ItemCode VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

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
    WHERE COD_CIA = @CompanyCode
      AND COMPANIA_VENTA_3 = @SalesCompanyCode
      AND ALMACEN_VENTA = @SalesWarehouseCode
      AND TIPO_MOVIMIENTO = @MovementType
      AND TIPO_DOCUMENTO = @DocumentType
      AND NRO_DOCUMENTO = @DocumentNumber
      AND COD_ITEM_2 = @ItemCode;
END;
GO