-- ============================================================
-- Script 01 (REFERENCIA del mentor): base de datos y 3 tablas
-- Compáralo con tu sql/01_crear_tablas.sql. Se puede ejecutar varias veces.
-- ============================================================

IF DB_ID('InventarioDb') IS NULL
    CREATE DATABASE InventarioDb;
GO

USE InventarioDb;
GO

IF OBJECT_ID('dbo.Productos', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Productos (
        Id            INT           IDENTITY(1,1) NOT NULL,
        Codigo        NVARCHAR(50)  NOT NULL,
        Nombre        NVARCHAR(150) NOT NULL,
        Descripcion   NVARCHAR(500) NULL,
        Precio        DECIMAL(18,2) NOT NULL,
        Stock         INT           NOT NULL CONSTRAINT DF_Productos_Stock DEFAULT 0,
        Activo        BIT           NOT NULL CONSTRAINT DF_Productos_Activo DEFAULT 1,
        FechaCreacion DATETIME2     NOT NULL CONSTRAINT DF_Productos_FechaCreacion DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_Productos        PRIMARY KEY (Id),
        CONSTRAINT UQ_Productos_Codigo UNIQUE (Codigo),
        CONSTRAINT CK_Productos_Precio CHECK (Precio > 0),   -- RN1
        CONSTRAINT CK_Productos_Stock  CHECK (Stock >= 0)    -- RN2
    );
END
GO

IF OBJECT_ID('dbo.Proveedores', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Proveedores (
        Id            INT           IDENTITY(1,1) NOT NULL,
        Nombre        NVARCHAR(150) NOT NULL,
        Contacto      NVARCHAR(100) NULL,
        Telefono      NVARCHAR(30)  NULL,
        Correo        NVARCHAR(150) NULL,
        Activo        BIT           NOT NULL CONSTRAINT DF_Proveedores_Activo DEFAULT 1,
        FechaCreacion DATETIME2     NOT NULL CONSTRAINT DF_Proveedores_FechaCreacion DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_Proveedores PRIMARY KEY (Id)
    );
END
GO

-- Tipo: 'E' = Entrada, 'S' = Salida. ProveedorId es NULL en salidas.
IF OBJECT_ID('dbo.Movimientos', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Movimientos (
        Id          INT           IDENTITY(1,1) NOT NULL,
        ProductoId  INT           NOT NULL,
        ProveedorId INT           NULL,
        Tipo        CHAR(1)       NOT NULL,
        Cantidad    INT           NOT NULL,
        Motivo      NVARCHAR(200) NULL,
        Fecha       DATETIME2     NOT NULL CONSTRAINT DF_Movimientos_Fecha DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_Movimientos             PRIMARY KEY (Id),
        CONSTRAINT FK_Movimientos_Productos   FOREIGN KEY (ProductoId)  REFERENCES dbo.Productos (Id),
        CONSTRAINT FK_Movimientos_Proveedores FOREIGN KEY (ProveedorId) REFERENCES dbo.Proveedores (Id),
        CONSTRAINT CK_Movimientos_Tipo        CHECK (Tipo IN ('E', 'S')),
        CONSTRAINT CK_Movimientos_Cantidad    CHECK (Cantidad > 0)       -- RN8
    );

    CREATE INDEX IX_Movimientos_ProductoId  ON dbo.Movimientos (ProductoId, Fecha);
    CREATE INDEX IX_Movimientos_ProveedorId ON dbo.Movimientos (ProveedorId);
END
GO
