using Inventory.Application.Abstractions.Persistence.Data;
using Inventory.Infrastructure.Data;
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

            return services;
        }
    }
}
