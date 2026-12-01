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
| **H36b** | `T2.1` | `ATV2.1` | Configuração do Boilerplate da API, Roteamento e Inicialização | [Todos] | `username1` | `✔️ Entregue` | [Instalação/README](src/backend/README.md) | [ ] |
| **H36b** | `T2.2` | `ATV2.1` | Modelagem e Persistência de Dados (Conexão DB, ORM, Schemas) | [Gabriel Yuri] | `Gabrielmarra04` | `✔️ Entregue` | [Seção 2.1](#21-schema-e-diagrama-entidade-relacionamento) | [ ] |
| **H36b** | `T2.3` | `ATV2.1` | Implementação de Endpoints CRUD e Lógica de Negócios Principal | [Todos] | `All` | `✔️ Entregue` | [Seção 3.0](#3-especificacao-avancada-de-endpoints) | [ ] |
| **H36b** | `T2.4` | `ATV2.1` | Mecanismo de Segurança da API (Autenticação/Autorização JWT) | [Melquizedeque .S Lobo] [Gabriel Yuri] | `zdekdev` ; `Gabrielmarra04` | `✔️ Entregue` | [Seção 3.3](#33-seguranca-e-autorizacao) | [ ] |
| **H35b** | `T2.5` | `ATV2.1` | Gateway, Integração de Serviços Web e Clientes HTTP Externos | [Thais] | `thaislellis` | `✔️ Entregue` | [Seção 2.2](#22-integracao-e-infraestrutura-distribuida) | [ ] |
| **H36c** | `T2.6` | `ATV2.2` | Desenvolvimento de Testes Automatizados (Unitários/Integração) | [Luiz Felipe] | `felipeliquer` | `✔️ Entregue` | [Seção 4.0](#4-estrategia-e-relatorio-de-testes-automatizados) | [ ] |
| **H35c** | `T2.7` | `ATV2.1` | Construção de Dockerfile e Configuração de docker-compose | [João] | `joaomacedo02` | `✔️ Entregue`| [Seção 5.1](#51-conteinerizacao-de-servicos) | [ ] |
| **H36c** | `T2.8` | `ATV2.2` | Proposta de Implantação e Pipeline de CI/CD Backend | [Nathaliene] | `Nathaliene` | `✔️ Entregue`| [Seção 5.2](#52-proposta-de-infraestrutura-de-deploy-e-ambiente-em-producao) | [ ] |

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
      "profissionalNome": String, "cnes": String, "estabelecimento": String,
      "status": "pendente" | "aprovado" | "negado",
      "dataSolicitacao": ISODate,
      "prazoResposta": ISODate,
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
| `POST` | `/api/v1/auth/responsavel/cadastro` | Cadastro da conta do responsável (nome completo, CPF, parentesco, e-mail, telefone e senha) | Não | Melquizedeque S. Lobo |
| `POST` | `/api/v1/auth/responsavel/login` | Login do responsável com e-mail e senha e geração do token JWT | Não | Melquizedeque S. Lobo |
| `POST` | `/api/v1/auth/responsavel/recuperar-senha/solicitar` | Recuperação de senha (passo 1): envia um código de 6 dígitos para o e-mail do responsável - RF-118 | Não | Thais Lellis |
| `POST` | `/api/v1/auth/responsavel/recuperar-senha/confirmar` | Recuperação de senha (passo 2): valida o código e grava a nova senha - RF-118 | Não | Thais Lellis |
| `PUT` | `/api/v1/responsavel/perfil/senha` | Troca de senha do responsável autenticado, confirmando a senha atual - RF-118 | Sim (`responsavel`) | Gabriel Yuri |
| `GET` | `/api/v1/responsavel/perfil` | Consulta do perfil do responsável autenticado (nome, e-mail, CPF, parentesco e telefone) - RF-117 | Sim (`responsavel`) | Gabriel Yuri |
| `PUT` | `/api/v1/responsavel/perfil` | Edição do nome, do e-mail e do telefone do responsável autenticado - RF-117 | Sim (`responsavel`) | Gabriel Yuri |
| `POST` | `/api/v1/crianca/cadastro` | Cadastro da criança vinculada ao responsável autenticado (RF-102) | Sim (`responsavel`) | Melquizedeque S. Lobo |
| `GET` | `/api/v1/crianca` | Lista todas as crianças vinculadas ao responsável autenticado, ordenadas pelo nome (RF-102) | Sim (`responsavel`) | Melquizedeque S. Lobo |
| `PUT` | `/api/v1/crianca/{criancaId}` | Atualiza os dados de identificação da criança vinculada ao responsável autenticado (RF-102) | Sim (`responsavel`) | Melquizedeque S. Lobo |
| `GET` | `/api/v1/crianca/{criancaId}` | Identificação da criança (CPF, nascimento, sexo, alergias e responsáveis) exibida junto aos dados de saúde (RF-111) | Sim (`responsavel` vinculado ou `profissional` com autorização do responsável) | Gabriel Yuri |
| `POST` | `/api/v1/crianca/{criancaId}/vacinacao` | Registro de aplicação de dose de vacina pelo profissional (RF-103) | Sim (`profissional, com autorização do responsável`) | Luiz Felipe R. Liquer |
| `GET` | `/api/v1/crianca/{criancaId}/vacinacao` | Histórico das vacinas aplicadas na criança, da mais recente para a mais antiga (RF-104) | Sim (`responsavel` vinculado ou `profissional` com autorização do responsável) | Gabriel Yuri |
| `POST` | `/api/v1/crianca/busca` | Busca da criança pelo CPF, só com dados de identificação (RF-111, Endpoint 10) | Sim (`profissional`) | Gabriel Yuri |
| `POST` | `/api/v1/crianca/{criancaId}/autorizacao` | Solicitação de acesso aos dados da criança (RF-111, Endpoint 11) | Sim (`profissional`) | Gabriel Yuri |
| `GET` | `/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` | Situação da solicitação (RF-111, Endpoint 12) | Sim (`profissional` solicitante ou `responsavel` vinculado) | Gabriel Yuri |
| `GET` | `/api/v1/responsavel/{responsavelId}/autorizacao` | Solicitações feitas às crianças do responsável, com filtro por status (RF-111, Endpoint 13) | Sim (`responsavel`) | Gabriel Yuri |
| `PATCH` | `/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` | Aprovação ou negação da solicitação pelo responsável (RF-111, Endpoint 14) | Sim (`responsavel` vinculado) | Gabriel Yuri |
| `GET` | `/api/v1/profissional/autorizacao` | Situação do acesso do profissional a cada criança já solicitada, com filtro por status (RF-111, Endpoint 15) | Sim (`profissional`) | Gabriel Yuri |
|`POST`| `/api/v1/campanha/alerta` | Cria alertas personalizados para campanhas de vacinas - RF-110 | Sim | Nathaliene Cristina|
| `GET` | `/api/v1/crianca/{criancaId}/crescimento` | Histórico de crescimento da criança (peso, altura, perímetro cefálico, IMC e idade em meses) - RF-108 | Sim | João Vitor (`joaomacedo02`) |
| `POST` | `/api/v1/crianca/{criancaId}/crescimento` | Registro de crescimento da criança em cada consulta (peso, altura e perímetro cefálico) - RF-107 | Sim (`profissional`, com autorização do responsável) | João Vitor (`joaomacedo02`) |
| `GET` | `/api/v1/crianca/{criancaId}/historico` | Histórico de consultas da criança (profissional, CNES, data e horário da liberação), com vacinas, crescimento, marcos e anexos de cada consulta - RF-119, Endpoint 16 | Sim (`responsavel` vinculado ou `profissional` com autorização do responsável) | Gabriel Yuri |

---

### 3.2. Detalhamento dos Payloads de Requisição e Resposta (Exemplos)

#### Endpoint: `/api/v1/auth/profissional/consulta-cns` (Consulta de vínculos do profissional - RF-101)

- **Verbo**: `POST`
- **Perfil autorizado**: público (primeira etapa do primeiro acesso/login do profissional; não exige token)
- **Headers Requeridos**: `Content-Type: application/json`
- **Payload de Entrada (JSON)**:

```json
{
  "cns": "700406463990141"
}
```

O CNS é aceito com ou sem máscara e validado pelo dígito verificador (`CnsValidator`).

- **Payload de Resposta de Sucesso (`200 OK`)**: dados do profissional e os vínculos retornados pelo CNES/DATASUS, usados para montar a lista de unidades do primeiro acesso e do login. Cada vínculo traz `ativo` (situação do vínculo no CNES) e `unidadeAtiva` (situação do estabelecimento, quando o enriquecimento está habilitado; vem `null` caso não seja possível consultar).

```json
{
  "nome": "Rodrigo Figueiredo",
  "cns": "700406463990141",
  "consultadoEm": "2026-10-09T14:00:00+00:00",
  "vinculos": [
    {
      "cnes": "0015245",
      "estabelecimento": "UBS Centro",
      "municipio": "Belo Horizonte",
      "uf": "MG",
      "cbo": "223505",
      "descricaoCbo": "Enfermeiro",
      "papel": "enfermeiro",
      "ativo": true,
      "unidadeAtiva": true,
      "sus": true,
      "tipoVinculo": "Vínculo empregatício",
      "subtipoVinculo": "CLT",
      "detalhamentoVinculo": "Não informado",
      "cargaHorariaAmbulatorial": 40,
      "cargaHorariaHospitalar": 0,
      "cargaHorariaOutros": 0
    }
  ]
}
```

O campo `papel` é derivado do CBO (`medico`, `enfermeiro`, `tecnico`, `outro` ou `nao_identificado`).

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `CNS_INVALIDO` | CNS ausente, fora do formato de 15 dígitos ou com dígito verificador inválido |
| `404` | `PROFISSIONAL_NAO_ENCONTRADO` | Nenhum profissional encontrado para o CNS informado |
| `404` | `SEM_VINCULOS_ATIVOS` | Profissional sem vínculos retornados pelo CNES |
| `503` | `DATASUS_INDISPONIVEL` | Falha ou indisponibilidade na consulta ao DATASUS |

---

#### Endpoint: `/api/v1/auth/profissional/primeiro-acesso` (Primeiro acesso do profissional - RF-101)

- **Verbo**: `POST`
- **Perfil autorizado**: público (não exige token)
- **Headers Requeridos**: `Content-Type: application/json`
- **Payload de Entrada (JSON)**:

```json
{
  "cns": "700406463990141",
  "cnes": "0015245",
  "senha": "123456"
}
```

O `cnes` deve ser um dos vínculos retornados por `consulta-cns`, e a senha precisa ter ao menos 6 caracteres. Antes de criar a conta, a API confirma no DATASUS que o CNES é um vínculo ativo do profissional.

- **Payload de Resposta de Sucesso (`201 Created`)**:

```json
{
  "id": "profissionalId",
  "cns": "700406463990141",
  "criadoEm": "2026-10-09T14:00:00Z"
}
```

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `CNS_INVALIDO` | CNS ausente, fora do formato de 15 dígitos ou com dígito verificador inválido |
| `400` | `DADOS_INVALIDOS` | CNES ausente ou senha com menos de 6 caracteres |
| `400` | `CNES_NAO_VINCULADO` | O CNES informado não é um vínculo ativo do profissional |
| `404` | `PROFISSIONAL_NAO_ENCONTRADO` | Nenhum profissional encontrado para o CNS informado |
| `409` | `CONTA_JA_EXISTE` | Já existe uma conta para este CNS; deve ser usado o login |
| `503` | `DATASUS_INDISPONIVEL` | Falha ou indisponibilidade na consulta ao DATASUS |

---

#### Endpoint: `/api/v1/auth/profissional/login` (Login do profissional - RF-101)

- **Verbo**: `POST`
- **Perfil autorizado**: público (não exige token)
- **Headers Requeridos**: `Content-Type: application/json`
- **Payload de Entrada (JSON)**:

```json
{
  "cns": "700406463990141",
  "cnes": "0015245",
  "senha": "123456"
}
```

- **Payload de Resposta de Sucesso (`200 OK`)**:

```json
{
  "token": "jwt-token",
  "tipoUsuario": "profissional",
  "expiraEm": "2026-10-09T15:00:00Z"
}
```

O token é do tipo `Bearer` e expira em 480 minutos (8 horas, um turno de trabalho); além de `sub` e do perfil, ele carrega `cns`, `nome`, `cnes` e `estabelecimento` (detalhes na seção 3.3).

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `CNS_INVALIDO` | CNS ausente, fora do formato de 15 dígitos ou com dígito verificador inválido |
| `400` | `DADOS_INVALIDOS` | CNS, CNES ou senha ausentes |
| `400` | `CNES_NAO_VINCULADO` | O CNES informado não é um vínculo ativo do profissional |
| `401` | `CREDENCIAIS_INVALIDAS` | CNS ou senha incorretos |
| `404` | `PROFISSIONAL_NAO_ENCONTRADO` | Nenhum profissional encontrado para o CNS informado |
| `503` | `DATASUS_INDISPONIVEL` | Falha ou indisponibilidade na consulta ao DATASUS |

---

#### Endpoint: `/api/v1/auth/responsavel/cadastro` (Cadastro do responsável - RF-102)

- **Verbo**: `POST`
- **Perfil autorizado**: público (não exige token)
- **Headers Requeridos**: `Content-Type: application/json`
- **Payload de Entrada (JSON)**:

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

Regras: nome de 3 a 120 caracteres; parentesco de 3 a 40 caracteres; CPF válido e único por conta; telefone com 10 ou 11 dígitos (DDD + número); e-mail válido e único; senha com ao menos 6 caracteres. CPF e telefone são aceitos com ou sem máscara e gravados normalizados; o e-mail é normalizado para minúsculas; a senha é gravada somente com hash BCrypt.

- **Payload de Resposta de Sucesso (`201 Created`)**:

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

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | Nome, parentesco, telefone, e-mail ou senha fora das regras |
| `400` | `CPF_INVALIDO` | CPF sem 11 dígitos ou com dígito verificador inválido |
| `409` | `EMAIL_JA_CADASTRADO` | Já existe uma conta com o e-mail informado |
| `409` | `CPF_JA_CADASTRADO` | Já existe uma conta com o CPF informado |

---

#### Endpoint: `/api/v1/auth/responsavel/login` (Login do responsável - RF-102)

- **Verbo**: `POST`
- **Perfil autorizado**: público (não exige token)
- **Headers Requeridos**: `Content-Type: application/json`
- **Payload de Entrada (JSON)**:

```json
{
  "email": "ana@email.com",
  "senha": "123456"
}
```

- **Payload de Resposta de Sucesso (`200 OK`)**:

```json
{
  "token": "jwt-token",
  "tipoUsuario": "responsavel",
  "expiraEm": "2026-10-09T15:00:00Z"
}
```

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | E-mail ou senha ausentes |
| `401` | `CREDENCIAIS_INVALIDAS` | E-mail ou senha incorretos (o mesmo código vale para e-mail inexistente, para não revelar se a conta existe) |

---

#### Endpoint: `/api/v1/crianca/cadastro` (Cadastro da criança - RF-102)

- **Verbo**: `POST`
- **Perfil autorizado**: responsável autenticado (token JWT de `responsavel`; token de profissional recebe `403 Forbidden`)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada (JSON)**: o vínculo não é enviado no corpo; a API grava o id do responsável autenticado (claim `sub` do JWT), conforme o RNF-204.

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

- **Payload de Resposta de Sucesso (`201 Created`)**:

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

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | Nome, data de nascimento, sexo ou alergia fora das regras |
| `400` | `CPF_INVALIDO` | CPF sem 11 dígitos ou com dígito verificador inválido |
| `401` | — | Token ausente, vencido ou inválido |
| `403` | — | Token válido de profissional (apenas responsável pode cadastrar) |
| `409` | `CRIANCA_JA_CADASTRADA` | Já existe uma criança cadastrada com o CPF informado |

Com a criança vinculada, os endpoints de leitura já existentes (histórico de vacinação e de crescimento) passam a atender o responsável autenticado.

---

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

- **Autenticação:** exige `Authorization: Bearer <token_jwt>`. Sem token, ou com token vencido ou inválido, a resposta é `401 Unauthorized` com o cabeçalho `WWW-Authenticate: Bearer` e corpo `{ "errorCode": "...", "message": "..." }`, com `errorCode` igual a `TOKEN_AUSENTE`, `TOKEN_INVALIDO` ou `TOKEN_EXPIRADO`.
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
| `401` | `TOKEN_AUSENTE` | Requisição sem o cabeçalho `Authorization` |
| `401` | `TOKEN_INVALIDO` | Token com assinatura, emissor ou audiência inválidos, ou sem a identificação do usuário |
| `401` | `TOKEN_EXPIRADO` | Token vencido |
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

#### Endpoint: `/api/v1/crianca/{criancaId}` (Identificação da Criança - RF-111)

- **Verbo**: `GET`
- **Perfil autorizado**: o mesmo do histórico de vacinação: responsável vinculado à criança; profissional de saúde somente com autorização de acesso aprovada e dentro do prazo (RF-111). Antes da liberação, o profissional vê apenas o que a busca por CPF devolve (nome, nascimento e responsáveis).
- **Uso**: cartão com o nome da criança na tela de dados de saúde do painel web.
- **Parâmetro de Rota**: `criancaId` (identificador da criança)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada**: não possui.
- **Payload de Resposta de Sucesso (`200 OK`)**: enviada com `Cache-Control: no-store`. `alergia` vem `null` quando não há alergia registrada; `cpf` vem só com dígitos.

```json
{
  "id": "criancaId",
  "nomeCompleto": "Helena Carvalho",
  "cpf": "12345678909",
  "dataNascimento": "2024-05-10",
  "sexo": "feminino",
  "alergia": "Lactose",
  "responsaveis": [{ "nome": "Ana Carvalho" }]
}
```

- **Respostas de erro**: as mesmas do histórico de vacinação (`401` `TOKEN_*`, `403` `ACESSO_NEGADO` / `AUTORIZACAO_NAO_CONCEDIDA` / `AUTORIZACAO_EXPIRADA`, `404` `CRIANCA_NAO_ENCONTRADA`).

#### Endpoint: `/api/v1/crianca/{criancaId}/crescimento` (Histórico de Crescimento - RF-108)
- **Verbo**: `GET`
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Parâmetro de rota**: `criancaId` (identificador da criança)
- **Regras de acesso**: o responsável precisa estar vinculado à criança; o profissional precisa ter autorização de acesso aprovada e dentro do prazo.
- **Payload de Resposta de Sucesso (`200 OK`)**: lista ordenada da consulta mais recente para a mais antiga. `imc` é calculado pela API (peso em kg / altura em m ao quadrado) e vem nulo se faltar peso ou altura; `idadeMeses` é a idade da criança na data da consulta.
```json
  [
    {
      "id": "650000000000000000000102",
      "dataConsulta": "2026-03-10",
      "idadeMeses": 12,
      "peso": 9.1,
      "altura": 73,
      "perimetroCefalico": 45,
      "imc": 17.1
    }
  ]
```
- **Comportamento em caso de Erro**:
  - `400 Bad Request`: `{ "errorCode": "ID_INVALIDO", ... }` (identificador mal formado)
  - `401 Unauthorized`: token ausente ou inválido
  - `403 Forbidden`: `ACESSO_NEGADO` (responsável não vinculado), `AUTORIZACAO_NAO_CONCEDIDA` ou `AUTORIZACAO_EXPIRADA` (profissional)
  - `404 Not Found`: `{ "errorCode": "CRIANCA_NAO_ENCONTRADA", ... }`

#### Endpoint: `/api/v1/crianca/{criancaId}/crescimento` (Registro de Crescimento - RF-107)
- **Verbo**: `POST`
- **Perfil autorizado**: profissional de saúde com autorização de acesso aprovada e dentro do prazo (RF-111). O responsável não registra medidas.
- **Parâmetro de Rota**: `criancaId` (identificador da criança)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>` e `Content-Type: application/json`
- **Payload de Entrada (JSON)**:
```json
{
  "dataConsulta": "2026-09-02",
  "peso": 12.4,
  "altura": 87.5,
  "perimetroCefalico": 47.4
}
```
Regras: todos os campos são obrigatórios; peso entre 0,3 e 200 kg; altura entre 20 e 220 cm; perímetro cefálico entre 15 e 70 cm; a data da consulta não pode ser futura nem anterior ao nascimento da criança. O profissional é obtido do JWT, nunca do corpo da requisição.

- **Payload de Resposta de Sucesso (`201 Created`)**: o registro gravado, no mesmo formato do histórico (`idadeMeses` e `imc` calculados pela API).
```json
{
  "id": "crescimentoId",
  "dataConsulta": "2026-09-02",
  "idadeMeses": 27,
  "peso": 12.4,
  "altura": 87.5,
  "perimetroCefalico": 47.4,
  "imc": 16.2
}
```

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | Data da consulta futura ou anterior ao nascimento da criança |
| `400` | — | Campo ausente ou fora dos limites (resposta padrão de validação, com os campos inválidos) |
| `401` | `TOKEN_AUSENTE` / `TOKEN_INVALIDO` / `TOKEN_EXPIRADO` | Token ausente, inválido ou vencido |
| `403` | — | Token de responsável (somente o profissional registra) |
| `403` | `ACESSO_NEGADO` / `AUTORIZACAO_NAO_CONCEDIDA` / `AUTORIZACAO_EXPIRADA` | Profissional sem autorização válida para a criança |
| `404` | `CRIANCA_NAO_ENCONTRADA` | Criança inexistente ou identificador em formato inválido |


#### Endpoint: `/api/v1/crianca/{criancaId}/historico` (Histórico de consultas - RF-119)

- **Método:** `GET` · **Perfil:** `responsavel` vinculado ou `profissional` com autorização aprovada.
- **Agrupamento:** a consulta é montada pelo `HistoricoConsultasService`, juntando vacinas, crescimento, marcos e anexos do profissional por **data + profissional + CNES**, da mais recente para a mais antiga.
- **Origem gravada nos registros:** ao registrar vacina, crescimento, marco ou anexo, o profissional grava no subdocumento `autorizacaoId`, `profissionalNome`, `cnes` e `estabelecimento`, copiados da autorização de acesso aprovada em vigor (`OrigemDaConsulta`). Registros antigos, sem esses campos, usam a aprovação do profissional mais próxima da data.
- **Horário:** `liberadoEm` é a `dataResposta` (UTC) da aprovação do profissional no dia da consulta (horário de Brasília), ou `null`.
- **Resposta e códigos:** ver Endpoint 16 em [contexto.md](contexto.md).

#### Endpoints: `/api/v1/auth/responsavel/recuperar-senha/solicitar` e `/confirmar` (Recuperação de senha do responsável - RF-118)

O responsável que esqueceu a senha a redefine pela tela de login do app, em dois passos. A posse do e-mail é comprovada por um **código de 6 dígitos**: saber o e-mail de alguém não basta para trocar a senha dessa pessoa.

> A versão anterior (`POST /api/v1/auth/responsavel/recuperar-senha` com `email` e `novaSenha`) trocava a senha só com o e-mail, sem verificação, e respondia `404` para e-mails sem conta. Ela foi **removida**.

**Passo 1 — `POST /api/v1/auth/responsavel/recuperar-senha/solicitar`**

- **Headers Requeridos**: `Content-Type: application/json`
- **Payload de entrada (JSON)**:

```json
{
  "email": "responsavel@email.com"
}
```

- **Resposta (`202 Accepted`)**, sem corpo, **exista ou não a conta**. Assim a API não revela quais e-mails estão cadastrados (o app diz "se o e-mail estiver cadastrado, você receberá um código").
- Se a conta existir, a API gera um código aleatório de 6 dígitos (`RandomNumberGenerator`), grava **apenas o hash BCrypt** do código na coleção `codigosRecuperacaoSenha` (um documento por responsável, com `_id` = id do usuário) e envia o código por e-mail (`IEmailService`/MailKit, configuração `Smtp`).
- O código vale **15 minutos**. Um novo pedido substitui o código anterior. Pedidos repetidos em menos de **60 segundos** não geram outro e-mail, o que evita bombardear a caixa de entrada.
- Um índice TTL em `expiraEm` faz o MongoDB apagar os códigos vencidos.
- **Desenvolvimento sem SMTP**: quando o e-mail não é enviado e o ambiente é `Development`, o código aparece no log da API (`[DEV] ... Codigo de recuperacao de senha`). Em produção, nunca.

**Passo 2 — `POST /api/v1/auth/responsavel/recuperar-senha/confirmar`**

- **Headers Requeridos**: `Content-Type: application/json`
- **Payload de entrada (JSON)**:

```json
{
  "email": "responsavel@email.com",
  "codigo": "482913",
  "novaSenha": "novaSenha123"
}
```

- **Resposta (`204 No Content`)**: senha alterada (hash BCrypt). O código é apagado (uso único).
- Cada confirmação consome uma tentativa de forma atômica (`FindOneAndUpdate`), antes de comparar o código. Depois de **5 tentativas**, nem o código certo vale e é preciso pedir outro.

**Erros dos dois passos**

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | E-mail inválido. No passo 2, também código sem 6 dígitos ou nova senha com menos de 6 caracteres |
| `400` | `CODIGO_INVALIDO` | (passo 2) Código errado, expirado, já usado, sem tentativas restantes, nenhum código pedido ou e-mail sem conta. É um único código de erro para não revelar qual condição falhou |
| `429` | `LIMITE_DE_TENTATIVAS_EXCEDIDO` | Mais de 10 requisições por minuto do mesmo IP, somando os dois passos (política `recuperacao-senha-por-ip`, cabeçalho `Retry-After`) |

- **Onde está no código**: `Controllers/AuthResponsavelController.cs`, `Services/RecuperacaoSenhaResponsavelService.cs`, `Repositories/CodigoRecuperacaoSenhaRepository.cs`, `Models/CodigoRecuperacaoSenha.cs`, `Services/SmtpEmailService.cs` e `Configuration/LimiteDeBusca.cs` (limite por IP).

#### Endpoint: `PUT /api/v1/responsavel/perfil/senha` (Troca de senha do responsável autenticado - RF-118)

Usado pelo botão **Alterar senha** da tela de perfil. Exige o token e a **senha atual**.

- **Headers Requeridos**: `Authorization: Bearer <token_jwt>` e `Content-Type: application/json`
- **Payload de entrada (JSON)**:

```json
{
  "senhaAtual": "123456",
  "novaSenha": "novaSenha123"
}
```

- **Resposta (`204 No Content`)**: senha alterada.

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | Senha atual ausente ou nova senha com menos de 6 caracteres |
| `400` | `SENHA_ATUAL_INCORRETA` | A senha atual não confere |
| `401` | `TOKEN_AUSENTE` / `TOKEN_INVALIDO` / `TOKEN_EXPIRADO` | Sem token, token inválido ou vencido |
| `403` | `ACESSO_NEGADO` | Token de profissional |
| `404` | `RESPONSAVEL_NAO_ENCONTRADO` | A conta do token não existe mais |

- **Onde está no código**: `Controllers/ResponsavelController.cs` (`AlterarSenha`) e `Services/PerfilResponsavelService.cs` (`AlterarSenhaAsync`).

#### Endpoint: `/api/v1/responsavel/perfil` (Perfil do responsável - RF-117)

O responsável consulta e edita os dados do próprio perfil. A rota **não tem id**: o responsável é identificado pelo token (claim `sub`), então ninguém consegue consultar ou alterar o perfil de outra pessoa. Pelo aplicativo são editáveis o **nome**, o **e-mail** e o **telefone**; CPF e parentesco voltam apenas para leitura.

- **Verbos**: `GET` (consulta) e `PUT` (edição)
- **Perfil autorizado**: responsável
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>` e, no `PUT`, `Content-Type: application/json`
- **Payload de entrada do `PUT` (JSON)**:

```json
{
  "nomeCompleto": "Maria Souza",
  "email": "maria.souza@email.com",
  "telefone": "(31) 98888-7777"
}
```

Os três campos são obrigatórios. O nome passa por `trim` e precisa ter de 3 a 120 caracteres; o e-mail é normalizado (minúsculas, sem espaços) e o telefone é aceito com ou sem máscara e gravado só com os dígitos (10 ou 11, com DDD) — as mesmas regras do cadastro (RF-102). O e-mail é o login do responsável: ele não pode pertencer a outra conta, mas manter o próprio e-mail é permitido. CPF, parentesco e senha não são alterados.

- **Payload de Resposta de Sucesso (`200 OK`)** — igual no `GET` e no `PUT` (já com os dados salvos). A senha nunca é devolvida.

```json
{
  "id": "650000000000000000000001",
  "nomeCompleto": "Maria Souza",
  "cpf": "22334455628",
  "parentesco": "Mãe",
  "email": "maria.souza@email.com",
  "telefone": "31988887777",
  "criadoEm": "2026-11-01T10:00:00Z"
}
```

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | (`PUT`) Nome ausente, com menos de 3 ou mais de 120 caracteres, e-mail inválido ou telefone sem 10/11 dígitos |
| `401` | `TOKEN_AUSENTE` / `TOKEN_INVALIDO` / `TOKEN_EXPIRADO` | Sem token, token inválido ou vencido |
| `403` | `ACESSO_NEGADO` | Token de profissional (perfil sem permissão para a rota) |
| `404` | `RESPONSAVEL_NAO_ENCONTRADO` | A conta do token não existe mais |
| `409` | `EMAIL_JA_CADASTRADO` | (`PUT`) O e-mail informado já pertence a outra conta |

- **Onde está no código**: `Controllers/ResponsavelController.cs`, `Services/PerfilResponsavelService.cs`, `DTOs/PerfilResponsavelResponse.cs` e `DTOs/AtualizarPerfilResponsavelRequest.cs`. A gravação usa `IUsuarioService.AtualizarPerfilAsync`, que altera só `nomeCompleto`, `email` e `telefone` no documento do usuário.
- **Nome atualizado sem novo login**: o token guarda o nome da época do login (claim `nome`), mas o `GET /api/v1/responsavel/home` busca o nome no banco (`NotificacaoService.ObterHomeAsync`). Assim, depois do `PUT`, a home já devolve o nome novo com o mesmo token. A claim só é usada se a conta não for encontrada.
- **Um e-mail por login (índice único no MongoDB)**: além da verificação feita pelos serviços, a coleção `usuarios` tem o índice único `ux_usuarios_email_responsavel` em `email`, restrito a `tipoUsuario = "responsavel"` (`Data/IndicesMongo.cs`). Ele é criado no startup da API (`IndicesMongoInicializador`, operação idempotente) e cobre o caso de duas requisições simultâneas passarem pela verificação: o MongoDB recusa a segunda gravação e a API responde `409 EMAIL_JA_CADASTRADO`, tanto no cadastro quanto na edição do perfil. Se o banco já tiver e-mails repetidos, o índice não é criado, a API registra no log quais são e continua no ar; basta corrigir as contas e reiniciar. A criação pode ser desligada com `MongoDb:CriarIndicesNoStartup = false` (usado nos testes).

#### Endpoint: `/api/v1/crianca/{criancaId}/anexos` (Anexos e documentos da criança - RF-112)
O endpoint permite consultar, adicionar, atualizar e remover anexos vinculados a uma criança.
- **Verbo**: `GET`, `POST`, `PATCH` e `DELETE`
- **Perfil autorizado**: responsável vinculado à criança; profissional de saúde somente com autorização de acesso aprovada e dentro do prazo
- **Parâmetro de Rota**: `criancaId` (identificador da criança)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt> e Content-Type: application/json nas operações com corpo.`
  
**1. Listar anexos — GET `/api/v1/crianca/{criancaId}/anexos`**
- **Payload de Entrada**: não possui.
- **Resposta de Sucesso (200 OK)**: lista de anexos vinculados à criança.
```json
 {
    "id": "anexoId",
    "nomeArquivo": "carteira_vacinacao.pdf",
    "descricaoAnexo": "Carteira de vacinação",
    "enviadoPor": "usuarioId",
    "dataUpload": "2026-10-09T14:00:00Z"
  }
```
2. Adicionar anexo — POST /api/v1/crianca/{criancaId}/anexos
- **Payload de Entrada (JSON)**:
 ```json
{
  "nomeArquivo": "carteira_vacinacao.pdf",
  "descricaoAnexo": "Carteira de vacinação"
}
```
- **Payload de Resposta de Sucesso (`200 OK`)**: criação do anexo, com os dados registrados.

**3. Atualizar anexo — PATCH `/api/v1/crianca/{criancaId}/anexos/{anexoId}`**

- **Parâmetro de Rota**: criancaId e anexoId.
- **Payload de Entrada**: dados do anexo a atualizar, conforme o DTO utilizado pelo endpoint.
- **Payload de Resposta de Sucesso (`200 OK`)**: confirmação da atualização do anexo.

**4. Remover anexo — DELETE `/api/v1/crianca/{criancaId}/anexos/{anexoId}`**

- **Parâmetro de Rota**: criancaId e anexoId.
- **Payload de Entrada**: não possui.
- **Resposta de Sucesso**: confirmação da remoção do anexo.
- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `ID_INVALIDO ` | Identificador inválido, conforme a validação do endpoint |
| `401` | — | Token ausente, inválido ou expirado |
| `403` | `ACESSO_NEGADO` | Usuário autenticado sem autorização para acessar a criança |
| `404` | `CRIanca_NAO_ENCONTRADA` | Criança não encontrada |
| `404` | `ANEXO_NAO_ENCONTRADO` | Anexo não encontrado para a criança informada |

#### Endpoint: `/api/v1/crianca/{criancaId}/marcos-desenvolvimento` (Marcos do desenvolvimento - RF-109)

O endpoint permite consultar, registrar, atualizar e excluir avaliações dos marcos do desenvolvimento neuropsicomotor de uma criança.

- **Verbo**: `GET`, `POST`, `PATCH` e `DELETE`
- **Perfil autorizado**: responsável vinculado à criança; profissional de saúde somente com autorização de acesso aprovada e dentro do prazo.
- **Parâmetro de Rota**: `criancaId` (identificador da criança)
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>` e `Content-Type: application/json` nas operações com corpo.

**1. Listar avaliações — GET `/api/v1/crianca/{criancaId}/marcos-desenvolvimento`**

- **Payload de Entrada**: não possui.
- **Payload de Resposta de Sucesso (`200 OK`)**: lista de avaliações dos marcos do desenvolvimento cadastradas para a criança.

**2. Registrar avaliação — POST `/api/v1/crianca/{criancaId}/marcos-desenvolvimento`**

- **Payload de Entrada (JSON)**: 
  
 ```json
{
  "faixaEtaria": "0 a 6 meses",
  "dataAvaliacao": "2026-10-09",
  "marcosAtingidos": {
    "sorriSocialmente": true,
    "sustentaCabeca": true
  },
  "observacoes": "Desenvolvimento conforme esperado."
}
```
- **Payload de Resposta de Sucesso (`200 OK`)**: confirmação do registro da avaliação.

**3. Atualizar avaliação — PATCH `/api/v1/crianca/{criancaId}/marcos-desenvolvimento/{marcoId}`**

- **Parâmetros de Rota**: `criancaId` e `marcoId` (identificador da avaliação).
- **Payload de Entrada**: dados da avaliação a atualizar, conforme o DTO utilizado pelo endpoint.
- **Payload de Resposta de Sucesso (`200 OK`)**: confirmação da atualização da avaliação.

**4. Excluir avaliação — DELETE `/api/v1/crianca/{criancaId}/marcos-desenvolvimento/{marcoId}`**

- **Parâmetros de Rota**: `criancaId` e `marcoId` (identificador da avaliação).
- **Payload de Entrada**: não possui.
- **Payload de Resposta de Sucesso**: confirmação da exclusão da avaliação.

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | Dados da avaliação inválidos, conforme as validações do endpoint |
| `401` | — | Token ausente, inválido ou expirado |
| `403` | `ACESSO_NEGADO` | Usuário autenticado sem autorização para acessar a criança |
| `404` | `CRIanca_NAO_ENCONTRADA` | Criança não encontrada |
| `404` | `MARCO_NAO_ENCONTRADO` | Avaliação não encontrada para a criança informada |





#### Endpoint: `/api/v1/campanha/alerta`(Criação de alertas personalizados para campanhas de vacinas - RF-110)
- **Verbo**: `POST`
- **Perfil autorizado**: profissional de saúde autenticado (token JWT)
- **Headers Requeridos**: Authorization: Bearer <token_jwt> e Content-Type: application/json

- **Payload de Entrada (JSON)**:

```json

{
  "campanhaVacina": "string",
  "faixaEtariaAlvo": "string",
  "dataEnvio": "2026-10-11T21:08:36.652Z",
  "canal": 0,
  "mensagem": "stringstri"

}

```

- **Payload Resposta de Sucesso (201 Created)**:

```json

  {
  "id": "6acc06d47c7f3c47dba840b8",
  "campanhaVacina": "Vacinação Infantil",
  "faixaEtariaAlvo": "0 a 5",
  "dataEnvio": "2026-10-11T21:57:12.059Z",
  "canal": 0,
  "mensagem": "A Campanha de Vacinação Infantil já começou! Manter as vacinas das nossas crianças em dia é a melhor forma de garantir um crescimento forte e saudável.",
  "status": 1,
  "unidadeSaudeNome": "CENTRO DE SAUDE LAGOA",
  "responsaveisNotificadosCount": 1
}

```

  - **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `DADOS_INVALIDOS` | Campos obrigatórios ausentes ou fora do formato esperado |
| `401` | `TOKEN_AUSENTE / TOKEN_INVALIDO / TOKEN_EXPIRADO` | Token ausente, vencido ou inválido |
| `403` | `ACESSO_NEGADO` | Usuário autenticado sem permissão para disparar alertas de campanha |


#### Convenções dos endpoints do RF-111

- **Autenticação:** todos exigem `Authorization: Bearer <token_jwt>`. Sem token, ou com token vencido ou inválido, a resposta é `401 Unauthorized` com o cabeçalho `WWW-Authenticate: Bearer` e corpo `{ "errorCode": "...", "message": "..." }`, com `errorCode` igual a `TOKEN_AUSENTE`, `TOKEN_INVALIDO` ou `TOKEN_EXPIRADO`.
- **Perfil errado:** quando a rota exige um perfil (`profissional` ou `responsavel`) e o token é do outro, a resposta é `403 Forbidden` com `errorCode` igual a `ACESSO_NEGADO`.
- **Erros de regra de negócio:** corpo `{ "errorCode": "...", "message": "..." }`. As mensagens são enviadas sem acentos.
- **JSON malformado ou corpo ausente:** `400 Bad Request` no formato padrão do ASP.NET (`application/problem+json`).
- **Datas:** `dataNascimento` no formato `AAAA-MM-DD`; os instantes (`dataSolicitacao`, `prazoResposta`, `dataResposta` e `dataExpiracao`) em UTC, no padrão ISO 8601 com `Z` no final. Campo sem valor vem como `null`.
- **Identificadores:** `criancaId`, `autorizacaoId` e `responsavelId` são ObjectIds do MongoDB (24 caracteres hexadecimais). Um id em formato inválido é tratado como inexistente (`404`).
- **Cache:** as respostas trazem `Cache-Control: no-store, no-cache` e `Pragma: no-cache`, para o painel sempre ler a situação atual e os dados do menor não ficarem guardados no navegador ou em proxies.

Exemplo (`401 Unauthorized` - token assinado com outra chave):

```json
{
  "errorCode": "TOKEN_INVALIDO",
  "message": "O token informado e invalido."
}
```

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
| `401` | `TOKEN_AUSENTE` | Requisição sem o cabeçalho `Authorization` |
| `401` | `TOKEN_INVALIDO` | Token com assinatura, emissor ou audiência inválidos, ou sem a identificação do usuário |
| `401` | `TOKEN_EXPIRADO` | Token vencido |
| `403` | `ACESSO_NEGADO` | Token de responsável (perfil sem permissão para a rota) |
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
| `401` | `TOKEN_AUSENTE` | Requisição sem o cabeçalho `Authorization` |
| `401` | `TOKEN_INVALIDO` | Token com assinatura, emissor ou audiência inválidos, ou sem a identificação do usuário |
| `401` | `TOKEN_EXPIRADO` | Token vencido |
| `403` | `ACESSO_NEGADO` | Token de responsável (perfil sem permissão para a rota) |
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
| `401` | `TOKEN_AUSENTE` | Requisição sem o cabeçalho `Authorization` |
| `401` | `TOKEN_INVALIDO` | Token com assinatura, emissor ou audiência inválidos, ou sem a identificação do usuário |
| `401` | `TOKEN_EXPIRADO` | Token vencido |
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
| `401` | `TOKEN_AUSENTE` | Requisição sem o cabeçalho `Authorization` |
| `401` | `TOKEN_INVALIDO` | Token com assinatura, emissor ou audiência inválidos, ou sem a identificação do usuário |
| `401` | `TOKEN_EXPIRADO` | Token vencido |
| `403` | `ACESSO_NEGADO` | Token de profissional (perfil sem permissão para a rota) |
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
| `401` | `TOKEN_AUSENTE` | Requisição sem o cabeçalho `Authorization` |
| `401` | `TOKEN_INVALIDO` | Token com assinatura, emissor ou audiência inválidos, ou sem a identificação do usuário |
| `401` | `TOKEN_EXPIRADO` | Token vencido |
| `403` | `ACESSO_NEGADO` | Token de profissional (perfil sem permissão para a rota) |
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

#### Endpoint: `/api/v1/profissional/autorizacao` (Situação dos Acessos do Profissional - RF-111, Endpoint 15)

- **Verbo**: `GET`
- **Perfil autorizado**: profissional de saúde, identificado pelo token. A rota não tem id, então ninguém lista os pedidos de outro profissional.
- **Parâmetro de Consulta (opcional)**: `status`, com `pendente`, `aprovado`, `negado` ou `expirado` (sem diferenciar maiúsculas). Sem o parâmetro, retorna todas.
- **Headers Requeridos**: `Authorization: Bearer <token_jwt>`
- **Payload de Entrada**: não possui.
- **Uso**: tela inicial do painel web. Enquanto houver pedido `pendente`, o painel consulta este endpoint a cada 5 segundos.
- **Payload de Resposta de Sucesso (`200 OK`)**: um item por criança, com a solicitação mais recente do profissional para ela e o status calculado no momento da consulta, da mais recente para a mais antiga. Sem nenhuma, a lista vem vazia (`[]`).

```json
[
  {
    "id": "autorizacaoId",
    "criancaId": "criancaId",
    "nomeCrianca": "Helena Carvalho",
    "status": "aprovado",
    "dataSolicitacao": "2026-09-28T14:00:00Z",
    "prazoResposta": "2026-09-28T16:00:00Z",
    "dataResposta": "2026-09-28T14:03:10Z",
    "dataExpiracao": "2026-09-28T16:03:10Z"
  }
]
```

Pedidos anteriores da mesma criança continuam gravados para auditoria, mas não aparecem: o painel mostra a situação atual de cada acesso.

- **Respostas de erro**:

| Status | `errorCode` | Quando ocorre |
| :---: | :--- | :--- |
| `400` | `STATUS_INVALIDO` | Valor de `status` fora da lista |
| `401` | `TOKEN_AUSENTE` | Requisição sem o cabeçalho `Authorization` |
| `401` | `TOKEN_INVALIDO` | Token com assinatura, emissor ou audiência inválidos, ou sem a identificação do usuário |
| `401` | `TOKEN_EXPIRADO` | Token vencido |
| `403` | `ACESSO_NEGADO` | Token de responsável (perfil sem permissão para a rota) |

#### Onde está no código

| Arquivo (`src/backend/`) | Responsabilidade |
| :--- | :--- |
| `Controllers/AutorizacaoAcessoController.cs` | Endpoints 10 a 15: perfil exigido em cada rota (`[Authorize(Roles)]`), limite de buscas e `Cache-Control: no-store` |
| `Services/AutorizacaoAcessoService.cs` | Regras da busca, da solicitação, das listagens (do responsável e do profissional) e da resposta; notificação dos responsáveis |
| `Services/AcessoCriancaService.cs` | Regra única de acesso aos dados da criança (Endpoints 3 a 8): o responsável vinculado sempre acessa; o profissional, só com aprovação dentro do prazo. Já usada pela vacinação e pelo crescimento, e pronta para os Endpoints 3, 6 e 8 |
| `Models/AutorizacaoAcesso.cs` | Status calculado na leitura (`StatusEm`): `pendente` e `aprovado` viram `expirado` quando o respectivo prazo passa |
| `Repositories/CriancaRepository.cs` | Gravações atômicas das regras 5 (uma solicitação por vez) e 8 (resposta definitiva); consulta das crianças com pedido do profissional (`$elemMatch` em `autorizacoesAcesso.profissionalId`, Endpoint 15) |
| `Configuration/AutorizacaoSettings.cs` e `Configuration/LimiteDeBusca.cs` | `Autorizacao:DuracaoHoras` (2) e `Autorizacao:LimiteBuscasPorMinuto` (30), validados quando a API sobe |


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
| **Tempo de expiração** | 480 minutos, ou 8 horas (`Jwt:ExpiracaoMinutos` no `appsettings.json` e no `appsettings.Development.json`), para cobrir um turno de trabalho sem novo login; passado esse prazo, é preciso logar novamente. Vale para os dois perfis (profissional e responsável) e é independente dos prazos de 2 horas da autorização de acesso do RF-111 (`Autorizacao:DuracaoHoras`) |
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

A **recuperação de senha do responsável** exige um código de 6 dígitos enviado ao e-mail da conta. O código é guardado só como hash BCrypt, vale 15 minutos, aceita no máximo 5 tentativas e é de uso único. Os endpoints anônimos de recuperação têm limite de 10 requisições por minuto por IP, e o pedido do código responde igual para e-mails com ou sem conta. A troca de senha pelo perfil exige a senha atual.

#### Fluxo de autenticação do profissional (RF-101)

1. O profissional informa o **CNS** e a API consulta o CNES/DATASUS, devolvendo os vínculos ativos (`POST /api/v1/auth/profissional/consulta-cns`).
2. No **primeiro acesso**, ele escolhe a unidade (CNES) e cria uma senha; a API confirma no DATASUS que o CNES é um vínculo ativo antes de criar a conta (`POST /api/v1/auth/profissional/primeiro-acesso`).
3. No **login**, ele informa CNS, unidade e senha; a API valida a senha e consulta o DATASUS novamente (fonte da verdade) para confirmar o vínculo e obter nome e estabelecimento, que entram no token (`POST /api/v1/auth/profissional/login`).

#### Perfis de acesso (RBAC)

O sistema tem dois perfis de usuário: **responsável** (aplicativo móvel) e **profissional de saúde** (painel web). O perfil é gravado no token (`tipoUsuario`/`role`), o que permite restringir cada endpoint ao perfil correto com `[Authorize(Roles = "profissional")]` conforme forem implementados (RNF-204).

---

# 4. Estratégia e Relatório de Testes Automatizados

Os testes automatizados ficam em `src/backend/backend.Tests`. Os testes de service são unitários: o acesso ao MongoDB é substituído por um repositório fake em memória (`CriancaRepositoryFake`).

1. **Ferramenta de Asserção Utilizada**: `xUnit` 2.9.2 (.NET 8)
2. **Método de Execução do Comando de Teste**: 

```
cd src/backend/backend.Tests
dotnet test
```

3. **Cobertura Esperada/Alcançada**: Suíte atual com 124 testes aprovados e 0 falhas.

### Relatório de Testes dos Requisitos RF-101, RF-102 e do Mecanismo JWT (T2.4)

Os 58 casos de teste abaixo cobrem a autenticação por CNES (RF-101), o cadastro/login do responsável e o cadastro da criança (RF-102) e a emissão/validação do token JWT (T2.4). As suítes são unitárias e não dependem de MongoDB nem do DATASUS: os serviços externos e repositórios são substituídos por fakes em memória (`DatasusCnesClientFake`, `ProfissionalServiceFake`, `UsuarioServiceFake`, `CriancaRepositoryFake`).

| Módulo do Sistema | Tipo de Teste (Unitário/Integração) | Cenários Avaliados | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Validação de CNS (RF-101)** | Unitário | `CnsValidatorTests`: CNS válido com e sem máscara; 14 dígitos, prefixo e dígito verificador inválidos | ✔️ Passou |
| **Consulta CNES/DATASUS (RF-101)** | Unitário | `ConsultaProfissionalServiceTests`: mapeamento de profissional, vínculos, papel e situação; CNS inválido sem chamar o DATASUS; profissional inexistente; sem vínculos; DATASUS indisponível | ✔️ Passou |
| **Autenticação do profissional (RF-101)** | Unitário | `AuthServiceTests`: primeiro acesso (sucesso, CNS inválido, senha curta, conta duplicada, CNES não vinculado, DATASUS fora) e login (token com CNS/CNES/nome; credenciais inválidas; CNES não vinculado; DATASUS fora) | ✔️ Passou |
| **Geração e validação do JWT (T2.4)** | Unitário | `TokenServiceTests`: claims `sub`, perfil e extras; expiração configurada; assinatura aceita com o papel disponível para `[Authorize(Roles = ...)]`; token de outra chave rejeitado | ✔️ Passou |
| **Validação de CPF (RF-102)** | Unitário | `CpfValidatorTests`: CPF válido com e sem máscara; dígito verificador, quantidade de dígitos e sequências repetidas inválidas | ✔️ Passou |
| **Cadastro e login do responsável (RF-102)** | Unitário | `AuthResponsavelServiceTests`: sucesso com CPF/telefone normalizados; e-mail e CPF duplicados; CPF inválido; nome, parentesco, telefone, e-mail e senha inválidos; login com token gerado, senha errada e e-mail inexistente | ✔️ Passou |
| **Cadastro da criança (RF-102)** | Unitário | `CriancaServiceTests`: sucesso com vínculo ao responsável do token; sem alergia; CPF duplicado e inválido; nome, data futura, sexo e alergia inválidos | ✔️ Passou |
| **Validação do JWT nos endpoints (T2.4)** | Integração (API em memória) | `VacinacaoEndpointTests`: sem token → 401; token de outra chave → 401; token expirado → 401; token sem `sub`/`tipoUsuario` → 401 | ✔️ Passou |

### Relatório de Testes do Requisito RF-103 (T2.6)

| Módulo do Sistema | Tipo de Teste (Unitário/Integração) | Cenários Avaliados | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Registro de vacinação (RF-103)** | Unitário (repositório fake) | `VacinacaoServiceTests`: acesso negado não grava a vacinação; criança inexistente e ID inválido retornam não encontrada; acesso liberado grava a vacinação na criança e devolve o contrato | ✔️ Passou |

### Relatório de Testes dos Requisitos RF-109, RF112 e RF118 (T2.6)

| Módulo do Sistema | Tipo de Teste (Unitário/Integração) | Cenários Avaliados | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Marcos do desenvolvimento (RF-109)** | Unitário | `MarcoDesenvolvimentoServiceTests`: consulta, registro, atualização e exclusão de avaliações; validação de acesso à criança conforme responsável ou profissional autorizado | ✔️ Passou parcialmente — testes funcionais dependem do fluxo de autorização profissional |
| **Anexos e documentos da criança (RF-112)** | Unitário | `AnexoServiceTests.cs` e `AnexoRepositoryFake.cs`: testes de acesso autorizado, tentativa de acesso sem autorização, listagem e adição de anexos  | ✔️ Passou parcialmente — testes funcionais dependem do fluxo de autorização profissional |
| **Recuperação de senha do responsável (RF-118)** | Unitário (fakes de usuários, códigos, e-mail e relógio) | `RecuperacaoSenhaResponsavelServiceTests` (15 casos): o e-mail leva um código de 6 dígitos e só o hash é gravado, com validade de 15 min; e-mail sem conta responde `Ok` sem enviar nada; e-mail inválido → `DadosInvalidos`; novo pedido em menos de 1 min não reenvia; novo código invalida o anterior; código certo troca a senha e não vale de novo (uso único); código errado, expirado, sem pedido ou de e-mail sem conta → `CodigoInvalido` sem trocar a senha; após 5 tentativas erradas nem o código certo vale; código fora do formato ou senha curta → `DadosInvalidos` | ✔️ Passou |
| **Endpoints da recuperação de senha (RF-118)** | Integração (API em memória) | `RecuperacaoSenhaEndpointTests` (4 casos): fluxo completo `solicitar` (`202`) → código do e-mail → `confirmar` (`204`) troca a senha; e-mail sem conta também recebe `202` e nenhum e-mail sai; código errado → `400 CODIGO_INVALIDO`; o endpoint antigo `POST /recuperar-senha` (troca só com e-mail) responde `404` e não altera a senha | ✔️ Passou |
| **Troca de senha no perfil (RF-118)** | Unitário + integração | `PerfilResponsavelServiceTests`: senha atual correta grava a nova; senha atual errada → `SenhaAtualIncorreta`; dados inválidos e conta inexistente. `PerfilResponsavelEndpointTests`: `PUT /perfil/senha` → `204`, senha atual errada → `400 SENHA_ATUAL_INCORRETA`, sem token → `401` | ✔️ Passou |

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
4. Enquanto isso, o painel acompanha a situação: `GET /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` na tela da criança e `GET /api/v1/profissional/autorizacao` na tela inicial, que lista a situação de todos os pedidos do profissional.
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

O RF-104 (histórico completo de vacinas aplicadas da criança, `GET /api/v1/crianca/{criancaId}/vacinacao`) é coberto por quatro suítes em `src/backend/backend.Tests`, que somam 32 casos: 23 exercitam diretamente a leitura do histórico, 5 validam o JWT na mesma rota (já relatados no T2.4) e 4 pertencem ao registro de vacinação (RF-103, relatados acima). Como a rota entrega dados de saúde de menores (Lei nº 13.709/2018 – LGPD, arts. 11 e 14), a ênfase recai sobre o controle de acesso (RNF-204) e sobre o contrato de resposta.

As suítes não dependem de MongoDB em execução: os services são testados com o repositório em memória `CriancaRepositoryFake`; `MapeamentoMongoTests` serializa e desserializa documentos BSON sem abrir conexão; e `VacinacaoEndpointTests` sobe a API em memória (`ApiFactory`, baseada em `WebApplicationFactory<Program>`), com o repositório substituído pelo fake e os tokens JWT gerados por `TokenDeTeste`. Os testes seguem o padrão Arrange-Act-Assert, com `[Fact]` e `[Theory]` do xUnit nos casos parametrizados.

| Módulo do Sistema | Tipo de Teste (Unitário/Integração) | Cenários Avaliados | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Controle de acesso à criança** | Unitário (repositório fake) | `AcessoCriancaServiceTests` (9 casos): responsável vinculado tem acesso e recebe a criança; responsável não vinculado é negado e a criança não é exposta; criança inexistente retorna não encontrada; IDs fora do formato ObjectId (`abc`, `123`, `650000000000000000000zzz`) retornam não encontrada sem consultar o banco; perfis profissional, desconhecido ou vazio são negados | ✔️ Passou |
| **Listagem do histórico de vacinação** | Unitário (repositório fake) | `VacinacaoServiceTests` (6 casos de listagem): ordem da aplicação mais recente para a mais antiga, com desempate alfabético pelo nome da vacina; cópia dos campos do contrato (`id`, `vacina`, `dataAplicacao`, `lote`, `dose`, `profissional`); registro sem nome do profissional traz `profissional.id` e `nome` nulo; vacina sem profissional registrado traz `profissional` nulo; criança sem vacinas retorna lista vazia e não erro; acesso negado não devolve nenhuma vacinação | ✔️ Passou |
| **Mapeamento MongoDB das vacinações** | Unitário (serialização BSON, sem conexão com o banco) | `MapeamentoMongoTests` (3 casos): gravação no formato do schema documentado (`_id`, `responsaveis` e `profissionalId` como ObjectId; `dataAplicacao` como data UTC à meia-noite; ordem dos campos do subdocumento); `profissionalNome` nulo não é gravado; documento do banco é lido como `Crianca` (datas como `DateOnly`, ids como texto, vacinação sem nome do profissional e `crescimento` vazio quando ausente) | ✔️ Passou |
| **Endpoint de histórico de vacinação** | Integração (API em memória) | `VacinacaoEndpointTests` (5 casos do RF-104): responsável vinculado recebe `200` com o contrato (lista ordenada; `id` com 24 caracteres, `vacina`, `dataAplicacao` em `AAAA-MM-DD`, `dose`, `lote` e `profissional` com `id` e `nome`); criança sem vacinas recebe `200` com `[]`; responsável não vinculado recebe `403` com `ACESSO_NEGADO`; criança inexistente recebe `404` com `CRIANCA_NAO_ENCONTRADA`; ID inválido recebe `404` e não `500` | ✔️ Passou |

### Relatório de Testes do Requisito RF-110

O RF-110 (criação de alertas personalizados para campanhas de vacinas, `POST /api/v1/campanha/alerta)` é coberto por testes unitários e de integração em src/backend/backend.Tests. Os testes validam o envio de alertas direcionadas aos responsáveis.

| Módulo do Sistema | Tipo de Teste (Unitário/Integração) | Cenários Avaliados | Status da Suíte |
| :--- | :--- | :--- | :---: |
|**Persistência e Estrutura do Alerta (RF-110)**| Unitário (repositório fake)| CampanhaServiceTests: garantia de persistência no repositório (CriarAlerta_DevePersistirAlertaNoRepositorio), preenchimento exato dos campos da requisição (CriadoPor, UnidadeSaudeId, UnidadeSaudeNome, CampanhaVacina, Mensagem, Canal, FaixaEtariaAlvo) e retorno correto do DTO de resposta.| ✔️ Passou |
|**Gerenciamento de Status (RF-110)**| Unitário (repositório fake)| CampanhaServiceTests: validação do status inicial e atualização correta para Enviado ao finalizar o fluxo de criação do alerta. | ✔️ Passou |
|**Canais de Notificação (Push, Email e Todos) (RF-110)**| Unitário (repositório fake)| CampanhaServiceTests: canal Push gera notificações individuais por responsável vinculado; múltiplos responsáveis em uma criança geram múltiplas notificações; repetição de responsável em crianças distintas é contabilizada de forma única; canal Email processa sem persistir no repositório de notificações; canal Todos combina as regras. | ✔️ Passou |
|**Filtro por Faixa Etária Alvo (RF-110)**| Unitário (repositório fake)| CampanhaServiceTests: faixa etária vazia ou inválida notifica todas as crianças; faixa definida restringe estritamente às crianças do intervalo correspondente; validação de limites exatos (idade mínima incluída, idade máxima excluída) e tratamento quando nenhuma criança se enquadra na faixa. | ✔️ Passou |

### Relatório de Testes do Requisito RF-117

O RF-117 (consulta e edição do perfil do responsável, `GET`/`PUT /api/v1/responsavel/perfil`) tem 38 casos em `src/backend/backend.Tests`, sem MongoDB: as contas ficam no `UsuarioServiceFake` (os testes de integração usam a `ApiFactory` com esse fake no lugar do `IUsuarioService`).

| Módulo do Sistema | Tipo de Teste (Unitário/Integração) | Cenários Avaliados | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Consulta e edição do perfil (RF-117)** | Unitário (serviço fake) | `PerfilResponsavelServiceTests` (24 casos): consulta devolve os dados do próprio responsável; conta inexistente ou de profissional retorna não encontrada; edição salva nome e e-mail normalizados (trim e minúsculas) e o telefone só com dígitos (celular e fixo, com máscara); CPF, parentesco e senha não mudam; manter o próprio e-mail é permitido; e-mail de outra conta retorna `EmailJaCadastrado` sem alterar nada; gravação recusada pelo índice único (corrida entre requisições) também retorna `EmailJaCadastrado`; nome vazio, curto ou acima de 120 caracteres, e-mails inválidos e telefones ausentes ou sem 10/11 dígitos retornam `DadosInvalidos` | ✔️ Passou |
| **Endpoint do perfil (RF-117)** | Integração (API em memória) | `PerfilResponsavelEndpointTests` (12 casos): a home (`GET /api/v1/responsavel/home`) mostra o nome editado com o mesmo token, sem novo login; e-mail gravado por outra requisição ao mesmo tempo → `409 EMAIL_JA_CADASTRADO`; `GET` devolve o perfil do token sem `senhaHash`; sem token → `401 TOKEN_AUSENTE`; token de profissional → `403 ACESSO_NEGADO`; conta removida → `404`; `PUT` atualiza nome, e-mail e telefone e o `GET` seguinte reflete a mudança; o `PUT` altera só a conta do token; e-mail de outra conta → `409 EMAIL_JA_CADASTRADO`; dados inválidos e telefone inválido → `400 DADOS_INVALIDOS`; `PUT` sem token → `401` | ✔️ Passou |
| **E-mail único no MongoDB (RF-117)** | Unitário | `MapeamentoMongoTests`: o índice `ux_usuarios_email_responsavel` é único, em `email` e restrito a `tipoUsuario = "responsavel"`; `AuthResponsavelServiceTests`: cadastro recusado pelo índice (corrida) retorna `EmailJaCadastrado` sem criar conta. Conferido também num MongoDB local: o índice é criado no startup e barra inserção e edição diretas com e-mail repetido | ✔️ Passou |

---

# 5. Instruções de Implantação e DevOps

*(Esta seção atende diretamente à rubrica **H35c**)*

Abaixo detalhe como a aplicação backend é empacotada de forma portável e como seria o processo ideal de implantação/hospedagem em nuvem (proposta teórica). **Nota:** Não há cobrança de deploy prático em nuvem nesta disciplina; a avaliação consiste na demonstração teórica da arquitetura física proposta e nas automações de build/testes locais.

## 5.1. Conteinerização de Serviços

A API do ImuniKids é empacotada em uma imagem Docker para rodar de forma idêntica em qualquer máquina (desenvolvimento, testes e, futuramente, nuvem), evitando o problema de "funciona na minha máquina". O `docker-compose.yml` sobe a API e o banco MongoDB juntos, de forma autocontida, com um único comando.

**Dockerfile do backend (build em múltiplos estágios):**
- *Estágio de build:* usa a imagem `mcr.microsoft.com/dotnet/sdk:8.0`. Copia primeiro só o `backend.csproj` e executa `dotnet restore`, para o Docker reaproveitar o cache das dependências quando apenas o código muda; o cache de pacotes NuGet também é mantido entre builds (recurso do BuildKit). Depois copia o restante e executa `dotnet publish -c Release`, sem refazer o restore.
- *Estágio final:* usa a imagem leve `mcr.microsoft.com/dotnet/aspnet:8.0`, que contém só o runtime, e recebe apenas o resultado publicado. A imagem final fica menor e não carrega o SDK nem o código-fonte. A aplicação roda com um usuário sem privilégios de administrador (`app`), o que reduz o impacto caso o contêiner seja comprometido. Expõe a porta `8080` e inicia com `dotnet backend.dll`.

**Docker Compose (dois serviços na mesma rede):**
- `mongo`: imagem oficial `mongo:7`. O usuário e a senha de administrador vêm das variáveis `MONGO_ROOT_USERNAME` e `MONGO_ROOT_PASSWORD`, com valores padrão de desenvolvimento. A porta `27017` é exposta apenas no endereço local (`127.0.0.1`), para ferramentas como Compass e mongosh, e não fica acessível a outras máquinas da rede. O volume nomeado `mongo_data`, montado em `/data/db`, mantém os dados quando o contêiner é recriado. Um `healthcheck` verifica a cada 10 segundos se o banco responde a um `ping`.
- `api`: construída a partir do Dockerfile do backend (`./src/backend`). Usa `depends_on` com `condition: service_healthy`, ou seja, só inicia depois que o Mongo estiver saudável, evitando falhas de conexão na subida. Publica a porta `5050` do computador na `8080` do contêiner.
- **Comunicação em rede:** o Docker Compose cria uma rede interna em que os contêineres se enxergam pelo nome do serviço. Por isso a API conecta ao banco usando `mongo` como host (`mongodb://...@mongo:27017/imunikids?authSource=admin`), e não `localhost`.
- **Configuração e segredos:** a connection string e a chave do JWT chegam à API por variáveis de ambiente (`MongoDb__ConnectionString` e `Jwt__SecretKey`), formato que o ASP.NET Core usa para sobrescrever o `appsettings.json`. A chave JWT vem do arquivo `.env`, que não é versionado (o modelo está em `.env.example`), e o compose se recusa a iniciar se ela não estiver definida.
- **Observação:** as credenciais padrão do Mongo (`admin`/`admin123`) valem só para o ambiente local e podem ser trocadas pelo `.env`. Em produção o banco seria um cluster gerenciado e as credenciais ficariam em secrets (ver seção 5.2).

**Como executar localmente:**

```bash
cp .env.example .env          # preencha JWT_SECRET_KEY (ex.: openssl rand -hex 32)
docker compose up -d --build
```

A API fica em `http://localhost:5050`, e o Swagger em `http://localhost:5050/swagger` (habilitado porque o compose define `ASPNETCORE_ENVIRONMENT=Development`). Para parar: `docker compose down` (os dados continuam no volume).

- **Caminho do Dockerfile do Backend**: [src/backend/Dockerfile](src/backend/Dockerfile)
- **Caminho do Docker Compose**: [docker-compose.yml](docker-compose.yml)


---

## 5.2. Proposta de Infraestrutura de Deploy e Ambiente em Produção

O ecossistema do ImuniKids foi arquitetado considerando alta disponibilidade, escalabilidade horizontal e separação estrita de ambientes (Desenvolvimento, Homologação e Produção). A infraestrutura combina automação de ponta a ponta via CI/CD com serviços gerenciados em nuvem.

- **Modelo de CI/CD Planejado**: A esteira de integração e entrega contínua é estruturada utilizando GitHub Actions. A cada abertura de Pull Request ou Push para a branch principal (main/master), o pipeline executa automaticamente etapas de restauração de pacotes, build da solução em .NET 8 e execução integral da suíte de testes unitários e de integração (dotnet test), impedindo que códigos com falhas ou regressões sejam mesclados. Após a aprovação e merge, o pipeline realiza o empacotamento da aplicação (via Docker ou build nativo) e o deploy automatizado para o ambiente de produção.
- **Arquitetura Física Proposta**: 
Hospedagem da API: A API backend responde em um ambiente conteinerizado (Docker) orquestrado em provedores de nuvem modernos e flexíveis (como Render, Fly.io ou AWS ECS), garantindo escalabilidade automática conforme a demanda de acessos dos responsáveis e profissionais de saúde.
Banco de Dados: O armazenamento persistente (MongoDB) é gerido através de um cluster gerenciado em nuvem (ex: MongoDB Atlas), oferecendo replicação automática, backups diários automatizados e criptografia em repouso e trânsito.
Gerenciamento de Segredos: Dados sensíveis, como Connection Strings do banco de dados, chaves de criptografia do token JWT e credenciais de serviços externos (Integração DATASUS), são injetados de forma segura por meio de Environment Variables (Variáveis de Ambiente) e Secrets nativos do provedor de hospedagem e do GitHub Actions, nunca ficando expostos no código-fonte.

---

# 6. Referências Acadêmicas e de Engenharia

[Registre as referências que deram suporte técnico para a modelagem lógica, banco de dados ou metodologias de automação do backend das APIs.]

1. **DATE, C. J**. *Introdução a Sistemas de Bancos de Dados*. Rio de Janeiro: Elsevier, 2004.
2. **RICHARDSON, Leonard; RUBY, Sam**. *RESTful Web Services*. O'Reilly Media, 2007.
3. [Adicione referências de documentação oficial, SGBDs ou bibliotecas utilizadas].

