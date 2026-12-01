using ImuniKids.Backend.Clients;
using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Data;
using ImuniKids.Backend.Middleware;
using ImuniKids.Backend.Repositories;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using System.Text;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();

var corsOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() ?? Array.Empty<string>();
builder.Services.AddCors(options =>
{
    options.AddPolicy("Frontend", policy =>
    {
        if (builder.Environment.IsDevelopment())
        {
            // O Flutter Web em desenvolvimento (flutter run -d chrome) usa uma
            // porta aleatória; aceitamos qualquer porta em localhost/127.0.0.1.
            policy.SetIsOriginAllowed(origin =>
                    Uri.TryCreate(origin, UriKind.Absolute, out var uri)
                    && (uri.Host == "localhost" || uri.Host == "127.0.0.1"))
                .AllowAnyHeader()
                .AllowAnyMethod();
            return;
        }

        // Produção: apenas as origens explicitamente configuradas.
        policy.WithOrigins(corsOrigins)
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});
builder.Services.AddSwaggerGen(options =>
{
    options.SchemaFilter<ConsultaCnsSchemaFilter>();

    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = SecuritySchemeType.Http,
        Scheme = "Bearer",
        BearerFormat = "JWT",
        In = ParameterLocation.Header,
        Description = "Cole apenas o token retornado no login; a interface acrescenta o prefixo Bearer."
    });
    options.OperationFilter<SecurityRequirementsOperationFilter>();
});

builder.Services.Configure<DatasusOptions>(builder.Configuration.GetSection(DatasusOptions.SectionName));
builder.Services.Configure<MongoDbSettings>(builder.Configuration.GetSection(MongoDbSettings.SectionName));
builder.Services.Configure<JwtSettings>(builder.Configuration.GetSection(JwtSettings.SectionName));
builder.Services.Configure<SeedSettings>(builder.Configuration.GetSection(SeedSettings.SectionName));
builder.Services.Configure<SmtpSettings>(builder.Configuration.GetSection(SmtpSettings.SectionName));
builder.Services.AddOptions<AutorizacaoSettings>()
    .Bind(builder.Configuration.GetSection(AutorizacaoSettings.SectionName))
    .Validate(
        autorizacao => autorizacao.DuracaoHoras > 0 && autorizacao.LimiteBuscasPorMinuto > 0,
        "Autorizacao:DuracaoHoras e Autorizacao:LimiteBuscasPorMinuto devem ser maiores que zero.")
    .ValidateOnStart();

builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddSingleton<MongoDbContext>();
builder.Services.AddScoped<ICriancaRepository, CriancaRepository>();
builder.Services.AddScoped<IResponsavelRepository, ResponsavelRepository>();
builder.Services.AddScoped<INotificacaoRepository, NotificacaoRepository>();
builder.Services.AddScoped<AcessoCriancaService>();
builder.Services.AddScoped<AutorizacaoAcessoService>();
builder.Services.AddScoped<VacinacaoService>();

builder.Services.AddHttpClient<IDatasusCnesClient, DatasusCnesClient>(client =>
{
    client.Timeout = Timeout.InfiniteTimeSpan;
    client.DefaultRequestHeaders.UserAgent.ParseAdd(
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36");
    client.DefaultRequestHeaders.Accept.ParseAdd("application/json");
})
.AddStandardResilienceHandler();

builder.Services.AddSingleton<CnsValidator>();
builder.Services.AddSingleton<CpfValidator>();
builder.Services.AddSingleton<CboMapper>();
builder.Services.AddScoped<ConsultaProfissionalService>();
builder.Services.AddScoped<CrescimentoService>();
builder.Services.AddScoped<RegistroCrescimentoService>();
builder.Services.AddScoped<MarcoDesenvolvimentoService>();
builder.Services.AddScoped<AnexoService>();
builder.Services.AddScoped<HistoricoConsultasService>();
builder.Services.AddScoped<IAnexoArquivoService, AnexoArquivoService>();
builder.Services.AddScoped<IProfissionalService, ProfissionalService>();
builder.Services.AddScoped<IUsuarioService, UsuarioService>();
builder.Services.AddSingleton<TokenService>();
builder.Services.AddScoped<AuthService>();
builder.Services.AddScoped<AuthResponsavelService>();
builder.Services.AddSingleton<IEmailService, SmtpEmailService>();
builder.Services.AddScoped<ICodigoRecuperacaoSenhaRepository, CodigoRecuperacaoSenhaRepository>();
builder.Services.AddScoped<RecuperacaoSenhaResponsavelService>();
builder.Services.AddScoped<PerfilResponsavelService>();
builder.Services.AddScoped<CriancaService>();
builder.Services.AddScoped<IdentificacaoCriancaService>();

builder.Services.AddScoped<ICampanhaRepository, CampanhaRepository>();
builder.Services.AddScoped<NotificacaoService>();
builder.Services.AddScoped<CampanhaService>();

builder.Services.AddHostedService<IndicesMongoInicializador>();

// Conta de teste criada no startup quando Seed:TestResponsavel:Enabled = true.
builder.Services.AddHostedService<TestDataSeeder>();

var jwtSection = builder.Configuration.GetSection(JwtSettings.SectionName);
// Em produção a chave vem da variável de ambiente Jwt__SecretKey; sem ela a
// API não sobe, para nunca assinar tokens com uma chave conhecida.
var jwtSecretKey = jwtSection["SecretKey"];
if (string.IsNullOrWhiteSpace(jwtSecretKey) || jwtSecretKey.Length < 32)
    throw new InvalidOperationException(
        "Configuração 'Jwt:SecretKey' ausente ou com menos de 32 caracteres. Defina a variável de ambiente Jwt__SecretKey.");

builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = jwtSection["Issuer"],
            ValidAudience = jwtSection["Audience"],
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecretKey))
        };
        options.Events = RespostasDeAutenticacao.Eventos();
    });

builder.Services.AddAuthorization();
builder.Services.AddLimiteDeBuscaPorCpf();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.UseMiddleware<ExceptionHandlingMiddleware>();

app.UseCors("Frontend");

// Frontend web (Flutter) compilado no Docker e servido pelo próprio backend
// na raiz "/". Em desenvolvimento local sem build web, o wwwroot não existe e
// estas linhas não têm efeito (o front roda via `flutter run`).
var webRoot = app.Environment.WebRootPath ?? Path.Combine(app.Environment.ContentRootPath, "wwwroot");
var indexHtml = Path.Combine(webRoot, "index.html");
if (File.Exists(indexHtml))
{
    app.UseDefaultFiles();
    app.UseStaticFiles();
}

app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();

app.MapControllers();

if (File.Exists(indexHtml))
{
    // Rotas do SPA (ex.: /painel) caem no index.html do Flutter.
    app.MapFallbackToFile("index.html");
}

app.Run();

public partial class Program { }
