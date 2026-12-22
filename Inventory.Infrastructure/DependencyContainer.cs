using Inventory.Application.Abstractions.Persistence.Data;
using Inventory.Application.Abstractions.Persistence.Respositories;
using Inventory.Infrastructure.Data;
using Inventory.Infrastructure.Persistence.SqlServer.Respositories;
using Microsoft.Extensions.DependencyInjection;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Infrastructure
{
    public static class DependencyContainer
    {
        public static IServiceCollection AddInfrastructure(this IServiceCollection services) 
        {

            services.AddSingleton<IDbConnectionFactory, SqlConnectionFactory>();

            services.AddScoped<IMovementRepository, MovementRepository>();

            return services;
        }
    }
}
