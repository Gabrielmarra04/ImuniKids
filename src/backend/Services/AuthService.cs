using System.Security.Claims;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

public sealed class AuthService
{
    private const int TamanhoMinimoSenha = 6;

    private readonly ConsultaProfissionalService _consultaProfissional;
    private readonly IProfissionalService _profissionais;
    private readonly TokenService _tokenService;
    private readonly CnsValidator _cnsValidator;

    public AuthService(
        ConsultaProfissionalService consultaProfissional,
        IProfissionalService profissionais,
        TokenService tokenService,
        CnsValidator cnsValidator)
    {
        _consultaProfissional = consultaProfissional;
        _profissionais = profissionais;
        _tokenService = tokenService;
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

    public async Task<ResultadoLogin> LoginAsync(
        LoginProfissionalRequest request,
        CancellationToken cancellationToken)
    {
        var cns = CnsValidator.Normalizar(request.Cns);
        if (!_cnsValidator.EhValido(cns))
        {
            return ResultadoLogin.CnsInvalido();
        }

        if (string.IsNullOrWhiteSpace(request.Senha))
        {
            return ResultadoLogin.DadosInvalidos();
        }

        var cnes = CnsValidator.Normalizar(request.Cnes);
        if (cnes is null)
        {
            return ResultadoLogin.DadosInvalidos();
        }

        var profissional = await _profissionais.ObterPorCnsAsync(cns!, cancellationToken);
        if (profissional is null || !_profissionais.VerificarSenha(profissional, request.Senha))
        {
            return ResultadoLogin.CredenciaisInvalidas();
        }

        var consulta = await _consultaProfissional.ConsultarAsync(cns, cancellationToken, incluirSituacaoUnidades: false);
        switch (consulta.Status)
        {
            case StatusConsultaCns.CnsInvalido:
                return ResultadoLogin.CnsInvalido();
            case StatusConsultaCns.NaoEncontrado:
            case StatusConsultaCns.SemVinculos:
                return ResultadoLogin.ProfissionalNaoEncontrado();
            case StatusConsultaCns.DatasusIndisponivel:
                return ResultadoLogin.DatasusIndisponivel();
        }

        var vinculo = consulta.Resposta!.Vinculos
            .FirstOrDefault(vinculo => vinculo.Ativo && CnsValidator.Normalizar(vinculo.Cnes) == cnes);
        if (vinculo is null)
        {
            return ResultadoLogin.CnesNaoVinculado();
        }

        var token = _tokenService.GerarToken(profissional.Id!, TiposUsuario.Profissional, new[]
        {
            new Claim("cns", profissional.Cns),
            new Claim("nome", consulta.Resposta.Nome ?? string.Empty),
            new Claim("cnes", cnes),
            new Claim("estabelecimento", vinculo.Estabelecimento ?? string.Empty)
        });

        return ResultadoLogin.Ok(new LoginResponse
        {
            Token = token.Token,
            TipoUsuario = TiposUsuario.Profissional,
            ExpiraEm = token.ExpiraEm.UtcDateTime
        });
    }
}
