using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Domain.ValueObjects
{
    public sealed record MovementKey(
        string CompanyCode, // CodCia
        string SalesCompanyCode, //COMPANIA_VENTA_3
        string SalesWarehouseCode, //ALMACEN_VENTA
        string MovementType, //TIPO_MOVIMIENTO
        string DocumentType, //TIPO_DOCUMENTO
        string DocumentNumber, //NRO_DOCUMENTO
        string ItemCode //COD_ITEM_2
    );
}
