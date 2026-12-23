using Dapper;
using Inventory.Application.Abstractions.Persistence.Data;
using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Stock;
using Inventory.Domain.Entities;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Infrastructure.Persistence.SqlServer.Respositories
{
    public class StockRepository(
        IDbConnectionFactory connectionFactory) : IStockRepository
    {
        private readonly IDbConnectionFactory _connectionFactory = connectionFactory;

        public async Task<PagedResult<Stock>> GetAllAsync(
            StockFilterDTO filter)
        {
            using var connection = _connectionFactory.CreateConnection();

            using var result = await connection.QueryMultipleAsync(
                "usp_dnt_Stock_ObtenerTodos",
                new
                {
                    filter.CompanyCode,
                    filter.SalesCompanyCode,
                    filter.WarehouseCode,
                    filter.ItemCode,
                    filter.PageNumber,
                    filter.PageSize
                },
                commandType: CommandType.StoredProcedure
            );

            var stocks = (await result.ReadAsync<Stock>()).ToList();

            var totalRecords = await result.ReadSingleAsync<int>();

            return new PagedResult<Stock>
            {
                Items = stocks,
                TotalRecords = totalRecords,
                PageNumber = filter.PageNumber,
                PageSize = filter.PageSize
            };
        }
    }
}
