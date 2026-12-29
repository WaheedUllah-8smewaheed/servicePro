using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using Microsoft.OpenApi.Writers;
using ServiceHubApi.Auth;
using ServiceHubApi.Controllers;
using ServiceHubApi.Data;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;
using ServiceHubApi.Services;
using ServiceHubApi.Swagger;
using Swashbuckle.AspNetCore.Swagger;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("ServiceHub");
if (string.IsNullOrWhiteSpace(connectionString))
{
    throw new InvalidOperationException(
        "Configure the PostgreSQL connection using ConnectionStrings__ServiceHub.");
}

var signingKey = builder.Configuration["Jwt:SigningKey"];
if (string.IsNullOrWhiteSpace(signingKey) || Encoding.UTF8.GetByteCount(signingKey) < 32)
{
    throw new InvalidOperationException(
        "Configure Jwt:SigningKey with at least 32 UTF-8 bytes using user-secrets or an environment variable.");
}

builder.Services.AddDbContext<ServiceHubDbContext>(options =>
    options.UseNpgsql(connectionString));
builder.Services
    .AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower;
        options.JsonSerializerOptions.DictionaryKeyPolicy = JsonNamingPolicy.SnakeCaseLower;
    });

builder.Services.Configure<Microsoft.AspNetCore.Mvc.ApiBehaviorOptions>(options =>
{
    options.InvalidModelStateResponseFactory = ApiErrorContract.InvalidModelStateResponse;
});

var cors = builder.Configuration.GetSection("Cors");
builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        if (cors.GetValue<bool>("AllowAnyOrigin"))
        {
            policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod();
        }
        else
        {
            policy.WithOrigins(cors.GetSection("AllowedOrigins").Get<string[]>() ?? [])
                .AllowAnyHeader()
                .AllowAnyMethod();
        }
    });
});

var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(signingKey));
builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = false,
            ValidateAudience = false,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = key,
            ClockSkew = TimeSpan.Zero,
            NameClaimType = "user_id",
            RoleClaimType = "role",
        };
        options.Events = new JwtBearerEvents
        {
            OnTokenValidated = async context =>
            {
                if (context.Principal?.FindFirst("token_type")?.Value != "access"
                    || !long.TryParse(context.Principal.FindFirst("user_id")?.Value, out var userId))
                {
                    context.Fail("Token is not a valid access token.");
                    return;
                }

                var db = context.HttpContext.RequestServices.GetRequiredService<ServiceHubDbContext>();
                var userExists = await db.AccountsUser.AnyAsync(
                    user => user.Id == userId && user.IsActive,
                    context.HttpContext.RequestAborted);
                if (!userExists)
                {
                    context.Fail("User not found or inactive.");
                }
            },
            OnChallenge = async context =>
            {
                context.HandleResponse();
                context.Response.StatusCode = StatusCodes.Status401Unauthorized;
                await context.Response.WriteAsJsonAsync(
                    ApiErrorContract.Create(
                        "AuthenticationFailed",
                        "Authentication credentials were not provided.",
                        new Dictionary<string, object?> { ["detail"] = "Authentication credentials were not provided." }));
            },
            OnForbidden = async context =>
            {
                context.Response.StatusCode = StatusCodes.Status403Forbidden;
                await context.Response.WriteAsJsonAsync(
                    ApiErrorContract.Create(
                        "PermissionDenied",
                        "You do not have permission to perform this action.",
                        new Dictionary<string, object?> { ["detail"] = "You do not have permission to perform this action." }));
            },
        };
    });

builder.Services.AddAuthorization(options =>
{
    options.FallbackPolicy = new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build();
});
builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<JwtTokenService>();
builder.Services.AddScoped<CurrentUserContext>();
builder.Services.AddScoped<WorkerProfileService>();
builder.Services.AddScoped<Microsoft.AspNetCore.Identity.IPasswordHasher<AccountsUser>, DjangoPasswordHasher>();
builder.Services.AddSingleton<MediaStorageService>();
builder.Services.AddSwaggerGen(options =>
{
    options.ResolveConflictingActions(apiDescriptions =>
        apiDescriptions.FirstOrDefault(description =>
            description.ActionDescriptor.DisplayName?.Contains(
                nameof(WorkersController.UpdateMyProfileJson),
                StringComparison.Ordinal) == true)
        ?? apiDescriptions.First());
    options.OperationFilter<WorkerProfileUpdateOperationFilter>();
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Kasib API",
        Description = "Home-services marketplace API for Pakistan (inDrive-style bidding)",
        Version = "1.0.0",
    });
    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        In = ParameterLocation.Header,
    });
    options.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer",
                },
            },
            Array.Empty<string>()
        },
    });
});

var app = builder.Build();
var mediaRoot = builder.Configuration["Media:Root"] ?? "media";
var mediaPath = Path.GetFullPath(Path.IsPathRooted(mediaRoot)
    ? mediaRoot
    : Path.Combine(app.Environment.ContentRootPath, mediaRoot));
Directory.CreateDirectory(mediaPath);

app.UseMiddleware<ApiExceptionMiddleware>();
app.UseCors();
app.UseStatusCodePages(async statusContext =>
{
    if (statusContext.HttpContext.Response.StatusCode == StatusCodes.Status404NotFound)
    {
        statusContext.HttpContext.Response.ContentType = "application/json";
        await statusContext.HttpContext.Response.WriteAsJsonAsync(
            ApiErrorContract.Create(
                "NotFound",
                "Not found.",
                new Dictionary<string, object?> { ["detail"] = "Not found." }));
    }
});
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(mediaPath),
    RequestPath = "/media",
});
app.UseSwagger(options => options.RouteTemplate = "api/schema/{documentName}.json");
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/api/schema/v1.json", "Kasib API v1");
    options.RoutePrefix = "api/docs";
});
app.MapGet("/api/schema/", (ISwaggerProvider provider) =>
{
    using var writer = new StringWriter();
    provider.GetSwagger("v1").SerializeAsV3(new OpenApiJsonWriter(writer));
    return Results.Content(writer.ToString(), "application/vnd.oai.openapi+json");
}).AllowAnonymous();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();

public partial class Program;
