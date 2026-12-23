using Inventory.Application.DTOs.Stock;
using Inventory.Domain.Entities;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.Mappings
{
    public static class StockMappings
    {
        public static StockDTO ToDTO(this Stock domain) => new()
        {
            CompanyCode = domain.CompanyCode,
            SalesCompanyCode = domain.SalesCompanyCode,
            WarehouseCode = domain.WarehouseCode,
            ItemCode = domain.ItemCode,
            CurrentStock = domain.CurrentStock
        };
    }
}
