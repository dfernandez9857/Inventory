using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Application.Abstractions.Services;
using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Stock;
using Inventory.Application.Mappings;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.Services
{
    public class StockService(IStockRepository repository) : IStockService
    {
        private readonly IStockRepository _repository = repository;

        public async Task<PagedResult<StockDTO>> GetAllAsync(
            StockFilterDTO filter)
        {
            var result = await _repository.GetAllAsync(filter);

            return new PagedResult<StockDTO>
            {
                Items = result.Items
                    .Select(x => x.ToDTO())
                    .ToList(),

                TotalRecords = result.TotalRecords,
                PageNumber = result.PageNumber,
                PageSize = result.PageSize
            };
        }
    }
}
