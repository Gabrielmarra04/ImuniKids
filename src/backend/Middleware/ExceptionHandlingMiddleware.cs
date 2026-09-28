namespace ImuniKids.Backend.Middleware;

public class ExceptionHandlingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly IWebHostEnvironment _environment;

    public ExceptionHandlingMiddleware(RequestDelegate next, IWebHostEnvironment environment)
    {
        _next = next;
        _environment = environment;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }

        catch (Exception ex)
        {
            context.Response.StatusCode = StatusCodes.Status500InternalServerError;
            context.Response.ContentType = "application/json";

            if (_environment.IsDevelopment())
            {
                await context.Response.WriteAsJsonAsync(new
                {
                    status = 500,
                    message = ex.Message,
                    details = ex.ToString()
                });
            }
            else
            {
                await context.Response.WriteAsJsonAsync(new
                {
                    status = 500,
                    message = "Ocorreu um erro interno no servidor."
                });
            }
        }
    }
}