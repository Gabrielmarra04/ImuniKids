|# 🏗️ Etapa 1: Contexto e Planejamento da Solução Distribuída

Este documento serve como diretriz mestre e repositório de evidências para a **Etapa 1: Contexto e Planejamento da Solução**. Ele foi estruturado de forma a facilitar o acompanhamento e auto-gestão das atividades pelos alunos.

---

## 🎯 Rubricas de Avaliação desta Etapa

Ao final desta Etapa, cada aluno será avaliado individualmente nestas 5 competências:

1. **H26a-ADS-CST: Definir o problema de forma clara e objetiva, apresentando os objetivos, a justificativa e a motivação da escolha**: Definir o problema de forma clara e objetiva, apresentando os objetivos, a justificativa e a motivação da escolha (Medido na seção [Catálogo de Serviços Web](#-catalogo-de-servicos-web)).
2. **H26b-ADS-CST - Identificar os perfis de usuários, investigar suas necessidades e elaborar Personas.**: Identificar os perfis de usuários, investigar suas necessidades e elaborar Personas. (Medido na seção [Arquitetura da Solução](#-arquitetura-da-solucao)).
3. **H26c-ADS-CST - Definir os requisitos funcionais e não funcionais do projeto de acordo com o contexto levantado**: Definir os requisitos funcionais e não funcionais do projeto de acordo com o contexto levantado (Medido na seção [Especificação de Contratos de APIs](#-especificacao-de-contratos-de-apis)).
4. **H24a-ADS-CST - Definir e documentar a arquitetura da aplicação distribuída**: Definir e documentar a arquitetura da aplicação distribuída (Medido na seção [Projeto do Frontend Web](#-projeto-do-frontend-web)).

---

## 📅 Cronograma do Semestre (Semana → Período)

Esta tabela é a referência única de planejamento semanal do projeto, usada por todas as Etapas. Ela usa **número relativo de semana** (Semana 1, Semana 2...), não datas fixas, para que o template continue válido em qualquer semestre — cada turma ancora a "Semana 1" na semana real de início da disciplina.

| Semana | Etapa | Atividade Prevista                                                           |
| :----: | :---: | :--------------------------------------------------------------------------- |
|   1    |   1   | Apresentação do Projeto                                                      |
|   2    |   1   | Definição dos Temas e Organização dos Grupos                                 |
|   3    |   1   | Especificações do Projeto                                                    |
|   4    |   1   | Arquitetura da Solução                                                       |
|   5    |   2   | Desenvolvimento de Funcionalidades - API (inclui apresentação da Etapa 1)    |
|   6    |   2   | Desenvolvimento de Funcionalidades - API                                     |
|   7    |   2   | Desenvolvimento de Funcionalidades - API                                     |
|   8    |   2   | Desenvolvimento de Funcionalidades - API                                     |
|   9    |   2   | Testes - API                                                                 |
|   10   |   3   | Desenvolvimento de Funcionalidades - Web (inclui apresentação da Etapa 2)    |
|   11   |   3   | Desenvolvimento de Funcionalidades - Web                                     |
|   12   |   3   | Desenvolvimento de Funcionalidades - Web                                     |
|   13   |   3   | Testes - Front-End Web                                                       |
|   14   |   4   | Desenvolvimento de Funcionalidades - Mobile (inclui apresentação da Etapa 3) |
|   15   |   4   | Desenvolvimento de Funcionalidades - Mobile                                  |
|   16   |   4   | Desenvolvimento de Funcionalidades - Mobile                                  |
|   17   |   4   | Testes - Front-End Mobile                                                    |
|   18   |   5   | Apresentação Final do Projeto                                                |

_As Semanas 1 e 2 não possuem tarefa de documentação associada (organização inicial do grupo e apresentação do projeto)._

---

## 📅 QUADRO DE CONTRIBUIÇÃO REAL (ETAPA 1)

**Atenção alunos:** Preencham esta tabela para atualizar o andamento das tarefas e quem foi o responsável por cada entrega. Garanta que o nome, usuário do GitHub e o link para a seção onde está o seu trabalho estejam devidamente preenchidos.

- **Status admitidos**: `⌛ Não Iniciado` | `📝 Em Progresso` | `✔️ Entregue`
- **Autoria Git**: Indica se há commits desse estudante modificando a seção correspondente.

**Atividades Semanais desta Etapa** (ver [Cronograma do Semestre](#-cronograma-do-semestre-semana--periodo)):

- `ATV1.1` — Especificações do Projeto (Semana 3)
- `ATV1.2` — Arquitetura da Solução (Semana 4)

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa                        | Estudante Responsável                                                                                     |                                      GitHub Username                                      | Status de Entrega | Evidência/Seção Temática                                | Autoria Git |
| :----------------: | :-------: | :---------------: | :--------------------------------------------------- | :-------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------: | :---------------: | :------------------------------------------------------ | :---------: |
|      **H26a**      |  `T1.1`   |     `ATV1.1`      | Definição do Problema, Objetivos e Justificativa     | [Gabriel Yuri]                                                                                            |                                     `Gabrielmarra04`                                      |   `✔️ Entregue`   | [Seção 1](#11-problema-objetivos-e-justificativa)       |     [ ]     |
|      **H34a**      |  `T1.2`   |     `ATV1.1`      | Descrição das Personas e Mapa de Stakeholders        | [Gabriel Yuri]                                                                                            |                                     `Gabrielmarra04`                                      |   `✔️ Entregue`   | [Seção 1.2](#12-personas-e-stakeholders)                |     [ ]     |
|      **H34a**      |  `T1.3`   |     `ATV1.1`      | Definição de Requisitos Funcionais e Priorização     | [Gabriel Yuri]; [Nathaliene]; [Melquizedeque S. Lobo]; [Thais Lellis]; [Luiz Felipe]; [João Vitor Macedo] | `Gabrielmarra04`; `Nathaliene`; `zdekdev`; `thaislellis`; `felipeliquer`; `joaomacedo02`; |   `✔️ Entregue`   | [Seção 2.1](#21-requisitos-funcionais-e-não-funcionais) |     [ ]     |
|      **H34a**      |  `T1.4`   |     `ATV1.1`      | Catálogo de Serviços Web e Acordos de SLA            | [Nathaliene]                                                                                              |                                       `Nathaliene`                                        |   `✔️ Entregue`   | [Seção 3.0](#-catalogo-de-servicos-web)                 |     [ ]     |
|      **H35a**      |  `T1.5`   |     `ATV1.2`      | Diagrama de Componentes Físico e Lógico da Solução   | [Melquizedeque S. Lobo]                                                                                   |                                         `zdekdev`                                         |   `✔️ Entregue`   | [Seção 4.1](#41-diagrama-de-arquitetura)                |     [ ]     |
|      **H35a**      |  `T1.6`   |     `ATV1.2`      | Definição das Tecnologias Distribuídas e Hospedagem  | [Melquizedeque S. Lobo]                                                                                   |                                         `zdekdev`                                         |   `✔️ Entregue`   | [Seção 4.2](#42-tecnologias-e-hospedagem)               |     [ ]     |
|      **H36a**      |  `T1.7`   |     `ATV1.2`      | Especificação de Contratos de API (Endpoints/Verbos) | [Thais Lellis]                                                                                            |                                       `thaislellis`                                       |   `✔️ Entregue`   | [Seção 5.0](#-especificacao-de-contratos-de-apis)       |     [ ]     |
|      **H37a**      |  `T1.8`   |     `ATV1.2`      | Wireframes do Frontend Web e Fluxograma de Navegação | [Luiz Felipe]                                                                                             |                                      `felipeliquer`                                       |   `✔️ Entregue`   | [Seção 6.0](#-projeto-do-frontend-web)                  |     [ ]     |
|      **H38a**      |  `T1.9`   |     `ATV1.2`      | Wireframes do Frontend Móvel e Fluxo de Gestos       | João Vitor Macedo                                                                                         |                                      `joaomacedo02`                                       |   `✔️ Entregue`   | [Seção 7.0](#-projeto-do-frontend-movel)                |     [ ]     |

---

# 1. Introdução e Contexto

Os primeiros anos de vida são um período crítico para a saúde da criança: é quando se concentra a maior parte do calendário vacinal, quando o crescimento físico é mais acelerado e quando se consolidam os marcos do desenvolvimento neuropsicomotor (habilidades motoras, cognitivas, de linguagem e sociais que servem de referência para identificar precocemente eventuais atrasos ou necessidades de intervenção). No Brasil, esse acompanhamento é historicamente registrado na Caderneta de Saúde da Criança, documento físico que reúne o histórico vacinal, os dados de crescimento e os resultados das triagens neonatais (testes do pezinho, olhinho, orelhinha, coraçãozinho e linguinha) realizados já na primeira semana de vida.

A “Carteira Infantil Digital” nasce da proposta de digitalizar esse acompanhamento, aproximando famílias e profissionais de saúde por meio de dois canais integrados: um aplicativo mobile, onde o responsável consulta o histórico completo da criança e recebe lembretes sobre vacinas e consultas próximas, e um painel web, utilizado pelos postos de saúde para registrar cada atendimento, vacinação, crescimento e marcos do desenvolvimento. Este documento apresenta a especificação técnica inicial desse sistema, desenvolvido como projeto acadêmico do curso de Análise e Desenvolvimento de Sistemas, utilizando C# no backend, Flutter no frontend (Web e Mobile) e MongoDB como banco de dados.

## 1.1. Problema, Objetivos e Justificativa

### O Problema

O acompanhamento da saúde da criança nos primeiros anos de vida, em especial o cumprimento do calendário vacinal, o monitoramento do crescimento e dos marcos do desenvolvimento neuropsicomotor, depende no modelo atual, quase inteiramente do cartão de vacinação físico e do prontuário em papel mantido pelo posto de saúde.

### Objetivo Geral

Desenvolver uma solução distribuída (Web e Mobile) que digitalize o acompanhamento da saúde da criança de 0 a 9 anos, integrando o registro de vacinação, crescimento e marcos do desenvolvimento neuropsicomotor entre os postos de saúde e os responsáveis pela criança.

#### Objetivos Críticos Específicos

1. Prover uma API RESTful centralizada (C#) que sirva de fonte única de dados para os clientes Web e Mobile, garantindo que qualquer registro feito pelo posto de saúde seja refletido de forma consistente e íntegra no aplicativo do responsável.
2. Disponibilizar ao responsável, via aplicativo móvel (Flutter), o cadastro de suas crianças e o cartão digital da criança com histórico de vacinas, crescimento e desenvolvimento, incluindo notificações proativas sobre doses e consultas próximas.
3. Disponibilizar aos profissionais de saúde, via painel Web (Flutter Web) o registro de atendimentos (vacinação, crescimento e marcos do desenvolvimento) e a criação de alertas personalizados de campanhas de vacinação.
4. Garantir a integridade e a disponibilidade dos dados de saúde da criança por meio de um modelo de dados (MongoDB), calendário vacinal, tabela de marcos do desenvolvimento, registros operacionais por criança, permitindo a atualização de regras e calendários oficiais sem perda ou inconsistência do histórico já registrado.

### Justificativa

A relevância prática do projeto é reforçada pelo cenário atual da imunização infantil no Brasil. Levantamento de dados do Programa Nacional de Imunizações relativo a 2025 indica que apenas duas vacinas do calendário infantil: BCG e hepatite B, atingiram a meta de 95% de cobertura recomendada para crianças de até um ano, revelando uma tendência de queda em relação ao ano anterior. Dados do Anuário VacinaBR (2025) mostram ainda que, mesmo com sinais de recuperação a partir de 2022, 80% ou mais da população brasileira ainda vivia em municípios que não atingiam as metas de cobertura vacinal do PNI para a maioria das vacinas do calendário nacional.

Esse cenário evidencia a importância de ferramentas que facilitem o acompanhamento e reduzam a perda de doses por falha de controle familiar. Uma carteira digital, com lembretes automáticos e histórico sempre disponível, pode desempenhar de forma complementar às políticas públicas de saúde. O projeto também se alinha ao Objetivo de Desenvolvimento Sustentável nº 3 da ONU (Saúde e Bem-Estar) e observa a Lei Geral de Proteção de Dados (LGPD, Lei nº 13.709/2018) no tratamento de dados de saúde de menores, tratados como dado sensível ao longo de toda a modelagem do sistema.

## 1.2. Personas e Stakeholders

### Persona 1: Ana Carvalho

- **Perfil e Atitude**: 29 anos, auxiliar administrativa, mãe de primeira viagem. Usa o smartphone diariamente para tarefas do dia a dia, mas tem familiaridade baixa/média com aplicativos de saúde específicos.
- **Frustração com o Modelo Atual**: já perdeu o cartão de vacinação físico da filha uma vez e precisou reconstituir o histórico diretamente no posto de saúde; não lembra as datas das próximas doses nem dos marcos de desenvolvimento esperados para a idade da filha.
- **Como a Solução o Ajuda**: acessa o cartão digital da criança pelo aplicativo mobile a qualquer momento, recebe notificações automáticas de vacinas e consultas próximas, e acompanha a evolução de crescimento em um único lugar.

### Persona 2: Rodrigo Figueiredo

- **Perfil e Atitude**: 41 anos, técnico de enfermagem em uma UBS, atende entre 15 e 20 crianças por dia. Já utiliza sistemas do SUS (como o e-SUS) no trabalho, com familiaridade média/alta com tecnologia.
- **Frustração**: repete o preenchimento de dados em múltiplos sistemas e formulários de papel; perde tempo localizando o histórico de crianças que trocaram de posto de referência.
- **Como a Solução o Ajuda**: utiliza um painel web centralizado onde registra rapidamente vacina, crescimento ou marco do desenvolvimento em poucos cliques, com o histórico completo da criança sempre visível na tela de acordo com a permissão liberada pelo responsável.

### Mapa de Interesses dos Stakeholders:

- **Stakeholders Diretos (Atores principais)**: responsáveis (usuários do aplicativo mobile), profissionais de saúde (usuários do painel web) e administrador do sistema (gestão de catálogos e postos).
- **Stakeholders Indiretos (Quem é alterado pelo sistema)**: gestores municipais de saúde, interessados em indicadores agregados de cobertura vacinal e desenvolvimento infantil; equipe de infraestrutura/TI responsável pela manutenção dos serviços na nuvem.

---

# 2. Especificações do Projeto

## 2.1. Requisitos Funcionais e Não Funcionais

### Requisitos Funcionais (RF)

|    ID    | Descrição do Requisito                                                                                                                                                                                  | Canal Prático (Onde ocorre?) | Prioridade | Rubrica Associada |
| :------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :--------------------------: | :--------: | :---------------: |
| `RF-101` | Permitir que o profissional de saúde realize o login ao sistema utilizando o CNES                                                                                                                       |           Web/API            |    Alta    |      `H37a`       |
| `RF-102` | Permitir que o responsável crie uma conta e vincule a criança ao cartão digital no seu perfil                                                                                                           |          Móvel/API           |    Alta    |      `H38a`       |
| `RF-103` | Permitir que o profissional de saúde registre a aplicação de uma dose de vacina (data, lote, dose)                                                                                                      |        Móvel/WEB/API         |    Alta    |      `H36a`       |
| `RF-104` | o Sistema deve exibir o histórico completo de vacinas aplicadas da criança ao responsável (aplicativo) e ao profissional de saúde com autorização de acesso aprovada (painel Web)                       |        Móvel/WEB/API         |    Alta    |      `H37a`       |
| `RF-105` | Calcular e expor a data prevista da próxima dose de vacina de cada criança, com base no calendário do PNI                                                                                               |        Móvel/WEB/API         |    Alta    |      `H36a`       |
| `RF-106` | Notificar o responsável sobre vacinas ou consultas próximas do prazo ou em atraso                                                                                                                       |        Móvel/WEB/API         |    Alta    |      `H36a`       |
| `RF-107` | Permitir que o profissional registre dados de crescimento (peso, altura, perímetro cefálico) em cada consulta                                                                                           |        Móvel/WEB/API         |    Alta    |      `H36a`       |
| `RF-108` | Exibir ao responsável a evolução do crescimento da criança de forma gráfica (Peso, Altura, IMC, Perímetro cefálico)                                                                                     |        Móvel/WEB/API         |    Alta    |      `H36a`       |
| `RF-109` | Permitir o registro da avaliação de marcos do desenvolvimento neuropsicomotor por faixa etária                                                                                                          |        Móvel/WEB/API         |    Alta    |      `H37a`       |
| `RF-110` | Permitir criar alertas personalizados para campanhas de vacinas                                                                                                                                         |        Móvel/WEB/API         |   Média    |      `H36a`       |
| `RF-111` | Permitir que o profissional de saúde solicite ao responsável autorização de acesso aos dados de uma criança, que o responsável aprove ou negue, com validade limitada                                   |        Móvel/WEB/API         |    Alta    |      `H36a`       |
| `RF-112` | Permitir ao Responsável adicionar anexos/Documentos vinculado a criança                                                                                                                                 |        Móvel/WEB/API         |    Alta    |      `H36a`       |
| `RF-113` | Exibir ao profissional de saúde, na tela inicial do painel Web, os indicadores atualizados do dia (crianças atendidas hoje e autorizações de acesso pendentes) e o acesso às principais funcionalidades |           WEB/API            |   Média    |      `H37a`       |
| `RF-114` | Permitir que o profissional de saúde consulte os dados do seu perfil (identificação e unidades de vínculo) e atualize seus dados de contato                                                             |           WEB/API            |   Média    |      `H37a`       |
| `RF-115` | Exibir ao profissional de saúde o histórico de saúde consolidado da criança (vacinas, crescimento e marcos do desenvolvimento) em uma única linha do tempo cronológica                                  |           WEB/API            |    Alta    |      `H37a`       |
| `RF-116` | Exibir ao responsável, na tela inicial do aplicativo, as crianças vinculadas à sua conta e o acesso à carteira, ao histórico, às notificações e ao perfil                                               |          Móvel/API           |   Média    |      `H38a`       |
| `RF-117` | Permitir que o responsável consulte e edite os dados do seu perfil (nome e e-mail)                                                                                                                      |          Móvel/API           |   Média    |      `H38a`       |
| `RF-118` | Permitir que o responsável recupere o acesso à conta quando esquecer a senha                                                                                                                            |          Móvel/API           |   Média    |      `H38a`       |
| `RF-119` | Exibir ao responsável o histórico de consultas da criança (profissional, estabelecimento de saúde pelo CNES, data e horário), da mais recente para a mais antiga, com o resumo do que foi registrado em cada uma |          Móvel/API           |    Alta    |      `H38a`       |

### Requisitos Não Funcionais (RNF)

|    ID     | Descrição do Requisito Técnico                                                                                                                                  |    Categoria    | Prioridade | Rubrica Associada |
| :-------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------: | :--------: | :---------------: |
| `RNF-201` | Garantir tempo de resposta inferior a 2,0s para requisições de leitura do cartão digital (histórico de vacinas, crescimento e marcos)                           |   Desempenho    |    Alta    |  `H36a`, `H35a`   |
| `RNF-202` | Suportar consulta ao cartão digital em modo leitura offline no aplicativo móvel, com cache local dos últimos dados sincronizados                                | Disponibilidade |   Média    |  `H38a`, `H35a`   |
| `RNF-203` | Autenticar todas as requisições via token JWT com expiração e renovação, sem exposição de senha em texto claro                                                  |    Segurança    |    Alta    |      `H36a`       |
| `RNF-204` | Controle de acesso por papéis: responsável acessa apenas crianças vinculadas ao seu perfil; profissional acessa apenas crianças atendidas na sua unidade (CNES) |    Segurança    |   Média    |                   |
| `RNF-205` | Suportar ao menos 100 usuários simultâneos por instância sem degradação acima dos limites de resposta definidos                                                 | Escalabilidade  |   Média    |

## 2.2. Diagrama de Casos de Uso

<img width="3860" height="2372" alt="Diagrama de casos de uso ImuniKids" src="https://github.com/user-attachments/assets/d6da2d97-bc15-4d72-93f1-bf422cd5d7d5" />

Diagrama de casos de uso disponível aqui: https://lucid.app/lucidchart/270ee7f4-7e9d-4348-975c-b6ea42d23568/edit?viewport_loc=-1313%2C-468%2C3960%2C2015%2C0_0&invitationId=inv_2c14f0d7-cc25-42d8-9652-49b2e38c0a78

---

# 3. Catálogo de Serviços Web

​Na arquitetura da Carteira Infantil Digital, o backend é estruturado como uma API RESTful centralizada em ASP.NET Core 8, disponibilizando serviços fundamentais para a integração contínua entre a aplicação Mobile (responsáveis) e o painel Web (profissionais das Unidades Básicas de Saúde).

​A gestão de serviços do sistema é organizada de forma a garantir alta disponibilidade, consistência de dados sensíveis de saúde (conforme diretrizes da LGPD) e baixa latência no envio de notificações críticas do calendário vacinal.

​Abaixo está o mapeamento dos serviços de TI disponibilizados pela solução:

| Serviço de TI                                          |       Canal de Comunicação       |         Nível de Serviço (SLA) Esperado          | Mecanismo de Monitoração                                                   |   Responsável   |
| :----------------------------------------------------- | :------------------------------: | :----------------------------------------------: | :------------------------------------------------------------------------- | :-------------: |
| **Serviço de Autenticação e Autorização (Identity)**   |        JSON / HTTPS (JWT)        |   Uptime de 99.9% / Tempo de resposta < 500ms    | Health Checks nativos do ASP.NET Core e Logs de Auditoria                  | [Nome do Aluno] |
| **Serviço de Gestão da Carteira e Prontuário Digital** |      JSON / HTTPS (RESTful)      |    Uptime de 99.5% / Tempo de resposta < 1.2s    | Middleware de Telemetria / Logs de Exceção (Serilog/Application Insights)  | [Nome do Aluno] |
| **Serviço de Registro de Vacinação e Atendimentos**    |      JSON / HTTPS (RESTful)      |     Uptime de 99.5% / Tempo de resposta < 1s     | Monitoramento de transações no MongoDB e Health Check de Banco             | [Nome do Aluno] |
| **Serviço de Notificações e Alertas de Campanhas**     | HTTPS / Push Protocol (FCM/APNs) | Entrega de notificações em até 30s após o evento | Fila de Retentativa e Monitoramento de Status de Entrega (Dead Letter Log) | [Nome do Aluno] |

---

# 4. Arquitetura da Solução

_(Esta seção atende diretamente à rubrica **H35a**)_

## 4.1. Diagrama de Arquitetura

 <img width="1892" height="1502" alt="Segundo Diagrama de Arquitetura" src="https://github.com/user-attachments/assets/06ae4094-8aeb-4cb3-986d-73b6ee7f24ef" />

---

## 4.2. Tecnologias e Hospedagem

A pilha distribuída do projeto foi escolhida priorizando **reuso de código entre plataformas** (uma única base de código Flutter gera Android, iOS e Web), **forte tipagem ponta a ponta** (C# no backend, Dart tipado no cliente) e **flexibilidade de esquema** (MongoDB).

- **Backend / API**: **ASP.NET Core 8 (C#)** com Web API em arquitetura em camadas (_Controllers → Services → Repositories_). _Justificativa: tipagem forte, ecossistema maduro para APIs REST, middleware pipeline nativo (autenticação, logging, exception handling), boa performance, e familiaridade do grupo com a stack .NET._
- **Frontend Web**: **Flutter Web** (mesmo base de código do mobile). _Justificativa: elimina a necessidade de manter dois frontends separados; como o painel da UBS é majoritariamente CRUD/listagem, o Flutter Web atende sem perda significativa de UX; ainda permite evoluir para desktop no futuro com o mesmo código._
- **Frontend Móvel**: **Flutter** (Android e iOS a partir da mesma base de código). _Justificativa: notificações nativas (FCM/APNs via plugin), acesso a câmera/galeria para foto da criança, armazenamento local seguro (`flutter_secure_storage`) para o token JWT, e widgets responsivos que reduzem o tempo de implementação de UI mobile-first._
- **Banco de Dados**: **MongoDB** (NoSQL, orientado a documentos). _Justificativa: Esquema flexível, com tipagem automatica para suportar atualizações futuras do sistema e histórico da criança (vacinas, crescimento, marcos) com campos aninhados por data; modelo de agregações nativo para consultas como "próximas doses nos próximos 30 dias" sem a rigidez de um esquema relacional; fácil de escalar horizontalmente._
- **Hospedagem em Nuvem**: _[A definir com o grupo]_

---

# 5. Especificação de Contratos de APIs

### Endpoint 1: Autenticação do Responsável (/api/v1/auth/responsavel/login)

> O cadastro da conta do responsável é feito por `POST /api/v1/auth/responsavel/cadastro` (nome completo, e-mail e senha). Abaixo, o login do responsável e, em seguida, o login do profissional.

- **Método**: `POST`
- **Objetivo**: Permitir a autenticação de responsáveis no sistema.
- **Payload de Requisição**:
  ```json
  {
    "email": "usuario@email.com",
    "senha": "123456"
  }
  ```
- **Resposta Sucesso (`200 OK`)**:

  ```json
  {
    "token": "jwt-token",
    "tipoUsuario": "responsavel",
    "expiraEm": "2026-09-01T22:00:00Z"
  }
  ```

- **Método**: `POST`
- **Objetivo**: Permitir a autenticação de profissionais de saúde no sistema.
- **Payload de Requisição**:

  ```json
  {
    "cns": "700406463990141",
    "cnes": "0015245",
    "senha": "123456"
  }
  ```

  > O `cnes` é a unidade escolhida pelo profissional na lista de vínculos ativos retornada por `POST /api/v1/auth/profissional/consulta-cns`. A criação da senha no primeiro acesso é feita por `POST /api/v1/auth/profissional/primeiro-acesso`.

- **Resposta Sucesso (`200 OK`)**:
  ```json
  {
    "token": "jwt-token",
    "tipoUsuario": "profissional",
    "expiraEm": "2026-09-01T22:00:00Z"
  }
  ```
- **Códigos de Resposta**:

200 OK: autenticação realizada com sucesso.

400 Bad Request: dados da requisição inválidos ou incompletos.

401 Unauthorized: credenciais incorretas (e-mail e senha do responsável, ou CNS e senha do profissional).

### Endpoint 2: Cadastro de Criança (/api/v1/crianca/cadastro)

- **Método**: `POST`
- - **Objetivo**: Permitir o cadastro uma criança e a vinculação um ou mais responsáveis.
- **Payload de Requisição**:
  > O vínculo não é enviado no corpo: a API usa o id do responsável autenticado (claim `sub` do JWT), conforme o fluxo do aplicativo móvel (RF-102).
  ```json
  {
    "nomeCompleto": "Nome da Criança",
    "dataNascimento": "2020-05-10",
    "sexo": "masculino",
    "cpf": "123.456.789-09",
    "alergia": "lactose"
  }
  ```
- **Resposta Sucesso (`201 Created`)**:
  ```json
  {
    "id": "criancaId",
    "nomeCompleto": "Nome da Criança",
    "dataNascimento": "2020-05-10",
    "sexo": "masculino",
    "cpf": "12345678909",
    "alergia": "lactose",
    "responsaveis": ["responsavelId"]
  }
  ```
- **Códigos de Resposta**:

201 Created: criança cadastrada com sucesso.

400 Bad Request: dados inválidos ou incompletos.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas sem permissão para cadastrar criança.

### Endpoint 3: Consulta da Criança / Carteira Digital (/crianca/{id})

- **Método**: `GET`
- **Objetivo**: Permitir a consulta dos dados da criança e das informações necessárias para exibição da carteira digital.
- **Parâmetro de Rota**:
  id → identificador da criança
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**:
  ```json
  {
    "id": "criancaId",
    "nomeCompleto": "Nome da Criança",
    "dataNascimento": "2020-05-10",
    "sexo": "masculino",
    "cpf": "123.345.567-89",
    "alergia": "lactose",
    "responsaveis": [
      {
        "id": "responsavelId",
        "nome": "Nome do Responsável"
      }
    ]
  }
  ```
- **Códigos de Resposta**:

200 OK: dados da criança consultados com sucesso.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas sem permissão para acessar a criança.

404 Not Found: criança não encontrada.

### Endpoint 4: Registro de Vacinação (/crianca/{criancaId}/vacinacao)

- **Método**: `POST`
- **Objetivo**: Permitir que o profissional de saúde registre a aplicação de uma dose de vacina para uma criança.
- **Parâmetro de Rota**:
  id → identificador da criança
- **Payload de Requisição**:
  ```json
  {
    "vacina": "BCG",
    "dataAplicacao": "2026-09-02",
    "lote": "ABC123",
    "dose": "Única"
  }
  ```
- **Resposta Sucesso (`201 Created`)**:
  ```json
  {
    "id": "vacinacaoId",
    "criancaId": "criancaId",
    "vacina": "BCG",
    "dataAplicacao": "2026-09-02",
    "lote": "ABC123",
    "dose": "Única"
  }
  ```
- **Códigos de Resposta**:

201 Created: registro de vacinação criado com sucesso.

400 Bad Request: dados inválidos ou incompletos.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não possui permissão para registrar a vacinação.

404 Not Found: criança não encontrada.

### Endpoint 5: Consulta do Histórico de Vacinação (/crianca/{criancaId}/vacinacao)

- **Método**: `GET`
- **Objetivo**: Permitir a consulta do histórico de vacinas aplicadas à criança.
- **Parâmetro de Rota**:
  id → identificador da criança
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**:
  ```json
  [
    {
      "id": "vacinacaoId",
      "vacina": "BCG",
      "dataAplicacao": "2026-09-02",
      "lote": "ABC123",
      "dose": "Única"
    },
    {
      "id": "vacinacaoId2",
      "vacina": "Hepatite B",
      "dataAplicacao": "2026-09-02",
      "lote": "XYZ456",
      "dose": "1ª dose"
    }
  ]
  ```
- **Códigos de Resposta**:

200 OK: histórico de vacinação consultado com sucesso.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não possui permissão para acessar os dados da criança.

404 Not Found: criança não encontrada.

### Endpoint 6: Registro de Crescimento (/crianca/{criancaId}/crescimento)

- **Método**: `POST`
- **Objetivo**: Permitir que o profissional de saúde registre os dados de crescimento da criança durante uma consulta.
- **Parâmetro de Rota**:
  id → identificador da criança
- **Payload de Requisição**:
  ```json
  {
    "dataConsulta": "2026-09-02",
    "peso": 18.5,
    "altura": 110.2,
    "perimetroCefalico": 51.0
  }
  ```
- **Resposta Sucesso (`201 Created`)**:
  ```json
  {
    "id": "crescimentoId",
    "criancaId": "criancaId",
    "dataConsulta": "2026-09-02",
    "peso": 18.5,
    "altura": 110.2,
    "perimetroCefalico": 51.0
  }
  ```
- **Códigos de Resposta**:

201 Created: registro de crescimento criado com sucesso.

400 Bad Request: dados inválidos ou incompletos.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não possui permissão para registrar dados.

404 Not Found: criança não encontrada.

### Endpoint 7: Consulta do Histórico de Crescimento (/crianca/{criancaId}/crescimento)

- **Método**: `GET`
- **Objetivo**: Permitir a consulta do histórico de crescimento da criança, possibilitando acompanhar sua evolução ao longo do tempo.
- **Parâmetro de Rota**:
  id → identificador da criança
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**:
  ```json
  [
    {
      "id": "crescimentoId",
      "dataConsulta": "2026-09-02",
      "peso": 18.5,
      "altura": 110.2,
      "perimetroCefalico": 51.0
    },
    {
      "id": "crescimentoId2",
      "dataConsulta": "2026-06-02",
      "peso": 17.8,
      "altura": 108.5,
      "perimetroCefalico": 50.5
    }
  ]
  ```
- **Códigos de Resposta**:

200 OK: histórico de crescimento consultado com sucesso.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não possui permissão para acessar os dados da criança.

404 Not Found: criança não encontrada.

### Endpoint 8: Avaliação dos Marcos do Desenvolvimento (/crianca/{criancaId}/marco-desenvolvimento)

- **Método**: `POST`
- **Objetivo**: Permitir que o profissional de saúde registre a avaliação dos marcos do desenvolvimento neuropsicomotor da criança.
- **Parâmetro de Rota**:
  id → identificador da criança
- **Payload de Requisição**:
  ```json
  {
    "faixaEtaria": "2 anos",
    "dataAvaliacao": "2026-09-02",
    "marcosAtingidos": true,
    "observacoes": "Desenvolvimento dentro do esperado."
  }
  ```
- **Resposta Sucesso (`201 Created`)**:
  ```json
  {
    "id": "marcoId",
    "criancaId": "criancaId",
    "faixaEtaria": "2 anos",
    "dataAvaliacao": "2026-09-02",
    "marcosAtingidos": true,
    "observacoes": "Desenvolvimento dentro do esperado."
  }
  ```
- **Códigos de Resposta**:

201 Created: avaliação registrada com sucesso.

400 Bad Request: dados inválidos ou incompletos.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não possui permissão para registrar a avaliação.

404 Not Found: criança não encontrada.

### Endpoint 9: Consulta de Notificações (/responsavel/{responsavelId}/notificacao)

- **Método**: `GET`
- **Objetivo**: Permitir que o responsável consulte as notificações relacionadas às crianças vinculadas à sua conta, como avisos de vacinação, consultas e possíveis encaminhamentos.
- **Parâmetro de Rota**:
  id → identificador da criança
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**:
  ```json
  [
    {
      "id": "notificacaoId",
      "tipo": "Vacinação",
      "mensagem": "A próxima dose da vacina está prevista para 15/09/2026.",
      "data": "2026-09-02",
      "lida": false
    }
  ]
  ```
- **Códigos de Resposta**:

200 OK: notificações consultadas com sucesso.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não possui permissão para acessar as notificações.

404 Not Found: responsável não encontrado.

## 5.1. Autorização de Acesso do Profissional aos Dados da Criança (RF-111)

O profissional de saúde só pode visualizar ou registrar dados de uma criança depois que o **responsável** autorizar. O fluxo tem quatro passos: o profissional **localiza** a criança pelo CPF, **solicita** o acesso, o responsável **aprova ou nega** pelo aplicativo em até **2 horas** e, se aprovar, o acesso vale por **2 horas**. Os Endpoints 10 a 14 abaixo especificam esse fluxo, e o Endpoint 15 mostra ao profissional, na tela inicial do painel, a situação de cada pedido.

### Status da autorização

|   Status   | Significado                                                                                           | Como é definido                         |
| :--------: | :---------------------------------------------------------------------------------------------------- | :-------------------------------------- |
| `pendente` | Solicitação criada, aguardando a resposta do responsável até `prazoResposta`                          | Gravado ao solicitar                    |
| `aprovado` | Responsável permitiu o acesso, que vale até `dataExpiracao`                                           | Gravado ao aprovar                      |
|  `negado`  | Responsável recusou; nenhum acesso é liberado                                                         | Gravado ao negar                        |
| `expirado` | Uma aprovação passou de `dataExpiracao` **ou** uma solicitação ficou sem resposta até `prazoResposta` | **Calculado na leitura**, não é gravado |

Somente o estado `aprovado` (dentro do prazo) libera os dados da criança ao profissional.

### Regras de negócio

1. **Duração:** ao solicitar, `prazoResposta = dataSolicitacao + 2 horas`; ao aprovar, `dataResposta` recebe o instante da aprovação e `dataExpiracao = dataResposta + 2 horas`. A duração fica em configuração (`Autorizacao:DuracaoHoras`, valor `2`) e vale para os dois prazos. As duas datas são gravadas no momento da solicitação e da aprovação para que uma mudança futura na configuração não altere pedidos já feitos.
2. **Escopo:** a autorização vale para o par **profissional × criança**. Enquanto estiver `aprovado` e dentro do prazo, libera os Endpoints 3 a 8 (consulta da criança e registro e consulta de vacinação, crescimento e marcos do desenvolvimento) para aquele profissional e somente para aquela criança. A busca (Endpoint 10) e os Endpoints 11 a 15 não exigem autorização prévia.
3. **Responsável vinculado:** o responsável cadastrado na criança acessa os dados sem precisar de autorização.
4. **Acesso sem autorização válida:** os Endpoints 3 a 8 respondem `403 Forbidden` quando o usuário é profissional e não há autorização válida, com um destes códigos de erro: `AUTORIZACAO_NAO_CONCEDIDA` (não existe solicitação aprovada: inexistente, pendente, sem resposta no prazo ou negada) ou `AUTORIZACAO_EXPIRADA` (a última aprovação passou de `dataExpiracao`).
5. **Uma solicitação por vez:** não é possível solicitar se já existe uma solicitação `pendente` do mesmo profissional para a criança, ainda dentro do `prazoResposta` (`409`, `SOLICITACAO_PENDENTE`), nem se existe uma aprovação ainda válida (`409`, `ACESSO_JA_CONCEDIDO`).
6. **Nova solicitação:** depois de `negado` ou `expirado` (aprovação vencida ou pedido sem resposta em 2 horas), o profissional pode solicitar novamente. Cada solicitação é um novo registro, e nenhum registro é apagado, o que mantém o histórico de quem acessou os dados de um menor (LGPD).
7. **Notificação:** ao criar a solicitação, o sistema gera uma notificação para cada responsável da criança (coleção `notificacoes`, consultada no Endpoint 9, com `tipo` igual a `"AutorizacaoAcesso"`), informando o nome e a unidade do profissional, por exemplo: _"Rodrigo Figueiredo (UBS Centro) pediu acesso aos dados de Helena. Abra o aplicativo para aprovar ou negar. O pedido vale por 2 horas."_ Se a gravação da notificação falhar, a solicitação continua valendo, pois ela aparece ao responsável no Endpoint 13.
8. **Resposta definitiva:** apenas um responsável vinculado à criança responde; uma solicitação já respondida não pode ser alterada (`409`, `SOLICITACAO_JA_RESPONDIDA`) e uma solicitação que passou de `prazoResposta` não pode mais ser respondida (`409`, `SOLICITACAO_EXPIRADA`).
9. **Identidade pelo token:** o `profissionalId` e o `responsavelId` são obtidos do JWT e nunca do corpo da requisição. O nome e a unidade do profissional também vêm do token (claims `nome`, `cnes` e `estabelecimento`) e são copiados para a solicitação.
10. **Concorrência:** a verificação e a gravação das regras 5 e 8 acontecem em uma única operação atômica no MongoDB. Dois pedidos simultâneos do mesmo profissional geram um só registro e, se dois responsáveis respondem ao mesmo tempo, vale a primeira resposta (a segunda recebe `409`, `SOLICITACAO_JA_RESPONDIDA`).
11. **Proteção da busca por CPF:** a busca devolve nome e data de nascimento de um menor, por isso o Endpoint 10 aceita até 30 buscas por minuto por profissional (`Autorizacao:LimiteBuscasPorMinuto`). Acima disso responde `429 Too Many Requests` (`LIMITE_DE_BUSCAS_EXCEDIDO`) com o cabeçalho `Retry-After`, o que dificulta varrer CPFs em sequência para descobrir quem está cadastrado.
12. **Sem cache e com trilha de auditoria:** as respostas dos Endpoints 10 a 15 trazem `Cache-Control: no-store` (o painel sempre lê a situação atual e os dados não ficam guardados no navegador ou em proxies) e o log da API registra quem buscou, solicitou e respondeu, somente com identificadores — nunca CPF ou nomes.

Erros de regra de negócio seguem o formato já usado pela API:

```json
{
  "errorCode": "SOLICITACAO_PENDENTE",
  "message": "Já existe uma solicitação pendente para esta criança."
}
```

| `errorCode`                  | HTTP  | Quando ocorre                                                                                                |
| :--------------------------- | :---: | :----------------------------------------------------------------------------------------------------------- |
| `CPF_INVALIDO`               | `400` | CPF ausente, sem 11 dígitos ou com dígito verificador inválido (Endpoint 10)                                 |
| `STATUS_INVALIDO`            | `400` | `status` diferente de `aprovado`/`negado` (Endpoint 14) ou filtro desconhecido (Endpoints 13 e 15)           |
| `ACESSO_NEGADO`              | `403` | Usuário não é o profissional solicitante nem responsável da criança, ou consulta solicitações de outra conta |
| `AUTORIZACAO_NAO_CONCEDIDA`  | `403` | Profissional sem aprovação para a criança (Endpoints 3 a 8)                                                  |
| `AUTORIZACAO_EXPIRADA`       | `403` | A última aprovação do profissional passou de `dataExpiracao` (Endpoints 3 a 8)                               |
| `CRIANCA_NAO_ENCONTRADA`     | `404` | Criança inexistente (identificador ou CPF)                                                                   |
| `SOLICITACAO_NAO_ENCONTRADA` | `404` | Solicitação inexistente para a criança informada                                                             |
| `RESPONSAVEL_NAO_ENCONTRADO` | `404` | Conta do responsável inexistente (Endpoint 13)                                                               |
| `SOLICITACAO_PENDENTE`       | `409` | Já existe solicitação pendente dentro do prazo (Endpoint 11)                                                 |
| `ACESSO_JA_CONCEDIDO`        | `409` | Já existe aprovação válida (Endpoint 11)                                                                     |
| `SOLICITACAO_JA_RESPONDIDA`  | `409` | A solicitação já foi aprovada ou negada (Endpoint 14)                                                        |
| `SOLICITACAO_EXPIRADA`       | `409` | O responsável tentou responder depois de `prazoResposta` (Endpoint 14)                                       |
| `LIMITE_DE_BUSCAS_EXCEDIDO`  | `429` | Mais buscas por CPF do que o limite por minuto (Endpoint 10)                                                 |

### Impacto no modelo de dados

O subdocumento `autorizacoesAcesso` da coleção `criancas` ganha os campos `prazoResposta` (`ISODate`, gravado ao solicitar), `dataExpiracao` (`ISODate`, ausente até a aprovação) e a cópia dos dados do profissional no momento do pedido (`profissionalNome`, `cnes` e `estabelecimento`, vindos do token, pois o nome do profissional vem do DATASUS no login e não fica na coleção `profissional`), já incluídos no schema de [backend-apis.md](backend-apis.md#21-schema-e-diagrama-entidade-relacionamento). Os demais campos (`profissionalId`, `status`, `dataSolicitacao`, `dataResposta`) já existiam. A coleção `notificacoes` passa a receber os avisos da regra 7.

### Endpoint 10: Busca de Criança por CPF (/crianca/busca)

- **Método**: `POST`
- **Objetivo**: Permitir que o profissional de saúde localize uma criança pelo CPF para, em seguida, solicitar o acesso aos dados dela. Retorna apenas dados de identificação, nunca dados de saúde.
- **Perfil autorizado**: profissional de saúde (JWT).
- **Por que `POST` e não `GET`**: o CPF é dado pessoal. Na URL ele ficaria registrado em logs de acesso, históricos de navegação e proxies; no corpo da requisição, não.
- **Parâmetro de Rota**: Não possui.
- **Payload de Requisição**:
  ```json
  {
    "cpf": "123.456.789-09"
  }
  ```
  O CPF é aceito com ou sem máscara (pontos e traço).
- **Resposta Sucesso (`200 OK`)**:
  ```json
  {
    "id": "criancaId",
    "nomeCompleto": "Nome da Criança",
    "dataNascimento": "2020-05-10",
    "responsaveis": [
      {
        "nome": "Nome do Responsável"
      }
    ],
    "autorizacao": {
      "id": "autorizacaoId",
      "status": "aprovado",
      "dataExpiracao": "2026-09-28T16:03:10Z"
    }
  }
  ```
  O campo `autorizacao` traz a solicitação mais recente **do profissional autenticado** para esta criança e vem `null` quando ele nunca solicitou. Com ele o painel decide o próximo passo: abrir o prontuário (`aprovado` dentro do prazo), aguardar (`pendente`) ou oferecer uma nova solicitação (`negado`, `expirado` ou `null`). CPF, sexo e alergia não são retornados.
- **Códigos de Resposta**:

200 OK: criança localizada.

400 Bad Request: CPF ausente ou inválido (`CPF_INVALIDO`).

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não é profissional de saúde.

404 Not Found: nenhuma criança cadastrada com o CPF informado (`CRIANCA_NAO_ENCONTRADA`).

429 Too Many Requests: o profissional passou do limite de buscas por minuto (`LIMITE_DE_BUSCAS_EXCEDIDO`); o cabeçalho `Retry-After` informa em quantos segundos tentar de novo.

### Endpoint 11: Solicitação de Acesso à Criança (/crianca/{criancaId}/autorizacao)

- **Método**: `POST`
- **Objetivo**: Permitir que o profissional de saúde solicite ao responsável o acesso aos dados de uma criança.
- **Perfil autorizado**: profissional de saúde (JWT).
- **Parâmetro de Rota**:
  criancaId → identificador da criança
- **Payload de Requisição**: Não possui. O profissional é identificado pelo token; qualquer corpo enviado é ignorado.
- **Resposta Sucesso (`201 Created`)**:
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
  O cabeçalho `Location` aponta para o Endpoint 12 desta solicitação, que o painel consulta enquanto aguarda a resposta.
- **Códigos de Resposta**:

201 Created: solicitação registrada e responsável notificado.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não é profissional de saúde.

404 Not Found: criança não encontrada (`CRIANCA_NAO_ENCONTRADA`).

409 Conflict: já existe solicitação pendente dentro do prazo (`SOLICITACAO_PENDENTE`) ou acesso ainda válido (`ACESSO_JA_CONCEDIDO`) para esta criança.

### Endpoint 12: Consulta da Situação da Autorização (/crianca/{criancaId}/autorizacao/{autorizacaoId})

- **Método**: `GET`
- **Objetivo**: Permitir consultar a situação de uma solicitação. O painel web usa esta consulta repetidamente (sugestão: a cada 5 segundos) enquanto aguarda a resposta do responsável.
- **Perfil autorizado**: profissional que fez a solicitação ou responsável vinculado à criança.
- **Parâmetro de Rota**:
  criancaId → identificador da criança
  autorizacaoId → identificador da solicitação
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**:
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
  O campo `status` assume `pendente`, `aprovado`, `negado` ou `expirado`.
- **Códigos de Resposta**:

200 OK: situação da autorização consultada com sucesso.

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não é o profissional solicitante nem responsável da criança (`ACESSO_NEGADO`).

404 Not Found: criança (`CRIANCA_NAO_ENCONTRADA`) ou solicitação (`SOLICITACAO_NAO_ENCONTRADA`) não encontrada.

### Endpoint 13: Consulta das Solicitações do Responsável (/responsavel/{responsavelId}/autorizacao)

- **Método**: `GET`
- **Objetivo**: Permitir que o responsável consulte as solicitações de acesso feitas por profissionais às crianças vinculadas à sua conta, para aprovar ou negar.
- **Perfil autorizado**: responsável (o `responsavelId` da rota deve ser o mesmo do token).
- **Parâmetro de Rota**:
  responsavelId → identificador do responsável
- **Parâmetro de Consulta (opcional)**:
  status → filtra por `pendente`, `aprovado`, `negado` ou `expirado`. Sem o parâmetro, retorna todas, da mais recente para a mais antiga.
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**:
  ```json
  [
    {
      "id": "autorizacaoId",
      "criancaId": "criancaId",
      "nomeCrianca": "Nome da Criança",
      "profissional": {
        "id": "profissionalId",
        "nome": "Nome do Profissional",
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
  O `estabelecimento` é a unidade de saúde em que o profissional fez login, para o responsável saber quem está pedindo antes de decidir.
- **Códigos de Resposta**:

200 OK: solicitações consultadas com sucesso (lista vazia quando não há nenhuma).

400 Bad Request: valor de `status` inválido (`STATUS_INVALIDO`).

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não é responsável; ou o `responsavelId` da rota não corresponde ao usuário do token (`ACESSO_NEGADO`).

404 Not Found: responsável não encontrado (`RESPONSAVEL_NAO_ENCONTRADO`).

### Endpoint 14: Resposta do Responsável à Solicitação (/crianca/{criancaId}/autorizacao/{autorizacaoId})

- **Método**: `PATCH`
- **Objetivo**: Permitir que o responsável aprove ou negue uma solicitação pendente. Ao aprovar, o acesso do profissional fica liberado por 2 horas.
- **Perfil autorizado**: responsável vinculado à criança.
- **Parâmetro de Rota**:
  criancaId → identificador da criança
  autorizacaoId → identificador da solicitação
- **Payload de Requisição**:
  ```json
  {
    "status": "aprovado"
  }
  ```
  O campo `status` aceita apenas `aprovado` ou `negado` (sem diferenciar maiúsculas). Os demais campos enviados são ignorados.
- **Resposta Sucesso (`200 OK`)**:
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
  Quando o `status` é `negado`, `dataExpiracao` retorna `null`.
- **Códigos de Resposta**:

200 OK: resposta registrada com sucesso.

400 Bad Request: `status` ausente ou diferente de `aprovado` e `negado` (`STATUS_INVALIDO`).

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não é responsável vinculado à criança (`ACESSO_NEGADO`). Um profissional nunca consegue aprovar o próprio pedido.

404 Not Found: criança (`CRIANCA_NAO_ENCONTRADA`) ou solicitação (`SOLICITACAO_NAO_ENCONTRADA`) não encontrada.

409 Conflict: a solicitação já foi respondida (`SOLICITACAO_JA_RESPONDIDA`) ou passou do prazo de resposta de 2 horas (`SOLICITACAO_EXPIRADA`).

### Endpoint 15: Situação dos Acessos do Profissional (/profissional/autorizacao)

- **Método**: `GET`
- **Objetivo**: Mostrar ao profissional, na tela inicial do painel web, a situação do acesso a cada criança para a qual ele já pediu autorização, sem precisar buscar o CPF de novo.
- **Perfil autorizado**: profissional de saúde. O profissional é identificado pelo token, por isso a rota não tem id: ninguém consegue listar os pedidos de outro profissional.
- **Parâmetro de Rota**: Não possui.
- **Parâmetro de Consulta (opcional)**:
  status → filtra por `pendente`, `aprovado`, `negado` ou `expirado`. Sem o parâmetro, retorna todas.
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**: um item por criança, com a solicitação **mais recente** do profissional para ela e o status calculado no momento da consulta, da solicitação mais recente para a mais antiga. Os pedidos anteriores da mesma criança continuam gravados (regra 6), mas não aparecem aqui.
  ```json
  [
    {
      "id": "autorizacaoId",
      "criancaId": "criancaId",
      "nomeCrianca": "Nome da Criança",
      "status": "pendente",
      "dataSolicitacao": "2026-09-28T14:00:00Z",
      "prazoResposta": "2026-09-28T16:00:00Z",
      "dataResposta": null,
      "dataExpiracao": null
    }
  ]
  ```
  Só o nome da criança é devolvido, que o profissional já viu na busca. Enquanto houver pedido `pendente`, o painel consulta este endpoint periodicamente (sugestão: a cada 5 segundos).
- **Códigos de Resposta**:

200 OK: lista consultada com sucesso (vazia quando o profissional nunca pediu acesso).

400 Bad Request: valor de `status` inválido (`STATUS_INVALIDO`).

401 Unauthorized: usuário não autenticado.

403 Forbidden: usuário autenticado, mas não é profissional (`ACESSO_NEGADO`).

### Endpoint 16: Histórico de Consultas (/crianca/{criancaId}/historico)

- **Método**: `GET`
- **Objetivo**: Mostrar ao responsável, na aba **Histórico** do aplicativo, as consultas da criança (RF-119), da mais recente para a mais antiga.
- **Perfil autorizado**: responsável vinculado ou profissional com autorização aprovada (mesmas regras dos Endpoints 3 a 8).
- **Como a consulta é montada**: não há uma entidade "consulta". Os registros do profissional (vacinas, crescimento, marcos do desenvolvimento e anexos que ele enviou) são agrupados por **data + profissional + CNES**. Ao registrar, o backend grava em cada item a autorização de acesso em vigor (`autorizacaoId`) e copia dela o nome do profissional, o CNES e o estabelecimento. Em registros antigos, sem esses campos, a unidade vem da aprovação daquele profissional mais próxima da data do registro. Registros feitos pelo responsável e anexos enviados por ele não entram no histórico.
- **Horário (`liberadoEm`)**: momento, em UTC, em que o responsável aprovou o acesso do profissional naquele dia (horário de Brasília). Fica `null` quando não há aprovação na data da consulta, como em registros antigos ou com data retroativa.
- **Parâmetro de Rota**: `criancaId`.
- **Payload de Requisição**: Não possui.
- **Resposta Sucesso (`200 OK`)**:
  ```json
  [
    {
      "data": "2026-08-14",
      "liberadoEm": "2026-08-14T12:42:00Z",
      "idadeMeses": 60,
      "profissional": { "id": "profissionalId", "nome": "Ana Ribeiro" },
      "cnes": "2105160",
      "estabelecimento": "UBS Centro",
      "vacinas": [{ "id": "vacinaId", "vacina": "DTP", "dose": "2º reforço", "lote": "DTP2507A" }],
      "crescimento": { "id": "registroId", "peso": 18.4, "altura": 108.0, "perimetroCefalico": 50.5, "imc": 15.8 },
      "marcos": [{ "id": "marcoId", "faixaEtaria": "5 anos", "atingidos": 6, "total": 7, "naoAtingidos": ["Escreve o próprio nome"], "observacoes": "Reforçar escrita." }],
      "anexos": [{ "id": "anexoId", "nomeArquivo": "receita.pdf", "descricaoAnexo": null, "tipoConteudo": "application/pdf", "tamanhoBytes": 219136 }]
    }
  ]
  ```
- **Códigos de Resposta**:

200 OK: histórico consultado com sucesso (lista vazia quando não há consultas).

401 Unauthorized: usuário não autenticado.

403 Forbidden: sem vínculo com a criança ou sem autorização aprovada (`ACESSO_NEGADO`, `AUTORIZACAO_NAO_CONCEDIDA`, `AUTORIZACAO_EXPIRADA`).

404 Not Found: criança não encontrada (`CRIANCA_NAO_ENCONTRADA`).

# 6. Projeto do Frontend Web

O fluxograma abaixo representa a navegação do profissional de saúde dentro do painel web, desde o acesso inicial até o logout.

- **Start:** acesso à página do sistema web.
- **Decisão:** direcionamento obrigatório para a etapa de autenticação.
- **Realizar Login:** inserção das credenciais de acesso.
- **Dados login corretos:** validação das credenciais informadas; em caso de erro, retorna à tela de login; em caso de sucesso, avança.
- **Tela de Início:** dashboard principal, exibido após o login bem-sucedido.
- **Decisão:** a partir da tela de início, o usuário escolhe entre as funcionalidades disponíveis:
- **Buscar criança existente → Solicitar autorização do responsável:** pesquisa um paciente e exige a confirmação de consentimento para visualização dos dados.
- **Autorizado?:** validação da permissão; se negada, o sistema bloqueia e retorna à busca; se concedida, libera o prontuário.
- **Acesso ao prontuário digital:** painel central do paciente contendo as opções de Registrar vacinação, registrar crescimento e avaliar marcos do desenvolvimento.
- **Gerar alerta de campanha de vacinação:** módulo para criação de alertas, que redireciona automaticamente de volta à tela de início após o uso.
- **Perfil:** acesso aos dados do próprio profissional.
- **Logout:** encerramento da sessão do usuário no sistema.

<img width="8191" height="1354" alt="fluxo web" src="https://github.com/user-attachments/assets/1a2a1c18-c81c-4d32-8d70-eea3fc4226fa" />

**Fluxograma Completo disponível em:** https://mermaid.ai/d/73a2ef43-4389-46cf-b012-24ecf8cc9512

### 6.1. Relação de Telas do Sistema Web:

- **Tela 1: Login do profissional de saúde**
  <img width="923" height="655" alt="image" src="https://github.com/user-attachments/assets/ce383f2c-dbc1-4e70-aa0e-aa4a6b529016" />

- **Tela 2: Falha no login do profissional de saúde**
  <img width="923" height="655" alt="image" src="https://github.com/user-attachments/assets/589f8bba-18fd-4251-a302-90cb8413024f" />

- **Tela 3: Home da do sistema do profissional de saúde**
  <img width="922" height="654" alt="image" src="https://github.com/user-attachments/assets/3cba80f2-0120-4a49-a63f-a43a764feefa" />

- **Tela 4: Perfil do profissional de saúde**
  <img width="922" height="655" alt="image" src="https://github.com/user-attachments/assets/33a56b64-dce0-46a0-90cf-042d749b827a" />

- **Tela 5: Autorização do responsável da criança**
  <img width="925" height="654" alt="image" src="https://github.com/user-attachments/assets/18180f3c-efbd-4d4a-87f4-a64b78be7297" />

- **Tela 6: Autorização negada pelo responsável da criança**
  <img width="924" height="656" alt="image" src="https://github.com/user-attachments/assets/39c397c7-6e38-4703-991b-aa4710f752e6" />

- **Tela 7: Acesso do profissional de saúde ao prontuário autorizado pelo responsável da criança**
  <img width="922" height="752" alt="image" src="https://github.com/user-attachments/assets/2466ea0c-d0d5-48e7-9509-c90357360bff" />

- **Tela 8: Registro de vacinação**
  <img width="618" height="738" alt="image" src="https://github.com/user-attachments/assets/fbbdc97a-a357-4f2e-8a7b-4a3db402c2c7" />

- **Tela 9: Registro de crescimento**
  <img width="615" height="805" alt="image" src="https://github.com/user-attachments/assets/16d6ca7c-f2b3-4955-b770-6307659942a9" />

- **Tela 10: Marcos do desenvolvimento**
  <img width="617" height="441" alt="image" src="https://github.com/user-attachments/assets/20a82ac5-4b1a-4397-9472-ed8234ec043f" />

- **Tela 11: Histórico de saúde**
  <img width="617" height="687" alt="image" src="https://github.com/user-attachments/assets/3c734e0d-5142-4edf-879f-944436c53498" />

- **Tela 12: Alertas de campanha de vacinação**
  <img width="636" height="451" alt="image" src="https://github.com/user-attachments/assets/5a5d2829-2281-4078-90f7-7ec785abebf7" />

Protótipo web completo no Figma: https://www.figma.com/design/FkAX4924u4wPcZiQU1MtWD/Prot%C3%B3tipo-Carteirinha-Digital-Infantil?node-id=129-1201&t=1c88XwzU06cCS9wr-1

### 6.2. Wireframes Web:

- Login:
  Ao preencher os dados e clicar em "Entrar", o sistema consulta a API de autenticação. Se a senha estiver errada, a mensagem de erro aparece na tela imediatamente, sem a página piscar ou recarregar.

- Tela inicial:
  Assim que o profissional entra no sistema, a tela chama a API para buscar e exibir os números atualizados do dia, como "crianças atendidas hoje" e "autorizações pendentes".

- Buscar criança:
  Ao digitar o CPF e clicar em "buscar", a API é consultada e o card com os dados da criança (nome, idade, responsável) aparece na mesma hora na tela.

- Solicitar autorização:
  Se o acesso estiver bloqueado, o sistema usa uma API para enviar um aviso direto para o aplicativo do responsável. A tela fica aguardando e se destrava sozinha assim que o responsável aprovar pelo celular, sem o profissional precisar atualizar a página.

- Salvar registros (Vacinas, Crescimento e Marcos):
  Em todas as telas de prontuário, ao preencher um formulário e clicar em "salvar registro", a API envia as informações para o banco de dados. O prontuário da criança é atualizado na hora com o novo dado.

- Alertas de Campanha:
  Após configurar a mensagem de vacinação e clicar em "enviar alerta", a API faz o disparo das mensagens (App/SMS) nos bastidores, deixando a tela livre para o profissional continuar trabalhando.

- Meu Perfil:
  Ao alterar dados de contato e clicar em "Salvar", a API atualiza o cadastro e as novas informações já mudam na tela instantaneamente.

---

# 7. Projeto do Frontend Móvel

O fluxograma abaixo representa a navegação do usuário responsável pela criança dentro do aplicativo, desde a abertura até o logout.

- Start: abertura do aplicativo.
- Decisão: verifica se o usuário já possui conta.
- Realizar Login / Realizar Cadastro: usuário existente faz login; usuário novo se cadastra e em seguida realiza o login.
- Dados Login corretos: validação das credenciais informadas.
- Tela de Início: tela principal, exibida após o login bem-sucedido.
- Decisão: a partir da Tela de Início, o usuário escolhe entre as funcionalidades disponíveis:
  - Menu superior → Notificações: acesso aos alertas de vacina.
  - Cadastrar nova criança → Preenchimento dos dados da criança: vincula uma nova criança à conta.
  - Carteira → Acesso às vacinas já tomadas e futuras vacinas a serem tomadas.
  - Histórico → Acesso a todo histórico das vacinas da criança.
  - Perfil → Editar dados do responsável.
- Logout: encerramento da sessão do usuário.

<img width="1275" height="451" alt="Captura de Tela 2026-09-01 às 17 39 51" src="https://github.com/user-attachments/assets/55a4498e-9e47-4625-a363-a9b08b54357f" />

Fluxograma completo disponível no Lucid: https://lucid.app/lucidchart/4952c34f-4c00-4d9f-87fc-1e153defd8cf/edit?page=0_0&invitationId=inv_c73649ea-46a8-4166-a7b2-881f89283781#

### 7.2. Wireframes Móveis:

Tela de Cadastro do usuário responsável pela criança:

<img width="340" height="609" alt="Captura de Tela 2026-09-01 às 17 43 34" src="https://github.com/user-attachments/assets/f9b44faf-ef0b-4f6f-babf-c6a58763df7c" />

Tela de Login:

<img width="371" height="639" alt="Captura de Tela 2026-09-01 às 17 45 03" src="https://github.com/user-attachments/assets/c79d915d-b706-46e5-9b8d-4122a68dd535" />

Tela para recuperar senha:

<img width="354" height="615" alt="Captura de Tela 2026-09-01 às 19 44 47" src="https://github.com/user-attachments/assets/080ee554-73d8-464b-ac1c-d64cb6b19919" />

Tela de início:

<img width="347" height="637" alt="image" src="https://github.com/user-attachments/assets/cb32949c-3c5a-4a89-acb6-4a2bbb9b1e28" />

Tela de cadastro da criança:

<img width="330" height="610" alt="image" src="https://github.com/user-attachments/assets/800d3be8-9296-4501-b386-5e8d7c04277f" />

Tela de anexos:

<img width="372" height="647" alt="image" src="https://github.com/user-attachments/assets/3b03cec4-eb32-4452-a5a0-272f39771fee" />

Tela de carteira de vacinas:

<img width="314" height="580" alt="Captura de Tela 2026-09-01 às 17 47 37" src="https://github.com/user-attachments/assets/551340a3-af15-48cd-89ff-dbef8dd20851" />

Tela de histórico de vacinação da criança:

<img width="324" height="567" alt="Captura de Tela 2026-09-01 às 17 48 12" src="https://github.com/user-attachments/assets/3c756304-167b-4422-9c54-c9d93ce21fa7" />

Tela de notificações do usuário:

<img width="1096" height="677" alt="image" src="https://github.com/user-attachments/assets/a2e92cb8-2037-44e3-aa87-bb39d703a4a8" />

Tela de perfil do usuário:

<img width="326" height="567" alt="Captura de Tela 2026-09-01 às 17 49 19" src="https://github.com/user-attachments/assets/d2423747-b8b8-4b7d-95cb-56c121faa6d3" />

Modal para editar dados do usuário:

<img width="302" height="513" alt="Captura de Tela 2026-09-01 às 17 50 01" src="https://github.com/user-attachments/assets/8038bc69-c825-4e55-a78a-66ed32e8fdfd" />

Protótipo completo no Figma: https://www.figma.com/design/FkAX4924u4wPcZiQU1MtWD/Protótipo-Carteirinha-Digital-Infantil?node-id=1-901&p=f&t=OKbaW3wiIk2UMy1y-0

---

# 8. Referências Acadêmicas e de Engenharia

ESTADO DE MINAS. Queda na cobertura vacinal de bebês acende alerta para 2026. Belo Horizonte, 20 jan. 2026. Disponível em: https://www.em.com.br/saude/2026/01/7336951-queda-na-cobertura-vacinal-de-bebes-acende-alerta-para-2026.html. Acesso em: 26 ago. 2026.
BRASIL. Lei nº 13.709, de 14 de agosto de 2018. Lei Geral de Proteção de Dados Pessoais (LGPD). Brasília, DF: Presidência da República, 2018. Disponível em: https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm. Acesso em: 26 ago. 2026.
INSTITUTO QUESTÃO DE CIÊNCIA; SOCIEDADE BRASILEIRA DE IMUNIZAÇÕES; FUNDO DAS NAÇÕES UNIDAS PARA A INFÂNCIA (UNICEF). Anuário VacinaBR 2025. [S. l.], 2025. Disponível em: https://www.unicef.org/brazil/relatorios/anuario-vacinabr-2025. Acesso em: 26 ago. 2026.
