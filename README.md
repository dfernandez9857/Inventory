# Inventory

Aplicación full-stack para la gestión de movimientos de inventario y consulta de stock.

## Estructura del repositorio

- `src/Backend/Inventory/Inventory.slnx`: solución .NET 8.
  - `Inventory.Domain`: entidades y value objects.
  - `Inventory.Application`: DTOs, servicios, abstracciones y mapeos.
  - `Inventory.Infrastructure`: persistencia con Dapper/SQL Server.
  - `Inventory.Presentation.Api`: API mínima (endpoints).
- `src/Backend/Inventory/Scripts`: scripts SQL (`01` a `13`) para tablas, datos iniciales y stored procedures.
- `src/Frontend/inventory-ui`: aplicación Angular 17.

El backend organiza sus capas siguiendo principios de Clean Architecture: las dependencias apuntan hacia el dominio.

## Requisitos

- .NET 8 SDK
- Node.js + npm
- SQL Server

## Base de datos

1. Crear una base de datos en SQL Server.
2. Ejecutar los scripts en orden numérico desde `src/Backend/Inventory/Scripts` (`01` a `13`).

## Configuración del backend

La API requiere la cadena de conexión `ConnectionStrings:DefaultConnection`.

Ejemplo usando user-secrets (desde `src/Backend/Inventory`):

```powershell
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=localhost;Database=InventoryDb;Trusted_Connection=True;TrustServerCertificate=True;" --project Inventory.Presentation.Api/Inventory.Presentation.Api.csproj
```

> Ajusta el valor según tu entorno.

## Ejecutar backend

Desde la raíz del repositorio:

```powershell
dotnet run --project src/Backend/Inventory/Inventory.Presentation.Api/Inventory.Presentation.Api.csproj
```

URLs de desarrollo (launchSettings):

- `https://localhost:7264`
- `http://localhost:5147`
- Swagger (Development): `https://localhost:7264/swagger`

## Ejecutar frontend

Desde `src/Frontend/inventory-ui`:

```powershell
npm install
npm start
```

Aplicación: `http://localhost:4200`

La URL base de la API se configura en `src/Frontend/inventory-ui/src/environments/environment.ts` (`apiURL`).

## Funcionalidades implementadas (Frontend)

- **Movimientos** (`/movements`)
  - Listado paginado.
  - Filtros por fecha, tipo de movimiento y número de documento.
  - Creación de movimientos.
  - Edición de movimientos (la clave del movimiento se mantiene fija en edición).
  - Eliminación con confirmación.
- **Stock** (`/stock`)
  - Listado paginado.
  - Filtros por compañía, compañía de venta, almacén e ítem.
- **Componentes compartidos** (`src/app/shared/components`)
  - `loading`: indicador de carga.
  - `pagination`: paginación reutilizable.
  - `messages`: mensajes de éxito/error/alerta.

## Endpoints principales (API)

- `GET /api/movements` — listar movimientos (paginado/filtros)
- `GET /api/movements/by-key` — obtener movimiento por clave compuesta
- `POST /api/movements` — crear movimiento
- `PUT /api/movements/by-key` — actualizar movimiento
- `DELETE /api/movements/by-key` — eliminar movimiento
- `GET /api/stocks` — listar stock (paginado/filtros)
- `GET /api/movement-types` — listar tipos de movimiento activos

## Comandos útiles

### Backend
```powershell
dotnet build src/Backend/Inventory/Inventory.slnx
```

### Frontend
```powershell
npm run build
npm test
```

## Notas

- La API usa stored procedures definidos en `src/Backend/Inventory/Scripts`.
- CORS está configurado para `http://localhost:4200`.
- No hay proyectos de pruebas en el backend actualmente.

## Supuestos, decisiones de diseño y fuera de alcance

### Supuestos

- La clave del movimiento (7 campos) es inmodificable luego del registro: identifica al registro y es su PK. Por regla de negocio y porque así se solicitó, no se permite cambiarla; la edición solo modifica los campos de detalle y evita reasignar stock/auditoría por un cambio de identidad.
- `COD_CIA` y `COMPANIA_VENTA_3` se tratan como códigos independientes y se almacenan tal cual, sin normalización ni validación. Queda sin definir si "compañía" y `COD_CIA` son el mismo concepto.
- Las tablas `MOVIMIENTO_TIPO` (incluidos sus valores `EN`, `SA`, `TR`), `STOCK_ALMACEN` y `AUDITORIA_MOV_INVENTARIO` se definieron a criterio, sin un catálogo externo de referencia.

### Decisiones de diseño

- **Capas en el backend**: dominio, aplicación, infraestructura y API separadas para aislar las reglas de la BD y del framework; las dependencias apuntan hacia el dominio.
- **Stock y auditoría en stored procedures**: ajuste, reversión y auditoría ocurren en una sola transacción en la BD, manteniendo la consistencia sin duplicar reglas en C#.

### Fuera de alcance (por tiempo)

- Tablas maestras de compañías, almacenes y proveedores, y validación de códigos contra esas maestras (incluye resolver la equivalencia entre "compañía" y `COD_CIA`).
- Autenticación y autorización.
- Pruebas automatizadas en el backend.

## Uso de herramientas de IA

- Construcción del frontend.
- Elaboración y validaciones de parte de los stored procedures.
- Validación de la estructura de salida del paginado en el backend (`StockRepository.GetAllAsync` y `MovementRepository.GetAllAsync`).
- Creación de este `README.md`.

La estructura del proyecto (tanto frontend como backend) fue definida manualmente.
