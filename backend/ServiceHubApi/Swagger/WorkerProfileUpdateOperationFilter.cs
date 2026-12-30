using Microsoft.OpenApi.Models;
using ServiceHubApi.DTOs;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace ServiceHubApi.Swagger;

public sealed class WorkerProfileUpdateOperationFilter : IOperationFilter
{
    public void Apply(OpenApiOperation operation, OperationFilterContext context)
    {
        var apiDescription = context.ApiDescription;
        if (!string.Equals(apiDescription.HttpMethod, "PATCH", StringComparison.Ordinal)
            || !string.Equals(
                apiDescription.RelativePath?.TrimEnd('/'),
                "api/v1/workers/me/profile",
                StringComparison.Ordinal))
        {
            return;
        }

        var formSchema = context.SchemaGenerator.GenerateSchema(
            typeof(WorkerProfileFormUpdateDto),
            context.SchemaRepository);
        operation.RequestBody ??= new OpenApiRequestBody();
        operation.RequestBody.Content["multipart/form-data"] =
            new OpenApiMediaType { Schema = formSchema };
        operation.RequestBody.Content["application/x-www-form-urlencoded"] =
            new OpenApiMediaType { Schema = formSchema };
    }
}
