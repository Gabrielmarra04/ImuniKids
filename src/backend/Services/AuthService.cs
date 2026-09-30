using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public sealed class AuthService
{
    private const int TamanhoMinimoSenha = 6;

    private readonly ConsultaProfissionalService _consultaProfissional;
    private readonly ProfissionalService _profissionais;
    private readonly CnsValidator _cnsValidator;

    public AuthService(
        ConsultaProfissionalService consultaProfissional,
        ProfissionalService profissionais,
        CnsValidator cnsValidator)
    {
        _consultaProfissional = consultaProfissional;
        _profissionais = profissionais;
        _cnsValidator = cnsValidator;
    }

    public async Task<ResultadoPrimeiroAcesso> PrimeiroAcessoAsync(
        PrimeiroAcessoProfissionalRequest request,
        CancellationToken cancellationToken)
    {
        var cns = CnsValidator.Normalizar(request.Cns);
        if (!_cnsValidator.EhValido(cns))
        {
            return ResultadoPrimeiroAcesso.CnsInvalido();
        }

        if (string.IsNullOrWhiteSpace(request.Senha) || request.Senha.Length < TamanhoMinimoSenha)
        {
            return ResultadoPrimeiroAcesso.DadosInvalidos();
        }

        var cnes = CnsValidator.Normalizar(request.Cnes);
        if (cnes is null)
        {
            return ResultadoPrimeiroAcesso.DadosInvalidos();
        }

        var existente = await _profissionais.ObterPorCnsAsync(cns!, cancellationToken);
        if (existente is not null)
        {
            return ResultadoPrimeiroAcesso.ContaJaExiste();
        }

        var consulta = await _consultaProfissional.ConsultarAsync(cns, cancellationToken, incluirSituacaoUnidades: false);
        switch (consulta.Status)
        {
            case StatusConsultaCns.CnsInvalido:
                return ResultadoPrimeiroAcesso.CnsInvalido();
            case StatusConsultaCns.NaoEncontrado:
            case StatusConsultaCns.SemVinculos:
                return ResultadoPrimeiroAcesso.ProfissionalNaoEncontrado();
            case StatusConsultaCns.DatasusIndisponivel:
                return ResultadoPrimeiroAcesso.DatasusIndisponivel();
        }

        var vinculo = consulta.Resposta!.Vinculos
            .FirstOrDefault(vinculo => vinculo.Ativo && CnsValidator.Normalizar(vinculo.Cnes) == cnes);
        if (vinculo is null)
        {
            return ResultadoPrimeiroAcesso.CnesNaoVinculado();
        }

        var profissional = await _profissionais.CriarAsync(cns!, request.Senha!, cancellationToken);

        return ResultadoPrimeiroAcesso.Ok(new PrimeiroAcessoProfissionalResponse
        {
            Id = profissional.Id!,
            Cns = profissional.Cns,
            CriadoEm = profissional.CriadoEm
        });
    }
}
