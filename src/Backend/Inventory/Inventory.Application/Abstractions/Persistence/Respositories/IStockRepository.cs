using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Stock;
using Inventory.Domain.Entities;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.Abstractions.Persistence.Respositories
{
    public interface IStockRepository
    {
        Task<PagedResult<Stock>> GetAllAsync(StockFilterDTO filter);
    }
}
