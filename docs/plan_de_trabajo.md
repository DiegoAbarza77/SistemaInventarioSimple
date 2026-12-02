# Plan de trabajo - Sistema de Inventario Simple

Cómo usar este documento: avanzamos **una etapa a la vez, en orden**. Una etapa se cierra cuando están sus entregables y has superado su prueba de salida. Cada tarea dice quién hace qué: tú escribes, el mentor guía y revisa.

## El ciclo que se repite en cada módulo

Todo módulo (Productos, Proveedores, Inventario, Ventas...) sigue los mismos 7 pasos. Aprenderlos una vez sirve para siempre:

1. **Requerimiento:** qué debe hacer (RP1, RS1...).
2. **Reglas de negocio:** qué NO puede pasar (RN1...).
3. **Datos:** tablas y restricciones.
4. **Lógica en SQL:** consultas y procedimientos almacenados cuando haga falta.
5. **Código C#:** entidad, acceso a datos, servicio y endpoint de la API.
6. **Prueba:** Swagger/Postman y casos de error.
7. **Documentación y commit:** qué se hizo, y un commit en Git.

---

## Estado actual

| Etapa | Estado |
|---|---|
| 1. Análisis y planificación | Hecho (documentos de referencia; falta tu versión si quieres) |
| 2. Configuración del entorno | Casi: falta crear la solución y los proyectos |
| 3. Diseño de base de datos | Hecho (3 tablas base + categorías y ventas) |
| 4. SQL Server | En pausa: scripts 01 y 02 listos, faltan consultas y procedimientos |
| 5 a 10 | Pendientes |

---

## Etapa 1: Análisis y planificación

**Objetivo:** saber exactamente qué se va a construir antes de escribir código.

| Tarea | Entregable |
|---|---|
| Listar requerimientos por módulo | `docs/requerimientos.md` |
| Definir reglas de negocio | Sección de reglas (RN) en el mismo documento |
| Definir la arquitectura en capas | `docs/arquitectura.md` (diagrama y explicación breve) |
| Definir alcance: versión 1 y versión 2 | Sección "dentro / fuera de alcance" |

**Aprendes:** analizar un requerimiento y convertirlo en reglas verificables.
**Prueba de salida:** puedes explicar con tus palabras por qué la API no habla directo con el cliente y por qué eso permite añadir una app móvil.

## Etapa 2: Configuración del entorno

**Objetivo:** que todo compile y se conecte antes de programar funcionalidad.

| Tarea | Entregable |
|---|---|
| SDK .NET 10 fijado con `global.json` | Hecho |
| Git inicializado, `.gitignore`, README | Hecho |
| Crear la solución | `src/SistemaInventario.sln` (o `.slnx`) |
| Crear los 3 proyectos (Domain, Data, Api) y sus referencias | Estructura de carpetas |
| Crear repositorio en GitHub y primer push | Repositorio remoto |
| Primer "Hola mundo" de la API en Swagger | API corriendo en `https://localhost` |

**Aprendes:** qué es una solución, un proyecto y una referencia; compilar y ejecutar desde Visual Studio y desde la terminal.
**Prueba de salida:** `dotnet build` pasa sin errores y Swagger abre en el navegador.

## Etapa 3: Diseño de base de datos

**Objetivo:** un modelo de datos correcto, con reglas dentro de la propia base.

| Tarea | Entregable |
|---|---|
| Identificar tablas y columnas | `docs/modelo_datos.md` |
| Definir relaciones y restricciones | Mismo documento |
| Dibujar el diagrama entidad-relación | Diagrama (SSMS puede generarlo) |

**Aprendes:** normalización básica, claves primarias y foráneas, tipos de dato, restricciones.
**Prueba de salida:** intentas insertar datos inválidos a propósito y la base los rechaza.

## Etapa 4: SQL Server

**Objetivo:** que la base tenga datos, consultas y lógica transaccional.

| Tarea | Entregable |
|---|---|
| Crear la base y las tablas | `sql/01_...`, `sql/02_...` (hechos) |
| Datos de prueba (productos, proveedores, categorías) | `sql/03_datos_prueba.sql` |
| Consultas básicas: `SELECT`, `WHERE`, `ORDER BY`, `JOIN`, `GROUP BY` | `sql/04_consultas.sql` |
| Procedimiento: registrar entrada | `sql/05_usp_registrar_entrada.sql` |
| Procedimiento: registrar salida | `sql/06_usp_registrar_salida.sql` |
| Procedimiento: registrar venta | `sql/07_usp_registrar_venta.sql` |
| Procedimiento: anular venta | `sql/08_usp_anular_venta.sql` |
| Vistas o consultas para reportes | `sql/09_reportes.sql` |

**Aprendes:** `JOIN`, agrupaciones, transacciones, `TRY...CATCH`, procedimientos almacenados, parámetros.
**Prueba de salida:** una venta con stock insuficiente falla y no deja ningún dato a medias.

## Etapa 5: Backend C#

**Objetivo:** una API REST con lógica de negocio, por módulos.

Orden de módulos, de más simple a más complejo:

1. Categorías
2. Proveedores
3. Productos
4. Movimientos / Inventario
5. Ventas
6. Reportes

Por cada módulo se hace, en este orden:

| Paso | Qué es | Dónde |
|---|---|---|
| Entidad | Clase C# que representa la tabla | `Domain` |
| DbContext y configuración | Mapea las clases a tablas (EF Core) | `Data` |
| DTO | Objeto que entra y sale por la API (no se expone la entidad directa) | `Api` |
| Servicio | Aquí viven las reglas de negocio | `Data` o `Application` |
| Controlador | Recibe la petición HTTP y llama al servicio | `Api` |
| Validaciones | Rechazar datos inválidos con mensajes claros | `Api` |

**Aprendes:** clases y propiedades, `async/await`, inyección de dependencias, LINQ, REST (`GET`, `POST`, `PUT`, `DELETE`), códigos HTTP (200, 201, 400, 404).
**Prueba de salida:** el CRUD de cada módulo funciona completo desde Swagger.

## Etapa 6: Integración (C# con SQL Server)

**Objetivo:** unir la API con la base, y conocer las dos formas de hacerlo.

| Tarea | Entregable |
|---|---|
| Cadena de conexión segura (sin contraseñas en Git) | `appsettings.json` y *User Secrets* |
| EF Core para CRUD normal | Hecho dentro de la Etapa 5 |
| Migraciones de EF Core (o mantener los scripts SQL) | Decisión documentada |
| ADO.NET para llamar a los procedimientos almacenados (ventas y entradas) | Clase de acceso con `SqlConnection` y `SqlCommand` |
| Manejo de errores de base en la API | Mensajes claros al cliente |

**Aprendes:** cuándo conviene EF Core y cuándo ADO.NET; transacciones desde C#; manejo de excepciones.
**Prueba de salida:** registrar una venta desde Swagger descuenta el stock correctamente.

## Etapa 7: Pruebas

| Tarea | Entregable |
|---|---|
| Probar cada endpoint con Swagger y Postman | Colección de Postman exportada en `docs/` |
| Casos felices y casos de error por cada requerimiento | Tabla de casos de prueba |
| Pruebas unitarias de las reglas de negocio (xUnit) | Proyecto `Inventario.Tests` |
| Prueba de concurrencia: dos ventas del mismo producto a la vez | Resultado documentado |

**Aprendes:** diseñar casos de prueba, pruebas automáticas, depuración con puntos de interrupción.
**Prueba de salida:** cada requerimiento (RP, RI, RV, RS, RR) tiene al menos un caso probado.

## Etapa 8: Frontend web

**Objetivo:** una interfaz que consuma la API, sin tocar la base directamente.

| Tarea | Entregable |
|---|---|
| Elegir tecnología (Blazor, React o similar) | Decisión documentada |
| Pantalla de productos | Lista, crear, editar, desactivar |
| Pantalla de ventas (la más importante para el negocio) | Buscar por código de barras, armar el ticket |
| Pantalla de inventario y reportes | Stock bajo, ventas del día |

**Aprendes:** consumir una API, formularios, validación en pantalla.

## Etapa 9: Seguridad

| Tarea | Entregable |
|---|---|
| Usuarios y roles (dueño, cajero) | Tablas `Usuarios` y `Roles` |
| Autenticación con JWT | Login que devuelve un token |
| Autorización por rol | El cajero no puede cambiar precios, por ejemplo |
| Auditoría | Quién hizo cada cambio y cuándo |
| Contraseñas con hash | Nunca se guardan en texto plano |

**Aprendes:** autenticación frente a autorización, JWT, hash de contraseñas, buenas prácticas de seguridad.

## Etapa 10: Aplicación móvil

| Tarea | Entregable |
|---|---|
| Elegir tecnología (MAUI, Flutter o similar) | Decisión documentada |
| Consumir la misma API | Sin cambios en el backend |
| Funciones clave: consultar stock, escanear código de barras | App básica |

**Aprendes:** por qué la arquitectura en capas valió la pena: la API ya existe.

---

## Versión 2 (después de las 10 etapas)

Lotes con fecha de vencimiento, descuentos e impuestos, ventas a granel (cantidades decimales), informes en PDF, copias de seguridad y puesta en producción.

## Documentos que tendrás al final

| Documento | Etapa |
|---|---|
| `requerimientos.md` | 1 |
| `arquitectura.md` | 1 |
| `modelo_datos.md` y diagrama ER | 3 |
| Scripts `sql/` numerados | 3 y 4 |
| Colección de Postman y tabla de casos de prueba | 7 |
| `README.md` con cómo instalar y ejecutar | Todas |
| Historial de commits en GitHub | Todas |
