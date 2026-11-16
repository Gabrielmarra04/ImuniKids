namespace ImuniKids.Backend.Services;

/// Lancada quando o MongoDB recusa a gravacao porque o e-mail ja pertence a outro responsavel 
public sealed class EmailJaCadastradoException : Exception
{
    public EmailJaCadastradoException(Exception? inner = null)
        : base("Ja existe outra conta de responsavel com este e-mail.", inner)
    {
    }
}
