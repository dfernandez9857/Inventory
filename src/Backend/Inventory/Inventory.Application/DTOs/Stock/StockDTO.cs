using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.DTOs.Stock
{
    public class StockDTO
    {
        public string CompanyCode { get; set; } = string.Empty;
        public string SalesCompanyCode { get; set; } = string.Empty;
        public string WarehouseCode { get; set; } = string.Empty;
        public string ItemCode { get; set; } = string.Empty;
        public long CurrentStock { get; set; }
    }
}
