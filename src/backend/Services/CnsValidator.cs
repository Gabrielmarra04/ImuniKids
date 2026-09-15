namespace ImuniKids.Backend.Services;

public sealed class CnsValidator
{
    public static string? Normalizar(string? cns)
    {
        if (string.IsNullOrWhiteSpace(cns))
        {
            return null;
        }

        var digitos = new string(cns.Where(char.IsDigit).ToArray());
        return digitos.Length == 0 ? null : digitos;
    }

    public bool EhValido(string? cns)
    {
        var numero = Normalizar(cns);
        if (numero is null || numero.Length != 15)
        {
            return false;
        }

        if (numero[0] is not ('1' or '2' or '7' or '8' or '9'))
        {
            return false;
        }

        if (numero[0] is '7' or '8' or '9')
        {
            var somaProvisorio = 0;
            for (var i = 0; i < 15; i++)
            {
                somaProvisorio += (numero[i] - '0') * (15 - i);
            }

            return somaProvisorio % 11 == 0;
        }

        var soma = 0;
        for (var i = 0; i < 14; i++)
        {
            soma += (numero[i] - '0') * (15 - i);
        }

        var digito = 11 - (soma % 11);
        if (digito == 11)
        {
            digito = 0;
        }

        return digito != 10 && digito == numero[14] - '0';
    }
}
