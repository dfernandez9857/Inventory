using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Application.Abstractions.Services;
using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Movements;
using Inventory.Application.DTOs.Movimientos;
using Inventory.Domain.ValueObjects;
using Inventory.Application.Mappings;

namespace Inventory.Application.Services
{
    public class MovementService(IMovementRepository repository) : IMovementService
    {
        private readonly IMovementRepository _repository = repository;

        public async Task<PagedResult<MovementDTO>> GetAllAsync(MovementFilterDTO filter)
        {
            var result = await _repository.GetAllAsync(filter);

            return new PagedResult<MovementDTO>
            {
                Items = result.Items
                    .Select(x=>x.ToDTO())
                    .ToList(),
                TotalRecords = result.TotalRecords,
                PageNumber = result.PageNumber,
                PageSize = result.PageSize
            };
        }

        public async Task<MovementDTO?> GetByIdAsync(MovementKey key)
        {
            var movement = await _repository.GetByIdAsync(key);
            return movement?.ToDTO();
        }
        public async Task<MovementDTO> CreateAsync(CreateMovementDTO createMovement)
        {
            var movement = createMovement.ToDomain();

            var movementCreated =  await _repository.CreateAsync(movement);

            return movementCreated.ToDTO();
        }

        public async Task UpdateAsync(MovementKey key, UpdateMovementDTO updateMovement)
        {
            var movement = updateMovement.ToDomain();

            await _repository.UpdateAsync(key, movement);
        }

        public Task DeleteAsync(MovementKey key)
        {
            return _repository.DeleteAsync(key);
        }
    }
}
