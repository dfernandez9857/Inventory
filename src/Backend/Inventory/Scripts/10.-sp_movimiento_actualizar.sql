CREATE OR ALTER PROCEDURE dbo.usp_MovInventario_Actualizar
    @CompanyCode VARCHAR(5),
    @SalesCompanyCode VARCHAR(5),
    @SalesWarehouseCode VARCHAR(10),
    @MovementType VARCHAR(2),
    @DocumentType VARCHAR(2),
    @DocumentNumber VARCHAR(50),
    @ItemCode VARCHAR(50),

    @NewCompanyCode VARCHAR(5),
    @NewSalesCompanyCode VARCHAR(5),
    @NewSalesWarehouseCode VARCHAR(10),
    @NewMovementType VARCHAR(2),
    @NewDocumentType VARCHAR(2),
    @NewDocumentNumber VARCHAR(50),
    @NewItemCode VARCHAR(50),
    @NewSupplier VARCHAR(100) = NULL,
    @NewDestinationWarehouse VARCHAR(50) = NULL,
    @NewQuantity INT,
    @NewTransactionDate DATE = NULL,
    @NewReferenceDocument1 VARCHAR(50) = NULL,
    @NewReferenceDocument2 VARCHAR(50) = NULL,
    @NewReferenceDocument3 VARCHAR(50) = NULL,
    @NewReferenceDocument4 VARCHAR(50) = NULL,
    @NewReferenceDocument5 VARCHAR(50) = NULL,
    @UserName VARCHAR(100) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE
            @OldMovementType VARCHAR(2),
            @OldDestinationWarehouse VARCHAR(50),
            @OldQuantity INT,
            @OldItemCode VARCHAR(50),
            @OldCompanyCode VARCHAR(5),
            @OldSalesCompanyCode VARCHAR(5),
            @OldSalesWarehouseCode VARCHAR(10),
            @OldData NVARCHAR(MAX),
            @NewData NVARCHAR(MAX),
            @Delta BIGINT,
            @NegativeDelta BIGINT;

        -- Obtener y bloquear el movimiento original.
        SELECT
            @OldMovementType = TIPO_MOVIMIENTO,
            @OldDestinationWarehouse = ALMACEN_DESTINO,
            @OldQuantity = CANTIDAD,
            @OldItemCode = COD_ITEM_2,
            @OldCompanyCode = COD_CIA,
            @OldSalesCompanyCode = COMPANIA_VENTA_3,
            @OldSalesWarehouseCode = ALMACEN_VENTA
        FROM dbo.MOV_INVENTARIO WITH (UPDLOCK, HOLDLOCK)
        WHERE COD_CIA = @CompanyCode
          AND COMPANIA_VENTA_3 = @SalesCompanyCode
          AND ALMACEN_VENTA = @SalesWarehouseCode
          AND TIPO_MOVIMIENTO = @MovementType
          AND TIPO_DOCUMENTO = @DocumentType
          AND NRO_DOCUMENTO = @DocumentNumber
          AND COD_ITEM_2 = @ItemCode;

        IF @@ROWCOUNT = 0
            THROW 50009, 'El movimiento que desea actualizar no existe.', 1;

        IF @OldQuantity IS NULL OR @OldQuantity <= 0
            THROW 50010, 'El movimiento original tiene una cantidad no válida.', 1;

        SELECT @OldData =
        (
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
              AND COD_ITEM_2 = @ItemCode
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        );

        -- Validar el nuevo movimiento.
        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.MOVIMIENTO_TIPO
            WHERE CODIGO = @NewMovementType
              AND ACTIVE = 1
        )
        BEGIN
            THROW 50029,
                'El tipo de movimiento no existe o está inactivo.',
                1;
        END;

        IF @NewMovementType NOT IN ('EN', 'SA', 'TR')
        BEGIN
            THROW 50030,
                'El tipo de movimiento no tiene una regla de stock implementada.',
                1;
        END;

        IF @NewQuantity IS NULL OR @NewQuantity <= 0
            THROW 50011, 'La nueva cantidad debe ser mayor que cero.', 1;

        IF @NewMovementType = 'TR'
            BEGIN
                IF @NewDestinationWarehouse IS NULL
                   OR LTRIM(RTRIM(@NewDestinationWarehouse)) = ''
                    THROW 50013, 'La transferencia requiere un almacén destino.', 1;

                IF @NewSalesWarehouseCode = @NewDestinationWarehouse
                    THROW 50014, 'El almacén origen y destino no pueden ser iguales.', 1;
            END
        ELSE IF @NewDestinationWarehouse IS NOT NULL
            BEGIN
                THROW 50015, 'Solo las transferencias pueden tener almacén destino.', 1;
            END;

        -- Revertir el movimiento original.
        SET @Delta = CONVERT(BIGINT, @OldQuantity);
        SET @NegativeDelta = -@Delta;

        IF @OldMovementType = 'EN'
            BEGIN
                EXEC dbo.usp_Stock_Ajustar
                    @OldCompanyCode,
                    @OldSalesCompanyCode,
                    @OldSalesWarehouseCode,
                    @OldItemCode,
                    @NegativeDelta;
            END
        ELSE IF @OldMovementType = 'SA'
            BEGIN
                EXEC dbo.usp_Stock_Ajustar
                    @OldCompanyCode,
                    @OldSalesCompanyCode,
                    @OldSalesWarehouseCode,
                    @OldItemCode,
                    @Delta;
            END
        ELSE IF @OldMovementType = 'TR'
            BEGIN
                IF @OldDestinationWarehouse IS NULL
                    THROW 50016, 'La transferencia original no tiene almacén destino.', 1;

                EXEC dbo.usp_Stock_Ajustar
                    @OldCompanyCode,
                    @OldSalesCompanyCode,
                    @OldSalesWarehouseCode,
                    @OldItemCode,
                    @Delta;

                EXEC dbo.usp_Stock_Ajustar
                    @OldCompanyCode,
                    @OldSalesCompanyCode,
                    @OldDestinationWarehouse,
                    @OldItemCode,
                    @NegativeDelta;
            END
        ELSE
            BEGIN
                THROW 50017, 'El tipo del movimiento original no es válido.', 1;
            END;

        -- Aplicar el nuevo movimiento.
        SET @Delta = CONVERT(BIGINT, @NewQuantity);
        SET @NegativeDelta = -@Delta;

        IF @NewMovementType = 'EN'
            BEGIN
                EXEC dbo.usp_Stock_Ajustar
                    @NewCompanyCode,
                    @NewSalesCompanyCode,
                    @NewSalesWarehouseCode,
                    @NewItemCode,
                    @Delta;
            END
        ELSE IF @NewMovementType = 'SA'
            BEGIN
                EXEC dbo.usp_Stock_Ajustar
                    @NewCompanyCode,
                    @NewSalesCompanyCode,
                    @NewSalesWarehouseCode,
                    @NewItemCode,
                    @NegativeDelta;
            END
        ELSE IF @NewMovementType = 'TR'
            BEGIN
                EXEC dbo.usp_Stock_Ajustar
                    @NewCompanyCode,
                    @NewSalesCompanyCode,
                    @NewSalesWarehouseCode,
                    @NewItemCode,
                    @NegativeDelta;

                EXEC dbo.usp_Stock_Ajustar
                    @NewCompanyCode,
                    @NewSalesCompanyCode,
                    @NewDestinationWarehouse,
                    @NewItemCode,
                    @Delta;
            END;

        -- Actualizar el movimiento, incluyendo los campos de su PK.
        UPDATE dbo.MOV_INVENTARIO
        SET
            COD_CIA = @NewCompanyCode,
            COMPANIA_VENTA_3 = @NewSalesCompanyCode,
            ALMACEN_VENTA = @NewSalesWarehouseCode,
            TIPO_MOVIMIENTO = @NewMovementType,
            TIPO_DOCUMENTO = @NewDocumentType,
            NRO_DOCUMENTO = @NewDocumentNumber,
            COD_ITEM_2 = @NewItemCode,
            PROVEEDOR = @NewSupplier,
            ALMACEN_DESTINO = @NewDestinationWarehouse,
            CANTIDAD = @NewQuantity,
            FECHA_TRANSACCION = @NewTransactionDate,
            DOC_REF_1 = @NewReferenceDocument1,
            DOC_REF_2 = @NewReferenceDocument2,
            DOC_REF_3 = @NewReferenceDocument3,
            DOC_REF_4 = @NewReferenceDocument4,
            DOC_REF_5 = @NewReferenceDocument5
        WHERE COD_CIA = @CompanyCode
          AND COMPANIA_VENTA_3 = @SalesCompanyCode
          AND ALMACEN_VENTA = @SalesWarehouseCode
          AND TIPO_MOVIMIENTO = @MovementType
          AND TIPO_DOCUMENTO = @DocumentType
          AND NRO_DOCUMENTO = @DocumentNumber
          AND COD_ITEM_2 = @ItemCode;

        SELECT @NewData =
        (
            SELECT
                @NewCompanyCode AS CompanyCode,
                @NewSalesCompanyCode AS SalesCompanyCode,
                @NewSalesWarehouseCode AS SalesWarehouseCode,
                @NewMovementType AS MovementType,
                @NewDocumentType AS DocumentType,
                @NewDocumentNumber AS DocumentNumber,
                @NewItemCode AS ItemCode,
                @NewSupplier AS Supplier,
                @NewDestinationWarehouse AS DestinationWarehouse,
                @NewQuantity AS Quantity,
                @NewTransactionDate AS TransactionDate,
                @NewReferenceDocument1 AS ReferenceDocument1,
                @NewReferenceDocument2 AS ReferenceDocument2,
                @NewReferenceDocument3 AS ReferenceDocument3,
                @NewReferenceDocument4 AS ReferenceDocument4,
                @NewReferenceDocument5 AS ReferenceDocument5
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
            DATOS_ANTERIORES,
            DATOS_NUEVOS
        )
        VALUES
        (
            'UPDATE',
            @UserName,
            @CompanyCode,
            @SalesCompanyCode,
            @SalesWarehouseCode,
            @MovementType,
            @DocumentType,
            @DocumentNumber,
            @ItemCode,
            @OldData,
            @NewData
        );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO