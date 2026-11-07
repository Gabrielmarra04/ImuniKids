namespace ImuniKids.Backend.Services;

/// Calculos puros do RF-108 (sem acesso a banco, faceis de testar).
public static class CrescimentoCalculator
{
    /// IMC = peso(kg) / altura(m)^2, com 1 casa decimal. Nulo se faltar peso ou altura.
    public static double? CalcularImc(double pesoKg, double alturaCm)
    {
        if (pesoKg <= 0 || alturaCm <= 0)
        {
            return null;
        }

        var alturaM = alturaCm / 100.0;
        return Math.Round(pesoKg / (alturaM * alturaM), 1);
    }

    /// Meses completos entre o nascimento e a data de referencia (nunca negativo).
    public static int CalcularIdadeEmMeses(DateOnly nascimento, DateOnly referencia)
    {
        var meses = (referencia.Year - nascimento.Year) * 12 + (referencia.Month - nascimento.Month);

        if (referencia.Day < nascimento.Day)
        {
            meses--;
        }

        return Math.Max(meses, 0);
    }
}