using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.DTOs.Stock
{
    public class StockFilterDTO
    {
        public string? CompanyCode { get; set; }
        public string? SalesCompanyCode { get; set; }
        public string? WarehouseCode { get; set; }
        public string? ItemCode { get; set; }

        public int PageNumber { get; set; } = 1;
        public int PageSize { get; set; } = 20;
    }
}
