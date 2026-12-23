IF NOT EXISTS (SELECT 1 FROM dbo.STOCK_ALMACEN)
BEGIN
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        --Validaciones
        -- Validar que los tipos utilizados en los movimientos existan en el catálogo.
        IF EXISTS
        (
            SELECT 1
            FROM dbo.MOV_INVENTARIO M
            LEFT JOIN dbo.MOVIMIENTO_TIPO T
                ON T.CODIGO = M.TIPO_MOVIMIENTO
            WHERE T.CODIGO IS NULL
        )
        BEGIN
            THROW 50024,
                'Existen movimientos con tipos que no están registrados en MOVIMIENTO_TIPO.',
                1;
        END;

        -- Validar que todos los tipos tengan una regla de impacto implementada.
        IF EXISTS
        (
            SELECT 1
            FROM dbo.MOV_INVENTARIO
            WHERE TIPO_MOVIMIENTO NOT IN ('EN', 'SA', 'TR')
        )
        BEGIN
            THROW 50025,
                'Existen movimientos con tipos cuyo impacto en el stock no está implementado.',
                1;
        END;


        --Validar existencia de tipos
        IF EXISTS
        (
            SELECT CODIGO
            FROM (VALUES ('EN'), ('SA'), ('TR')) AS V(CODIGO)
            WHERE NOT EXISTS
            (
                SELECT 1
                FROM dbo.MOVIMIENTO_TIPO T
                WHERE T.CODIGO = V.CODIGO
            )
        )
        BEGIN
            THROW 50026,
                'Faltan tipos de movimiento requeridos en MOVIMIENTO_TIPO.',
                1;
        END;

        -- Validar cantidades.
        IF EXISTS
        (
            SELECT 1
            FROM dbo.MOV_INVENTARIO
            WHERE CANTIDAD IS NULL OR CANTIDAD <= 0
        )
        BEGIN
            THROW 50027,
                'Existen movimientos con cantidades nulas o no válidas.',
                1;
        END;
        

        --Inicia
        ;WITH MovimientosStock AS
        (
            -- Entradas.
            SELECT
                COD_CIA,
                COMPANIA_VENTA_3,
                ALMACEN_VENTA AS ALMACEN,
                COD_ITEM_2 AS COD_ITEM,
                CONVERT(BIGINT, CANTIDAD) AS CANTIDAD
            FROM dbo.MOV_INVENTARIO
            WHERE TIPO_MOVIMIENTO = 'EN'

            UNION ALL

            -- Salidas.
            SELECT
                COD_CIA,
                COMPANIA_VENTA_3,
                ALMACEN_VENTA,
                COD_ITEM_2,
                -CONVERT(BIGINT, CANTIDAD)
            FROM dbo.MOV_INVENTARIO
            WHERE TIPO_MOVIMIENTO = 'SA'

            UNION ALL

            -- Transferencias: salida del origen.
            SELECT
                COD_CIA,
                COMPANIA_VENTA_3,
                ALMACEN_VENTA,
                COD_ITEM_2,
                -CONVERT(BIGINT, CANTIDAD)
            FROM dbo.MOV_INVENTARIO
            WHERE TIPO_MOVIMIENTO = 'TR'

            UNION ALL

            -- Transferencias: entrada al destino.
            SELECT
                COD_CIA,
                COMPANIA_VENTA_3,
                ALMACEN_DESTINO,
                COD_ITEM_2,
                CONVERT(BIGINT, CANTIDAD)
            FROM dbo.MOV_INVENTARIO
            WHERE TIPO_MOVIMIENTO = 'TR'
        )
        SELECT
            COD_CIA,
            COMPANIA_VENTA_3,
            ALMACEN,
            COD_ITEM,
            SUM(CANTIDAD) AS STOCK_ACTUAL
        INTO #StockInicial
        FROM MovimientosStock
        GROUP BY
            COD_CIA,
            COMPANIA_VENTA_3,
            ALMACEN,
            COD_ITEM;

        IF EXISTS
        (
            SELECT 1
            FROM #StockInicial
            WHERE STOCK_ACTUAL < 0
        )
        BEGIN
            DROP TABLE #StockInicial;

            THROW 50023,
                'No se puede inicializar el stock: existen saldos negativos en los movimientos históricos.',
                1;
        END;

        INSERT INTO dbo.STOCK_ALMACEN
        (
            COD_CIA,
            COMPANIA_VENTA_3,
            ALMACEN,
            COD_ITEM,
            STOCK_ACTUAL
        )
        SELECT
            COD_CIA,
            COMPANIA_VENTA_3,
            ALMACEN,
            COD_ITEM,
            STOCK_ACTUAL
        FROM #StockInicial;

        DROP TABLE #StockInicial;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF OBJECT_ID('tempdb..#StockInicial') IS NOT NULL
            DROP TABLE #StockInicial;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END
ELSE
BEGIN
    PRINT 'STOCK_ALMACEN ya contiene registros. No se realizó la inicialización.';
END;
GO