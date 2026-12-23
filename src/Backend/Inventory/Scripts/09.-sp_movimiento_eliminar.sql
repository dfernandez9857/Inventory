CREATE OR ALTER PROCEDURE dbo.usp_MovInventario_Eliminar
    @CompanyCode VARCHAR(5),
    @SalesCompanyCode VARCHAR(5),
    @SalesWarehouseCode VARCHAR(10),
    @MovementType VARCHAR(2),
    @DocumentType VARCHAR(2),
    @DocumentNumber VARCHAR(50),
    @ItemCode VARCHAR(50),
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
            @Delta BIGINT,
            @NegativeDelta BIGINT,
            @OldData NVARCHAR(MAX);

        SELECT
            @OldMovementType = TIPO_MOVIMIENTO,
            @OldDestinationWarehouse = ALMACEN_DESTINO,
            @OldQuantity = CANTIDAD
        FROM dbo.MOV_INVENTARIO WITH (UPDLOCK, HOLDLOCK)
        WHERE COD_CIA = @CompanyCode
          AND COMPANIA_VENTA_3 = @SalesCompanyCode
          AND ALMACEN_VENTA = @SalesWarehouseCode
          AND TIPO_MOVIMIENTO = @MovementType
          AND TIPO_DOCUMENTO = @DocumentType
          AND NRO_DOCUMENTO = @DocumentNumber
          AND COD_ITEM_2 = @ItemCode;

        IF @@ROWCOUNT = 0
            THROW 50018, 'El movimiento que desea eliminar no existe.', 1;

        IF @OldQuantity IS NULL OR @OldQuantity <= 0
            THROW 50019, 'El movimiento tiene una cantidad no válida.', 1;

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

        SET @Delta = CONVERT(BIGINT, @OldQuantity);
        SET @NegativeDelta = -@Delta;

        -- Revertir el impacto del movimiento.
        IF @OldMovementType = 'EN'
            BEGIN
                EXEC dbo.usp_dnt_Stock_Ajustar
                    @CompanyCode,
                    @SalesCompanyCode,
                    @SalesWarehouseCode,
                    @ItemCode,
                    @NegativeDelta;
            END
        ELSE IF @OldMovementType = 'SA'
            BEGIN
                EXEC dbo.usp_dnt_Stock_Ajustar
                    @CompanyCode,
                    @SalesCompanyCode,
                    @SalesWarehouseCode,
                    @ItemCode,
                    @Delta;
            END
        ELSE IF @OldMovementType = 'TR'
            BEGIN
                IF @OldDestinationWarehouse IS NULL
                    THROW 50020, 'La transferencia no tiene almacén destino.', 1;

                EXEC dbo.usp_dnt_Stock_Ajustar
                    @CompanyCode,
                    @SalesCompanyCode,
                    @SalesWarehouseCode,
                    @ItemCode,
                    @Delta;

                EXEC dbo.usp_dnt_Stock_Ajustar
                    @CompanyCode,
                    @SalesCompanyCode,
                    @OldDestinationWarehouse,
                    @ItemCode,
                    @NegativeDelta;
            END
        ELSE
            BEGIN
                THROW 50021, 'El tipo del movimiento no es válido.', 1;
            END;

        DELETE FROM dbo.MOV_INVENTARIO
        WHERE COD_CIA = @CompanyCode
          AND COMPANIA_VENTA_3 = @SalesCompanyCode
          AND ALMACEN_VENTA = @SalesWarehouseCode
          AND TIPO_MOVIMIENTO = @MovementType
          AND TIPO_DOCUMENTO = @DocumentType
          AND NRO_DOCUMENTO = @DocumentNumber
          AND COD_ITEM_2 = @ItemCode;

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
            DATOS_ANTERIORES
        )
        VALUES
        (
            'DELETE',
            @UserName,
            @CompanyCode,
            @SalesCompanyCode,
            @SalesWarehouseCode,
            @MovementType,
            @DocumentType,
            @DocumentNumber,
            @ItemCode,
            @OldData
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