namespace ImuniKids.Backend.Configuration;

public sealed class MongoDbSettings
{
    public const string SectionName = "MongoDb";

    public string ConnectionString { get; set; } = string.Empty;
    public string DatabaseName { get; set; } = string.Empty;

    public bool CriarIndicesNoStartup { get; set; } = true;
}