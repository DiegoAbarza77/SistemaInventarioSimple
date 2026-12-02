-- ============================================================
-- Script 02 (REFERENCIA del mentor): categorías, costo, stock mínimo y ventas
-- Se ejecuta DESPUÉS del script 01, sobre la base InventarioDb ya creada.
-- Se puede ejecutar varias veces sin error.
-- ============================================================

USE InventarioDb;
GO

-- ------------------------------------------------------------
-- 1. Categorias (RC1-RC3)
-- ------------------------------------------------------------
IF OBJECT_ID('dbo.Categorias', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Categorias (
        Id            INT           IDENTITY(1,1) NOT NULL,
        Nombre        NVARCHAR(100) NOT NULL,
        Activo        BIT           NOT NULL CONSTRAINT DF_Categorias_Activo DEFAULT 1,
        FechaCreacion DATETIME2     NOT NULL CONSTRAINT DF_Categorias_FechaCreacion DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_Categorias        PRIMARY KEY (Id),
        CONSTRAINT UQ_Categorias_Nombre UNIQUE (Nombre)
    );

    -- Categorías iniciales para un negocio tipo "mall chino"
    INSERT INTO dbo.Categorias (Nombre) VALUES
        (N'Snacks'), (N'Bebidas'), (N'Comida preparada'),
        (N'Aseo y confort'), (N'Útiles y papelería'), (N'Hogar'), (N'Otros');
END
GO

-- ------------------------------------------------------------
-- 2. Productos: CategoriaId, Costo, StockMinimo
--    (la restricción va dentro del ADD: así no falla al compilar el lote)
-- ------------------------------------------------------------
IF COL_LENGTH('dbo.Productos', 'CategoriaId') IS NULL
    ALTER TABLE dbo.Productos
        ADD CategoriaId INT NULL
            CONSTRAINT FK_Productos_Categorias FOREIGN KEY REFERENCES dbo.Categorias (Id);
GO

IF COL_LENGTH('dbo.Productos', 'Costo') IS NULL
    ALTER TABLE dbo.Productos
        ADD Costo DECIMAL(18,2) NOT NULL
            CONSTRAINT DF_Productos_Costo DEFAULT 0
            CONSTRAINT CK_Productos_Costo CHECK (Costo >= 0);
GO

IF COL_LENGTH('dbo.Productos', 'StockMinimo') IS NULL
    ALTER TABLE dbo.Productos
        ADD StockMinimo INT NOT NULL
            CONSTRAINT DF_Productos_StockMinimo DEFAULT 0
            CONSTRAINT CK_Productos_StockMinimo CHECK (StockMinimo >= 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Productos_CategoriaId')
    CREATE INDEX IX_Productos_CategoriaId ON dbo.Productos (CategoriaId);
GO

-- ------------------------------------------------------------
-- 3. Ventas (cabecera del ticket) - RS1-RS6
-- ------------------------------------------------------------
IF OBJECT_ID('dbo.Ventas', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Ventas (
        Id               INT           IDENTITY(1,1) NOT NULL,
        Fecha            DATETIME2     NOT NULL CONSTRAINT DF_Ventas_Fecha DEFAULT SYSUTCDATETIME(),
        MetodoPago       VARCHAR(20)   NOT NULL,
        Estado           VARCHAR(20)   NOT NULL CONSTRAINT DF_Ventas_Estado DEFAULT 'COMPLETADA',
        Total            DECIMAL(18,2) NOT NULL,
        FechaAnulacion   DATETIME2     NULL,
        MotivoAnulacion  NVARCHAR(200) NULL,

        CONSTRAINT PK_Ventas            PRIMARY KEY (Id),
        CONSTRAINT CK_Ventas_MetodoPago CHECK (MetodoPago IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA')),
        CONSTRAINT CK_Ventas_Estado     CHECK (Estado IN ('COMPLETADA', 'ANULADA')),
        CONSTRAINT CK_Ventas_Total      CHECK (Total >= 0),
        -- Una venta anulada debe tener fecha de anulación, y una completada no
        CONSTRAINT CK_Ventas_Anulacion  CHECK (
            (Estado = 'ANULADA'    AND FechaAnulacion IS NOT NULL) OR
            (Estado = 'COMPLETADA' AND FechaAnulacion IS NULL))
    );

    CREATE INDEX IX_Ventas_Fecha ON dbo.Ventas (Fecha);   -- consultas por fecha (RS5)
END
GO

-- ------------------------------------------------------------
-- 4. DetalleVentas (líneas del ticket)
--    Guarda PrecioUnitario y CostoUnitario DE ESE DÍA (snapshot).
-- ------------------------------------------------------------
IF OBJECT_ID('dbo.DetalleVentas', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DetalleVentas (
        Id             INT           IDENTITY(1,1) NOT NULL,
        VentaId        INT           NOT NULL,
        ProductoId     INT           NOT NULL,
        Cantidad       INT           NOT NULL,
        PrecioUnitario DECIMAL(18,2) NOT NULL,
        CostoUnitario  DECIMAL(18,2) NOT NULL,
        Subtotal       AS (Cantidad * PrecioUnitario) PERSISTED,   -- columna calculada

        CONSTRAINT PK_DetalleVentas           PRIMARY KEY (Id),
        CONSTRAINT FK_DetalleVentas_Ventas    FOREIGN KEY (VentaId)    REFERENCES dbo.Ventas (Id),
        CONSTRAINT FK_DetalleVentas_Productos FOREIGN KEY (ProductoId) REFERENCES dbo.Productos (Id),
        CONSTRAINT UQ_DetalleVentas_Linea     UNIQUE (VentaId, ProductoId),  -- una línea por producto
        CONSTRAINT CK_DetalleVentas_Cantidad  CHECK (Cantidad > 0),
        CONSTRAINT CK_DetalleVentas_Precio    CHECK (PrecioUnitario > 0),
        CONSTRAINT CK_DetalleVentas_Costo     CHECK (CostoUnitario >= 0)
    );

    CREATE INDEX IX_DetalleVentas_ProductoId ON dbo.DetalleVentas (ProductoId);  -- "más vendidos"
END
GO

-- ------------------------------------------------------------
-- 5. Movimientos: enlazar el movimiento con la venta que lo originó
--    NULL en movimientos que no son ventas (compras, mermas, ajustes)
-- ------------------------------------------------------------
IF COL_LENGTH('dbo.Movimientos', 'VentaId') IS NULL
    ALTER TABLE dbo.Movimientos
        ADD VentaId INT NULL
            CONSTRAINT FK_Movimientos_Ventas FOREIGN KEY REFERENCES dbo.Ventas (Id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Movimientos_VentaId')
    CREATE INDEX IX_Movimientos_VentaId ON dbo.Movimientos (VentaId);
GO
