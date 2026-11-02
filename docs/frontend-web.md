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

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa | Estudante Responsável | GitHub Username | Status de Entrega | Evidência/Seção Temática | Autoria Git |
| :---: | :---: | :---: | :--- | :--- | :---: | :---: | :--- | :---: |
| **H37b** | `T3.1` | `ATV3.1` | Configuração do Projeto Web (Create React App, Vite, etc.) | Melquizedeque S. Lobo | `zdekdev` | `✔️ Entregue` | [Instalação/README](../src/frontend/README.md) | [ ] |
| **H37b** | `T3.2` | `ATV3.1` | Estilização Global, Layout Base Responsivo e Temas (CSS) | [Luiz Felipe] | `felipeliquer` | `✔️ Entregue` | [Seção 1.2](#12-estilização-global-e-layout-base) | [ ] |
| **H37b** | `T3.3` | `ATV3.1` | Desenvolvimento das Telas Chaves (Home, Cadastro, Dashboards) | Melquizedeque S. Lobo | `zdekdev` | `📝 Em Progresso` | [Seção 2.1](#21-telas-implementadas) | [ ] |
| **H35b** | `T3.4` | `ATV3.1` | Consumo Assíncrono da API backend (Services HTTP / Axios) | [Luiz Felipe] | `felipeliquer` | `📝 Em Progresso` | [Seção 3.2](#32-servicos-de-chamada-a-api) | [ ] |
| **H37b** | `T3.5` | `ATV3.1` | Gerenciamento de Estado Global do Cliente (Auth, Rotas Privadas) | Melquizedeque S. Lobo | `zdekdev` | `✔️ Entregue` | [Seção 2.2](#22-rotas-e-estado-de-autenticacao) | [ ] |
| **H37c** | `T3.6` | `ATV3.2` | Desenvolvimento de Testes Modernos (Jest / Testing Library / Cypress) | [Melquizedeque S. Lobo] | `zdekdev` | `📝 Em Progresso` | [Seção 4.1](#41-arquivos-de-testes) | [ ] |
| **H35c** | `T3.7` | `ATV3.1` | Configuração de Build, Otimização (Assets, Caching) e Docker | [Nome do Aluno 1] | `username1` | `⌛ Não Iniciado` | [Seção 5.1](#51-conteinerisacao-da-aplicacao-web) | [ ] |
| **H37c** | `T3.8` | `ATV3.2` | Proposta de Implantação e Pipeline de CI/CD Web | [Nome do Aluno 5] | `username5` | `⌛ Não Iniciado` | [Seção 5.2](#52-proposta-de-infraestrutura-de-deploy-e-automacao-de-builds) | [ ] |

---

# 1. Escopo e Diretrizes da Interface Web

[Insira aqui uma breve introdução descrevendo o escopo técnico do produto Web que foi entregue. Qual framework visual principal foi adotado (ex: React com Vite, Angular, Vue), como a interface se conecta na topologia da sua rede distribuída e como as premissas de UX/UI foram priorizadas.]

## 1.1. Identidade Visual da Interface Web

O visual segue o protótipo do Figma da área do profissional de saúde. A interface usa um tema claro fixo, pensado para quem trabalha em uma UBS: leitura rápida, layout limpo e aparência confiável.

| Uso | Cor |
|---|---|
| Principal (logo, destaques) | `#1C6B6B` |
| Principal escura (títulos) | `#123F3F` |
| Sucesso (ex.: vacina em dia) | `#4BCAA1` |
| Alerta (ex.: vacina atrasada) | `#EE946B` |
| Fundo da tela | `#EFEFEF` |
| Cartões | `#FFFFFF` |
| Borda | `#E2E2E1` |
| Texto secundário | `#999995` |

As cores ficam em `src/frontend/lib/core/config/brand_colors.dart` (classe `ImuniColors`), para todas as telas usarem os mesmos valores.

**Tipografia:** fonte padrão do tema do Flutter, sem fonte personalizada nesta etapa.

**Componentes:** Flutter Web com a biblioteca Forui e os widgets Material, mais componentes próprios do projeto (seção 1.2).

## 1.2. Estilização Global e Layout Base

O tema é claro e fixo (`themeMode: ThemeMode.light` no `app.dart`) e as cores ficam em um só lugar, para todas as telas terem o mesmo visual. Criamos componentes reutilizáveis:

| Componente | Arquivo | Para que serve |
|---|---|---|
| `ImuniCard` | `lib/core/widgets/imuni_card.dart` | Cartão branco com borda e título opcional |
| `StatusBadge` | `lib/core/widgets/status_badge.dart` | Selo verde (ok) ou laranja (alerta) |
| `ImuniButton` | `lib/core/widgets/imuni_button.dart` | Botão principal ou secundário |
| `LayoutBase` | `lib/core/layout/layout_base.dart` | Moldura das telas internas: cabeçalho + conteúdo |

**Cabeçalho:** logo ImuniKids, campo de busca de criança por CPF e o perfil do profissional no canto direito (com "Meu perfil" e "Sair"). Ele se repete em todas as telas.

**Responsivo:** o conteúdo fica centralizado, com largura máxima de 1100 px, e rola na vertical. Em telas menores que 700 px, o nome do profissional some e fica só o ícone do perfil, para a busca ter espaço.

**Tela larga**

<img width="900" alt="Painel do profissional em tela larga, com cabeçalho e conteúdo centralizado" src="img/layout-base-largo.png" />

**Tela estreita**

<img width="400" alt="Painel do profissional em tela estreita, com busca e ícone do perfil" src="img/layout-base-estreito.png" />

---

# 2. Desenvolvimento de Páginas e Componentes

*(Esta seção atende diretamente à rubrica **H37b**)*

Abaixo detalhe como as interfaces visuais foram implementadas nos diretórios de código em [src/frontend/](src/frontend/).

## 2.1. Telas Implementadas

Descreva as telas desenvolvidas e como elas interagem com os fluxos operacionais planejados.

[Explique o funcionamento da tela, indicando os campos de controle e o que ocorre quando há a submissão de dados.]

*   **Página 1: Login do profissional**: Tela inicial do portal. Campos: **CNS** (15 dígitos; ao completar dispara `POST /api/v1/auth/profissional/consulta-cns` e exibe o nome do profissional), **Estabelecimento de saúde** (`FSelect` de CNES preenchido com os vínculos ativos retornados) e **Senha** (só habilita após escolher o CNES). Na submissão o formulário é validado e chama `POST /api/v1/auth/profissional/login` com CNS + CNES + senha; em caso de sucesso a sessão é persistida (`shared_preferences`) e o usuário segue para o painel, e em caso de erro a mensagem/`errorCode` do backend é exibida em um *toast*. O link **Primeiro acesso** abre a página 2.
*   **Página 2: Meu primeiro acesso**: Cadastro do profissional em `POST /api/v1/auth/profissional/primeiro-acesso`. Campos: **CNS** (validado no DATASUS via `consulta-cns` antes de liberar o restante), **Senha** (mínimo de 6 caracteres, mesmo limite do backend) e **Confirmar senha**. Não há campo de CNES: a conta é do CNS e vale para todos os estabelecimentos em que o profissional atua — o vínculo ativo retornado pela consulta é enviado apenas porque o backend confere o par CNS × CNES antes de gravar. Na submissão valida-se senha/confirmação e a conta é criada (201); o retorno leva de volta ao login com o CNS preenchido e um *toast* de sucesso, enquanto `409 CONTA_JA_EXISTE` orienta a usar o login.
*   **Página 3: Dashboard de Soluções**: ...

*Insira ou anexe Screenshots funcionais do sistema rodando:*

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

*(Esta seção atende diretamente à rubrica **H35b**)*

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

[Cole ou indique o trecho de código ou arquivo de configuração onde as requisições assíncronas são configuradas de forma centralizada (ex: `api.ts` usando Axios com suas URLs base de endpoints e injetando cabeçalhos de autenticação).]

---

# 4. Estratégia e Relatório de Testes Web

*(Esta seção atende diretamente à rubrica **H37c**)*

[Descreva como a qualidade da interface e a resiliência a bugs foram validadas no projeto Web. Indique que ferramentas foram aplicadas para rodar os testes localmente.]

## 4.1. Arquivos de Testes

- **Ferramenta de Asserção de Interface**: `flutter_test` (widget tests) e `MockClient` do `package:http/testing` para simular o backend sem rede.
- **Comando de Execução**: `flutter test` (executado em `src/frontend/`).

Arquivos: [test/widget_test.dart](../src/frontend/test/widget_test.dart), [test/profissional_api_test.dart](../src/frontend/test/profissional_api_test.dart) e [test/app_session_test.dart](../src/frontend/test/app_session_test.dart).

### Tabela de Cobertura de Testes Web:

| Componente Web | Tipo de Teste (Unitário/E2E) | Cenário de Teste Validado | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Tela de Login** | Unitário (widget) | Renderiza título, campos CNS/estabelecimento/senha, botão Entrar e o bloco de dados de teste; clicar em Entrar sem CNS mostra o aviso "Informe os 15 dígitos do CNS" sem chamar a rede | ✔️ Passou |
| **Link de Primeiro acesso** | Unitário (widget) | Tocar no link abre a tela de cadastro com os campos CNS, Confirmar senha e o botão "Criar acesso" | ✔️ Passou |
| **API — consulta-cns** | Unitário | 200 desserializa nome e vínculos; 400 lança `ApiException` com `CNS_INVALIDO` | ✔️ Passou |
| **API — login** | Unitário | 401 lança `ApiException` com `CREDENCIAIS_INVALIDAS` | ✔️ Passou |
| **API — primeiro acesso** | Unitário | 201 desserializa a conta criada e envia o corpo esperado; 409 lança `ApiException` com `CONTA_JA_EXISTE` | ✔️ Passou |
| **Sessão do profissional** | Unitário | Grava e reconstrói a sessão; devolve nulo quando expirada ou sem registro; limpar apaga os dados | ✔️ Passou |

**Resultado: 11 testes, todos passando** (`flutter test` → `All tests passed!`).

---

# 5. Instruções de Implantação e DevOps Web

*(Esta seção atende diretamente à rubrica **H35c**)*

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

1. **NIELSEN, Jakob**. *Projetando Websites*: Usabilidade Desenvolvido por Jakob Nielsen. Rio de Janeiro: Campus, 2000.
2. **KRUG, Steve**. *Não me faça pensar*: Uma abordagem de bom senso à usabilidade na Web. Rio de Janeiro: Alta Books, 2014.
3. [Adicione referências de documentação oficial de frameworks e CSS utilizados].

