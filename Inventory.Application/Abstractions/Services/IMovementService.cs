using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Movements;
using Inventory.Application.DTOs.Movimientos;
using Inventory.Domain.ValueObjects;

namespace Inventory.Application.Abstractions.Services
{
    public interface IMovementService
    {
        Task<MovementDTO?> GetByIdAsync(MovementKey key);

        Task<PagedResult<MovementDTO>> GetAllAsync(
            MovementFilterDTO filter);

        Task<MovementDTO> CreateAsync(CreateMovementDTO createMovement);

        Task UpdateAsync(
            MovementKey key,
            UpdateMovementDTO updateMovement);

        Task DeleteAsync(MovementKey key);

    }
}
