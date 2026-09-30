using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

public static class RespostasAcessoCrianca
{
    public static IActionResult Negar(ControllerBase controller, StatusAcessoCrianca status)
    {
        return status switch
        {
            StatusAcessoCrianca.CriancaNaoEncontrada => controller.NotFound(new
            {
                errorCode = "CRIANCA_NAO_ENCONTRADA",
                message = "Crianca nao encontrada."
            }),
            _ => Proibido(controller, "ACESSO_NEGADO",
                "O usuario nao possui permissao para acessar os dados desta crianca.")
        };
    }

    private static IActionResult Proibido(ControllerBase controller, string errorCode, string message) =>
        controller.StatusCode(StatusCodes.Status403Forbidden, new { errorCode, message });
}
