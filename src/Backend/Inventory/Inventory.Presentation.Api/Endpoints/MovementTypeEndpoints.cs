using Inventory.Application.Abstractions.Services;

namespace Inventory.Presentation.Api.Endpoints
{
    public static class MovementTypeEndpoints
    {
        public static void MapMovementTypeEndpoints(this IEndpointRouteBuilder app)
        {
            var group = app.MapGroup("api/movement-types")
                .WithTags("MovementTypes");

            group.MapGet("/", GetAllAsync);
        }

        private static async Task<IResult> GetAllAsync(
            IMovementTypeService service) 
        {
            try
            {
                var results =  await service.GetAllAsync();
                return Results.Ok(results);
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
