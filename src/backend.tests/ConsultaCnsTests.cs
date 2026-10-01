using Xunit;
using FluentAssertions;
using System.ComponentModel.DataAnnotations;
using System.Collections.Generic;

// Importa a pasta de DTOs da equipa


namespace backend.tests
{
    public class ConsultaCnsTests
    {
        [Fact(DisplayName = "Validar CNS - Deve falhar se o CNS tiver menos de 15 dígitos")]
        public void ConsultaCnsRequest_ComCnsCurto_DeveSerInvalido()
        {
            // 1. ARRANGE (Preparação)
            var request = new ConsultaCnsRequest 
            { 
                cns = "12345" // 5 dígitos propositadamente para forçar erro
            };

            // 2. ACT (Ação)
            var validacaoResultados = new List();
            var contexto = new ValidationContext(request);
            bool ehValido = Validator.TryValidateObject(request, contexto, validacaoResultados, true);

            // 3. ASSERT (Verificação)
            ehValido.Should().BeFalse("porque um CNS de 5 dígitos não pode ser aceite pelo sistema");
            validacaoResultados.Should().NotBeEmpty("porque o sistema deve gerar uma mensagem de erro apontando a falha");
        }

        [Fact(DisplayName = "Validar CNS - Deve falhar se o CNS tiver mais de 15 dígitos")]
        public void ConsultaCnsRequest_ComCnsLongo_DeveSerInvalido()
        {
            // 1. ARRANGE
            var request = new ConsultaCnsRequest 
            { 
                cns = "1234567890123456" // 16 dígitos propositadamente para forçar erro
            };

            // 2. ACT
            var validacaoResultados = new List();
            var contexto = new ValidationContext(request);
            bool ehValido = Validator.TryValidateObject(request, contexto, validacaoResultados, true);

            // 3. ASSERT
            ehValido.Should().BeFalse("porque um CNS de 16 dígitos ultrapassa o limite e não pode ser aceite");
            validacaoResultados.Should().NotBeEmpty("o sistema deve gerar uma mensagem de erro de tamanho máximo");
        }
    }
}