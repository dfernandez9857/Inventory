using Inventory.Application.DTOs.Movements;
using Inventory.Domain.Entities;

namespace Inventory.Application.Mappings
{
    public static class MovementMappings
    {
        public static Movement ToDomain(this CreateMovementDTO dto) => new()
        {
            CompanyCode = dto.CompanyCode,
            SalesCompanyCode = dto.SalesCompanyCode,
            SalesWarehouseCode = dto.SalesWarehouseCode,
            MovementType = dto.MovementType,
            DocumentType = dto.DocumentType,
            DocumentNumber = dto.DocumentNumber,
            ItemCode = dto.ItemCode,
            Supplier = dto.Supplier,
            DestinationWarehouse = dto.DestinationWarehouse,
            Quantity = dto.Quantity,
            TransactionDate = dto.TransactionDate,
            ReferenceDocument1 = dto.ReferenceDocument1,
            ReferenceDocument2 = dto.ReferenceDocument2,
            ReferenceDocument3 = dto.ReferenceDocument3,
            ReferenceDocument4 = dto.ReferenceDocument4,
            ReferenceDocument5 = dto.ReferenceDocument5
        };

        public static Movement ToDomain(this UpdateMovementDTO dto) => new()
        {
            CompanyCode = dto.CompanyCode,
            SalesCompanyCode = dto.SalesCompanyCode,
            SalesWarehouseCode = dto.SalesWarehouseCode,
            MovementType = dto.MovementType,
            DocumentType = dto.DocumentType,
            DocumentNumber = dto.DocumentNumber,
            ItemCode = dto.ItemCode,
            Supplier = dto.Supplier,
            DestinationWarehouse = dto.DestinationWarehouse,
            Quantity = dto.Quantity,
            TransactionDate = dto.TransactionDate,
            ReferenceDocument1 = dto.ReferenceDocument1,
            ReferenceDocument2 = dto.ReferenceDocument2,
            ReferenceDocument3 = dto.ReferenceDocument3,
            ReferenceDocument4 = dto.ReferenceDocument4,
            ReferenceDocument5 = dto.ReferenceDocument5
        };

        public static MovementDTO ToDTO(this Movement domain) => new()
        {
            CompanyCode = domain.CompanyCode,
            SalesCompanyCode = domain.SalesCompanyCode,
            SalesWarehouseCode = domain.SalesWarehouseCode,
            MovementType = domain.MovementType,
            DocumentType = domain.DocumentType,
            DocumentNumber = domain.DocumentNumber,
            ItemCode = domain.ItemCode,
            Supplier = domain.Supplier,
            DestinationWarehouse = domain.DestinationWarehouse,
            Quantity = domain.Quantity,
            TransactionDate = domain.TransactionDate,
            ReferenceDocument1 = domain.ReferenceDocument1,
            ReferenceDocument2 = domain.ReferenceDocument2,
            ReferenceDocument3 = domain.ReferenceDocument3,
            ReferenceDocument4 = domain.ReferenceDocument4,
            ReferenceDocument5 = domain.ReferenceDocument5
        };
    }
}
