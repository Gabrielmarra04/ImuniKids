namespace ImuniKids.Backend.Services;

public enum StatusRecuperacaoSenhaResponsavel
{
	Ok,
	DadosInvalidos,
	ResponsavelNaoEncontrado
}

public sealed class ResultadoRecuperacaoSenhaResponsavel
{
	private ResultadoRecuperacaoSenhaResponsavel(StatusRecuperacaoSenhaResponsavel status)
	{
		Status = status;
	}

	public StatusRecuperacaoSenhaResponsavel Status { get; }

	public static ResultadoRecuperacaoSenhaResponsavel Ok() =>
		new(StatusRecuperacaoSenhaResponsavel.Ok);

	public static ResultadoRecuperacaoSenhaResponsavel DadosInvalidos() =>
		new(StatusRecuperacaoSenhaResponsavel.DadosInvalidos);

	public static ResultadoRecuperacaoSenhaResponsavel ResponsavelNaoEncontrado() =>
		new(StatusRecuperacaoSenhaResponsavel.ResponsavelNaoEncontrado);
}