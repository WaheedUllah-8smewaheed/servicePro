using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using ServiceHubApi.Auth;
using ServiceHubApi.Controllers;
using ServiceHubApi.Data;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;
using ServiceHubApi.Services;
using ServiceHubApi.Swagger;

var builder = WebApplication.CreateBuilder(args);

var useLocalPostgres = builder.Environment.IsDevelopment()
    && builder.Configuration.GetValue<bool>("Database:UseLocalPostgres");
var connectionString = (useLocalPostgres ? builder.Configuration.GetConnectionString("ServiceHubLocal") : null)
    ?? builder.Configuration.GetConnectionString("ServiceHub");
if (string.IsNullOrWhiteSpace(connectionString))
{
    throw new InvalidOperationException(
        "Configure the PostgreSQL connection using ConnectionStrings__ServiceHub.");
}

if (useLocalPostgres)
{
    connectionString = new Npgsql.NpgsqlConnectionStringBuilder(connectionString)
    {
        Host = "127.0.0.1",
        Port = 5432,
    }.ConnectionString;
}

if (args is ["check_signup"])
{
    if (!builder.Environment.IsDevelopment())
        throw new InvalidOperationException("The signup database check is for Development only.");
    Environment.ExitCode = await SignupStorageCheck.RunAsync(connectionString);
    return;
}

builder.Services.AddDbContext<ServiceHubDbContext>(options =>
    options.UseNpgsql(connectionString));
builder.Services.AddDataProtection();
builder.Services.AddSingleton<MediaStorageService>();
builder.Services.AddScoped<WalletService>();
builder.Services.AddScoped<Microsoft.AspNetCore.Identity.IPasswordHasher<AccountsUser>, DjangoPasswordHasher>();

if (args is ["seed_data"])
{
    if (!builder.Environment.IsDevelopment())
    {
        throw new InvalidOperationException("Demo seeding requires the Development environment.");
    }

    builder.Services.AddScoped<DemoDataSeeder>();
    await using var host = builder.Build();
    await using var scope = host.Services.CreateAsyncScope();
    await scope.ServiceProvider.GetRequiredService<DemoDataSeeder>().RunAsync();
    Console.WriteLine("Demo data committed.");
    return;
}

var signingKey = builder.Configuration["Jwt:SigningKey"];
if (string.IsNullOrWhiteSpace(signingKey) || Encoding.UTF8.GetByteCount(signingKey) < 32)
{
    throw new InvalidOperationException(
        "Configure Jwt:SigningKey with at least 32 UTF-8 bytes using user-secrets or an environment variable.");
}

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
builder.Services.AddStaffPortal(builder.Environment.IsDevelopment());
builder.Services.AddScoped<JwtTokenService>();
builder.Services.AddScoped<CurrentUserContext>();
builder.Services.AddScoped<WorkerProfileService>();
builder.Services.AddScoped<JobLifecycleService>();
builder.Services.AddScoped<PaymentService>();
builder.Services.AddScoped<OffersService>();
builder.Services.AddScoped<ReviewsService>();
builder.Services.AddSwaggerGen(options =>
{
    options.ResolveConflictingActions(apiDescriptions =>
        apiDescriptions.FirstOrDefault(description =>
            description.ActionDescriptor.DisplayName?.Contains(
                nameof(WorkersController.UpdateMyProfileJson),
                StringComparison.Ordinal) == true)
        ?? apiDescriptions.First());
    options.OperationFilter<WorkerProfileUpdateOperationFilter>();
    options.OperationFilter<BearerOperationFilter>();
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
});

var app = builder.Build();

app.UseMiddleware<ApiExceptionMiddleware>();
app.UseRouting();
app.UseRateLimiter();
app.Use(async (context, next) =>
{
    if (context.Request.Path.StartsWithSegments("/admin"))
    {
        context.Response.Headers.CacheControl = "no-store";
        context.Response.Headers["X-Content-Type-Options"] = "nosniff";
        context.Response.Headers["Referrer-Policy"] = "no-referrer";
        context.Response.Headers.ContentSecurityPolicy =
            "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'";
    }
    await next();
});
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
app.UseDevelopmentMedia();
app.UseSwagger(options => options.RouteTemplate = "api/schema/{documentName}.json");
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/api/schema/v1.json", "Kasib API v1");
    options.RoutePrefix = "api/docs";
});
app.MapApiDocumentation();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
app.MapRazorPages();

app.Run();

public partial class Program;
