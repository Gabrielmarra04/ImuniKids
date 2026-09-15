using ImuniKids.Backend.DTOs;
using Microsoft.OpenApi.Any;
using Microsoft.OpenApi.Models;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace ImuniKids.Backend.Configuration;

public sealed class ConsultaCnsSchemaFilter : ISchemaFilter
{
    public void Apply(OpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type != typeof(ConsultaCnsRequest) || schema.Properties is null)
        {
            return;
        }

        if (schema.Properties.TryGetValue("cns", out var cns))
        {
            cns.Example = new OpenApiString("700406463990141");
        }
    }
}
