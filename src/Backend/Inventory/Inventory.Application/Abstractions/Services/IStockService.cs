using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Stock;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.Abstractions.Services
{
    public interface IStockService
    {
        Task<PagedResult<StockDTO>> GetAllAsync(StockFilterDTO filter);
    }
}
