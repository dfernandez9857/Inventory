using Inventory.Application.Abstractions.Services;
using Inventory.Application.DTOs.Stock;

namespace Inventory.Presentation.Api.Endpoints
{
    public static class StockEndpoints
    {
        public static void MapStockEndpoints(this IEndpointRouteBuilder app)
        {
            var group = app.MapGroup("api/stocks")
                .WithTags("Stocks");

            group.MapGet("/", GetAllAsync);
        }

        private static async Task<IResult> GetAllAsync(
            IStockService service,
            [AsParameters] StockFilterDTO filter)
        {
            try
            {
                var result = await service.GetAllAsync(filter);

                return Results.Ok(result);
            }
            catch (Exception ex)
            {
                return Results.Problem(
                    detail: ex.Message,
                    statusCode: StatusCodes.Status500InternalServerError);
            }
        }
    }
}
