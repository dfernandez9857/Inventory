CREATE OR ALTER PROCEDURE dbo.usp_Stock_Ajustar
    @CompanyCode VARCHAR(5),
    @SalesCompanyCode VARCHAR(5),
    @WarehouseCode VARCHAR(50),
    @ItemCode VARCHAR(50),
    @Delta BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Delta = 0
        RETURN;

    IF @Delta > 0
        BEGIN
            IF EXISTS
            (
                SELECT 1
                FROM dbo.STOCK_ALMACEN WITH (UPDLOCK, HOLDLOCK)
                WHERE COD_CIA = @CompanyCode
                    AND COMPANIA_VENTA_3 = @SalesCompanyCode
                    AND ALMACEN = @WarehouseCode
                    AND COD_ITEM = @ItemCode
            )
                BEGIN
                    UPDATE dbo.STOCK_ALMACEN
                    SET STOCK_ACTUAL = STOCK_ACTUAL + @Delta
                    WHERE COD_CIA = @CompanyCode
                        AND COMPANIA_VENTA_3 = @SalesCompanyCode
                        AND ALMACEN = @WarehouseCode
                        AND COD_ITEM = @ItemCode;
                END
            ELSE
                BEGIN
                    INSERT INTO dbo.STOCK_ALMACEN
                    (
                        COD_CIA,
                        COMPANIA_VENTA_3,
                        ALMACEN,
                        COD_ITEM,
                        STOCK_ACTUAL
                    )
                    VALUES
                    (
                        @CompanyCode,
                        @SalesCompanyCode,
                        @WarehouseCode,
                        @ItemCode,
                        @Delta
                    );
                END
        END
    ELSE
        BEGIN
            UPDATE dbo.STOCK_ALMACEN WITH (UPDLOCK, HOLDLOCK)
            SET STOCK_ACTUAL = STOCK_ACTUAL + @Delta
            WHERE COD_CIA = @CompanyCode
                AND COMPANIA_VENTA_3 = @SalesCompanyCode
                AND ALMACEN = @WarehouseCode
                AND COD_ITEM = @ItemCode
                AND STOCK_ACTUAL >= ABS(@Delta);

            IF @@ROWCOUNT = 0
            BEGIN
                THROW 50001, 'Stock insuficiente para realizar la operación.', 1;
            END
        END
END;
GO