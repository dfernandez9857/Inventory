using Inventory.Application.DTOs.Common;
using Inventory.Application.DTOs.Movimientos;
using Inventory.Domain.Entities;
using Inventory.Domain.ValueObjects;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.Abstractions.Persistence.Respositories
{
    public interface IMovementRepository
    {
        Task<Movement> CreateAsync(Movement movement);
        Task UpdateAsync(MovementKey key, Movement movement);
        Task DeleteAsync(MovementKey key);
        Task<Movement?> GetByIdAsync(MovementKey key);
        Task<PagedResult<Movement>> GetAllAsync(MovementFilterDTO filter);
    }
}
