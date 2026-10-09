using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.Tests;

public class CpfValidatorTests
{
    private readonly CpfValidator _validador = new();

    [Theory]
    [InlineData("12345678909")]
    [InlineData("123.456.789-09")]
    public void Cpf_valido_e_aceito(string cpf) => Assert.True(_validador.EhValido(cpf));

    [Theory]
    [InlineData("12345678908")] // digito verificador errado
    [InlineData("1234567890")]  // 10 digitos
    [InlineData("11111111111")] // todos os digitos iguais
    [InlineData("")]
    [InlineData(null)]
    public void Cpf_invalido_e_rejeitado(string? cpf) => Assert.False(_validador.EhValido(cpf));

    [Fact]
    public void Normalizar_remove_a_mascara() =>
        Assert.Equal("12345678909", CpfValidator.Normalizar("123.456.789-09"));
}
