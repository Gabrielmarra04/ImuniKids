# 🏗️ Etapa 1: Contexto e Planejamento da Solução Distribuída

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

| Semana | Etapa | Atividade Prevista |
| :---: | :---: | :--- |
| 1 | 1 | Apresentação do Projeto |
| 2 | 1 | Definição dos Temas e Organização dos Grupos |
| 3 | 1 | Especificações do Projeto |
| 4 | 1 | Arquitetura da Solução |
| 5 | 2 | Desenvolvimento de Funcionalidades - API (inclui apresentação da Etapa 1) |
| 6 | 2 | Desenvolvimento de Funcionalidades - API |
| 7 | 2 | Desenvolvimento de Funcionalidades - API |
| 8 | 2 | Desenvolvimento de Funcionalidades - API |
| 9 | 2 | Testes - API |
| 10 | 3 | Desenvolvimento de Funcionalidades - Web (inclui apresentação da Etapa 2) |
| 11 | 3 | Desenvolvimento de Funcionalidades - Web |
| 12 | 3 | Desenvolvimento de Funcionalidades - Web |
| 13 | 3 | Testes - Front-End Web |
| 14 | 4 | Desenvolvimento de Funcionalidades - Mobile (inclui apresentação da Etapa 3) |
| 15 | 4 | Desenvolvimento de Funcionalidades - Mobile |
| 16 | 4 | Desenvolvimento de Funcionalidades - Mobile |
| 17 | 4 | Testes - Front-End Mobile |
| 18 | 5 | Apresentação Final do Projeto |

*As Semanas 1 e 2 não possuem tarefa de documentação associada (organização inicial do grupo e apresentação do projeto).*

---

## 📅 QUADRO DE CONTRIBUIÇÃO REAL (ETAPA 1)

**Atenção alunos:** Preencham esta tabela para atualizar o andamento das tarefas e quem foi o responsável por cada entrega. Garanta que o nome, usuário do GitHub e o link para a seção onde está o seu trabalho estejam devidamente preenchidos.

- **Status admitidos**: `⌛ Não Iniciado` | `📝 Em Progresso` | `✔️ Entregue`
- **Autoria Git**: Indica se há commits desse estudante modificando a seção correspondente.

**Atividades Semanais desta Etapa** (ver [Cronograma do Semestre](#-cronograma-do-semestre-semana--periodo)):
- `ATV1.1` — Especificações do Projeto (Semana 3)
- `ATV1.2` — Arquitetura da Solução (Semana 4)

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa | Estudante Responsável | GitHub Username | Status de Entrega | Evidência/Seção Temática | Autoria Git |
| :---: | :---: | :---: | :--- | :--- | :---: | :---: | :--- | :---: |
| **H26a** | `T1.1` | `ATV1.1` | Definição do Problema, Objetivos e Justificativa | [Gabriel Yuri] | `Gabrielmarra04` | `✔️ Entregue` | [Seção 1](#11-problema-objetivos-e-justificativa) | [ ] |
| **H34a** | `T1.2` | `ATV1.1` | Descrição das Personas e Mapa de Stakeholders | [Gabriel Yuri] | `Gabrielmarra04` | `✔️ Entregue` | [Seção 1.2](#12-personas-e-stakeholders) | [ ] |
| **H34a** | `T1.3` | `ATV1.1` | Definição de Requisitos Funcionais e Priorização | [Nome do Aluno 3] | `username3` | `⌛ Não Iniciado` | [Seção 2.1](#21-requisitos-funcionais-e-não-funcionais) | [ ] |
| **H34a** | `T1.4` | `ATV1.1` | Catálogo de Serviços Web e Acordos de SLA | [Nome do Aluno 1] | `username1` | `⌛ Não Iniciado` | [Seção 3.0](#-catalogo-de-servicos-web) | [ ] |
| **H35a** | `T1.5` | `ATV1.2` | Diagrama de Componentes Físico e Lógico da Solução | [Nome do Aluno 4] | `username4` | `⌛ Não Iniciado` | [Seção 4.1](#41-diagrama-de-arquitetura) | [ ] |
| **H35a** | `T1.6` | `ATV1.2` | Definição das Tecnologias Distribuídas e Hospedagem | [Nome do Aluno 5] | `username5` | `⌛ Não Iniciado` | [Seção 4.2](#42-tecnologias-e-hospedagem) | [ ] |
| **H36a** | `T1.7` | `ATV1.2` | Especificação de Contratos de API (Endpoints/Verbos) | [Nome do Aluno 6] | `username6` | `⌛ Não Iniciado` | [Seção 5.0](#-especificacao-de-contratos-de-apis) | [ ] |
| **H37a** | `T1.8` | `ATV1.2` | Wireframes do Frontend Web e Fluxograma de Navegação | [Nome do Aluno 3] | `username3` | `⌛ Não Iniciado` | [Seção 6.0](#-projeto-do-frontend-web) | [ ] |
| **H38a** | `T1.9` | `ATV1.2` | Wireframes do Frontend Móvel e Fluxo de Gestos | [Nome do Aluno 2] | `username2` | `⌛ Não Iniciado` | [Seção 7.0](#-projeto-do-frontend-movel) | [ ] |

---

# 1. Introdução e Contexto

Os primeiros anos de vida são um período crítico para a saúde da criança: é quando se concentra a maior parte do calendário vacinal, quando o crescimento físico é mais acelerado e quando se consolidam os marcos do desenvolvimento neuropsicomotor (habilidades motoras, cognitivas, de linguagem e sociais que servem de referência para identificar precocemente eventuais atrasos ou necessidades de intervenção). No Brasil, esse acompanhamento é historicamente registrado na Caderneta de Saúde da Criança, documento físico que reúne o histórico vacinal, os dados de crescimento e os resultados das triagens neonatais (testes do pezinho, olhinho, orelhinha, coraçãozinho e linguinha) realizados já na primeira semana de vida.

A “Carteira Infantil Digital” nasce da proposta de digitalizar esse acompanhamento, aproximando famílias e profissionais de saúde por meio de dois canais integrados: um aplicativo mobile, onde o responsável consulta o histórico completo da criança e recebe lembretes sobre vacinas e consultas próximas, e um painel web, utilizado pelos postos de saúde para registrar cada atendimento, vacinação, crescimento, triagens neonatais e marcos do desenvolvimento. Este documento apresenta a especificação técnica inicial desse sistema, desenvolvido como projeto acadêmico do curso de Análise e Desenvolvimento de Sistemas, utilizando C# no backend, Flutter no frontend (Web e Mobile) e MongoDB como banco de dados.

## 1.1. Problema, Objetivos e Justificativa

### O Problema
O acompanhamento da saúde da criança nos primeiros anos de vida, em especial o cumprimento do calendário vacinal, o monitoramento do crescimento e dos marcos do desenvolvimento neuropsicomotor, depende no modelo atual, quase inteiramente do cartão de vacinação físico e do prontuário em papel mantido pelo posto de saúde.
  
### Objetivo Geral
Desenvolver uma solução distribuída (Web e Mobile) que digitalize o acompanhamento da saúde da criança de 0 a 9 anos, integrando o registro de vacinação, crescimento, triagens neonatais e marcos do desenvolvimento neuropsicomotor entre os postos de saúde e os responsáveis pela criança.

#### Objetivos Críticos Específicos 
  1. Prover uma API RESTful centralizada (C#) que sirva de fonte única de dados para os clientes Web e Mobile, garantindo que qualquer registro feito pelo posto de saúde seja refletido de forma consistente e íntegra no aplicativo do responsável.
  2. Disponibilizar ao responsável, via aplicativo móvel (Flutter), o cadastro de suas crianças e o cartão digital da criança com histórico de vacinas, crescimento e desenvolvimento, incluindo notificações proativas sobre doses e consultas próximas.
  3. Disponibilizar aos profissionais de saúde, via painel Web (Flutter Web) o registro de atendimentos (vacinação, crescimento, triagens neonatais e marcos do desenvolvimento) e a criação de alertas personalizados de campanhas de vacinação.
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
- **Como a Solução o Ajuda**: utiliza um painel web centralizado onde registra rapidamente vacina, crescimento, triagem ou marco do desenvolvimento em poucos cliques, com o histórico completo da criança sempre visível na tela de acordo com a permissão liberada pelo responsável.

### Mapa de Interesses dos Stakeholders:
- **Stakeholders Diretos (Atores principais)**: responsáveis (usuários do aplicativo mobile), profissionais de saúde (usuários do painel web) e administrador do sistema (gestão de catálogos e postos).
- **Stakeholders Indiretos (Quem é alterado pelo sistema)**: gestores municipais de saúde, interessados em indicadores agregados de cobertura vacinal e desenvolvimento infantil; equipe de infraestrutura/TI responsável pela manutenção dos serviços na nuvem.

---

# 2. Especificações do Projeto

## 2.1. Requisitos Funcionais e Não Funcionais

### Requisitos Funcionais (RF)

| ID | Descrição do Requisito | Canal Prático (Onde ocorre?) | Prioridade | Rubrica Associada |
| :---: | :--- | :---: | :---: | :---: |
| `RF-101` | [Ex: Permitir que o gestor despache uma frota de entregadores] | Web | Alta | `H37a` |
| `RF-102` | [Ex: Permitir que o entregador de campo aceite a corrida] | Móvel | Alta | `H38a` |
| `RF-103` | [Ex: Expor serviços de geolocalização sincronizados] | API / Backend | Alta | `H36a` |

### Requisitos Não Funcionais (RNF)

| ID | Descrição do Requisito Técnico | Categoria | Prioridade | Rubrica Associada |
| :---: | :--- | :---: | :---: | :---: |
| `RNF-201` | [Ex: Sincronização offline-first das corridas no cliente móvel] | Disponibilidade | Alta | `H38a`, `H35a` |
| `RNF-202` | [Ex: Tempo de resposta para requisições de leitura menor que 1.5s] | Desempenho | Alta | `H36a`, `H35a` |

---

# 3. Catálogo de Serviços Web

*(Esta seção atende diretamente à rubrica **H34a**)*

[Análise técnica de como a lógica de TI será gerenciada. No contexto de Aplicações Distribuídas, descreva quais serviços do sistema são executados como processos independentes ou acoplados].

Use a tabela abaixo para mapear a Gestão de Serviços de TI que o grupo irá disponibilizar:

| Serviço de TI | Canal de Comunicação | Nível de Serviço (SLA) Esperado | Mecanismo de Monitoração | Responsável |
| :--- | :---: | :---: | :--- | :---: |
| **Serviço de Autenticação Centralizado (Identity)** | JSON / HTTPS | 99.9% de uptime / Up em < 2s pós queda | LOGs de Auditoria / Middleware de telemetria | [Nome do Aluno] |
| **Serviço de Processamento de Pagamento** | Mensageria / AMQP | Processamento em no máximo 10 segundos | Fila Morta (Dead Letter Queues) | [Nome do Aluno] |
| **Serviço de Geolocalização em Tempo Real** | WebSockets | Latência máxima de sincronismo < 300ms | Heartbeats a cada 5 segundos | [Nome do Aluno] |

---

# 4. Arquitetura da Solução

*(Esta seção atende diretamente à rubrica **H35a**)*

## 4.1. Diagrama de Arquitetura

[Insira aqui o link ou imagem do Diagrama de Componentes que demonstra fisicamente a distribuição do seu sistema. Mostre o fluxo de chamadas entre as interfaces Web e Mobile passando pelo API Gateway/API Backend, e a consequente comunicação com Bancos de Dados e Serviços de mensageria ou serviços externos.]

```mermaid
graph TD
    subgraph Clientes [Camada de Interface]
        Web[Interface Web: React/Vue/HTML]
        Mobile[Interface Móvel: React Native/Flutter]
    end

    subgraph Roteamente [API Gateway / Roteador]
        GW[Serviço Gateway / Proxy Reverso]
    end

    subgraph Backend [Serviços Distribuídos]
        Auth[Serviço de Autenticação - JWT]
        Core[API Principal - Lógica de Negócio]
        Notif[Serviço Assíncrono de Notificação]
    end

    subgraph Dados [Camada de Dados]
        DB[Banco de Dados Relacionado: SQL Server/Postgres]
        NoSQL[Banco Chave-Valor: Redis ou MongoDB]
    end

    Web -->|HTTPS| GW
    Mobile -->|HTTPS / WSS| GW
    GW -->|Internal Route| Auth
    GW -->|Internal Route| Core
    Core -->|Event/PubSub| Notif
    Auth -->|Queries| DB
    Core -->|Queries| DB
    Core -->|Caching| NoSQL
```

---

## 4.2. Tecnologias e Hospedagem

Descreva e justifique as escolhas da pilha de desenvolvimento distribuída:

* **Backend / API**: [Ex: Node.js (TypeScript) ou .NET 8 (C#) ou Spring Boot (Java)]. *Justificativa técnica baseada em performance concorrente.*
* **Frontend Web**: [Ex: React ou Angular]. *Justificativa com foco no dinamismo e Single Page Application.*
* **Frontend Móvel**: [Ex: React Native via Expo]. *Enquadramento das características nativas necessárias (câmera, sensores, offline).*
* **Banco de Dados**: [Ex: PostgreSQL e Redis]. *Papel de persistência relacional ácida e cache em memória distributed.*
* **Hospedagem em Nuvem**: [Ex: AWS para API e Banco de Dados, Vercel para interface Web, e Expo Go / APK para Mobile].

---

# 5. Especificação de Contratos de APIs

*(Esta seção atende diretamente à rubrica **H36a**)*

[Definição formal dos endpoints chaves de comunicação que servirão para o desenvolvimento na Etapa 2.]

### Endpoint Exemplo 1: Autenticação de Usuários (`/api/v1/auth/login`)
- **Método**: `POST`
- **Payload de Requisição**:
  ```json
  {
    "email": "user@pucminas.br",
    "password": "hashed_password"
  }
  ```
- **Resposta Sucesso (`200 OK`)**:
  ```json
  {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expiresIn": 3600,
    "user": { "id": 123, "nome": "Aluno Exemplar", "funcao": "admin" }
  }
  ```

### Endpoint Exemplo 2: Recuperação de Dados do Usuário (`/api/v1/users/{id}`)
- **Método**: `GET`
- ...

---

# 6. Projeto do Frontend Web

*(Esta seção atende diretamente à rubrica **H37a**)*

[Aqui o grupo deve descrever as interações que o usuário do canal Web executará de forma responsiva.]

### 6.1. Relação de Telas do Sistema Web:
- **Tela 1: Dashboard Administrativo**: [Descreva que informações e gráficos estarão expostos na console]
- **Tela 2: Cadastro de Entidades**: ...

### 6.2. Wireframes Web:
[Insira aqui os esboços que demonstram visualmente os layouts desktop, explicando onde haverá consumo assíncrono das APIs mapeadas]

---

# 7. Projeto do Frontend Móvel

*(Esta seção atende diretamente à rubrica **H38a**)*

[Aqui deve ser demonstrada a preocupação espacial e gestual exclusiva do ecossistema móvel.]

### 7.1. Fluxograma de Navegação (Navegabilidade):
- **Tela 1: Tela de Entrada e Login**: [Explique o formulário nativo]
- **Tela 2: Tela Principal com Mapa / Listagem Interativa**: ...

### 7.2. Wireframes Móveis:
[Insira aqui o link ou imagens dos wireframes desenhados para telefones. Demonstre usabilidade focada em uma mão, menus hamburguer, navegação por guias (tabs) e comportamentos de transição de tela.]

---

# 8. Referências Acadêmicas e de Engenharia

ESTADO DE MINAS. Queda na cobertura vacinal de bebês acende alerta para 2026. Belo Horizonte, 20 jan. 2026. Disponível em: https://www.em.com.br/saude/2026/01/7336951-queda-na-cobertura-vacinal-de-bebes-acende-alerta-para-2026.html. Acesso em: 26 ago. 2026.
BRASIL. Lei nº 13.709, de 14 de agosto de 2018. Lei Geral de Proteção de Dados Pessoais (LGPD). Brasília, DF: Presidência da República, 2018. Disponível em: https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm. Acesso em: 26 ago. 2026.
INSTITUTO QUESTÃO DE CIÊNCIA; SOCIEDADE BRASILEIRA DE IMUNIZAÇÕES; FUNDO DAS NAÇÕES UNIDAS PARA A INFÂNCIA (UNICEF). Anuário VacinaBR 2025. [S. l.], 2025. Disponível em: https://www.unicef.org/brazil/relatorios/anuario-vacinabr-2025. Acesso em: 26 ago. 2026.
