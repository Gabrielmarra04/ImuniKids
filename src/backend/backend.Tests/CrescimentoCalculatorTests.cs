using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.Tests;

public class CrescimentoCalculatorTests
{
    [Fact]
    public void CalcularImc_ComPesoEAlturaValidos_RetornaImc()
    {
        var resultado = CrescimentoCalculator.CalcularImc(9.1, 73.0);

        Assert.Equal((double?)17.1, resultado);
    }

    [Fact]
    public void CalcularImc_SemPeso_RetornaNulo()
    {
        var resultado = CrescimentoCalculator.CalcularImc(0, 73.0);

        Assert.Null(resultado);
    }

    [Fact]
    public void CalcularIdadeEmMeses_UmDiaAntesDeCompletarOMes_NaoContaOMesIncompleto()
    {
        var resultado = CrescimentoCalculator.CalcularIdadeEmMeses(
            new DateOnly(2025, 3, 10),
            new DateOnly(2026, 3, 9));

        Assert.Equal(11, resultado);
    }
}