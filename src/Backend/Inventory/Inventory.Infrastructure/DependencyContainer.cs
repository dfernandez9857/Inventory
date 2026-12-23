using Inventory.Application.Abstractions.Persistence.Data;
using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Infrastructure.Data;
using Inventory.Infrastructure.Persistence.SqlServer.Respositories;
using Microsoft.Extensions.DependencyInjection;

namespace Inventory.Infrastructure
{
    public static class DependencyContainer
    {
        public static IServiceCollection AddInfrastructure(this IServiceCollection services) 
        {

            services.AddSingleton<IDbConnectionFactory, SqlConnectionFactory>();

            services.AddScoped<IMovementRepository, MovementRepository>();
            services.AddScoped<IStockRepository, StockRepository>();
            services.AddScoped<IMovementTypeRepository, MovementTypeRepository>();

            return services;
        }
    }
}
