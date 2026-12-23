CREATE OR ALTER PROCEDURE dbo.usp_MovInventario_Registrar
    @CompanyCode VARCHAR(5),
    @SalesCompanyCode VARCHAR(5),
    @SalesWarehouseCode VARCHAR(10),
    @MovementType VARCHAR(2),
    @DocumentType VARCHAR(2),
    @DocumentNumber VARCHAR(50),
    @ItemCode VARCHAR(50),
    @Supplier VARCHAR(100) = NULL,
    @DestinationWarehouse VARCHAR(50) = NULL,
    @Quantity INT,
    @TransactionDate DATE = NULL,
    @ReferenceDocument1 VARCHAR(50) = NULL,
    @ReferenceDocument2 VARCHAR(50) = NULL,
    @ReferenceDocument3 VARCHAR(50) = NULL,
    @ReferenceDocument4 VARCHAR(50) = NULL,
    @ReferenceDocument5 VARCHAR(50) = NULL,
    @UserName VARCHAR(100) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.MOVIMIENTO_TIPO
            WHERE CODIGO = @MovementType
              AND ACTIVO = 1
        )
        BEGIN
            THROW 50029,
                'El tipo de movimiento no existe o está inactivo.',
                1;
        END;

        IF @MovementType NOT IN ('EN', 'SA', 'TR')
        BEGIN
            THROW 50030,
                'El tipo de movimiento no tiene una regla de stock implementada.',
                1;
        END;

        IF @Quantity IS NULL OR @Quantity <= 0
            THROW 50004, 'La cantidad debe ser mayor que cero.', 1;

        IF @MovementType = 'TR'
            BEGIN
                IF @DestinationWarehouse IS NULL
                   OR LTRIM(RTRIM(@DestinationWarehouse)) = ''
                    THROW 50006, 'La transferencia requiere un almacén destino.', 1;

                IF @SalesWarehouseCode = @DestinationWarehouse
                    THROW 50007, 'El almacén origen y destino no pueden ser iguales.', 1;
            END
        ELSE IF @DestinationWarehouse IS NOT NULL
            BEGIN
                THROW 50008, 'Solo las transferencias pueden tener almacén destino.', 1;
            END;

        DECLARE @Delta BIGINT = CONVERT(BIGINT, @Quantity);
        DECLARE @NegativeDelta BIGINT = -@Delta;

        -- EN: incrementa el almacén origen.
        IF @MovementType = 'EN'
        BEGIN
            EXEC dbo.usp_Stock_Ajustar
                @CompanyCode,
                @SalesCompanyCode,
                @SalesWarehouseCode,
                @ItemCode,
                @Delta;
        END;

        -- SA: disminuye el almacén origen.
        IF @MovementType = 'SA'
        BEGIN
            EXEC dbo.usp_Stock_Ajustar
                @CompanyCode,
                @SalesCompanyCode,
                @SalesWarehouseCode,
                @ItemCode,
                @NegativeDelta;
        END;

        -- TR: disminuye origen e incrementa destino.
        IF @MovementType = 'TR'
        BEGIN
            EXEC dbo.usp_Stock_Ajustar
                @CompanyCode,
                @SalesCompanyCode,
                @SalesWarehouseCode,
                @ItemCode,
                @NegativeDelta;

            EXEC dbo.usp_Stock_Ajustar
                @CompanyCode,
                @SalesCompanyCode,
                @DestinationWarehouse,
                @ItemCode,
                @Delta;
        END;

        INSERT INTO dbo.MOV_INVENTARIO
        (
            COD_CIA,
            COMPANIA_VENTA_3,
            ALMACEN_VENTA,
            TIPO_MOVIMIENTO,
            TIPO_DOCUMENTO,
            NRO_DOCUMENTO,
            COD_ITEM_2,
            PROVEEDOR,
            ALMACEN_DESTINO,
            CANTIDAD,
            FECHA_TRANSACCION,
            DOC_REF_1,
            DOC_REF_2,
            DOC_REF_3,
            DOC_REF_4,
            DOC_REF_5
        )
        VALUES
        (
            @CompanyCode,
            @SalesCompanyCode,
            @SalesWarehouseCode,
            @MovementType,
            @DocumentType,
            @DocumentNumber,
            @ItemCode,
            @Supplier,
            @DestinationWarehouse,
            @Quantity,
            @TransactionDate,
            @ReferenceDocument1,
            @ReferenceDocument2,
            @ReferenceDocument3,
            @ReferenceDocument4,
            @ReferenceDocument5
        );

        DECLARE @NewData NVARCHAR(MAX);

        SELECT @NewData =
        (
            SELECT
                @CompanyCode AS CompanyCode,
                @SalesCompanyCode AS SalesCompanyCode,
                @SalesWarehouseCode AS SalesWarehouseCode,
                @MovementType AS MovementType,
                @DocumentType AS DocumentType,
                @DocumentNumber AS DocumentNumber,
                @ItemCode AS ItemCode,
                @Supplier AS Supplier,
                @DestinationWarehouse AS DestinationWarehouse,
                @Quantity AS Quantity,
                @TransactionDate AS TransactionDate,
                @ReferenceDocument1 AS ReferenceDocument1,
                @ReferenceDocument2 AS ReferenceDocument2,
                @ReferenceDocument3 AS ReferenceDocument3,
                @ReferenceDocument4 AS ReferenceDocument4,
                @ReferenceDocument5 AS ReferenceDocument5
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        );

        INSERT INTO dbo.AUDITORIA_MOV_INVENTARIO
        (
            ACCION,
            USUARIO,
            COD_CIA,
            COMPANIA_VENTA_3,
            ALMACEN_VENTA,
            TIPO_MOVIMIENTO,
            TIPO_DOCUMENTO,
            NRO_DOCUMENTO,
            COD_ITEM_2,
            DATOS_NUEVOS
        )
        VALUES
        (
            'INSERT',
            @UserName,
            @CompanyCode,
            @SalesCompanyCode,
            @SalesWarehouseCode,
            @MovementType,
            @DocumentType,
            @DocumentNumber,
            @ItemCode,
            @NewData
        );

        COMMIT TRANSACTION;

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
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO