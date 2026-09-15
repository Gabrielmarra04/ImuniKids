using ImuniKids.Backend.Clients;
using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options => options.SchemaFilter<ConsultaCnsSchemaFilter>());

builder.Services.Configure<DatasusOptions>(builder.Configuration.GetSection(DatasusOptions.SectionName));

builder.Services.AddHttpClient<IDatasusCnesClient, DatasusCnesClient>(client =>
{
    client.Timeout = Timeout.InfiniteTimeSpan;
    client.DefaultRequestHeaders.UserAgent.ParseAdd(
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36");
    client.DefaultRequestHeaders.Accept.ParseAdd("application/json");
})
.AddStandardResilienceHandler();

builder.Services.AddSingleton<CnsValidator>();
builder.Services.AddSingleton<CboMapper>();
builder.Services.AddScoped<ConsultaProfissionalService>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.MapControllers();

app.Run();
