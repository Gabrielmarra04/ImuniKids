namespace ImuniKids.Backend.Services;

public sealed class CpfValidator
{
    public static string? Normalizar(string? cpf)
    {
        if (string.IsNullOrWhiteSpace(cpf))
        {
            return null;
        }

        var digitos = new string(cpf.Where(char.IsDigit).ToArray());
        return digitos.Length == 0 ? null : digitos;
    }

    public bool EhValido(string? cpf)
    {
        var numero = Normalizar(cpf);
        if (numero is null || numero.Length != 11)
        {
            return false;
        }

        if (numero.Distinct().Count() == 1)
        {
            return false;
        }

        var soma = 0;
        for (var i = 0; i < 9; i++)
        {
            soma += (numero[i] - '0') * (10 - i);
        }

        var resto = soma % 11;
        var primeiroDigito = resto < 2 ? 0 : 11 - resto;
        if (primeiroDigito != numero[9] - '0')
        {
            return false;
        }

        soma = 0;
        for (var i = 0; i < 10; i++)
        {
            soma += (numero[i] - '0') * (11 - i);
        }

        resto = soma % 11;
        var segundoDigito = resto < 2 ? 0 : 11 - resto;
        return segundoDigito == numero[10] - '0';
    }
}
