# 📱 Etapa 4: Interface Móvel Integrada (Front-end Móvel)

Este documento serve como diretriz mestre de interface e repositório de evidências para a **Etapa 4: Desenvolvimento do Front-end Móvel**. Ele foi estruturado para orientar o desenvolvimento prático do aplicativo móvel híbrido ou nativo e permitir o acompanhamento e a auto-gestão das atividades pelos alunos.

---

## 🎯 Rubricas de Avaliação desta Etapa

Ao final desta Etapa, cada aluno será avaliado individualmente nestas 6 competências (incluindo oportunidades de desenvolvimento e reavaliação):

1. **H21c-ADS-CST - Aplicar corretamente os padrões de codificação para o desenvolvimento da aplicação móbile.**: Gerenciar e documentar serviços de TI, de forma clara e objetiva (Reavaliação teórica e prática a partir do gerenciamento de serviços no frontend móvel em [src/mobile/](../src/mobile/)).
2. **H23e-ADS-CST - Implementar o projeto de interface e o fluxo de telas do sistema de uma aplicação móbile.**: Desenvolver uma arquitetura de aplicação distribuída (Integração dinâmica do aplicativo móvel com as APIs do backend distribuído desenvolvidas na Etapa 2, medido no código em [src/mobile/](../src/mobile/) e na seção [Conectividade e Integração de Dados Móveis](#3-conectividade-e-integracao-de-dados-moveis)).
3. **H24d-ADS-CST - Elaborar e documentar o projeto de interface e o fluxo de telas do sistema de uma aplicação móbile.**: Gerenciar uma arquitetura de aplicação distribuída, testando, implantando e avaliando a solução (Processo de modelagem de empacotamento, automação teórica de builds nativos e emulação local, medido na seção [Instruções de Implantação e DevOps Móvel](#5-instrucoes-de-implantacao-e-devops-movel)).
4. **H27c-ADS-CST - Desenvolver testes de sistema.**: Gerenciar uma aplicação móvel, testando, implantando e avaliando a solução (Escrita de suítes de testes unitários móveis, testes de interface móvel ou evidências instrumentadas de emulação bem-sucedida, medido na seção [Estratégia e Relatório de Testes Móveis](#4-estrategia-e-relatorio-de-testes-moveis)).

---

## 📅 QUADRO DE CONTRIBUIÇÃO REAL (ETAPA 4)

**Atenção alunos:** Preencham esta tabela para atualizar o andamento das tarefas e quem foi o responsável técnico pela construção do Front-end Móvel. Os nomes, usuários e links de evidências devem corresponder aos entregáveis em [src/mobile/](../src/mobile/).

- **Status admitidos**: `⌛ Não Iniciado` | `📝 Em Progresso` | `✔️ Entregue`
- **Autoria Git**: Indica se há commits desse estudante nos arquivos da tarefa.

**Atividades Semanais desta Etapa** (ver [Cronograma do Semestre](contexto.md#-cronograma-do-semestre-semana--periodo)):
- `ATV4.1` — Desenvolvimento de Funcionalidades - Mobile (Semanas 14 a 16)
- `ATV4.2` — Testes - Front-End Mobile (Semana 17)

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa | Estudante Responsável | GitHub Username | Status de Entrega | Evidência/Seção Temática | Autoria Git |
| :---: | :---: | :---: | :--- | :--- | :---: | :---: | :--- | :---: |
| **H38b** | `T4.1` | `ATV4.1` | Configuração Inicial e Estrutura do App (Expo, Flutter CLI, etc.) | Melquizedeque S. Lobo | `zdekdev` | `✔️ Entregue` | [Instalação/README](../src/mobile/README.md) | [ ] |
| **H38b** | `T4.2` | `ATV4.1` | Desenvolvimento da Navegação Nativa (Tabs, Drawer, Stack) | [Nome do Aluno 2] | `username2` | `⌛ Não Iniciado` | [Seção 2.1](#21-telas-desenvolvidas-e-fluxos-de-gestos) | [ ] |
| **H38b** | `T4.3` | `ATV4.1` | Implementação das Interfaces de Usuário Principais do App | [Nome do Aluno 3] | `username3` | `⌛ Não Iniciado` | [Seção 2.1](#21-telas-desenvolvidas-e-fluxos-de-gestos) | [ ] |
| **H38b** | `T4.4` | `ATV4.1` | Integração com Recursos Físicos (GPS, Câmera, Local Storage) | [Nome do Aluno 4] | `username4` | `⌛ Não Iniciado` | [Seção 2.2](#22-integracao-de-hardware-e-recursos-nativos) | [ ] |
| **H35b** | `T4.5` | `ATV4.1` | Sincronismo Remoto das Rota de APIs no Mobile (Axios, Offline-First)| [Nome do Aluno 5] | `username5` | `⌛ Não Iniciado` | [Seção 3.2](#32-servico-de-integracao-de-rede) | [ ] |
| **H38c** | `T4.6` | `ATV4.2` | Desenvolvimento de Testes Móveis de Componentes ou Usabilidade | [Nome do Aluno 6] | `username6` | `⌛ Não Iniciado` | [Seção 4.1](#41-suite-de-testes-mobile) | [ ] |
| **H35c** | `T4.7` | `ATV4.1` | Proposta de Pipeline de Build Móvel e Provisionamento | [Nome do Aluno 1] | `username1` | `⌛ Não Iniciado` | [Seção 5.1](#51-proposta-de-pipeline-de-build-e-empacotamento-nativo) | [ ] |
| **H38c** | `T4.8` | `ATV4.2` | Roteiro de Emulação e Instruções de Execução Local do App | [Nome do Aluno 5] | `username5` | `⌛ Não Iniciado` | [Seção 5.2](#52-disponibilizacao-de-ambiente-de-teste-e-emulacao-local) | [ ] |

---

# 1. Escopo e Diretrizes da Interface Móvel

[Insira aqui uma breve descrição do escopo técnico do produto móvel que foi entregue. Qual tecnologia de desenvolvimento híbrido ou nativo foi adotada (ex: React Native com Expo, Flutter), como o aplicativo móvel interage com o ecossistema distribuído de APIs e quais foram os pilares de usabilidade focados no contexto touch (gestos, acessibilidade, facilidade de uso com uma mão).]

---

# 2. Desenvolvimento de Telas e Sensores Móveis

*(Esta seção atende diretamente à rubrica **H38b**)*

Abaixo detalhe como as interfaces visuais e os comportamentos nativos físicos foram implementados nos diretórios de código em [src/mobile/](../src/mobile/).

## 2.1. Telas Desenvolvidas e Fluxos de Gestos

Descreva as telas desenvolvidas e como o encadeamento de fluxo de gestos foi construído na prática.

*   **Página 1: Login / Autenticação Móvel**: o app abre nesta tela quando não há sessão válida, com os campos **E-mail** e **Senha** (com botão de mostrar/ocultar). Ao tocar em **Entrar**, os campos são validados, o app envia `POST /api/v1/auth/responsavel/login` e, com credenciais válidas, persiste a sessão e abre a tela inicial; em caso de falha, exibe um aviso e permanece na tela.
*   **Página 2: Cadastro de responsável (Criar conta, RF-102)**: aberta pelo link **Criar conta** no login, reúne nome, CPF, parentesco (`FSelect` com opções predefinidas), e-mail, telefone, senha e confirmação, validando os mesmos limites do backend. Em **Criar conta**, envia `POST /api/v1/auth/responsavel/cadastro`; com `201` volta ao login com o e-mail preenchido e `400`/`409` viram aviso em `FToast`. Botão de voltar, link **Já tenho conta · Entrar** e gesto nativo retornam ao login.
*   **Página 3: Visualizador Operacional com Mapa / GPS**: ...

*Insira ou anexe Screenshots funcionais do aplicativo rodando em um emulador ou aparelho real:*
```
[Insira aqui fotos/capturas do app móvel para evidência física de telas e transições]
```

**Evidências capturadas em aparelho real (realme RMX3081, Android 13):**

<img width="300" alt="Tela de login do responsável: marca ImuniKids, campos de e-mail e senha, botão Entrar e link Criar conta" src="./img/mobile-login.png" />

<img width="300" alt="Tela Criar conta: app bar com voltar e título, formulário de nome, CPF, parentesco, e-mail, telefone e senhas" src="./img/mobile-cadastro.png" />

<img width="300" alt="Select de parentesco aberto com as opções Mãe, Pai, Avó, Avô, Tia, Tio e Irmã" src="./img/mobile-cadastro-parentesco.png" />

## 2.2. Integração de Hardware e Recursos Nativos

[Descreva de forma detalhada de que maneira o aplicativo faz uso ou integra componentes físicos do smartphone. Explique a lógica de códigos para ler dados de: Geolocalização/GPS (como rastreio em tempo real), Câmera/Leitor de código de barras, Armazenamento local leve para modo offline (AsyncStorage, SQLite) ou notificações push.]

---

# 3. Conectividade e Integração de Dados Móveis

*(Esta seção atende diretamente à rubrica **H35b**)*

## 3.1. Arquitetura de Comunicação Síncrona / Assíncrona

```mermaid
sequenceDiagram
    participant Mobile as App Mobile (Celular)
    participant localDB as SQLite / AsyncStorage
    participant Backend as API Gateway (Backend)
    
    Mobile->>localDB: Consulta dados salvos offline
    Mobile->>Backend: Envia requisição com dados locais (POST /api/v1/sync)
    alt Sem Conexão de Rede
        Backend--xMobile: Falha de Rede (Timeout)
        Mobile->>localDB: Armazena requisição na fila offline
    else Conexão Ativa
        Backend-->>Mobile: Retorna Sucesso (201 Sincronizado)
        Mobile->>localDB: Limpa fila local de sincronismo
    end
```

## 3.2. Serviço de Integração de Rede

[Descreva como o serviço de chamada à API web trata as oscilações de conectividade de rede características dos dispositivos celulares (re-tentativas automáticas, timeout, ou interceptador de requisições de JWT).]


**ApiClient e VacinacaoApi (T4.5, RF-105).** As chamadas ao backend, além do login, passam pelo `ApiClient` (`lib/core/api/api_client.dart`). Ele:

- monta a URL com o endereço do servidor (`baseUrl`);
- envia o token JWT no cabeçalho `Authorization` quando há sessão;
- espera no máximo 30 segundos por resposta;
- transforma os erros do servidor em `ApiException`, com `statusCode`, `errorCode` e `message`.

A `VacinacaoApi` usa o `ApiClient` para buscar as vacinas aplicadas da criança (`GET /api/v1/crianca/{criancaId}/vacinacao`). Essa lista é usada no histórico (RF-104) e para calcular a próxima dose (RF-105).

**Calendário vacinal e próxima dose (T4.5, RF-105).** A próxima dose é calculada no próprio app, sem endpoint novo no backend:

- `calendario_vacinal.dart` guarda as vacinas do calendário e a idade (em meses) em que cada dose deve ser tomada;
- `situacao_calendario.dart` calcula a data prevista de cada dose a partir da data de nascimento e compara com o histórico vindo da `VacinacaoApi` (pelo nome da vacina e da dose);
- cada dose fica como `aplicada`, `atrasada` (data prevista já passou) ou `pendente` (data ainda vai chegar), e a lista é ordenada pela data prevista;
- a próxima dose é a primeira da lista que ainda não foi aplicada. Se houver dose atrasada, ela vem primeiro. Se todas estiverem aplicadas, não há próxima dose.

---

# 4. Estratégia e Relatório de Testes Móveis

*(Esta seção atende diretamente à rubrica **H38c**)*

[Explique a abordagem de testes focados na usabilidade móvel. Se houveram testes automatizados de componentes ou testes dinâmicos de renderização física, detalhe localmente.]

A estratégia combina testes automatizados no Flutter com validação instrumentada em aparelho real. Os automatizados cobrem os contratos das APIs de login e de cadastro, a persistência da sessão e a renderização/validação das telas de login e de cadastro, sem depender de rede (descoberta do servidor e cliente HTTP isolados). A validação ponta a ponta foi feita em aparelho Android real (realme RMX3081): descoberta do servidor na rede Wi-Fi, login contra o backend em Docker, reabertura do app direto no painel, logout, navegação até o cadastro, seleção de parentesco e validação dos campos do formulário.

## 4.1. Suíte de Testes Mobile

- **Ferramenta de Teste Utilizada**: `flutter_test` (SDK do Flutter), com `MockClient` do pacote `http` e `InMemorySharedPreferencesAsync` para isolar rede e armazenamento.
- **Comando de Execução**: `flutter test` (análise estática com `flutter analyze`).
- **Resultado da última execução**: 30 testes, todos passando; `flutter analyze` sem issues.

### Tabela de Cobertura de Testes Mobile:

| Tela / Módulo Móvel | Tipo de Teste (Unitário/Instrumentado) | Comportamento Validado | Status da Suíte |
| :--- | :--- | :--- | :---: |
| **Tela de Login** | Componente (widget test) | Renderização dos campos, validação de e-mail/senha vazios sem acesso à rede, navegação ao cadastro pelo link "Criar conta" e layout em tela pequena (320×568) | ✔️ Passou |
| **Tela de Criar conta** | Componente (widget test) | Renderização do app bar e dos campos (incluindo o `FSelect` de parentesco), validação de todos os campos sem acesso à rede e layout em tela pequena (320×568) | ✔️ Passou |
| **AuthApi** | Unitário | Login: payload e tratamento de 200/400/401 (`ApiException`). Cadastro: payload e tratamento de 201/409/400 | ✔️ Passou |
| **AppSession** | Unitário | Persistência, expiração, registro inválido e logout | ✔️ Passou |
| **Fluxo de login (ponta a ponta)** | Instrumentado (manual, via adb) | Descoberta do servidor, login real no backend Docker, reabertura direto no painel e logout | ✔️ Passou |
| **Fluxo de cadastro (ponta a ponta)** | Instrumentado (manual, via adb) | Navegação login → criar conta, abertura do select de parentesco e validação dos campos no aparelho | ✔️ Passou |
| **ApiClient** | Unitário | Token no cabeçalho, corpo JSON no POST, `204` sem corpo, 401 com e sem token (`aoSessaoExpirada`), 403 com `errorCode` e resposta que não é JSON | ✔️ Passou |
| **VacinacaoApi** | Unitário | GET na rota da criança com token, lista de vacinas, lista vazia, resposta inesperada, 403 e 401 | ✔️ Passou |
| **Calendário vacinal** | Unitário | `somarMeses` (fim do mês), situação de cada dose (aplicada, atrasada, pendente) e escolha da próxima dose | ✔️ Passou |

---

# 5. Instruções de Implantação e DevOps Móvel

*(Esta seção atende diretamente à rubrica **H35c**)*

Abaixo detalhe conceitualmente como o aplicativo móvel é empacotado e disponibilizado para testes locais. **Nota:** Não há cobrança de envio do aplicativo móvel para lojas reais (App Store / Google Play); a avaliação baseia-se na proposta teórica de automação de builds e nas instruções de execução local/emulação.

## 5.1. Proposta de Pipeline de Build e Empacotamento Nativo

[Instruções teóricas de como configurar o empacotamento automatizado do app. Explique como seria planejado o pipeline de automação para gerar artefatos de teste (.apk, .ipa) ou usar canais modernos de nuvem para compilação.]

- **Modelo de Pipeline de Build Móvel**: (Ex: Configuração de build utilizando `Expo Application Services (EAS Build)`, `Fastlane` ou workflows do `GitHub Actions` compilando com Gradle locais/nuvem).

---

## 5.2. Disponibilização de Ambiente de Teste e Emulação Local

- **Canal de Execução de Teste**: (Ex: Como rodar localmente com `Expo Go QR Code` ou gerando builds de desenvolvimento locais).
- **Instruções de Emulação**: Descreva o passo a passo necessário para que um desenvolvedor consiga clonar o projeto a partir de `[src/mobile/](../src/mobile/)`, configurar as variáveis de backend no emulador local e testar o app em dispositivos ou emuladores locais (Android Studio / iOS Simulator).

---

# 6. Referências Acadêmicas e de Engenharia

[Registre os livros, manuais ou diretrizes de design móvel utilizados (ex: Material Design da Google ou Human Interface Guidelines da Apple).]

1. **GOOGLE**. *Material Design Guidelines*. Disponível em: <https://m3.material.io/>.
2. **APPLE**. *Human Interface Guidelines*. Disponível em: <https://developer.apple.com/design/human-interface-guidelines/>.
3. [Adicione referências de manuais e documentações oficiais das tecnologias híbridas ou nativas aplicadas].

