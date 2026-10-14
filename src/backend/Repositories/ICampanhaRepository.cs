using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface ICampanhaRepository
{
    Task CriarAsync(AlertaCampanha alerta);
    Task AtualizarStatusAsync(string id, TipoStatusAlerta status);
}
