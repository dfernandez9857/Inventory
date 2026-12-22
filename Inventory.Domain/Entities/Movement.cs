using Inventory.Domain.ValueObjects;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Linq;

namespace Inventory.Domain.Entities
{
    public class Movement
    {
        public string CompanyCode { get; set; } = string.Empty;
        public string SalesCompanyCode { get; set; } = string.Empty;
        public string SalesWarehouseCode { get; set; } = string.Empty;
        public string MovementType { get; set; } = string.Empty;
        public string DocumentType { get; set; } = string.Empty;
        public string DocumentNumber { get; set; } = string.Empty;
        public string ItemCode { get; set; } = string.Empty;
        public string? Supplier { get; set; }
        public string? DestinationWarehouse { get; set; }
        public int? Quantity { get; set; }
        public DateTime? TransactionDate { get; set; }
        public string? ReferenceDocument1 { get; set; }
        public string? ReferenceDocument2 { get; set; }
        public string? ReferenceDocument3 { get; set; }
        public string? ReferenceDocument4 { get; set; }
        public string? ReferenceDocument5 { get; set; }

        public MovementKey Key => new(
            CompanyCode,
            SalesCompanyCode,
            SalesWarehouseCode,
            MovementType,
            DocumentType,
            DocumentNumber,
            ItemCode
        );
    }
}
