using Inventory.Application.Abstractions.Services;
using Inventory.Application.DTOs.Movements;
using Inventory.Application.DTOs.Movimientos;
using Inventory.Domain.ValueObjects;

namespace Inventory.Presentation.Api.Endpoints
{
    public static class MovementEndpoints
    {
        public static void MapMovementEndpoints(this IEndpointRouteBuilder app) 
        {
            var group = app.MapGroup("api/movements")
                .WithTags("Movements");

            group.MapGet("/", GetAllAsync);

            group.MapGet("/by-key", GetByIdAsync)
                .WithName("GetByIdAsync");

            group.MapPost("/", CreateAsync);

            group.MapPut("/by-key", UpdateAsync);

            group.MapDelete("/by-key", DeleteAsync);
        }

        private static async Task<IResult> GetAllAsync(
            IMovementService service,
            [AsParameters] MovementFilterDTO filter) 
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

        private static async Task<IResult> GetByIdAsync(
            IMovementService service,
            [AsParameters] MovementKey key)
        {
            try
            {
                var movement = await service.GetByIdAsync(key);

                return movement is null
                    ? Results.NotFound()
                    : Results.Ok(movement);
            }
            catch (Exception ex)
            {
                return Results.Problem(
                    detail: ex.Message,
                    statusCode: StatusCodes.Status500InternalServerError);
            }
        }

        private static async Task<IResult> CreateAsync(
            IMovementService service,
            CreateMovementDTO request)
        {
            try
            {
                var movementCreated = await service.CreateAsync(request);

                return Results.CreatedAtRoute(
                    routeName: "GetByIdAsync",
                    routeValues:  new  { id  = movementCreated.Key },
                    value: movementCreated);
            }
            catch (Exception ex)
            {
                return Results.Problem(
                   detail: ex.Message,
                   statusCode: StatusCodes.Status500InternalServerError);
            }
        }


        private static async Task<IResult> UpdateAsync(
            IMovementService service,
            [AsParameters] MovementKey key,
            UpdateMovementDTO request)
        {
            try
            {
                await service.UpdateAsync(key, request);

                return Results.NoContent();
            }
            catch (Exception ex)
            {
                return Results.Problem(
                   detail: ex.Message,
                   statusCode: StatusCodes.Status500InternalServerError);
            }
        }

        private static async Task<IResult> DeleteAsync(
            IMovementService service,
            [AsParameters] MovementKey key)
        {
            try
            {
                await service.DeleteAsync(key);
                return Results.NoContent();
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
