namespace ImuniKids.Backend.Configuration;

/// <summary>
/// Configuração dos dados de seed (contas de teste) criados no startup.
/// Seção <c>Seed</c> em appsettings.
/// </summary>
public sealed class SeedSettings
{
    public const string SectionName = "Seed";

    public TestResponsavelSettings TestResponsavel { get; set; } = new();

    public TestProfissionalSettings TestProfissional { get; set; } = new();

    public TestCriancaSettings TestCrianca { get; set; } = new();
}

/// <summary>
/// Conta de teste do responsável criada automaticamente quando
/// <see cref="Enabled"/> é <c>true</c> e a conta ainda não existe.
/// </summary>
public sealed class TestResponsavelSettings
{
    public bool Enabled { get; set; }

    public string NomeCompleto { get; set; } = "Maria Silva";

    public string Cpf { get; set; } = "22334455628";

    public string Parentesco { get; set; } = "Mãe";

    public string Email { get; set; } = "responsavel@imunikids.com";

    public string Telefone { get; set; } = "11987654321";

    public string Senha { get; set; } = "Teste123";
}

/// <summary>
/// Profissional de saúde de teste criado automaticamente quando
/// <see cref="Enabled"/> é <c>true</c> e ainda não existe conta para o CNS.
///
/// O CNS padrão é real (existe no DATASUS) para que o fluxo completo —
/// consulta de CNS, seleção de CNES e login — funcione em desenvolvimento.
/// </summary>
public sealed class TestProfissionalSettings
{
    public bool Enabled { get; set; }

    public string Cns { get; set; } = "700406463990141";

    public string Senha { get; set; } = "Teste123";
}

/// <summary>
/// Criança de teste vinculada ao responsável de teste (<see cref="TestResponsavelSettings.Email"/>),
/// criada automaticamente quando <see cref="Enabled"/> é <c>true</c> e ainda não existe
/// criança com o CPF configurado. Permite testar a busca por CPF e a autorização de
/// acesso (RF-111) no portal web sem cadastrar a criança pelo aplicativo.
/// </summary>
public sealed class TestCriancaSettings
{
    public bool Enabled { get; set; }

    public string NomeCompleto { get; set; } = "Helena Silva";

    public DateOnly DataNascimento { get; set; } = new(2024, 5, 10);

    public string Sexo { get; set; } = "feminino";

    public string Cpf { get; set; } = "52998224725";

    public string? Alergia { get; set; }
}
