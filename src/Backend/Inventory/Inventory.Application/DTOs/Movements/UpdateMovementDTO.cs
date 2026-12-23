namespace Inventory.Application.DTOs.Movements
{
    public class UpdateMovementDTO
    {
        public string? Supplier { get; set; }
        public string? DestinationWarehouse { get; set; }
        public int? Quantity { get; set; }
        public DateTime? TransactionDate { get; set; }
        public string? ReferenceDocument1 { get; set; }
        public string? ReferenceDocument2 { get; set; }
        public string? ReferenceDocument3 { get; set; }
        public string? ReferenceDocument4 { get; set; }
        public string? ReferenceDocument5 { get; set; }
    }
}
