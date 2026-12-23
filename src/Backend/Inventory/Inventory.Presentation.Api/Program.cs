using Inventory.Application;
using Inventory.Infrastructure;
using Inventory.Presentation.Api.Endpoints;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
// Learn more about configuring Swagger/OpenAPI at https://aka.ms/aspnetcore/swashbuckle
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddApplication();
builder.Services.AddInfrastructure();

builder.Services.AddCors(option =>
{
    option.AddPolicy("AngularPolicy", policy =>
    {
        policy.WithOrigins("http://localhost:4200/")
            .AllowAnyHeader()
            .AllowAnyMethod();
    });

});

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.MapMovementEndpoints();
app.MapStockEndpoints();
app.MapMovementTypeEndpoints();

app.UseCors("AngularPolicy");

app.UseHttpsRedirection();
app.Run();
