using Microsoft.AspNetCore.Authorization;
using Microsoft.Net.Http.Headers;
using Microsoft.OpenApi.Models;
using Microsoft.OpenApi.Writers;
using Swashbuckle.AspNetCore.Swagger;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace ServiceHubApi.Swagger;

internal static class ApiDocumentation
{
    private static readonly (string Format, MediaTypeHeaderValue Type)[] Representations =
    [
        ("yaml", new("application/vnd.oai.openapi")),
        ("yaml", new("application/yaml")),
        ("json", new("application/vnd.oai.openapi+json")),
        ("json", new("application/json")),
    ];

    public static void MapApiDocumentation(this WebApplication app)
    {
        app.MapGet("/api/schema/", Schema).AllowAnonymous().ExcludeFromDescription();
        app.MapGet("/api/redoc/", () => Results.Content("""
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <meta name="viewport" content="width=device-width, initial-scale=1">
              <title>Kasib API reference</title>
              <style>body { margin: 0 }</style>
            </head>
            <body>
              <redoc spec-url="/api/schema/v1.json"></redoc>
              <script src="https://cdn.jsdelivr.net/npm/redoc@2.1.5/bundles/redoc.standalone.js"></script>
            </body>
            </html>
            """, "text/html")).AllowAnonymous().ExcludeFromDescription();
    }

    private static IResult Schema(HttpContext context, ISwaggerProvider provider)
    {
        var format = context.Request.Query["format"].ToString();
        if (format is not ("" or "yaml" or "json"))
        {
            return Results.NotFound();
        }

        context.Response.Headers.Vary = "Accept";
        var accept = context.Request.GetTypedHeaders().Accept;
        var candidates = Representations.Where(r => format.Length == 0 || r.Format == format);
        var selected = accept.Count == 0 ? candidates.First() :
            (from header in accept
             where header.Quality != 0
             orderby header.Quality ?? 1 descending
             from candidate in candidates
             where candidate.Type.IsSubsetOf(header)
             select candidate).FirstOrDefault();
        if (selected.Type is null)
        {
            return Results.StatusCode(StatusCodes.Status406NotAcceptable);
        }

        using var output = new StringWriter();
        IOpenApiWriter writer = selected.Format == "json"
            ? new OpenApiJsonWriter(output)
            : new OpenApiYamlWriter(output);
        provider.GetSwagger("v1").SerializeAsV3(writer);
        writer.Flush();
        return Results.Content(output.ToString(), selected.Type.ToString());
    }
}

public sealed class BearerOperationFilter : IOperationFilter
{
    public void Apply(OpenApiOperation operation, OperationFilterContext context)
    {
        if (context.ApiDescription.ActionDescriptor.EndpointMetadata.OfType<IAllowAnonymous>().Any())
        {
            return;
        }

        var bearer = new OpenApiSecurityScheme
        {
            Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" },
        };
        operation.Security = [new OpenApiSecurityRequirement { [bearer] = Array.Empty<string>() }];
    }
}
