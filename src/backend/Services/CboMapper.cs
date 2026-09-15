namespace ImuniKids.Backend.Services;

public sealed class CboMapper
{
    private static readonly (string Prefixo, string Papel)[] Mapeamento =
    {
        ("225", "medico"),
        ("2235", "enfermeiro"),
        ("322", "tecnico")
    };

    public string ObterPapel(string? cbo)
    {
        if (string.IsNullOrWhiteSpace(cbo))
        {
            return "nao_identificado";
        }

        var codigo = new string(cbo.Where(char.IsDigit).ToArray());
        if (codigo.Length == 0)
        {
            return "nao_identificado";
        }

        foreach (var (prefixo, papel) in Mapeamento)
        {
            if (codigo.StartsWith(prefixo, StringComparison.Ordinal))
            {
                return papel;
            }
        }

        return "outro";
    }
}
