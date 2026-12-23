using Inventory.Application.Abstractions.Persistence.Data;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using System.Data;

namespace Inventory.Infrastructure.Data
{
    public class SqlConnectionFactory : IDbConnectionFactory
    {
        private readonly string _connectionString;

        public SqlConnectionFactory(IConfiguration configuration)
        {
            _connectionString = configuration.GetConnectionString("DefaultConnection") ??
                throw new InvalidOperationException("No se encontró la cadena de conexión DefaultConnection.");
        }

        public IDbConnection CreateConnection() {
            return new SqlConnection(_connectionString);
        }
        
    }
}
