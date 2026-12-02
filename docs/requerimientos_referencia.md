# Requerimientos - Versión de referencia ()



## Módulo Productos (RP)

| Id | Requerimiento |
|---|---|
| RP1 | Registrar un producto con código, nombre, descripción, precio y stock inicial. |
| RP2 | Editar nombre, descripción y precio de un producto existente. |
| RP3 | Desactivar un producto (no se elimina físicamente). |
| RP4 | Reactivar un producto desactivado. |
| RP5 | Consultar un producto por su id. |
| RP6 | Listar productos, con filtro por activos/inactivos. |
| RP7 | Buscar productos por nombre o código. |

## Módulo Inventario (RI)

| Id | Requerimiento |
|---|---|
| RI1 | Registrar una entrada de mercadería (compra a proveedor), con cantidad y fecha. |
| RI2 | Registrar una salida de mercadería (venta, merma, ajuste), con cantidad, motivo y fecha. |
| RI3 | Consultar la existencia actual de un producto. |
| RI4 | Consultar el historial de movimientos de un producto, filtrable por rango de fechas. |

## Módulo Proveedores (RV)

| Id | Requerimiento |
|---|---|
| RV1 | Registrar un proveedor con nombre, contacto, teléfono y correo. |
| RV2 | Editar los datos de un proveedor. |
| RV3 | Desactivar un proveedor. |
| RV4 | Consultar y listar proveedores. |
| RV5 | Asociar un proveedor a cada entrada de mercadería. |

## Módulo Reportes (RR)

| Id | Requerimiento |
|---|---|
| RR1 | Reporte de productos con stock por debajo de un mínimo. |
| RR2 | Reporte de movimientos por rango de fechas. |
| RR3 | Reporte de valor total del inventario (precio x stock). |

## Reglas de negocio (RN)

| Id | Regla | Por qué |
|---|---|---|
| RN1 | El precio debe ser mayor que 0. | Un precio 0 o negativo casi siempre es un error de captura. |
| RN2 | El stock nunca puede quedar negativo. Una salida mayor a la existencia se rechaza. | Evita inventario "fantasma". |
| RN3 | El código de producto es único. | Identifica el producto sin ambigüedad. El nombre sí puede repetirse. |
| RN4 | El stock NO se edita directamente: solo cambia mediante movimientos (RI1, RI2). | Garantiza trazabilidad: siempre se sabe por qué cambió. El stock inicial de RP1 se registra como un primer movimiento. |
| RN5 | No se pueden registrar movimientos de un producto desactivado. | Un producto inactivo ya no forma parte de la operación. |
| RN6 | Los movimientos son inmutables: no se editan ni se borran. Un error se corrige con un movimiento contrario. | Es el principio de un registro contable. |
| RN7 | Un producto o proveedor con historial nunca se elimina físicamente. | Preserva la integridad de los movimientos pasados. |
| RN8 | Toda cantidad en un movimiento debe ser mayor que 0. El tipo (entrada/salida) define el signo. | Evita ambigüedad entre "salida de 5" y "entrada de -5". |

## Cosas que dejé fuera a propósito

Se agregan en las etapas 9 y siguientes: usuarios y roles, autenticación y auditoría (quién hizo cada cambio).
