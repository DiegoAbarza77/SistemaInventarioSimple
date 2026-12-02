-- ============================================================
-- Script 02b (REFERENCIA del mentor): categorías ampliadas
-- Para un negocio tipo "mall chino" con comida, bebidas y confort.
-- Se puede ejecutar varias veces: solo inserta las que no existen.
-- Ajusta la lista con el dueño del negocio (ver notas al final).
-- ============================================================

USE InventarioDb;
GO

INSERT INTO dbo.Categorias (Nombre)
SELECT v.Nombre
FROM (VALUES
    -- Comida y bebida del día
    (N'Golosinas y dulces'),
    (N'Galletas y panadería'),
    (N'Abarrotes'),
    (N'Lácteos y fiambres'),
    (N'Helados y congelados'),
    (N'Jugos y aguas'),
    (N'Bebidas alcohólicas'),
    -- Confort y cuidado
    (N'Cuidado personal'),
    (N'Aseo del hogar'),
    (N'Farmacia básica'),
    -- Bazar
    (N'Cocina y bazar'),
    (N'Juguetes'),
    (N'Electrónica y accesorios'),
    (N'Ferretería menor'),
    (N'Ropa y calcetería'),
    (N'Fiestas y regalos'),
    (N'Mascotas')
) AS v(Nombre)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Categorias c WHERE c.Nombre = v.Nombre);
GO

SELECT Id, Nombre FROM dbo.Categorias ORDER BY Nombre;
GO

-- Notas:
-- * "Bebidas alcohólicas" requiere patente en muchos lugares: pregunta al dueño si aplica.
-- * Las 7 categorías del script 02 se mantienen: Snacks, Bebidas, Comida preparada,
--   Aseo y confort, Útiles y papelería, Hogar, Otros.
-- * Hay solapes (ej. "Aseo y confort" vs "Cuidado personal" y "Aseo del hogar").
--   Ejercicio: decide con el dueño cuáles conservar y desactiva las demás
--   (UPDATE Categorias SET Activo = 0 ...) en vez de borrarlas.
