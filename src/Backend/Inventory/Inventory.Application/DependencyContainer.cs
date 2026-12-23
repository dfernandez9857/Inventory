using Inventory.Application.Abstractions.Services;
using Inventory.Application.Services;
using Microsoft.Extensions.DependencyInjection;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application
{
    public static class DependencyContainer
    {
        public static IServiceCollection AddApplication(this IServiceCollection services) 
        {
            services.AddScoped<IMovementService, MovementService>();
            services.AddScoped<IStockService, StockService>();
            services.AddScoped<IMovementTypeService, MovementTypeService>();

            return services;
        }
    }
}
