using Dapper;
using Inventory.Application.Abstractions.Persistence.Data;
using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Movimientos;
using Inventory.Domain.Entities;
using Inventory.Domain.ValueObjects;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Infrastructure.Persistence.SqlServer.Respositories
{
    public class MovementRepository(IDbConnectionFactory connectionFactory) : IMovementRepository
    {
        private readonly IDbConnectionFactory _connectionFactory = connectionFactory;

        public async Task<PagedResult<Movement>> GetAllAsync(MovementFilterDTO filter)
        {
            using var connection = _connectionFactory.CreateConnection();

            using var result = await connection.QueryMultipleAsync(
                "usp_dnt_MovInventario_ObtenerTodos",
                new
                {
                    filter.StartDate,
                    filter.EndDate,
                    filter.MovementType,
                    filter.DocumentNumber,
                    filter.PageNumber,
                    filter.PageSize
                },
                commandType: CommandType.StoredProcedure
            );

            var movements = await result.ReadAsync<Movement>();

            var totalRegistros = await result.ReadSingleAsync<int>();

            return new PagedResult<Movement>
            {
                Items = movements,
                TotalRecords = totalRegistros,
                PageNumber = filter.PageNumber,
                PageSize = filter.PageSize
            };
        }
        

        public async Task<Movement?> GetByIdAsync(MovementKey key)
        {
            using var connection = _connectionFactory.CreateConnection();

            return await connection.QuerySingleOrDefaultAsync<Movement>(
                "usp_dnt_MovInventario_ObtenerPorId",
                new
                {
                    key.CompanyCode,
                    key.SalesCompanyCode,
                    key.SalesWarehouseCode,
                    key.MovementType,
                    key.DocumentType,
                    key.DocumentNumber,
                    key.ItemCode
                },
                commandType: CommandType.StoredProcedure
            );
        }

        public async Task<Movement> CreateAsync(Movement movement)
        {
            using var connection = _connectionFactory.CreateConnection();

            var parameters = new
            {
                movement.CompanyCode,
                movement.SalesCompanyCode,
                movement.SalesWarehouseCode,
                movement.MovementType,
                movement.DocumentType,
                movement.DocumentNumber,
                movement.ItemCode,
                movement.Supplier,
                movement.DestinationWarehouse,
                movement.Quantity,
                movement.TransactionDate,
                movement.ReferenceDocument1,
                movement.ReferenceDocument2,
                movement.ReferenceDocument3,
                movement.ReferenceDocument4,
                movement.ReferenceDocument5

            };

            return await connection.QuerySingleAsync<Movement>(
                "usp_dnt_MovInventario_Registrar",
                parameters,
                commandType: CommandType.StoredProcedure
            );
        }

        public async Task UpdateAsync(MovementKey key, Movement movement)
        {
            using var connection = _connectionFactory.CreateConnection();

            var parameters = new
            {
                CompanyCode = key.CompanyCode,
                SalesCompanyCode = key.SalesCompanyCode,
                SalesWarehouseCode = key.SalesWarehouseCode,
                MovementType = key.MovementType,
                DocumentType = key.DocumentType,
                DocumentNumber = key.DocumentNumber,
                ItemCode = key.ItemCode,
                NewCompanyCode = movement.CompanyCode,
                NewSalesCompanyCode = movement.SalesCompanyCode,
                NewSalesWarehouseCode = movement.SalesWarehouseCode,
                NewMovementType = movement.MovementType,
                NewDocumentType = movement.DocumentType,
                NewDocumentNumber = movement.DocumentNumber,
                NewItemCode = movement.ItemCode,
                NewSupplier = movement.Supplier,
                NewDestinationWarehouse = movement.DestinationWarehouse,
                NewQuantity = movement.Quantity,
                NewTransactionDate = movement.TransactionDate,
                NewReferenceDocument1 = movement.ReferenceDocument1,
                NewReferenceDocument2 = movement.ReferenceDocument2,
                NewReferenceDocument3 = movement.ReferenceDocument3,
                NewReferenceDocument4 = movement.ReferenceDocument4,
                NewReferenceDocument5 = movement.ReferenceDocument5
            };

            await connection.ExecuteAsync(
                "usp_dnt_MovInventario_Actualizar",
                parameters,
                commandType: CommandType.StoredProcedure
            );
        }

        public async Task DeleteAsync(MovementKey key)
        {
            using var connection = _connectionFactory.CreateConnection();

            await connection.ExecuteAsync(
                "usp_dnt_MovInventario_Eliminar",
                new
                {
                    key.CompanyCode,
                    key.SalesCompanyCode,
                    key.SalesWarehouseCode,
                    key.MovementType,
                    key.DocumentType,
                    key.DocumentNumber,
                    key.ItemCode
                },
                commandType: CommandType.StoredProcedure
            );
        }
    }
}
