# 💻 Etapa 3: Interface Web Responsiva (Front-end Web)

Este documento serve como diretriz mestre de interface e repositório de evidências para a **Etapa 3: Desenvolvimento do Front-end Web**. Ele foi estruturado para orientar o desenvolvimento prático do cliente web e permitir o acompanhamento e a auto-gestão das atividades pelos alunos.

---

## 🎯 Rubricas de Avaliação desta Etapa

Ao final desta Etapa, cada aluno será avaliado individualmente nestas 6 competências (incluindo oportunidades de desenvolvimento e reavaliação):

1. **H21a-ADS-CST - Aplicar corretamente os padrões de codificação para o desenvolvimento da API.**: Gerenciar e documentar serviços de TI, de forma clara e objetiva (Reavaliação teórica e prática a partir do gerenciamento de serviços no frontend web em [src/frontend/](src/frontend/)).
2. **H21b-ADS-CST - Aplicar corretamente os padrões de codificação para o desenvolvimento da aplicação web.**: Desenvolver uma arquitetura de aplicação distribuída (Integração dinâmica do cliente web com as APIs do backend distribuído desenvolvidas na Etapa 2, medido no código em [src/frontend/](src/frontend/) e na seção [Fluxo de Dados e Integração com Backend](#3-fluxo-de-dados-e-integracao-com-backend)).
3. **H22a-ADS-CST - Utilizar corretamente Framework web MVC.**: Gerenciar uma arquitetura de aplicação distribuída, testando, implantando e avaliando a solução (Processo de empacotamento, otimização de build estático e elaboração da proposta de deploy automatizado do front-end Web, medido na seção [Instruções de Implantação e DevOps Web](#5-instrucoes-de-implantacao-e-devops-web)).
4. **H23c-ADS-CST - Implementar o projeto de interface e o fluxo de telas do sistema de uma aplicação web.**: Planejar e documentar uma aplicação Web, de forma clara e objetiva (Reavaliação/ajustes de planejamento, diagramação e design, medido em [docs/frontend-web.md](docs/frontend-web.md)).
5. **HH24c-ADS-CST - Elaborar e documentar o projeto de interface e o fluxo de telas do sistema de uma aplicação web.**: Desenvolver uma aplicação Web (Construção de telas e componentes funcionais baseados no layout responsivo planejado, consumo de dados assíncronos e controle de estados locais, medido em [src/frontend/](src/frontend/) e na seção [Desenvolvimento de Páginas e Componentes](#2-desenvolvimento-de-paginas-e-componentes)).
6. **H27b-ADS-CST - Desenvolver testes de integração.**: Gerenciar uma aplicação Web, testando, implantando e avaliando a solução (Escrita de suítes de testes automatizados unitários de componentes ou de interface de ponta a ponta, e auditoria de qualidade/performance no ecossistema web, medido na seção [Estratégia e Relatório de Testes Web](#4-estrategia-e-relatorio-de-testes-web)).

---

## 📅 QUADRO DE CONTRIBUIÇÃO REAL (ETAPA 3)

**Atenção alunos:** Preencham esta tabela para atualizar o andamento das tarefas e quem foi o responsável técnico pela construção do Front-end Web. Os nomes, usuários e links de evidências devem corresponder aos entregáveis em [src/frontend/](src/frontend/).

- **Status admitidos**: `⌛ Não Iniciado` | `📝 Em Progresso` | `✔️ Entregue`
- **Autoria Git**: Indica se há commits desse estudante nos arquivos da tarefa.

**Atividades Semanais desta Etapa** (ver [Cronograma do Semestre](contexto.md#-cronograma-do-semestre-semana--periodo)):

- `ATV3.1` — Desenvolvimento de Funcionalidades - Web (Semanas 10 a 12)
- `ATV3.2` — Testes - Front-End Web (Semana 13)

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa                                         | Estudante Responsável   | GitHub Username | Status de Entrega | Evidência/Seção Temática                                                    | Autoria Git |
| :----------------: | :-------: | :---------------: | :-------------------------------------------------------------------- | :---------------------- | :-------------: | :---------------: | :-------------------------------------------------------------------------- | :---------: |
|      **H37b**      |  `T3.1`   |     `ATV3.1`      | Configuração do Projeto Web (Create React App, Vite, etc.)            | Melquizedeque S. Lobo   |    `zdekdev`    |   `✔️ Entregue`   | [Instalação/README](../src/frontend/README.md)                              |     [ ]     |
|      **H37b**      |  `T3.2`   |     `ATV3.1`      | Estilização Global, Layout Base Responsivo e Temas (CSS)              | [Luiz Felipe]           | `felipeliquer`  |   `✔️ Entregue`   | [Seção 1.2](#12-estilização-global-e-layout-base)                           |     [ ]     |
|      **H37b**      |  `T3.3`   |     `ATV3.1`      | Desenvolvimento das Telas Chaves (Home, Cadastro, Dashboards)         | Melquizedeque S. Lobo   |    `zdekdev`    | `📝 Em Progresso` | [Seção 2.1](#21-telas-implementadas)                                        |     [ ]     |
|      **H35b**      |  `T3.4`   |     `ATV3.1`      | Consumo Assíncrono da API backend (Services HTTP / Axios)             | [Luiz Felipe]           | `felipeliquer`  | `📝 Em Progresso` | [Seção 3.2](#32-servicos-de-chamada-a-api)                                  |     [ ]     |
|      **H37b**      |  `T3.5`   |     `ATV3.1`      | Gerenciamento de Estado Global do Cliente (Auth, Rotas Privadas)      | Melquizedeque S. Lobo   |    `zdekdev`    |   `✔️ Entregue`   | [Seção 2.2](#22-rotas-e-estado-de-autenticacao)                             |     [ ]     |
|      **H37c**      |  `T3.6`   |     `ATV3.2`      | Desenvolvimento de Testes Modernos (Jest / Testing Library / Cypress) | [Melquizedeque S. Lobo] |    `zdekdev`    | `📝 Em Progresso` | [Seção 4.1](#41-arquivos-de-testes)                                         |     [ ]     |
|      **H35c**      |  `T3.7`   |     `ATV3.1`      | Configuração de Build, Otimização (Assets, Caching) e Docker          | [Nome do Aluno 1]       |   `username1`   | `⌛ Não Iniciado` | [Seção 5.1](#51-conteinerisacao-da-aplicacao-web)                           |     [ ]     |
|      **H37c**      |  `T3.8`   |     `ATV3.2`      | Proposta de Implantação e Pipeline de CI/CD Web                       | [Nome do Aluno 5]       |   `username5`   | `⌛ Não Iniciado` | [Seção 5.2](#52-proposta-de-infraestrutura-de-deploy-e-automacao-de-builds) |     [ ]     |

---

# 1. Escopo e Diretrizes da Interface Web

[Insira aqui uma breve introdução descrevendo o escopo técnico do produto Web que foi entregue. Qual framework visual principal foi adotado (ex: React com Vite, Angular, Vue), como a interface se conecta na topologia da sua rede distribuída e como as premissas de UX/UI foram priorizadas.]

## 1.1. Identidade Visual da Interface Web

O visual segue o protótipo do Figma da área do profissional de saúde. A interface usa um tema claro fixo, pensado para quem trabalha em uma UBS: leitura rápida, layout limpo e aparência confiável.

| Uso                           | Cor       |
| ----------------------------- | --------- |
| Principal (logo, destaques)   | `#1C6B6B` |
| Principal escura (títulos)    | `#123F3F` |
| Sucesso (ex.: vacina em dia)  | `#4BCAA1` |
| Alerta (ex.: vacina atrasada) | `#EE946B` |
| Fundo da tela                 | `#EFEFEF` |
| Cartões                       | `#FFFFFF` |
| Borda                         | `#E2E2E1` |
| Texto secundário              | `#999995` |

As cores ficam em `src/frontend/lib/core/config/brand_colors.dart` (classe `ImuniColors`), para todas as telas usarem os mesmos valores.

**Tipografia:** fonte padrão do tema do Flutter, sem fonte personalizada nesta etapa.

**Componentes:** Flutter Web com a biblioteca Forui e os widgets Material, mais componentes próprios do projeto (seção 1.2).

## 1.2. Estilização Global e Layout Base

O tema é claro e fixo (`themeMode: ThemeMode.light` no `app.dart`) e as cores ficam em um só lugar, para todas as telas terem o mesmo visual. Criamos componentes reutilizáveis:

| Componente    | Arquivo                              | Para que serve                                   |
| ------------- | ------------------------------------ | ------------------------------------------------ |
| `ImuniCard`   | `lib/core/widgets/imuni_card.dart`   | Cartão branco com borda e título opcional        |
| `StatusBadge` | `lib/core/widgets/status_badge.dart` | Selo verde (ok) ou laranja (alerta)              |
| `ImuniButton` | `lib/core/widgets/imuni_button.dart` | Botão principal ou secundário                    |
| `LayoutBase`  | `lib/core/layout/layout_base.dart`   | Moldura das telas internas: cabeçalho + conteúdo |

**Cabeçalho:** logo ImuniKids, campo de busca de criança por CPF e o perfil do profissional no canto direito (com "Meu perfil" e "Sair"). Ele se repete em todas as telas.

**Responsivo:** o conteúdo fica centralizado, com largura máxima de 1100 px, e rola na vertical. Em telas menores que 700 px, o nome do profissional some e fica só o ícone do perfil, para a busca ter espaço.

**Tela larga**

<img width="900" alt="Painel do profissional em tela larga, com cabeçalho e conteúdo centralizado" src="img/layout-base-largo.png" />

**Tela estreita**

<img width="400" alt="Painel do profissional em tela estreita, com busca e ícone do perfil" src="img/layout-base-estreito.png" />

---

# 2. Desenvolvimento de Páginas e Componentes

_(Esta seção atende diretamente à rubrica **H37b**)_

Abaixo detalhe como as interfaces visuais foram implementadas nos diretórios de código em [src/frontend/](src/frontend/).

## 2.1. Telas Implementadas

Descreva as telas desenvolvidas e como elas interagem com os fluxos operacionais planejados.

[Explique o funcionamento da tela, indicando os campos de controle e o que ocorre quando há a submissão de dados.]

- **Página 1: Login do profissional**: Tela inicial do portal. Campos: **CNS** (15 dígitos; ao completar dispara `POST /api/v1/auth/profissional/consulta-cns` e exibe o nome do profissional), **Estabelecimento de saúde** (`FSelect` de CNES preenchido com os vínculos ativos retornados) e **Senha** (só habilita após escolher o CNES). Na submissão o formulário é validado e chama `POST /api/v1/auth/profissional/login` com CNS + CNES + senha; em caso de sucesso a sessão é persistida (`shared_preferences`) e o usuário segue para o painel, e em caso de erro a mensagem/`errorCode` do backend é exibida em um _toast_. O link **Primeiro acesso** abre a página 2.
- **Página 2: Meu primeiro acesso**: Cadastro do profissional em `POST /api/v1/auth/profissional/primeiro-acesso`. Campos: **CNS** (validado no DATASUS via `consulta-cns` antes de liberar o restante), **Senha** (mínimo de 6 caracteres, mesmo limite do backend) e **Confirmar senha**. Não há campo de CNES: a conta é do CNS e vale para todos os estabelecimentos em que o profissional atua — o vínculo ativo retornado pela consulta é enviado apenas porque o backend confere o par CNS × CNES antes de gravar. Na submissão valida-se senha/confirmação e a conta é criada (201); o retorno leva de volta ao login com o CNS preenchido e um _toast_ de sucesso, enquanto `409 CONTA_JA_EXISTE` orienta a usar o login.
- **Página 3: Busca da criança e autorização de acesso (RF-111)**: o profissional digita o CPF da criança no campo de busca do cabeçalho e tecla Enter. O CPF é aceito com ou sem máscara e só é enviado com 11 dígitos. A tela chama `POST /api/v1/crianca/busca` (o CPF vai no corpo, não na URL) e mostra um cartão com o nome, a data de nascimento, a idade e os responsáveis. Logo abaixo, o cartão **Acesso aos dados de saúde** muda conforme a última solicitação do profissional:
  - **sem solicitação, negado ou expirado:** botão **Solicitar acesso** (ou **Solicitar novamente**), que chama `POST /api/v1/crianca/{criancaId}/autorizacao`;
  - **pendente:** selo "Aguardando resposta" e o horário-limite para o responsável responder. A tela consulta `GET /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` a cada 5 segundos e se atualiza sozinha quando o responsável aprova ou nega pelo aplicativo, sem recarregar a página;
  - **aprovado:** selo verde com o horário até quando o acesso vale, e abaixo o cartão **Histórico de vacinas** (Página 5). Quando esse horário passa, a tela consulta de novo e passa para "Expirado".

  Os erros da API aparecem na própria tela ou em um _toast_: CPF inválido, criança não encontrada, limite de 30 buscas por minuto (`429`) e pedido já pendente ou acesso já liberado (`409`, que dispara uma nova busca para mostrar a situação atual). Um `401` (sessão vencida) apaga a sessão e volta ao login.

- **Página 4: Painel inicial com a situação dos acessos (RF-111)**: abaixo da saudação, o cartão **Solicitações de acesso** chama `GET /api/v1/profissional/autorizacao` e lista uma linha por criança já solicitada, com o nome, um selo de status e o detalhe do horário:

  | Status     | Selo                                   | Detalhe exibido                                                       |
  | :--------- | :------------------------------------- | :-------------------------------------------------------------------- |
  | `pendente` | "Aguardando resposta" (verde-petróleo) | Quando foi solicitado e até quando o responsável pode responder       |
  | `aprovado` | "Aprovado" (verde)                     | Até quando o acesso está liberado                                     |
  | `negado`   | "Negado" (laranja)                     | Quando o responsável negou                                            |
  | `expirado` | "Expirado" (cinza)                     | Quando o acesso terminou, ou que o responsável não respondeu no prazo |

  Botões no topo do cartão mostram quantas solicitações há em cada status ("Todas", "Aguardando resposta", "Aprovado", "Negado" e "Expirado") e filtram a lista. A lista mostra 5 solicitações por vez; acima disso aparecem os controles de página ("6–10 de 12", "Página 2 de 3", anterior e próxima), e trocar o filtro volta para a primeira página. A paginação é feita no navegador, porque as contagens por status precisam da lista inteira, que já é curta (uma linha por criança). Enquanto houver pedido pendente, a lista é consultada a cada 5 segundos; quando uma aprovação vence, a tela consulta de novo e a linha passa para "Expirado". Ao voltar da tela de busca, a lista é recarregada. Sem solicitações, o cartão explica como começar.

- **Página 5: Histórico de vacinas da criança (RF-104)**: na tela da criança (Página 3), assim que o acesso está **aprovado**, aparece o cartão **Histórico de vacinas**, que chama `GET /api/v1/crianca/{criancaId}/vacinacao`. Cada linha mostra a data de aplicação, o nome da vacina, a dose, o lote e quem aplicou ("não informado" quando a dose foi registrada sem profissional). A ordem é a do backend: da dose mais recente para a mais antiga. O cartão tem quatro estados:

  | Estado           | O que aparece                                                   |
  | :--------------- | :-------------------------------------------------------------- |
  | Carregando       | "Carregando o histórico de vacinas…" com indicador de progresso |
  | Com doses        | Total de doses aplicadas e uma linha por dose                   |
  | Sem doses (`[]`) | "Nenhuma vacina registrada para esta criança até o momento."    |
  | Erro             | Mensagem do erro e o botão **Tentar novamente**                 |

  O histórico só existe na tela enquanto o acesso está aprovado: o cartão não é montado nos status pendente, negado ou expirado, e some sozinho quando a aprovação vence, levando junto os dados de saúde (LGPD). Se o backend responder `403 AUTORIZACAO_EXPIRADA` ou `AUTORIZACAO_NAO_CONCEDIDA` (por exemplo, a aprovação venceu no servidor antes do horário local), o cartão mostra o aviso e a tela refaz a busca, passando o cartão de acesso para "Expirado" com o botão **Solicitar novamente**. Um `401` encerra a sessão e volta ao login.

_Insira ou anexe Screenshots funcionais do sistema rodando:_

**Login do profissional de saúde**

<img width="900" alt="Tela de login do profissional de saúde" src="img/login-preview.png" />

**Primeiro acesso do profissional de saúde**

<img width="900" alt="Tela de primeiro acesso (cadastro) do profissional de saúde" src="img/primeiro-acesso-preview.png" />

```
[Insira aqui imagens das telas navegáveis na Web para evidência física]
```

## 2.2. Rotas e Estado de Autenticação

Quando o profissional entra, o portal guarda no navegador um "comprovante" de acesso (o token emitido pelo backend), junto com o tipo de usuário e a data de validade. A senha nunca fica salva. Esse registro fica no armazenamento local do navegador (`shared_preferences`, que na web usa o `localStorage`), então quem recarrega a página ou abre o portal de novo continua logado.

Antes de mostrar qualquer tela, o sistema lê esse registro e confere a validade: sessão válida abre direto o painel; sessão ausente, vencida ou corrompida abre o login (e o registro inválido é apagado). Como o painel só é montado depois dessa checagem, não existe caminho para a área privada de quem não está logado — é esse controle que faz o papel de guarda de rota (Route Guard).

Ao sair, o botão de logout apaga o registro do navegador e devolve o usuário ao login. O portal é uma página única: a troca entre login e painel acontece dentro da própria aplicação, sem endereços separados como `/login` ou `/painel`.

---

# 3. Fluxo de Dados e Integração com Backend

_(Esta seção atende diretamente à rubrica **H35b**)_

## 3.1. Arquitetura de Comunicação Cliente-Servidor

```mermaid
sequenceDiagram
    participant Browser as Front-end (Navegador)
    participant AuthContext as Estado (SPA Context)
    participant Backend as API Gateway (Backend)
    participant DB as Banco de Dados

    Browser->>AuthContext: Inicializa Aplicação
    AuthContext->>Browser: Verifica existência de Token no LocalStorage
    Browser->>Backend: Requisição HTTP POST /api/v1/auth/login
    Backend->>DB: Valida credenciais do Usuário
    DB-->>Backend: Sucesso
    Backend-->>Browser: Retorna JWT Token e Perfil
    Browser->>AuthContext: Atualiza Estado da Sessão (Token)
```

## 3.2. Serviços de Chamada à API

A URL base e os caminhos das rotas ficam em `lib/core/config/api_config.dart`. Cada grupo de rotas tem uma classe de serviço em `lib/core/api/`, que usa o pacote `http`, converte o JSON nos modelos de `lib/core/models/` e transforma as respostas de erro do backend (`{ "errorCode", "message" }`) em `ApiException`.

| Serviço                                     | Rotas                                                                                                                                                             | Autenticação                                                                                                |
| :------------------------------------------ | :---------------------------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------- |
| `ProfissionalApi` (`profissional_api.dart`) | `consulta-cns`, `login` e `primeiro-acesso` do profissional                                                                                                       | Não                                                                                                         |
| `AutorizacaoApi` (`autorizacao_api.dart`)   | `POST /crianca/busca`, `POST /crianca/{criancaId}/autorizacao`, `GET /crianca/{criancaId}/autorizacao/{autorizacaoId}` e `GET /profissional/autorizacao` (RF-111) | `Authorization: Bearer <token>` com o JWT da sessão                                                         |
| `VacinacaoApi` (`vacinacao_api.dart`)       | `GET /crianca/{criancaId}/vacinacao` (RF-104), convertido em `List<Vacinacao>` (`core/models/vacinacao_models.dart`)                                              | `Authorization: Bearer <token>`; o backend só responde `200` com o acesso RF-111 aprovado e dentro do prazo |

O fluxo do RF-104, depois que o acesso foi aprovado:

```mermaid
sequenceDiagram
    actor P as Profissional (painel web)
    participant API as API ImuniKids
    P->>API: GET /api/v1/crianca/{criancaId}/vacinacao
    alt acesso aprovado e no prazo
        API-->>P: 200 lista de doses (mais recente primeiro)
    else aprovação vencida ou inexistente
        API-->>P: 403 AUTORIZACAO_EXPIRADA / AUTORIZACAO_NAO_CONCEDIDA
        P->>API: POST /api/v1/crianca/busca (reconsulta o status)
        API-->>P: 200 autorização expirada → "Solicitar novamente"
    end
```

```dart
// lib/core/api/autorizacao_api.dart (trecho)
final request = http.Request(metodo, Uri.parse('$_baseUrl$path'))
  ..headers['Authorization'] = 'Bearer $_token';
if (payload != null) {
  request.headers['Content-Type'] = 'application/json';
  request.body = jsonEncode(payload);
}
```

O fluxo do RF-111 no painel, requisição por requisição:

```mermaid
sequenceDiagram
    actor P as Profissional (painel web)
    participant API as API ImuniKids
    actor R as Responsável (aplicativo)
    P->>API: POST /api/v1/crianca/busca (CPF no corpo)
    API-->>P: 200 identificação + última autorização (ou null)
    P->>API: POST /api/v1/crianca/{criancaId}/autorizacao
    API-->>P: 201 pendente, prazoResposta = agora + 2h
    loop a cada 5 s enquanto pendente
        P->>API: GET /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}
        API-->>P: 200 status atual
    end
    R->>API: PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}
    P->>API: GET (próximo ciclo)
    API-->>P: 200 aprovado, dataExpiracao = resposta + 2h
```

---

# 4. Estratégia e Relatório de Testes Web

_(Esta seção atende diretamente à rubrica **H37c**)_

[Descreva como a qualidade da interface e a resiliência a bugs foram validadas no projeto Web. Indique que ferramentas foram aplicadas para rodar os testes localmente.]

## 4.1. Arquivos de Testes

- **Ferramenta de Asserção de Interface**: `flutter_test` (widget tests) e `MockClient` do `package:http/testing` para simular o backend sem rede.
- **Comando de Execução**: `flutter test` (executado em `src/frontend/`).

Arquivos: [test/widget_test.dart](../src/frontend/test/widget_test.dart), [test/profissional_api_test.dart](../src/frontend/test/profissional_api_test.dart), [test/app_session_test.dart](../src/frontend/test/app_session_test.dart), [test/autorizacao_api_test.dart](../src/frontend/test/autorizacao_api_test.dart), [test/acesso_crianca_screen_test.dart](../src/frontend/test/acesso_crianca_screen_test.dart), [test/painel_screen_test.dart](../src/frontend/test/painel_screen_test.dart), [test/vacinacao_api_test.dart](../src/frontend/test/vacinacao_api_test.dart) e [test/historico_vacinas_card_test.dart](../src/frontend/test/historico_vacinas_card_test.dart).

### Tabela de Cobertura de Testes Web:

| Componente Web                               | Tipo de Teste (Unitário/E2E) | Cenário de Teste Validado                                                                                                                                                                                                                                                                                                                                                                                               | Status da Suíte |
| :------------------------------------------- | :--------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------: |
| **Tela de Login**                            | Unitário (widget)            | Renderiza título, campos CNS/estabelecimento/senha, botão Entrar e o bloco de dados de teste; clicar em Entrar sem CNS mostra o aviso "Informe os 15 dígitos do CNS" sem chamar a rede                                                                                                                                                                                                                                  |    ✔️ Passou    |
| **Link de Primeiro acesso**                  | Unitário (widget)            | Tocar no link abre a tela de cadastro com os campos CNS, Confirmar senha e o botão "Criar acesso"                                                                                                                                                                                                                                                                                                                       |    ✔️ Passou    |
| **API — consulta-cns**                       | Unitário                     | 200 desserializa nome e vínculos; 400 lança `ApiException` com `CNS_INVALIDO`                                                                                                                                                                                                                                                                                                                                           |    ✔️ Passou    |
| **API — login**                              | Unitário                     | 401 lança `ApiException` com `CREDENCIAIS_INVALIDAS`                                                                                                                                                                                                                                                                                                                                                                    |    ✔️ Passou    |
| **API — primeiro acesso**                    | Unitário                     | 201 desserializa a conta criada e envia o corpo esperado; 409 lança `ApiException` com `CONTA_JA_EXISTE`                                                                                                                                                                                                                                                                                                                |    ✔️ Passou    |
| **Sessão do profissional**                   | Unitário                     | Grava e reconstrói a sessão; devolve nulo quando expirada ou sem registro; limpar apaga os dados                                                                                                                                                                                                                                                                                                                        |    ✔️ Passou    |
| **API — busca da criança (RF-111)**          | Unitário                     | Envia o CPF no corpo com `Authorization: Bearer`; 200 desserializa a criança com e sem autorização; 429 lança `ApiException` com `LIMITE_DE_BUSCAS_EXCEDIDO`                                                                                                                                                                                                                                                            |    ✔️ Passou    |
| **API — solicitação e situação (RF-111)**    | Unitário                     | `POST` sem corpo na rota da criança e 201 pendente; 409 `SOLICITACAO_PENDENTE`; `GET` da situação lê o status `aprovado` e a `dataExpiracao`; 401 `TOKEN_EXPIRADO`                                                                                                                                                                                                                                                      |    ✔️ Passou    |
| **Tela de acesso à criança (RF-111)**        | Unitário (widget)            | Sem solicitação mostra os dados e "Solicitar acesso"; ao solicitar passa a "Aguardando resposta"; após 5 s a consulta traz "Aprovado" e o acompanhamento para; pedido negado oferece "Solicitar novamente"; CPF sem criança mostra o aviso                                                                                                                                                                              |    ✔️ Passou    |
| **API — situação dos acessos (RF-111)**      | Unitário                     | `GET /profissional/autorizacao` com `Authorization: Bearer` lê os quatro status; lista vazia quando não há pedidos                                                                                                                                                                                                                                                                                                      |    ✔️ Passou    |
| **Painel — solicitações de acesso (RF-111)** | Unitário (widget)            | Lista uma linha por criança com os selos "Aguardando resposta", "Aprovado", "Negado" e "Expirado"; o filtro "Negado (1)" deixa só a criança negada; com 7 solicitações mostra 5 por página, a próxima página traz as outras 2, trocar o filtro volta à página 1 e com até 5 itens não há paginação; pedido pendente vira "Aprovado" na consulta seguinte (5 s) e o acompanhamento para; sem pedidos mostra como começar |    ✔️ Passou    |
| **API — histórico de vacinas (RF-104)**      | Unitário                     | `GET /crianca/{criancaId}/vacinacao` com `Authorization: Bearer`; desserializa data, dose, lote e profissional (inclusive `profissional: null` e `nome: null`); `[]` vira lista vazia; 403 `AUTORIZACAO_EXPIRADA` e 401 `TOKEN_EXPIRADO` lançam `ApiException`                                                                                                                                                          |    ✔️ Passou    |
| **Cartão Histórico de vacinas (RF-104)**     | Unitário (widget)            | Lista as doses da mais recente para a mais antiga com data, dose, lote e quem aplicou ("não informado" sem profissional); lista vazia mostra o aviso; 403 de autorização mostra o aviso e avisa a tela; 401 encerra a sessão; falha de rede oferece "Tentar novamente" e recarrega                                                                                                                                      |    ✔️ Passou    |
| **Tela de acesso + histórico (RF-104)**      | Unitário (widget)            | Ao virar "Aprovado" o cartão mostra as vacinas; sem acesso aprovado a rota de vacinação não é chamada; 403 `AUTORIZACAO_EXPIRADA` refaz a busca, esconde o histórico e mostra "Expirado" com "Solicitar novamente"                                                                                                                                                                                                      |    ✔️ Passou    |

**Resultado: 39 testes, todos passando** (`flutter test` → `All tests passed!`).

---

# 5. Instruções de Implantação e DevOps Web

_(Esta seção atende diretamente à rubrica **H35c**)_

## 5.1. Conteinerização da Aplicação Web

[Descreva se o projeto conta com dockerização para servir a interface Web. Por exemplo, uso de imagens multi-stage contendo a etapa de geração de build node e a etapa final rodando um proxy reverso estático como o Nginx para melhor performance.]

- **Caminho do Dockerfile do Frontend Web**: `[src/frontend/Dockerfile](src/frontend/Dockerfile)`

---

## 5.2. Proposta de Infraestrutura de Deploy e Automação de Builds

Abaixo, apresente a proposta teórica de como o build de produção seria gerido e publicado. **Nota:** Não há cobrança de deploy prático na nuvem para esta disciplina; a avaliação consiste na demonstração teórica do plano de implantação/hospedagem e nos testes de interface executados localmente.

- **Serviço de Hospedagem Planejado**: (Ex: `Vercel`, `Netlify`, `GitHub Pages`).
- **Proposta de Fluxo Contínuo**: Explique como o build estático de produção seria planejado de forma automatizada no repositório (ex: GitHub Actions disparando build/teste a cada push).
- **Tratamento de Variáveis e Integração**: Descreva de forma textual como o frontend web se comunicaria com as URLs de variáveis de ambiente secretas em produção para apontar para as APIs distribuídas sem hardcode.

---

# 6. Referências Acadêmicas e de Engenharia

[Registre as fontes técnicas, documentação de frameworks (React, Angular) ou livros sobre usabilidade que inspiraram a solução.]

1. **NIELSEN, Jakob**. _Projetando Websites_: Usabilidade Desenvolvido por Jakob Nielsen. Rio de Janeiro: Campus, 2000.
2. **KRUG, Steve**. _Não me faça pensar_: Uma abordagem de bom senso à usabilidade na Web. Rio de Janeiro: Alta Books, 2014.
3. [Adicione referências de documentação oficial de frameworks e CSS utilizados].
