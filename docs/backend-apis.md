# ⚙️ Etapa 2: APIs, Web Services e Persistência de Dados Distribuída

Este documento serve como diretriz mestre de engenharia e repositório de evidências para a **Etapa 2: Desenvolvimento de APIs, Web Services e Persistência**. Ele foi estruturado para orientar o desenvolvimento prático do backend distribuído e permitir o acompanhamento e auto-gestão das atividades pelos alunos.

---

## 🎯 Rubricas de Avaliação desta Etapa

Ao final desta Etapa, cada aluno será avaliado individualmente nestas 6 competências (incluindo oportunidades de desenvolvimento e reavaliação):

1. **H21a-ADS-CST - Aplicar corretamente os padrões de codificação para o desenvolvimento da API.**: Gerenciar e documentar serviços de TI, de forma clara e objetiva (Reavaliação teórica e prática a partir do gerenciamento de serviços no backend em [src/backend/](src/backend/)).
2. **H23a-ADS-CST - Modelar os dados da API dentro do contexto levantado.**: Desenvolver uma arquitetura de aplicação distribuída (Medido no código em [src/backend/](src/backend/) e na seção [Modelagem da Aplicação e Arquitetura de Dados](#2-modelagem-da-aplicacao-e-arquitetura-de-dados)).
3. **H23b-ADS-CST - Definir corretamente os recursos e as rotas da API.**: Gerenciar uma arquitetura de aplicação distribuída, testando, implantando e avaliando a solução (Medido na seção [Instruções de Implantação e DevOps](#5-instrucoes-de-implantacao-e-devops)).
4. **H23d-ADS-CST - Implementar o processo de autenticação de usuário do sistema.**: Desenvolver APIs e Web Services (Medido na seção [Especificação Avançada de Endpoints](#3-especificacao-avancada-de-endpoints) e atualizações no design de contratos).
5. **H24a-ADS-CST - Definir e documentar a arquitetura da aplicação distribuída.**: Planejar e documentar APIs e Web Services, de forma clara e objetiva (Medido em [src/backend/](src/backend/) e na construção real dos endpoints).
6. **H24b-ADS-CST - Projetar a arquitetura baseada em API.**: Gerenciar APIs e Web Services, testando, implantando e avaliando a solução (Medido na seção [Estratégia e Relatório de Testes Automatizados](#4-estrategia-e-relatorio-de-testes-automatizados)).
7. **H25a-ADS-CST - Selecionar e avaliar corretamente o modelo de dados NoSQL para o contexto da aplicação distribuída.**: Planejar e documentar Banco de dados No-SQL, de forma clara e objetiva (Medido em [src/backend/](src/backend/) e na construção real dos endpoints).
8. **H25b-ADS-CST - Implementar corretamente as funcionalidades que envolvem o banco de dados NoSQL para armazenamento e recuperação de dados.**: Planejar e documentar Banco de dados No-SQL, de forma clara e objetiva (Medido em [src/backend/](src/backend/) e na construção real dos endpoints).
9. **H27a-ADS-CST - Desenvolver testes de unidade.**: Gerenciar APIs e Web Services, testando, implantando e avaliando a solução (Medido na seção [Estratégia e Relatório de Testes Automatizados](#4-estrategia-e-relatorio-de-testes-automatizados)).


---

## 📅 QUADRO DE CONTRIBUIÇÃO REAL (ETAPA 2)

**Atenção alunos:** Preencham esta tabela para atualizar o andamento das tarefas e quem foi o responsável técnico pela construção do backend. Os nomes, usuários e links de evidências devem corresponder aos entregáveis em [src/backend/](src/backend/).

- **Status admitidos**: `⌛ Não Iniciado` | `📝 Em Progresso` | `✔️ Entregue`
- **Autoria Git**: Indica se há commits desse estudante nos arquivos da tarefa.

**Atividades Semanais desta Etapa** (ver [Cronograma do Semestre](contexto.md#-cronograma-do-semestre-semana--periodo)):
- `ATV2.1` — Desenvolvimento de Funcionalidades - API (Semanas 5 a 8)
- `ATV2.2` — Testes - API (Semana 9)

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa | Estudante Responsável | GitHub Username | Status de Entrega | Evidência/Seção Temática | Autoria Git |
| :---: | :---: | :---: | :--- | :--- | :---: | :---: | :--- | :---: |
| **H36b** | `T2.1` | `ATV2.1` | Configuração do Boilerplate da API, Roteamento e Inicialização | [Nome do Aluno 1] | `username1` | `⌛ Não Iniciado` | [Instalação/README](src/backend/README.md) | [ ] |
| **H36b** | `T2.2` | `ATV2.1` | Modelagem e Persistência de Dados (Conexão DB, ORM, Schemas) | [Gabriel Yuri] | `Gabrielmarra04` | `✔️ Entregue` | [Seção 2.1](#21-schema-e-diagrama-entidade-relacionamento) | [ ] |
| **H36b** | `T2.3` | `ATV2.1` | Implementação de Endpoints CRUD e Lógica de Negócios Principal | [Todos] | `All` | `⌛ Não Iniciado` | [Seção 3.0](#3-especificacao-avancada-de-endpoints) | [ ] |
| **H36b** | `T2.4` | `ATV2.1` | Mecanismo de Segurança da API (Autenticação/Autorização JWT) | [Melquizedeque .S Lobo] [Gabriel Yuri] | `zdekdev` ; `Gabrielmarra04` | `✔️ Entregue` | [Seção 3.3](#33-seguranca-e-autorizacao) | [ ] |
| **H35b** | `T2.5` | `ATV2.1` | Gateway, Integração de Serviços Web e Clientes HTTP Externos | [Thais] | `thaislellis` | `✔️ Entregue` | [Seção 2.2](#22-integracao-e-infraestrutura-distribuida) | [ ] |
| **H36c** | `T2.6` | `ATV2.2` | Desenvolvimento de Testes Automatizados (Unitários/Integração) | [Luiz Felipe] | `felipeliquer` | `📝 Em Progresso` | [Seção 4.0](#4-estrategia-e-relatorio-de-testes-automatizados) | [ ] |
| **H35c** | `T2.7` | `ATV2.1` | Construção de Dockerfile e Configuração de docker-compose | [João] | `joaomacedo02` | `📝 Em Progresso` | [Seção 5.1](#51-conteinerizacao-de-servicos) | [ ] |
| **H36c** | `T2.8` | `ATV2.2` | Proposta de Implantação e Pipeline de CI/CD Backend | [Nathaliene] | `Nathaliene` | `⌛ Não Iniciado` | [Seção 5.2](#52-proposta-de-infraestrutura-de-deploy-e-ambiente-em-producao) | [ ] |

---

# 1. Escopo e Objetivos do Backend

O backend do ImuniKids é a fonte dos dados de saúde da criança: uma API RESTful centralizada em ASP.NET Core 8 (C#), com persistência em MongoDB. Ela é consumida simultaneamente por dois clientes Flutter, sendo o aplicativo mobile do responsável e o painel web do Profissional da saúde, garantindo que qualquer atendimento registrado durante a consulta seja resgistrado e consistente para o responsável, cumprindo os Objetivos específicos definidos na Etapa 1.
 
Tecnicamente, o backend é dividido em quatro módulos que espelham o Catálogo de Serviços Web:
 
| Módulo | Responsabilidade | RFs Atendidos |
| :--- | :--- | :---: |
| **Identity** | Cadastro, login e emissão/validação de JWT de responsáveis e profissionais | `RF-101`, `RF-102` |
| **Carteira e Prontuário Digital** | CRUD de crianças, vínculo com responsáveis, autorização de acesso do profissional | `RF-104`, `RF-111`, `RF-112` |
| **Registro de Vacinação e Atendimentos** | Vacinação, crescimento, marcos do desenvolvimento e anexos | `RF-103`, `RF-105`, `RF-107`, `RF-109`, `RF-110` |
| **Notificações e Alertas de Campanhas** | Notificações individuais (doses/consultas) e alertas de campanha em massa | `RF-106` |
 
Em termos de volumetria, o backend deve suportar por instância ao menos 100 usuários simultâneos sem degradação (`RNF-205`) e responder requisições de leitura do cartão digital em menos de 2s (`RNF-201`). 

---

# 2. Modelagem da Aplicação e Arquitetura de Dados

## 2.1. Schema e Diagrama Entidade-Relacionamento


```
// Coleção: usuarios
{
  "_id": ObjectId,
  "tipoUsuario": "responsavel",
  "nomeCompleto": String,
  "cpf": String,
  "parentesco": String,
  "email": String, 
  "telefone": String,
  "senhaHash": String,
  "criadoEm": ISODate
}

// Coleção: "profissional",
{
  "_id": ObjectId,
  "cns": String,
  "senhaHash": String,
  "nome": String,
  "criadoEm": ISODate
}

// Coleção: criancas 
{
  "_id": ObjectId,
  "nomeCompleto": String,
  "dataNascimento": ISODate,
  "sexo": String,
  "cpf": String, 
  "alergia": String,
  "responsaveis": [ObjectId], 

  "vacinacoes": [
    { "_id": ObjectId, "vacina": String, "dataAplicacao": ISODate,
      "lote": String, "dose": String, "profissionalId": ObjectId }
  ],
  "crescimento": [
    { "_id": ObjectId, "dataConsulta": ISODate, "peso": Number,
      "altura": Number, "perimetroCefalico": Number, "profissionalId": ObjectId }
  ],
  "marcosDesenvolvimento": [
    { "_id": ObjectId, "faixaEtaria": String, "dataAvaliacao": ISODate,
      "marcosAtingidos": Boolean, "observacoes": String, "profissionalId": ObjectId }
  ],
  "anexos": [
    { "_id": ObjectId, "nomeArquivo": String, "descricaoAnexo" : String,
      "enviadoPor": ObjectId, "dataUpload": ISODate }
  ],
  "autorizacoesAcesso": [
    { "_id": ObjectId, "profissionalId": ObjectId,
      "profissionalNome": String, "cnes": String, "estabelecimento": String,  // cópia do token no pedido
      "status": "pendente" | "aprovado" | "negado",   // "expirado" é calculado na leitura, nunca gravado
      "dataSolicitacao": ISODate,
      "prazoResposta": ISODate,                        // dataSolicitacao + 2h
      "dataResposta": ISODate,
      "dataExpiracao": ISODate }   // preenchidos só na resposta; dataExpiracao = dataResposta + 2h (aprovado)
  ]
}

// Coleção: calendarioVacinal 
{
  "_id": ObjectId,
  "vacina": String,
  "doses": [ { "numeroDose": String, "idadeRecomendadaDias": Number } ]
}

// Coleção: marcosReferencia
{
  "_id": ObjectId,
  "faixaEtaria": String,
  "marcosEsperados": [String]
}

// Coleção: notificacoes
{
  "_id": ObjectId,
  "responsavelId": ObjectId,
  "criancaId": ObjectId,
  "tipo": String,
  "mensagem": String,
  "data": ISODate,
  "lida": Boolean
}

// Coleção: alertasCampanha
{
  "_id": ObjectId,
  "criadoPor": ObjectId,
  "unidadeSaudeId": ObjectId,
  "titulo": String,
  "mensagem": String,
  "dataEnvio": ISODate,
  "status": "rascunho" | "enviado"
}

```

<img width="3477" height="1421" alt="imunikids-der" src="https://github.com/user-attachments/assets/e9774580-4467-4e72-a552-43fed16e41ec" />


## 2.2. Integração e Infraestrutura Distribuída

### Implementação atual

O backend do ImuniKids utiliza uma camada específica para comunicação com serviços externos, atualmente implementada para integração com os serviços DATASUS/CNES. A comunicação é realizada por meio de `HttpClient`, encapsulado pela interface `IDatasusCnesClient` e sua implementação `DatasusCnesClient`.

### 2.2.1. Arquitetura da Integração com Serviços Externos

O backend do ImuniKids possui uma integração com serviços externos do DATASUS/CNES para consulta de informações relacionadas a profissionais de saúde e seus vínculos com estabelecimentos.
A integração é realizada pela API ASP.NET Core 8 por meio de um cliente HTTP dedicado (`DatasusCnesClient`), abstraído pela interface `IDatasusCnesClient`.

<img width="1981" height="794" alt="diagrama serviço externo DATASUS" src="https://github.com/user-attachments/assets/24640f13-37cc-422a-b19e-108eaf176115" />
**Figura 1 — Arquitetura da integração com serviços externos do ImuniKids.**

### 2.2.2. Serviços Externos Integrados

O fluxo de comunicação segue a estrutura:
Cliente Flutter → Controller → Service → Client HTTP → Serviço externo.

O `AuthProfissionalController` disponibiliza o endpoint: `POST /api/v1/auth/profissional/consulta-cns`

A requisição é encaminhada ao `ConsultaProfissionalService`, que realiza a validação do CNS e coordena as consultas aos serviços externos.

### 2.2.3. Cliente HTTP e Abstração da Integração

A comunicação externa é encapsulada pelas classes `IDatasusCnesClient` e `DatasusCnesClient`.
A interface `IDatasusCnesClient` define as operações disponíveis para a integração:

- `BuscarProfissionaisPorCnsAsync`;
- `BuscarDetalheProfissionalAsync`;
- `BuscarEstabelecimentoAsync`.

A implementação `DatasusCnesClient` utiliza `HttpClient` para realizar as requisições HTTP e desserializa as respostas JSON para os Models específicos da integração.
Essa separação mantém a implementação da comunicação HTTP isolada da lógica de negócio presente no `ConsultaProfissionalService`.

### 2.2.4. Fluxo de Consulta do Profissional

A consulta inicia-se no endpoint `POST /api/v1/auth/profissional/consulta-cns`.
O `ConsultaProfissionalService` realiza as seguintes etapas:

1. Normaliza o CNS recebido.
2. Valida o número utilizando `CnsValidator`.
3. Consulta os profissionais correspondentes ao CNS no serviço CNES.
4. Obtém o identificador do profissional encontrado.
5. Consulta os detalhes do profissional.
6. Obtém seus vínculos profissionais.
7. Consulta informações dos estabelecimentos associados aos vínculos, quando o enriquecimento estiver habilitado.
8. Mapeia os dados recebidos para o DTO de resposta da aplicação.
9. Retorna o resultado ao controller.

### 2.2.5. Modelos de Dados da Integração
As respostas dos serviços externos são representadas por Models específicos no namespace `Models.Datasus`.
`ProfissionalCnes` representa os dados básicos retornados pela consulta de profissionais.
`ProfissionalCnesDetalhe` representa os dados detalhados do profissional e contém a coleção de `VinculoCnes`.
`VinculoCnes` representa os vínculos do profissional com estabelecimentos de saúde, incluindo informações como CNES, CBO, município, UF, tipo de vínculo e carga horária.
`EstabelecimentoCnes` representa os dados complementares dos estabelecimentos obtidos pelo serviço de Dados Abertos da Saúde.
Os Models utilizam `JsonPropertyName` para mapear os nomes das propriedades recebidas nos documentos JSON externos para as propriedades utilizadas no código C#.

### 2.2.6. Enriquecimento dos Dados dos Estabelecimentos

Após obter os vínculos do profissional, o `ConsultaProfissionalService` pode realizar uma segunda etapa de consulta para obter informações complementares dos estabelecimentos.
Esse comportamento é controlado pela configuração `EnriquecerEstabelecimentos`.
Quando habilitado, os códigos CNES presentes nos vínculos são identificados e utilizados para consultar os respectivos estabelecimentos no serviço de Dados Abertos da Saúde.
As consultas são realizadas de forma assíncrona e aguardadas por meio de `Task.WhenAll`.
As informações retornadas são utilizadas para determinar a situação da unidade e complementar a resposta apresentada ao cliente.

### 2.2.7. Comunicação Assíncrona e Concorrência

As operações de comunicação externa utilizam métodos assíncronos baseados em `Task` e `async/await`.
O `CancellationToken` é propagado desde o controller até o cliente HTTP, permitindo o cancelamento das operações quando necessário.
Quando existem múltiplos estabelecimentos associados aos vínculos de um profissional, as consultas são preparadas de forma concorrente e aguardadas por meio de `Task.WhenAll`.
Essa abordagem evita que cada consulta de estabelecimento dependa da conclusão sequencial da consulta anterior.

### 2.2.8. Resiliência e Tratamento de Falhas

O cliente HTTP é registrado por meio do mecanismo de `HttpClientFactory` e utiliza `AddStandardResilienceHandler()`.
A camada de serviço trata falhas relacionadas à comunicação e ao processamento das respostas externas, incluindo:

- `HttpRequestException`;
- `TaskCanceledException`;
- `TimeoutRejectedException`;
- `JsonException`.

Quando o serviço externo não pode ser consultado, o resultado é convertido para o estado `DatasusIndisponivel`, e o controller retorna `503 Service Unavailable` ao cliente.
Esse comportamento evita que uma indisponibilidade do serviço externo seja apresentada como erro interno não tratado da API.

### 2.2.9. Ponto de Entrada e Gateway

A implementação atual não possui um componente de API Gateway dedicado.
Os clientes da aplicação acessam diretamente a API ASP.NET Core, que funciona como ponto de entrada das requisições.
A integração com os serviços externos é realizada internamente pela camada de Services por meio do cliente `IDatasusCnesClient`/`DatasusCnesClient`.
A adoção futura de um Gateway dedicado não faz parte da implementação atualmente apresentada.

### Diretrizes para novas integrações

Recomendações para futuras integrações com serviços externos:

- **Isolamento da comunicação externa:** cada serviço externo deve possuir um cliente próprio, evitando chamadas HTTP diretamente nos Controllers.
- **Abstração por interfaces:** clientes externos devem ser acessados por interfaces, facilitando testes, manutenção e substituição da implementação.
- **Configuração externa:** URLs, credenciais, flags e demais parâmetros devem permanecer em configuração, não diretamente no código.
- **Comunicação assíncrona:** chamadas HTTP devem utilizar `async/await` e `CancellationToken`.
- **Resiliência:** integrações externas devem possuir mecanismos de tratamento de falhas, timeout, indisponibilidade e tentativas de recuperação quando apropriado.
- **Tratamento de erros:** falhas de serviços externos devem ser convertidas em respostas controladas pela API, evitando expor detalhes internos ao cliente.
- **Separação de responsabilidades:** o Controller deve cuidar da entrada/saída HTTP; o Service deve coordenar a regra de negócio; o Client deve cuidar da comunicação externa.
- **Concorrência:** quando houver múltiplas chamadas independentes, elas podem ser executadas concorrentemente quando isso reduzir o tempo total da operação.
- **Mapeamento de modelos:** os modelos recebidos de APIs externas devem ser separados dos DTOs expostos pela API do ImuniKids.
- **Observabilidade:** chamadas externas devem possuir logs suficientes para identificar falhas e problemas de integração, sem registrar dados sensíveis desnecessariamente.

# 3. Especificação Avançada de Endpoints

*(Esta seção atende diretamente à rubrica **H36b**)*

Abaixo devem estar listados os contratos reais que foram ou serão implementados no diretório [src/backend/](src/backend/). Cada endpoint deve ser detalhado descrevendo métodos HTTP, URLs, payloads aceitos e possíveis status codes.

### 3.1. Relação Geral de Endpoints

| Método / Verbo | Caminho da Rota (URI) | Descrição do Recurso / Ação | Reclama Autenticação? | Responsável Técnico |
| :---: | :--- | :--- | :---: | :---: |
| `POST` | `/api/v1/auth/profissional/consulta-cns` | Consulta os vínculos ativos do profissional no CNES/DATASUS para montar a lista de unidades | Não | Melquizedeque S. Lobo |
| `POST` | `/api/v1/auth/profissional/primeiro-acesso` | Cria a conta do profissional vinculando uma senha ao CNS | Não | Melquizedeque S. Lobo |
| `POST` | `/api/v1/auth/profissional/login` | Autentica o profissional e gera o token JWT | Não | Melquizedeque S. Lobo |
| `POST` | `/api/v1/auth/responsavel/cadastro` | Cadastro da conta do responsável (nome completo, e-mail e senha) | Não | Melquizedeque S. Lobo |
| `POST` | `/api/v1/auth/responsavel/login` | Login do responsável com e-mail e senha e geração do token JWT | Não | Melquizedeque S. Lobo |
| `POST` | `/api/v1/crianca/cadastro` | Cadastro da criança vinculada ao responsável autenticado (RF-102) | Sim (`responsavel`) | Melquizedeque S. Lobo |
| `POST` | `/api/v1/crianca/{criancaId}/vacinacao` | Registro de aplicação de dose de vacina pelo profissional (RF-103) | Sim (`profissional, com autorização do responsável`) | Luiz Felipe R. Liquer |
| `GET` | `/api/v1/crianca/{criancaId}/vacinacao` | Histórico das vacinas aplicadas na criança, da mais recente para a mais antiga (RF-104) | Sim (`responsavel` vinculado ou `profissional` com autorização do responsável) | Gabriel Yuri |
| `POST` | `/api/v1/crianca/busca` | Busca da criança pelo CPF, só com dados de identificação (RF-111, Endpoint 10) | Sim (`profissional`) | Gabriel Yuri |
| `POST` | `/api/v1/crianca/{criancaId}/autorizacao` | Solicitação de acesso aos dados da criança (RF-111, Endpoint 11) | Sim (`profissional`) | Gabriel Yuri |
| `GET` | `/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` | Situação da solicitação (RF-111, Endpoint 12) | Sim (`profissional` solicitante ou `responsavel` vinculado) | Gabriel Yuri |
| `GET` | `/api/v1/responsavel/{responsavelId}/autorizacao` | Solicitações feitas às crianças do responsável, com filtro por status (RF-111, Endpoint 13) | Sim (`responsavel`) | Gabriel Yuri |
| `PATCH` | `/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` | Aprovação ou negação da solicitação pelo responsável (RF-111, Endpoint 14) | Sim (`responsavel` vinculado) | Gabriel Yuri |

---

### 3.2. Detalhamento dos Payloads de Requisição e Resposta (Exemplos)

#### Endpoint: `/api/v1/orders` (Criação de Pedidos)
- **Verbo**: `POST`
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada (JSON)**:
  ```json
  {
    "userId": 45,
    "itens": [
      { "produtoId": 302, "quantidade": 2 }
    ],
    "enderecoEntrega": {
      "rua": "Av. Dom José Gaspar",
      "numero": "500",
      "cidade": "Belo Horizonte"
    }
  }
  ```
- **Payload de Resposta de Sucesso (`201 Created`)**:
  ```json
  {
    "orderId": 8092,
    "status": "pending",
    "createdAt": "2026-07-28T14:32:00Z",
    "previsaoEntrega": "2026-07-28T16:00:00Z"
  }
  ```
- **Comportamento em caso de Erro (`400 Bad Request` - Parâmetro Ausente)**:
  ```json
  {
    "errorCode": "INVALID_PARAMETERS",
    "message": "O campo 'enderecoEntrega.cidade' é obrigatório."
  }
  ```

#### Endpoint: `/api/v1/crianca/{criancaId}/vacinacao` (Registro de Vacinação - RF-103)

- **Verbo**: `POST`
- **Perfil autorizado**: profissional de saúde, com autorização de acesso aprovada e dentro do prazo (RF-111)
- **Parâmetro de Rota**: `criancaId` (identificador da criança)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada (JSON)**:

```json
{
  "vacina": "BCG",
  "dataAplicacao": "2026-09-02",
  "lote": "ABC123",
  "dose": "Única"
}
```

* Payload de Resposta de Sucesso (`201 Created`):

```json
{
  "id": "vacinacaoId",
  "vacina": "BCG",
  "dataAplicacao": "2026-09-02",
  "lote": "ABC123",
  "dose": "Única",
  "profissional": {
    "id": "profissionalId",
    "nome": "Nome do Profissional"
  }
}
```

**Comportamento em caso de Erro (`403 Forbidden` - Acesso Negado)**:

```json
{
  "errorCode": "ACESSO_NEGADO",
  "message": "O usuario nao possui permissao para acessar os dados desta crianca."
}
```

**Outros códigos de resposta**: `400 Bad Request`, `401 Unauthorized` e `404 Not Found`.

#### Convenções do endpoint do RF-104

- **Autenticação:** exige `Authorization: Bearer <token_jwt>`. Sem token, ou com token vencido ou de assinatura inválida, a resposta é `401 Unauthorized` sem corpo e com o cabeçalho `WWW-Authenticate: Bearer`.
- **Erros de regra de negócio:** corpo `{ "errorCode": "...", "message": "..." }`. As mensagens são enviadas sem acentos.
- **Datas:** `dataAplicacao` no formato `AAAA-MM-DD`.
- **Identificadores:** `criancaId` é um ObjectId do MongoDB (24 caracteres hexadecimais). Um id em formato inválido é tratado como criança inexistente (`404`).

#### Endpoint: `/api/v1/crianca/{criancaId}/vacinacao` (Histórico de Vacinação - RF-104)

- **Verbo**: `GET`
- **Perfil autorizado**: responsável vinculado à criança; profissional de saúde somente com autorização de acesso aprovada e dentro do prazo (RF-111)
- **Parâmetro de Rota**: `criancaId` (identificador da criança)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada**: não possui.
- **Payload de Resposta de Sucesso (`200 OK`)**: o histórico completo, da aplicação mais recente para a mais antiga; vacinas aplicadas no mesmo dia aparecem em ordem alfabética. Uma criança sem vacinas devolve `[]`.

```json
[
  {
    "id": "vacinacaoId",
    "vacina": "BCG",
    "dataAplicacao": "2026-09-28",
    "lote": "ABC123",
    "dose": "Unica",
    "profissional": {
      "id": "profissionalId",
      "nome": "Rodrigo Figueiredo"
    }
  }
]
```

O campo `profissional` vem `null` quando a dose foi registrada sem profissional, e `profissional.nome` vem `null` quando o nome não foi gravado no registro.

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `401` | — | Sem token, ou token vencido ou inválido |
| `403` | `ACESSO_NEGADO` | Responsável não vinculado à criança |
| `403` | `AUTORIZACAO_NAO_CONCEDIDA` | Profissional sem aprovação: nunca pediu, pedido pendente, negado ou sem resposta no prazo |
| `403` | `AUTORIZACAO_EXPIRADA` | Profissional cuja última aprovação passou de `dataExpiracao` |
| `404` | `CRIANCA_NAO_ENCONTRADA` | Criança inexistente ou id em formato inválido |

Exemplo (`403 Forbidden` - autorização expirada):

```json
{
  "errorCode": "AUTORIZACAO_EXPIRADA",
  "message": "A sua autorizacao de acesso a esta crianca expirou. Solicite um novo acesso ao responsavel."
}
```


---

### 3.3. Segurança e Autorização

A segurança da API é baseada em **JWT (JSON Web Token)**: depois do login, a API entrega ao cliente um "crachá digital" assinado, e ele passa a enviar esse token nas requisições para provar quem é, sem reenviar a senha a cada chamada.

#### Como o token é gerado e conferido

1. O cliente envia as credenciais de login.
2. Se estiverem corretas, a API monta o token com a identificação do usuário e o **assina com uma chave secreta**.
3. O cliente guarda o token e o envia no cabeçalho `Authorization: Bearer <token>` das próximas requisições.
4. Em cada requisição, a API confere a assinatura, o emissor, o público e a data de validade. Token inválido ou vencido devolve `401 Unauthorized`.

| Item | Como está implementado |
| :--- | :--- |
| **Algoritmo de assinatura** | `HS256` (HMAC com SHA-256): usa uma chave secreta compartilhada entre quem gera e quem valida o token |
| **Tempo de expiração** | 60 minutos (`Jwt:ExpiracaoMinutos` no `appsettings.json`); passado esse prazo, é preciso logar novamente |
| **Chave secreta** | Não fica no Git: em desenvolvimento cada aluno gera a sua com *user-secrets*; no Docker vem da variável `JWT_SECRET_KEY` (arquivo `.env`) |
| **Emissor e público** | `ImuniKids.Api` e `ImuniKids.Clientes`, definidos no `appsettings.json` |

#### Campos que vão no token

| Campo | O que representa |
| :--- | :--- |
| `sub` | id do usuário no banco de dados |
| `role` / `tipoUsuario` | perfil do usuário (`profissional` ou `responsavel`) |
| `cns` / `nome` | identificação do profissional, obtida na consulta ao CNES/DATASUS |
| `cnes` / `estabelecimento` | unidade escolhida no login, usada pelo painel e pelos registros de atendimento |
| `exp` / `iss` / `aud` | validade, emissor e público (campos padrão do JWT) |

#### Senhas

As senhas nunca são gravadas em texto claro: a API aplica **hash com BCrypt** antes de salvar no MongoDB e, no login, compara a senha digitada com o hash guardado. A coleção `profissional` registra apenas o CNS, o hash da senha e a data de criação da conta.

#### Fluxo de autenticação do profissional (RF-101)

1. O profissional informa o **CNS** e a API consulta o CNES/DATASUS, devolvendo os vínculos ativos (`POST /api/v1/auth/profissional/consulta-cns`).
2. No **primeiro acesso**, ele escolhe a unidade (CNES) e cria uma senha; a API confirma no DATASUS que o CNES é um vínculo ativo antes de criar a conta (`POST /api/v1/auth/profissional/primeiro-acesso`).
3. No **login**, ele informa CNS, unidade e senha; a API valida a senha e consulta o DATASUS novamente (fonte da verdade) para confirmar o vínculo e obter nome e estabelecimento, que entram no token (`POST /api/v1/auth/profissional/login`).

#### Perfis de acesso (RBAC)

O sistema tem dois perfis de usuário: **responsável** (aplicativo móvel) e **profissional de saúde** (painel web). O perfil é gravado no token (`tipoUsuario`/`role`), o que permite restringir cada endpoint ao perfil correto com `[Authorize(Roles = "profissional")]` conforme forem implementados (RNF-204).

### 3.4. Cadastro do responsável e da criança (RF-102)

O fluxo do aplicativo móvel é: criar a conta do responsável, autenticar e cadastrar a criança. A criança é vinculada ao responsável pelo id extraído do **token JWT** (`sub`); o corpo da requisição nunca informa quem é o responsável (RNF-204).

| Método | Caminho | Autenticação | Sucesso |
| :---: | :--- | :--- | :---: |
| `POST` | `/api/v1/auth/responsavel/cadastro` | Não | `201 Created` |
| `POST` | `/api/v1/auth/responsavel/login` | Não | `200 OK` |
| `POST` | `/api/v1/crianca/cadastro` | Sim (papel `responsavel`) | `201 Created` |

#### Cadastro do responsável

Payload de requisição:

```json
{
   "nomeCompleto": "Ana Carvalho",
   "cpf": "123.456.789-09",
   "parentesco": "Mãe",
   "email": "ana@email.com",
   "telefone": "(31) 99999-0000",
   "senha": "123456"
}
```

Resposta `201 Created`:

```json
{
   "id": "usuarioId",
   "nomeCompleto": "Ana Carvalho",
   "cpf": "12345678909",
   "parentesco": "Mãe",
   "email": "ana@email.com",
   "telefone": "31999990000",
   "criadoEm": "2026-10-01T14:00:00Z"
}
```

Erros: `400 Bad Request` (`DADOS_INVALIDOS`: nome fora de 3 a 120 caracteres, parentesco fora de 3 a 40 caracteres, telefone sem 10 ou 11 dígitos, e-mail inválido ou senha com menos de 6 caracteres; `CPF_INVALIDO`: CPF sem 11 dígitos ou com dígito verificador inválido) e `409 Conflict` (`EMAIL_JA_CADASTRADO` ou `CPF_JA_CADASTRADO`). CPF e telefone são aceitos com ou sem máscara e gravados normalizados; o e-mail é normalizado para minúsculas; a senha é gravada somente com hash BCrypt.

#### Login do responsável

Payload de requisição:

```json
{
   "email": "ana@email.com",
   "senha": "123456"
}
```

Resposta `200 OK`: mesmo formato do login do profissional — `token`, `tipoUsuario` (`responsavel`) e `expiraEm`.

Erros: `400 Bad Request` (`DADOS_INVALIDOS`) e `401 Unauthorized` (`CREDENCIAIS_INVALIDAS`, também para e-mail inexistente, para não revelar se a conta existe).

#### Cadastro da criança

Payload de requisição (o campo `responsaveis` não é enviado; vem do token):

```json
{
   "nomeCompleto": "Helena Carvalho",
   "dataNascimento": "2020-05-10",
   "sexo": "feminino",
   "cpf": "123.456.789-09",
   "alergia": "lactose"
}
```

Regras: nome de 3 a 120 caracteres; `dataNascimento` válida e não futura; `sexo` `masculino` ou `feminino`; CPF com 11 dígitos e dígito verificador válido (aceito com ou sem máscara e gravado normalizado); `alergia` opcional (até 200 caracteres).

Resposta `201 Created`:

```json
{
   "id": "criancaId",
   "nomeCompleto": "Helena Carvalho",
   "dataNascimento": "2020-05-10",
   "sexo": "feminino",
   "cpf": "12345678909",
   "alergia": "lactose",
   "responsaveis": [ "usuarioId" ]
}
```

Erros: `400 Bad Request` (`DADOS_INVALIDOS` ou `CPF_INVALIDO`), `401 Unauthorized`, `403 Forbidden` (token de profissional) e `409 Conflict` (`CRIANCA_JA_CADASTRADA`). Com a criança vinculada, os endpoints de leitura já existentes (histórico de vacinação e de crescimento) passam a atender o responsável autenticado.

### 3.5. Autorização de acesso do profissional aos dados da criança (RF-111)

As regras de negócio completas (status, prazos e regras 1 a 12) estão na [seção 5.1 do contexto.md](contexto.md#51-autorização-de-acesso-do-profissional-aos-dados-da-criança-rf-111). Esta seção especifica os endpoints do RF-111 e descreve como ele foi implementado.

#### Fluxo

1. O profissional faz login (RF-101) e localiza a criança pelo CPF: `POST /api/v1/crianca/busca`.
2. Solicita o acesso: `POST /api/v1/crianca/{criancaId}/autorizacao`. O pedido nasce `pendente`, com `prazoResposta` de 2 horas, e cada responsável da criança recebe uma notificação.
3. O responsável vê o pedido no aplicativo (`GET /api/v1/responsavel/{responsavelId}/autorizacao?status=pendente`) e responde com `aprovado` ou `negado`: `PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}`.
4. Enquanto isso, o painel acompanha a situação: `GET /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}`.
5. Aprovado, o profissional lê e registra os dados de saúde da criança por 2 horas a partir da aprovação. Depois disso recebe `403 AUTORIZACAO_EXPIRADA` e pode pedir de novo. Negado ou sem resposta em 2 horas, os dados continuam fechados (`403 AUTORIZACAO_NAO_CONCEDIDA`).

O diagrama mostra o mesmo fluxo, requisição por requisição:

```mermaid
sequenceDiagram
    actor P as Profissional (painel web)
    participant API as API ImuniKids
    actor R as Responsável (aplicativo)
    P->>API: POST /crianca/busca com o CPF
    API-->>P: 200 identificação da criança, autorizacao null
    P->>API: POST /crianca/{criancaId}/autorizacao
    Note over API: grava o pedido pendente e notifica os responsáveis
    API-->>P: 201 pendente, prazoResposta = agora + 2h
    R->>API: GET /responsavel/{responsavelId}/autorizacao?status=pendente
    API-->>R: 200 lista com o pedido
    loop enquanto o pedido estiver pendente, a cada 5 s
        P->>API: GET /crianca/{criancaId}/autorizacao/{autorizacaoId}
        API-->>P: 200 status atual
    end
    R->>API: PATCH /crianca/{criancaId}/autorizacao/{autorizacaoId} com status aprovado
    API-->>R: 200 aprovado, dataExpiracao = agora + 2h
    P->>API: GET e POST /crianca/{criancaId}/vacinacao
    API-->>P: 200 ou 201 até a dataExpiracao, depois 403 AUTORIZACAO_EXPIRADA
```

#### Convenções dos endpoints do RF-111

- **Autenticação:** todos exigem `Authorization: Bearer <token_jwt>`. Sem token, ou com token vencido ou de assinatura inválida, a resposta é `401 Unauthorized` sem corpo e com o cabeçalho `WWW-Authenticate: Bearer`.
- **Perfil errado:** quando a rota exige um perfil (`profissional` ou `responsavel`) e o token é do outro, a resposta é `403 Forbidden` sem corpo. Os demais `403` trazem `errorCode`.
- **Erros de regra de negócio:** corpo `{ "errorCode": "...", "message": "..." }`. As mensagens são enviadas sem acentos.
- **JSON malformado ou corpo ausente:** `400 Bad Request` no formato padrão do ASP.NET (`application/problem+json`).
- **Datas:** `dataNascimento` no formato `AAAA-MM-DD`; os instantes (`dataSolicitacao`, `prazoResposta`, `dataResposta` e `dataExpiracao`) em UTC, no padrão ISO 8601 com `Z` no final. Campo sem valor vem como `null`.
- **Identificadores:** `criancaId`, `autorizacaoId` e `responsavelId` são ObjectIds do MongoDB (24 caracteres hexadecimais). Um id em formato inválido é tratado como inexistente (`404`).
- **Cache:** as respostas trazem `Cache-Control: no-store, no-cache` e `Pragma: no-cache`, para o painel sempre ler a situação atual e os dados do menor não ficarem guardados no navegador ou em proxies.

#### Endpoint: `/api/v1/crianca/busca` (Busca da Criança por CPF - RF-111, Endpoint 10)

- **Verbo**: `POST`. O CPF vai no corpo, e não na URL, para não ficar registrado em logs de acesso, históricos de navegação e proxies.
- **Perfil autorizado**: profissional de saúde. Não exige autorização prévia do responsável.
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>` e `Content-Type: application/json`
- **Limite de uso**: 30 buscas por minuto por profissional (`Autorizacao:LimiteBuscasPorMinuto`), para dificultar a varredura de CPFs.
- **Payload de Entrada (JSON)**: o CPF é aceito com ou sem máscara.

```json
{
  "cpf": "123.456.789-09"
}
```

- **Payload de Resposta de Sucesso (`200 OK`)**: somente dados de identificação. CPF, sexo, alergia e dados de saúde nunca são devolvidos.

```json
{
  "id": "criancaId",
  "nomeCompleto": "Helena Carvalho",
  "dataNascimento": "2024-05-10",
  "responsaveis": [
    { "nome": "Ana Carvalho" }
  ],
  "autorizacao": {
    "id": "autorizacaoId",
    "status": "aprovado",
    "dataExpiracao": "2026-09-28T16:03:10Z"
  }
}
```

O campo `autorizacao` é a solicitação mais recente do profissional autenticado para esta criança, com o status já calculado, e vem `null` quando ele nunca solicitou. O painel decide o próximo passo por ele: `aprovado` abre o prontuário, `pendente` aguarda a resposta, e `negado`, `expirado` ou `null` oferecem uma nova solicitação.

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `CPF_INVALIDO` | CPF ausente, sem 11 dígitos ou com dígito verificador inválido |
| `401` | — | Sem token, ou token vencido ou inválido |
| `403` | — (corpo vazio) | Token de responsável |
| `404` | `CRIANCA_NAO_ENCONTRADA` | Nenhuma criança cadastrada com o CPF informado |
| `429` | `LIMITE_DE_BUSCAS_EXCEDIDO` | Mais de 30 buscas no mesmo minuto; o cabeçalho `Retry-After` informa quantos segundos esperar |

Exemplo (`429 Too Many Requests`):

```json
{
  "errorCode": "LIMITE_DE_BUSCAS_EXCEDIDO",
  "message": "Muitas buscas em pouco tempo. Aguarde um minuto e tente novamente."
}
```

#### Endpoint: `/api/v1/crianca/{criancaId}/autorizacao` (Solicitação de Acesso - RF-111, Endpoint 11)

- **Verbo**: `POST`
- **Perfil autorizado**: profissional de saúde, identificado pelo token
- **Parâmetro de Rota**: `criancaId` (identificador da criança)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada**: não possui. Qualquer corpo enviado é ignorado: status, datas e ids nunca vêm do cliente.
- **Efeitos**: grava a solicitação `pendente` com `prazoResposta = dataSolicitacao + 2 horas`, copia do token o nome, o CNES e o estabelecimento do profissional e cria uma notificação (`tipo` igual a `AutorizacaoAcesso`) para cada responsável da criança.
- **Payload de Resposta de Sucesso (`201 Created`)**: o cabeçalho `Location` aponta para a consulta desta solicitação (`/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}`).

```json
{
  "id": "autorizacaoId",
  "criancaId": "criancaId",
  "profissionalId": "profissionalId",
  "status": "pendente",
  "dataSolicitacao": "2026-09-28T14:00:00Z",
  "prazoResposta": "2026-09-28T16:00:00Z",
  "dataResposta": null,
  "dataExpiracao": null
}
```

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `401` | — | Sem token, ou token vencido ou inválido |
| `403` | — (corpo vazio) | Token de responsável |
| `404` | `CRIANCA_NAO_ENCONTRADA` | Criança inexistente ou id em formato inválido |
| `409` | `SOLICITACAO_PENDENTE` | O profissional já tem um pedido pendente, dentro do prazo, para esta criança |
| `409` | `ACESSO_JA_CONCEDIDO` | O profissional já tem uma aprovação válida para esta criança |

Exemplo (`409 Conflict`):

```json
{
  "errorCode": "SOLICITACAO_PENDENTE",
  "message": "Ja existe uma solicitacao pendente para esta crianca."
}
```

#### Endpoint: `/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` (Situação da Solicitação - RF-111, Endpoint 12)

- **Verbo**: `GET`
- **Perfil autorizado**: o profissional que fez a solicitação ou um responsável vinculado à criança
- **Parâmetros de Rota**: `criancaId` (identificador da criança) e `autorizacaoId` (identificador da solicitação)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada**: não possui.
- **Uso**: o painel consulta este endpoint repetidamente (sugestão: a cada 5 segundos) enquanto o pedido estiver `pendente`.
- **Payload de Resposta de Sucesso (`200 OK`)**: mesmo formato do Endpoint 11, com o status calculado no momento da consulta (`pendente`, `aprovado`, `negado` ou `expirado`).

```json
{
  "id": "autorizacaoId",
  "criancaId": "criancaId",
  "profissionalId": "profissionalId",
  "status": "aprovado",
  "dataSolicitacao": "2026-09-28T14:00:00Z",
  "prazoResposta": "2026-09-28T16:00:00Z",
  "dataResposta": "2026-09-28T14:03:10Z",
  "dataExpiracao": "2026-09-28T16:03:10Z"
}
```

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `401` | — | Sem token, ou token vencido ou inválido |
| `403` | `ACESSO_NEGADO` | Outro profissional, ou responsável não vinculado à criança |
| `404` | `CRIANCA_NAO_ENCONTRADA` | Criança inexistente ou id em formato inválido |
| `404` | `SOLICITACAO_NAO_ENCONTRADA` | A solicitação não existe para esta criança |

Exemplo (`403 Forbidden`):

```json
{
  "errorCode": "ACESSO_NEGADO",
  "message": "Voce nao possui permissao para esta operacao."
}
```

#### Endpoint: `/api/v1/responsavel/{responsavelId}/autorizacao` (Solicitações do Responsável - RF-111, Endpoint 13)

- **Verbo**: `GET`
- **Perfil autorizado**: responsável; o `responsavelId` da rota precisa ser o mesmo do token
- **Parâmetro de Rota**: `responsavelId` (identificador do responsável, que aparece na resposta do cadastro e no campo `sub` do token)
- **Parâmetro de Consulta (opcional)**: `status`, com `pendente`, `aprovado`, `negado` ou `expirado` (sem diferenciar maiúsculas). Sem o parâmetro, retorna todas.
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada**: não possui.
- **Payload de Resposta de Sucesso (`200 OK`)**: as solicitações feitas a todas as crianças do responsável, da mais recente para a mais antiga. Sem nenhuma, a lista vem vazia (`[]`).

```json
[
  {
    "id": "autorizacaoId",
    "criancaId": "criancaId",
    "nomeCrianca": "Helena Carvalho",
    "profissional": {
      "id": "profissionalId",
      "nome": "Rodrigo Figueiredo",
      "estabelecimento": "UBS Centro"
    },
    "status": "pendente",
    "dataSolicitacao": "2026-09-28T14:00:00Z",
    "prazoResposta": "2026-09-28T16:00:00Z",
    "dataResposta": null,
    "dataExpiracao": null
  }
]
```

O nome e o estabelecimento do profissional são copiados do token dele no momento do pedido, para o responsável saber quem está pedindo, e de qual unidade, antes de decidir.

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `STATUS_INVALIDO` | Valor de `status` fora da lista |
| `401` | — | Sem token, ou token vencido ou inválido |
| `403` | — (corpo vazio) | Token de profissional |
| `403` | `ACESSO_NEGADO` | O `responsavelId` da rota é de outra conta |
| `404` | `RESPONSAVEL_NAO_ENCONTRADO` | A conta do responsável não existe |

Exemplo (`400 Bad Request`):

```json
{
  "errorCode": "STATUS_INVALIDO",
  "message": "Filtre por pendente, aprovado, negado ou expirado."
}
```

#### Endpoint: `/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` (Resposta do Responsável - RF-111, Endpoint 14)

- **Verbo**: `PATCH`
- **Perfil autorizado**: responsável vinculado à criança. O profissional nunca consegue aprovar o próprio pedido.
- **Parâmetros de Rota**: `criancaId` (identificador da criança) e `autorizacaoId` (identificador da solicitação)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>` e `Content-Type: application/json`
- **Payload de Entrada (JSON)**: `status` aceita apenas `aprovado` ou `negado` (sem diferenciar maiúsculas); outros campos enviados são ignorados.

```json
{
  "status": "aprovado"
}
```

- **Regras**: a resposta é definitiva e só é aceita enquanto o pedido estiver `pendente` e dentro do `prazoResposta`. Ao aprovar, `dataResposta` recebe o instante da aprovação e `dataExpiracao = dataResposta + 2 horas`; ao negar, `dataExpiracao` fica `null`. Se dois responsáveis respondem ao mesmo tempo, vale a primeira resposta gravada.
- **Payload de Resposta de Sucesso (`200 OK`)**:

```json
{
  "id": "autorizacaoId",
  "criancaId": "criancaId",
  "profissionalId": "profissionalId",
  "status": "aprovado",
  "dataSolicitacao": "2026-09-28T14:00:00Z",
  "prazoResposta": "2026-09-28T16:00:00Z",
  "dataResposta": "2026-09-28T14:03:10Z",
  "dataExpiracao": "2026-09-28T16:03:10Z"
}
```

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `STATUS_INVALIDO` | `status` ausente ou diferente de `aprovado` e `negado` |
| `401` | — | Sem token, ou token vencido ou inválido |
| `403` | — (corpo vazio) | Token de profissional |
| `403` | `ACESSO_NEGADO` | Responsável não vinculado à criança |
| `404` | `CRIANCA_NAO_ENCONTRADA` | Criança inexistente ou id em formato inválido |
| `404` | `SOLICITACAO_NAO_ENCONTRADA` | A solicitação não existe para esta criança |
| `409` | `SOLICITACAO_JA_RESPONDIDA` | O pedido já foi aprovado ou negado |
| `409` | `SOLICITACAO_EXPIRADA` | Passaram as 2 horas do `prazoResposta` sem resposta |

Exemplo (`409 Conflict` - prazo de resposta vencido):

```json
{
  "errorCode": "SOLICITACAO_EXPIRADA",
  "message": "O prazo para responder a esta solicitacao terminou. O profissional pode solicitar novamente."
}
```

#### Onde está no código

| Arquivo (`src/backend/`) | Responsabilidade |
| :--- | :--- |
| `Controllers/AutorizacaoAcessoController.cs` | Endpoints 10 a 14: perfil exigido em cada rota (`[Authorize(Roles)]`), limite de buscas e `Cache-Control: no-store` |
| `Services/AutorizacaoAcessoService.cs` | Regras da busca, da solicitação, da listagem e da resposta; notificação dos responsáveis |
| `Services/AcessoCriancaService.cs` | Regra única de acesso aos dados da criança (Endpoints 3 a 8): o responsável vinculado sempre acessa; o profissional, só com aprovação dentro do prazo. Já usada pela vacinação e pelo crescimento, e pronta para os Endpoints 3, 6 e 8 |
| `Models/AutorizacaoAcesso.cs` | Status calculado na leitura (`StatusEm`): `pendente` e `aprovado` viram `expirado` quando o respectivo prazo passa |
| `Repositories/CriancaRepository.cs` | Gravações atômicas das regras 5 (uma solicitação por vez) e 8 (resposta definitiva) |
| `Configuration/AutorizacaoSettings.cs` e `Configuration/LimiteDeBusca.cs` | `Autorizacao:DuracaoHoras` (2) e `Autorizacao:LimiteBuscasPorMinuto` (30), validados quando a API sobe |

#### Segurança

- **Liberação só pelo responsável:** somente um usuário de perfil `responsavel` vinculado à criança aprova. O profissional não consegue aprovar o próprio pedido nem enviar status, datas ou ids no corpo: a identidade vem sempre do JWT.
- **Validade de 2 horas conferida no servidor:** cada requisição compara os prazos gravados com o relógio do servidor (`TimeProvider`), nunca com datas enviadas pelo cliente. Como `expirado` é calculado na leitura, nenhuma rotina agendada precisa "fechar" autorizações vencidas.
- **Operações atômicas no MongoDB:** a nova solicitação só faz o `$push` se o filtro `$not`/`$elemMatch` confirmar que o profissional não tem pedido em aberto; a resposta só grava se `$elemMatch` confirmar que o responsável é vinculado e o pedido ainda está pendente no prazo, atualizando o item por `arrayFilters` (`$[solicitacao]`). Assim, requisições simultâneas não criam pedidos duplicados nem sobrescrevem uma resposta já dada. O operador posicional `$` não foi usado porque o filtro toca dois arrays (`responsaveis` e `autorizacoesAcesso`), caso em que o MongoDB não garante qual posição seria atualizada.
- **Minimização de dados (LGPD):** a busca por CPF devolve apenas nome, data de nascimento e nome dos responsáveis. O CPF vai no corpo da requisição (não na URL) e nunca é registrado em log; a consulta dos responsáveis projeta somente `nomeCompleto`.
- **Anti-enumeração:** até 30 buscas por minuto por profissional (`429 LIMITE_DE_BUSCAS_EXCEDIDO`, com `Retry-After`); buscas sem resultado ficam no log com o id do profissional.
- **Trilha de auditoria:** nenhuma solicitação é apagada, e o log registra busca, solicitação e resposta somente com identificadores.

#### Testes

`AutorizacaoAcessoServiceTests`, `AutorizacaoAcessoEndpointTests`, `AutorizacaoAcessoTests`, `AcessoCriancaServiceTests`, `LimiteDeBuscaTests` e `MapeamentoMongoTests` (em `src/backend/backend.Tests`) cobrem todos os status, os dois prazos de 2 horas (com relógio simulado), os conflitos, a concorrência, as permissões de cada perfil e o formato das operações atômicas no MongoDB. Para rodar: `dotnet test` dentro de `src/backend/backend.Tests`.

---

# 4. Estratégia e Relatório de Testes Automatizados

*(Esta seção atende diretamente à rubrica **H36c**)*

[Explique a estratégia adotada pela equipe para testar as rotas de backend. Detalhe como rodar os testes localmente no repositório. O processo de avaliação pedagógica identificará a implementação física destes testes no diretório de código para validar as metas da rubrica.]

1. **Ferramenta de Asserção Utilizada**: (Ex: `Jest` em Node, `pytest` em Python, `xUnit/NUnit` em .NET).
2. **Método de Execução do Comando de Teste**:
   *(Exemplo)*: `npm run test:cov` ou `dotnet test`.
3. **Cobertura Esperada/Alcançada**: (Porcentagem geral de caminhos de controle avaliados).

### Exemplo de Quadro de Cobertura de Testes:

| Módulo do Sistema | Tipo de Teste (Unitário/Integração) | Cenários Avaliados | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Módulo de Autenticação** | Unitário | Geração do JWT, senhas incorretas, usuários inexistentes | ✔️ Passou |
| **Serviço de Pedidos** | Integração (com DB mockado) | Criação de orders, validação de itens esgotados, cálculo de frete | ✔️ Passou |

---

# 5. Instruções de Implantação e DevOps

*(Esta seção atende diretamente à rubrica **H35c**)*

Abaixo detalhe como a aplicação backend é empacotada de forma portável e como seria o processo ideal de implantação/hospedagem em nuvem (proposta teórica). **Nota:** Não há cobrança de deploy prático em nuvem nesta disciplina; a avaliação consiste na demonstração teórica da arquitetura física proposta e nas automações de build/testes locais.

## 5.1. Conteinerização de Serviços

[Insira aqui a justificativa e os caminhos de arquivos das imagens Docker criadas. Demonstre como múltiplos contêineres se comunicam na mesma rede por meio de um arquivo `docker-compose.yml` que sobe a API de backend juntamente com quaisquer instâncias de banco de dados ou mensageria de forma auto-contida para execução e testes locais.]

- **Caminho do Dockerfile do Backend**: `[src/backend/Dockerfile](src/backend/Dockerfile)` *(adicione o link do arquivo se ele já existir)*
- **Caminho do Docker Compose**: `[docker-compose.yml](docker-compose.yml)` *(opcional se na raiz)*

---

## 5.2. Proposta de Infraestrutura de Deploy e Ambiente em Produção

[Descreva de forma conceitual como seria estruturado o deploy contínuo (CI/CD) para o ambiente de produção. Por exemplo, indique como seria configurado o GitHub Actions para rodar testes locais e como seria a topologia de implantação na nuvem (ex: Render, AWS, Fly.io, Azure).]

- **Modelo de CI/CD Planejado**: [Indique que ações seriam realizadas a cada push/pull request para validar o código, como testes rodando automaticamente.]
- **Arquitetura Física Proposta**: [Apresente as premissas de arquitetura de hospedagem planejadas: onde a API responderia, como seriam geridos os bancos de dados em nuvem e variáveis de ambiente secretas.]

---

# 6. Referências Acadêmicas e de Engenharia

[Registre as referências que deram suporte técnico para a modelagem lógica, banco de dados ou metodologias de automação do backend das APIs.]

1. **DATE, C. J**. *Introdução a Sistemas de Bancos de Dados*. Rio de Janeiro: Elsevier, 2004.
2. **RICHARDSON, Leonard; RUBY, Sam**. *RESTful Web Services*. O'Reilly Media, 2007.
3. [Adicione referências de documentação oficial, SGBDs ou bibliotecas utilizadas].

