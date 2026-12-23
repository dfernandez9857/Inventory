using Inventory.Application.DTOs.Movements;

namespace Inventory.Application.Abstractions.Services
{
    public interface IMovementTypeService
    {
        Task<IEnumerable<MovementTypeDTO>> GetAllAsync();
    }
}
