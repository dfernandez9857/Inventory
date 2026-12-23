using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Application.Abstractions.Services;
using Inventory.Application.DTOs.Movements;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.Services
{
    public class MovementTypeService(IMovementTypeRepository repository) : IMovementTypeService
    {
        private readonly IMovementTypeRepository _respository = repository;
        public async Task<IEnumerable<MovementTypeDTO>> GetAllAsync()
        {
            var movementTypes = await _respository.GetAllAsync();

            return movementTypes.Select(x => new MovementTypeDTO
            {
                Code = x.Code,
                Name = x.Name
            });
        }
    }
}
