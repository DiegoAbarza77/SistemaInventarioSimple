# Modelo de datos - Versión de referencia (mentor)

> Úsalo para comparar con tu `modelo_datos.md`. Cada decisión tiene su porqué; si decides distinto, justifícalo.

## 1. Tablas

| Tabla | Para qué |
|---|---|
| `Proveedores` | Empresas a las que se compra (RV1-RV4). |
| `Productos` | Catálogo de productos (RP1-RP7). |
| `Movimientos` | Cada entrada o salida de stock (RI1, RI2, RI4). |

Opcional, para más adelante: `Categorias`. Lo dejamos fuera para mantenerlo simple.

## 2. Columnas

### Proveedores
| Columna | Tipo | Restricciones |
|---|---|---|
| Id | int | PK, IDENTITY(1,1) |
| Nombre | nvarchar(150) | NOT NULL |
| Contacto | nvarchar(100) | NULL |
| Telefono | nvarchar(30) | NULL |
| Correo | nvarchar(150) | NULL |
| Activo | bit | NOT NULL, DEFAULT 1 |
| FechaCreacion | datetime2 | NOT NULL, DEFAULT SYSUTCDATETIME() |

### Productos
| Columna | Tipo | Restricciones |
|---|---|---|
| Id | int | PK, IDENTITY(1,1) |
| Codigo | nvarchar(50) | NOT NULL, UNIQUE (RN3) |
| Nombre | nvarchar(150) | NOT NULL |
| Descripcion | nvarchar(500) | NULL |
| Precio | decimal(18,2) | NOT NULL, CHECK (Precio > 0) (RN1) |
| Stock | int | NOT NULL, DEFAULT 0, CHECK (Stock >= 0) (RN2) |
| Activo | bit | NOT NULL, DEFAULT 1 |
| FechaCreacion | datetime2 | NOT NULL, DEFAULT SYSUTCDATETIME() |

### Movimientos
| Columna | Tipo | Restricciones |
|---|---|---|
| Id | int | PK, IDENTITY(1,1) |
| ProductoId | int | NOT NULL, FK -> Productos(Id) |
| ProveedorId | int | NULL, FK -> Proveedores(Id) |
| Tipo | char(1) | NOT NULL, CHECK (Tipo IN ('E','S')) |
| Cantidad | int | NOT NULL, CHECK (Cantidad > 0) (RN8) |
| Motivo | nvarchar(200) | NULL |
| Fecha | datetime2 | NOT NULL, DEFAULT SYSUTCDATETIME() |

## 3. Relaciones

- Un **Producto** tiene muchos **Movimientos**; un Movimiento es de un solo Producto (1:N).
- Un **Proveedor** tiene muchos **Movimientos**; un Movimiento tiene como máximo un Proveedor (1:N). `ProveedorId` es NULL porque una salida (venta, merma) no tiene proveedor (RV5 aplica solo a entradas).
- Producto y Proveedor se relacionan **indirectamente** a través de los movimientos. No hay tabla puente porque no pedimos un catálogo "productos que vende cada proveedor". Si lo pidiéramos, sería muchos a muchos.

## 4. Decisiones clave

**Dinero:** `decimal(18,2)`, nunca `float`. `float` guarda aproximaciones binarias (0.1 no es exacto) y acumula errores de redondeo.

**Desactivar (RP3):** columna `Activo bit`, no se borra la fila. Cumple RN7.

**Stock (RN4):** lo guardo en `Productos.Stock` como valor *desnormalizado* y lo actualizo en la misma transacción que inserta el movimiento.
- Ventaja: consultar existencia (RI3) y el reporte de stock bajo (RR1) son lecturas rápidas, sin sumar miles de filas.
- Costo: hay que mantener consistentes `Stock` y `Movimientos`. Por eso la actualización se hace SIEMPRE en una transacción (lo practicaremos con un procedimiento almacenado en la Etapa 4, que además calza con el objetivo de ADO.NET).
- Alternativa válida: no guardar `Stock` y calcularlo con `SUM(CASE WHEN Tipo='E' THEN Cantidad ELSE -Cantidad END)`. Es más "puro" pero más lento.

**Movimientos inmutables (RN6):** no hay columnas de edición ni borrado lógico; solo se insertan filas.

**Fechas en UTC:** `SYSUTCDATETIME()` evita problemas de zona horaria cuando llegue la app móvil.

**Tipo como `char(1)`:** simple para empezar. Más adelante se puede pasar a una tabla de catálogo o a un enum de C#.

## 5. Lo que este diseño NO cubre todavía
- Quién hizo cada movimiento (usuarios, Etapa 9).
- Categorías, ubicaciones de almacén, costo de compra por unidad.
- Control de concurrencia (dos salidas simultáneas del mismo producto): lo veremos al implementar la transacción.

## 6. Diagrama (texto)

```
Proveedores 1 ───< Movimientos >─── 1 Productos >─── 1 Categorias
                       │
                       └── (VentaId, opcional) ──> Ventas 1 ───< DetalleVentas >─── 1 Productos
```

## 7. Ampliación v1.1: categorías, ventas y datos para un negocio real

Script: `sql/02_categorias_ventas_referencia.sql`.

### Categorias (nueva)
| Columna | Tipo | Restricciones |
|---|---|---|
| Id | int | PK, IDENTITY |
| Nombre | nvarchar(100) | NOT NULL, UNIQUE (RN15) |
| Activo | bit | NOT NULL, DEFAULT 1 |
| FechaCreacion | datetime2 | NOT NULL, DEFAULT SYSUTCDATETIME() |

### Productos (columnas nuevas)
| Columna | Tipo | Restricciones |
|---|---|---|
| CategoriaId | int | NULL, FK -> Categorias(Id) |
| Costo | decimal(18,2) | NOT NULL, DEFAULT 0, CHECK (Costo >= 0) |
| StockMinimo | int | NOT NULL, DEFAULT 0, CHECK (StockMinimo >= 0) |

`CategoriaId` queda NULL por ahora porque ya podrían existir productos sin categoría. Cuando todos tengan una, se puede volver NOT NULL.

### Ventas (nueva) - cabecera del ticket
| Columna | Tipo | Restricciones |
|---|---|---|
| Id | int | PK, IDENTITY |
| Fecha | datetime2 | NOT NULL, DEFAULT SYSUTCDATETIME() |
| MetodoPago | varchar(20) | NOT NULL, CHECK IN ('EFECTIVO','TARJETA','TRANSFERENCIA') |
| Estado | varchar(20) | NOT NULL, DEFAULT 'COMPLETADA', CHECK IN ('COMPLETADA','ANULADA') |
| Total | decimal(18,2) | NOT NULL, CHECK (Total >= 0) |
| FechaAnulacion | datetime2 | NULL |
| MotivoAnulacion | nvarchar(200) | NULL |

Un CHECK de tabla asegura coherencia: ANULADA exige FechaAnulacion; COMPLETADA no puede tenerla.

### DetalleVentas (nueva) - líneas del ticket
| Columna | Tipo | Restricciones |
|---|---|---|
| Id | int | PK, IDENTITY |
| VentaId | int | NOT NULL, FK -> Ventas(Id) |
| ProductoId | int | NOT NULL, FK -> Productos(Id) |
| Cantidad | int | NOT NULL, CHECK (Cantidad > 0) |
| PrecioUnitario | decimal(18,2) | NOT NULL, CHECK (> 0). Precio de ese día (RN10) |
| CostoUnitario | decimal(18,2) | NOT NULL, CHECK (>= 0). Costo de ese día (RN10) |
| Subtotal | calculada | Cantidad * PrecioUnitario, PERSISTED |

UNIQUE (VentaId, ProductoId): una sola línea por producto en cada venta.

### Movimientos (columna nueva)
| Columna | Tipo | Restricciones |
|---|---|---|
| VentaId | int | NULL, FK -> Ventas(Id). NULL si el movimiento no viene de una venta |

### Decisiones de esta ampliación
- **Los strings con CHECK (`'EFECTIVO'`…) en vez de números mágicos:** legibles al consultar la base. En C# se mapearán a un `enum`.
- **Precio y costo en la línea:** el ticket de hace un mes no cambia aunque hoy el producto cueste otra cosa. Sin esto, el reporte de ganancia (RS8) sería incorrecto.
- **Subtotal calculado:** evita que alguien guarde un subtotal que no coincida con cantidad x precio.
- **Total guardado en `Ventas`:** es redundante (se podría sumar), pero acelera los reportes. Se calcula siempre dentro de la misma transacción que crea la venta (RN13).
- **`VentaId` en `Movimientos`:** permite saber qué movimientos generó una venta y anularla con exactitud (RN11).
- **Fuera de alcance por ahora:** lotes y fechas de vencimiento, unidades a granel (cantidad decimal), descuentos, impuestos y usuarios/cajeros.
