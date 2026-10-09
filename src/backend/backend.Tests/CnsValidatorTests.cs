using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.Tests;

public class CnsValidatorTests
{
    private readonly CnsValidator _validador = new();

    [Theory]
    [InlineData("700406463990141")]
    [InlineData("123456789012348")]
    [InlineData("700.4064.6399.0141")]
    public void Cns_valido_e_aceito(string cns) => Assert.True(_validador.EhValido(cns));

    [Theory]
    [InlineData("123456789012349")] // digito verificador errado
    [InlineData("12345678901234")]  // 14 digitos
    [InlineData("023456789012345")] // prefixo invalido
    [InlineData("")]
    [InlineData(null)]
    public void Cns_invalido_e_rejeitado(string? cns) => Assert.False(_validador.EhValido(cns));

    [Fact]
    public void Normalizar_remove_a_mascara() =>
        Assert.Equal("700406463990141", CnsValidator.Normalizar("700.4064.6399.0141"));
}
