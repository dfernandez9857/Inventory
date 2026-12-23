IF NOT EXISTS (SELECT 1 FROM dbo.STOCK_ALMACEN)
BEGIN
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
END
ELSE
BEGIN
    PRINT 'STOCK_ALMACEN ya contiene registros. No se realizó la inicialización.';
END;
GO