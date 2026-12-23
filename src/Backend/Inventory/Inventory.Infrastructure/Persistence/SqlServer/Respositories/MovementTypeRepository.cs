using Dapper;
using Inventory.Application.Abstractions.Persistence.Data;
using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Domain.Entities;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Infrastructure.Persistence.SqlServer.Respositories
{
    public class MovementTypeRepository(
        IDbConnectionFactory connectionFactory
    ) : IMovementTypeRepository
    {
        private readonly IDbConnectionFactory _connectionFactory = connectionFactory;

        public async Task<IEnumerable<MovementType>> GetAllAsync()
        {
            using var connection = _connectionFactory.CreateConnection();

            return await connection.QueryAsync<MovementType>(
                "usp_MovimientoTipo_ObtenerTodos",
                commandType: CommandType.StoredProcedure
            );
        }
    }
}
