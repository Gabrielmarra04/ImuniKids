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
|      **H37b**      |  `T3.3`   |     `ATV3.1`      | Desenvolvimento das Telas Chaves (Home, Cadastro, Dashboards)         | Todos                   |    `Todos`      |   `✔️ Entregue`     | [Seção 2.1](#21-telas-implementadas)                                        |     [ ]     |
|      **H35b**      |  `T3.4`   |     `ATV3.1`      | Consumo Assíncrono da API backend (Services HTTP / Axios)             | Todos                   |    `Todos`      | `✔️ Entregue` | [Seção 3.2](#32-servicos-de-chamada-a-api)                                  |     [ ]     |
|      **H37b**      |  `T3.5`   |     `ATV3.1`      | Gerenciamento de Estado Global do Cliente (Auth, Rotas Privadas)      | Melquizedeque S. Lobo   |    `zdekdev`    |   `✔️ Entregue`   | [Seção 2.2](#22-rotas-e-estado-de-autenticacao)                             |     [ ]     |
|      **H37c**      |  `T3.6`   |     `ATV3.2`      | Desenvolvimento de Testes Modernos (Jest / Testing Library / Cypress) | Todos                   |    `Todos`      | `✔️ Entregue` | [Seção 4.1](#41-arquivos-de-testes)                                         |     [ ]     |
|      **H35c**      |  `T3.7`   |     `ATV3.1`      | Configuração de Build, Otimização (Assets, Caching) e Docker          | [Nome do Aluno 1]       |   `Todos`   | `✔️ Entregue` | [Seção 5.1](#51-conteinerisacao-da-aplicacao-web)                           |     [ ]     |
|      **H37c**      |  `T3.8`   |     `ATV3.2`      | Proposta de Implantação e Pipeline de CI/CD Web                       | [Nome do Aluno 5]       |   `todos`   | `📝 Em Progresso` | [Seção 5.2](#52-proposta-de-infraestrutura-de-deploy-e-automacao-de-builds) |     [ ]     |

---

# 1. Escopo e Diretrizes da Interface Web

O front-end web do ImuniKids é o **portal do profissional de saúde** (UBS/CNES). Pelo portal, o profissional entra com o CNS, localiza a criança pelo CPF, pede ao responsável a liberação dos dados de saúde e, enquanto a liberação vale, consulta o histórico de vacinas, a evolução do crescimento, os marcos de desenvolvimento e os anexos da criança. O responsável usa o aplicativo mobile (Etapa 4); o profissional usa só a web.

**Escopo entregue:**

| Requisito | O que o portal faz                                                                 |
| :-------- | :--------------------------------------------------------------------------------- |
| Login     | Login por CNS + estabelecimento (CNES) + senha e cadastro de primeiro acesso       |
| RF-111    | Busca da criança por CPF, pedido de acesso ao responsável e acompanhamento no painel |
| RF-104    | Histórico de vacinas aplicadas                                                     |
| RF-108    | Evolução do crescimento (peso, altura, IMC e perímetro cefálico) com gráfico e tabela |
| RF-107    | Registro de peso, altura e perímetro cefálico em cada consulta, pelo profissional  |
| RF-109    | Consulta, registro, edição e exclusão de avaliações de marcos de desenvolvimento   |
| RF-110    | Criação de alertas personalizados de campanhas de vacinação enviados aos responsáveis |
| RF-112    | Envio, visualização, download, edição e exclusão de anexos (PDF, JPG e PNG)        |
| RF-103    | Registro de vacinação: o profissional escolhe a vacina e a dose, informa lote e data de aplicação e grava a dose |
| RF-105    | Próxima dose calculada pelo calendário nacional, com as doses em atraso destacadas e preenchimento do formulário com um toque |
| RF-113    | Resumo do dia no painel: quantas crianças tiveram o acesso liberado hoje |

**Tecnologia:** **Flutter Web** (Dart, SDK 3.13 / Flutter 3.47) com a biblioteca de componentes **Forui** — a mesma do aplicativo mobile, para os dois clientes terem a mesma linguagem visual. A comunicação com o backend usa o pacote `http`.

**Premissas de UX/UI:**

- **Uso no balcão da UBS:** a busca por CPF fica no cabeçalho de todas as telas, para o profissional chegar à criança em um passo.
- **Retorno imediato:** cada cartão tem estados de carregando, vazio, erro com **Tentar novamente** e sucesso; mensagens curtas aparecem em _toast_.
- **Status por cor e texto:** selos verde (ok), laranja (alerta), verde-petróleo (pendente) e cinza (expirado), sempre com o texto escrito, para não depender só da cor.
- **Privacidade (LGPD):** os dados de saúde só aparecem enquanto a liberação do responsável vale. Quando ela vence, a tela esconde os dados sozinha, sem esperar o próximo clique.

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

O portal tem nove telas. O fluxo começa no login, passa pelo painel e pela busca da criança, e só chega aos dados de saúde depois que o responsável libera o acesso:

```mermaid
flowchart LR
    L[1. Login] -->|Primeiro acesso| PA[2. Primeiro acesso]
    PA -->|conta criada| L
    L -->|sessão válida| P[4. Painel]
    P -->|CPF no cabeçalho| B[3. Busca e autorização]
    B -->|acesso aprovado| H[5. Histórico de vacinas<br/>+ atalhos]
    P -->|clique na criança aprovada| D[6. Dados da criança]
    D --> H
    H --> C[7. Crescimento]
    H --> M[8. Marcos de desenvolvimento]
    H --> A[9. Anexos]
```

- **Página 1: Login do profissional**: Tela inicial do portal. Campos: **CNS** (15 dígitos; ao completar dispara `POST /api/v1/auth/profissional/consulta-cns` e exibe o nome do profissional), **Estabelecimento de saúde** (`FSelect` de CNES preenchido com os vínculos ativos retornados) e **Senha** (só habilita após escolher o CNES). Na submissão o formulário é validado e chama `POST /api/v1/auth/profissional/login` com CNS + CNES + senha; em caso de sucesso a sessão é persistida (`shared_preferences`) e o usuário segue para o painel, e em caso de erro a mensagem/`errorCode` do backend é exibida em um _toast_. O link **Primeiro acesso** abre a página 2.
<img width="1380" height="823" alt="pagina001" src="https://github.com/user-attachments/assets/626d80f9-1f79-4669-b32f-a2c36c913181" />

- **Página 2: Meu primeiro acesso**: Cadastro do profissional em `POST /api/v1/auth/profissional/primeiro-acesso`. Campos: **CNS** (validado no DATASUS via `consulta-cns` antes de liberar o restante), **Senha** (mínimo de 6 caracteres, mesmo limite do backend) e **Confirmar senha**. Não há campo de CNES: a conta é do CNS e vale para todos os estabelecimentos em que o profissional atua — o vínculo ativo retornado pela consulta é enviado apenas porque o backend confere o par CNS × CNES antes de gravar. Na submissão valida-se senha/confirmação e a conta é criada (201); o retorno leva de volta ao login com o CNS preenchido e um _toast_ de sucesso, enquanto `409 CONTA_JA_EXISTE` orienta a usar o login.
<img width="1044" height="623" alt="pagina02" src="https://github.com/user-attachments/assets/bc025c6d-6f04-4d2e-b565-db54be0860cf" />

- **Página 3: Busca da criança e autorização de acesso (RF-111)**: o profissional digita o CPF da criança no campo de busca do cabeçalho e tecla Enter. O CPF é aceito com ou sem máscara e só é enviado com 11 dígitos. A tela chama `POST /api/v1/crianca/busca` (o CPF vai no corpo, não na URL) e mostra um cartão com o nome, a data de nascimento, a idade e os responsáveis. Logo abaixo, o cartão **Acesso aos dados de saúde** muda conforme a última solicitação do profissional:
  - **sem solicitação, negado ou expirado:** botão **Solicitar acesso** (ou **Solicitar novamente**), que chama `POST /api/v1/crianca/{criancaId}/autorizacao`;
  - **pendente:** selo "Aguardando resposta" e o horário-limite para o responsável responder. A tela consulta `GET /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` a cada 5 segundos e se atualiza sozinha quando o responsável aprova ou nega pelo aplicativo, sem recarregar a página;
  - **aprovado:** selo verde com o horário até quando o acesso vale e, abaixo, o cartão **Dados de saúde** com os atalhos para Crescimento, Marcos de desenvolvimento e Anexos (Páginas 7 a 9), seguido do cartão **Histórico de vacinas** (Página 5). Quando esse horário passa, a tela consulta de novo e passa para "Expirado".

  Os erros da API aparecem na própria tela ou em um _toast_: CPF inválido, criança não encontrada, limite de 30 buscas por minuto (`429`) e pedido já pendente ou acesso já liberado (`409`, que dispara uma nova busca para mostrar a situação atual). Um `401` (sessão vencida) apaga a sessão e volta ao login.
<img width="1901" height="902" alt="pagina03" src="https://github.com/user-attachments/assets/bda1929a-1c61-44ab-9964-8a33bd10a3fa" />

- **Página 4: Painel inicial com a situação dos acessos (RF-111)**: abaixo da saudação, o cartão **Solicitações de acesso** chama `GET /api/v1/profissional/autorizacao` e lista uma linha por criança já solicitada, com o nome, um selo de status e o detalhe do horário:

  | Status     | Selo                                   | Detalhe exibido                                                       |
  | :--------- | :------------------------------------- | :-------------------------------------------------------------------- |
  | `pendente` | "Aguardando resposta" (verde-petróleo) | Quando foi solicitado e até quando o responsável pode responder       |
  | `aprovado` | "Aprovado" (verde)                     | Até quando o acesso está liberado                                     |
  | `negado`   | "Negado" (laranja)                     | Quando o responsável negou                                            |
  | `expirado` | "Expirado" (cinza)                     | Quando o acesso terminou, ou que o responsável não respondeu no prazo |

  Botões no topo do cartão mostram quantas solicitações há em cada status ("Todas", "Aguardando resposta", "Aprovado", "Negado" e "Expirado") e filtram a lista. A lista mostra 5 solicitações por vez; acima disso aparecem os controles de página ("6–10 de 12", "Página 2 de 3", anterior e próxima), e trocar o filtro volta para a primeira página. A paginação é feita no navegador, porque as contagens por status precisam da lista inteira, que já é curta (uma linha por criança). Enquanto houver pedido pendente, a lista é consultada a cada 5 segundos; quando uma aprovação vence, a tela consulta de novo e a linha passa para "Expirado". Ao voltar da tela de busca, a lista é recarregada. Sem solicitações, o cartão explica como começar. A linha de uma criança com status **Aprovado** é clicável (com a dica "Abrir os dados de saúde de …") e abre a Página 6; nos outros status a linha não é clicável.

  **Resumo de hoje (RF-113):** no cartão de boas-vindas, ao lado dos dados do profissional, o painel mostra o indicador **Crianças atendidas hoje**. O cálculo fica em `lib/features/painel/indicadores_painel.dart` (função `calcularIndicadores`) e usa a mesma lista de solicitações do cartão abaixo, sem chamada extra à API. Conta cada criança uma só vez, quando o responsável aprovou o acesso no dia de hoje, mesmo que a liberação já tenha vencido; pedidos pendentes, negados e de outros dias não entram. O indicador só aparece depois que a lista carrega sem erro e é recalculado sempre que a lista é recarregada. Em telas com menos de 700 px de largura útil, ele desce para baixo dos dados do profissional.

<img width="900" alt="Painel com o indicador Crianças atendidas hoje no cartão de boas-vindas" src="img/painel-resumo.png" />
<img width="1899" height="789" alt="pagina04" src="https://github.com/user-attachments/assets/e036cbec-a295-4a47-9535-138ad22e69a3" />
<img width="1883" height="724" alt="image" src="https://github.com/user-attachments/assets/eb45ba03-ea4c-483a-a997-ab6859fc7102" />


- **Página 5: Histórico de vacinas da criança (RF-104)**: na tela da criança (Página 3), assim que o acesso está **aprovado**, aparece o cartão **Histórico de vacinas**, que chama `GET /api/v1/crianca/{criancaId}/vacinacao`. Cada linha mostra a data de aplicação, o nome da vacina, a dose, o lote e quem aplicou ("não informado" quando a dose foi registrada sem profissional). A ordem é a do backend: da dose mais recente para a mais antiga. O cartão tem quatro estados:

  | Estado           | O que aparece                                                   |
  | :--------------- | :-------------------------------------------------------------- |
  | Carregando       | "Carregando o histórico de vacinas…" com indicador de progresso |
  | Com doses        | Total de vacinas aplicadas e uma linha por dose                 |
  | Sem doses (`[]`) | "Nenhuma vacina registrada para esta criança até o momento."    |
  | Erro             | Mensagem do erro e o botão **Tentar novamente**                 |

  O histórico só existe na tela enquanto o acesso está aprovado: o cartão não é montado nos status pendente, negado ou expirado, e some sozinho quando a aprovação vence, levando junto os dados de saúde (LGPD). Se o backend responder `403 AUTORIZACAO_EXPIRADA` ou `AUTORIZACAO_NAO_CONCEDIDA` (por exemplo, a aprovação venceu no servidor antes do horário local), o cartão mostra o aviso e a tela refaz a busca, passando o cartão de acesso para "Expirado" com o botão **Solicitar novamente**. Um `401` encerra a sessão e volta ao login.
<img width="1866" height="850" alt="image" src="https://github.com/user-attachments/assets/594f7326-4639-4c79-b734-251beb0bfaea" />
<img width="1875" height="738" alt="image" src="https://github.com/user-attachments/assets/78df4687-695b-4629-8b30-138f8535eb07" />

- **Página 6: Dados da criança (a partir do painel)**: aberta pelo clique na linha de uma criança aprovada na Página 4 (`lib/features/crianca/dados_crianca_screen.dart`). Mostra o nome da criança, o selo "Aprovado" com o horário-limite da liberação, o cartão **Dados de saúde** com os três atalhos e o **Histórico de vacinas** — o mesmo conteúdo da Página 3 aprovada (widget `DadosSaudeCrianca`, compartilhado pelas duas telas). A tela agenda um _timer_ para o fim da liberação: quando ele dispara, ou quando a API responde `403`, os dados somem e entra o cartão **Acesso encerrado**, que orienta a buscar a criança e pedir de novo. Se a liberação já estava vencida ao abrir, a tela abre bloqueada e não chama a API. O botão **Voltar ao painel** recarrega a lista de solicitações.
<img width="1873" height="873" alt="image" src="https://github.com/user-attachments/assets/990abede-8794-49fb-9604-52ec82126acf" />


- **Página 7: Evolução do crescimento (RF-108)**: `lib/features/crescimento/crescimento_screen.dart`, que chama `GET /api/v1/crianca/{criancaId}/crescimento` e ordena as medições pela data da consulta. A tela tem:
  - **cabeçalho** com o nome da criança, o selo "Autorizado" e até quando o acesso vale;
  - **gráfico de linha** (desenhado com `CustomPainter` em `grafico_linha.dart`, sem biblioteca externa) com um ponto por medição, na ordem em que foram registradas, e a data da consulta embaixo de cada ponto; os botões **Peso**, **Altura**, **IMC** e **Perímetro cefálico** trocam o indicador e o título do gráfico;
  - **Última medição**: data, idade, peso, altura, IMC e perímetro cefálico;
  - **Histórico de medições**: tabela com todas as consultas.
  <img width="1512" height="804" alt="preview-2" src="https://github.com/user-attachments/assets/9c1a97e5-4e90-44d9-ac6b-721d19338be1" />


  Sem medições, aparece "Nenhuma medição de crescimento registrada para esta criança." Os erros viram mensagens próprias: `403 AUTORIZACAO_NAO_CONCEDIDA` ou `AUTORIZACAO_EXPIRADA`, `404` (criança não encontrada), `401` (sessão expirada) e falha de rede, sempre com **Tentar novamente**.

  **Registro de medidas (RF-107):** para o profissional, a tela mostra acima do gráfico o cartão **Registrar novas medidas**, com os campos **Data da consulta** (calendário que não aceita data futura), **Peso (kg)**, **Altura (cm)** e **Perímetro cefálico (cm)**. Os números aceitam vírgula ou ponto. Antes de enviar, a tela confere os mesmos limites do backend (peso de 0,3 a 200 kg, altura de 20 a 220 cm e perímetro de 15 a 70 cm). **Registrar medidas** chama `POST /api/v1/crianca/{criancaId}/crescimento` e, se der certo, mostra "Medidas registradas com sucesso.", limpa o formulário e recarrega o gráfico e o histórico. Os erros viram mensagens na própria tela: `403` (liberação do responsável não concedida ou expirada, ou usuário que não é profissional), `404` (criança não encontrada), `400` (data fora do período válido) e falha de rede. O cartão fica escondido para o responsável.
<img width="1512" height="804" alt="preview-2" src="https://github.com/user-attachments/assets/1a6339dd-d3fd-406c-9e83-01fb0c0a8245" />

  
- **Página 8: Marcos de desenvolvimento (RF-109)**: `lib/features/marcos_desenvolvimento/marcos_desenvolvimento_screen.dart`. O formulário **Registrar avaliação** tem os campos **Faixa etária**, **Data da avaliação** (calendário que não aceita data futura), a lista **Marcos avaliados** (cada marco com descrição e a caixa **Marco atingido**; **Adicionar marco** e o ícone de remover) e **Observações** (opcional). Antes de enviar, a tela exige faixa etária, pelo menos um marco e descrição em todos eles. Na submissão chama `POST /api/v1/crianca/{criancaId}/marcos-desenvolvimento`. O cartão **Histórico de avaliações** lista as avaliações (`GET` na mesma rota) com o selo "Atingido" ou "Não atingido" em cada marco; **Editar** carrega a avaliação no formulário (que vira **Salvar alterações**, enviando `PATCH .../{marcoId}`) e **Excluir** pede confirmação antes do `DELETE .../{marcoId}`. Um `403` troca a tela pelo cartão **Acesso não liberado**.
<img width="1896" height="818" alt="image" src="https://github.com/user-attachments/assets/518951a9-68ec-41ff-b37e-7abd3a70bc14" />
<img width="1892" height="941" alt="image" src="https://github.com/user-attachments/assets/afcebd83-4ea8-4452-8b59-26f8efc923cf" />

- **Página 9: Anexos da criança (RF-112)**: `lib/features/anexos/anexos_screen.dart`. O cartão **Adicionar documentos** abre o seletor de arquivos (`file_picker`) com PDF, JPG e PNG; a tela recusa arquivo acima de 10 MB ou com outra extensão antes de enviar. A **Descrição do documento** é opcional. **Enviar documento** faz `POST /api/v1/crianca/{criancaId}/anexos` em `multipart/form-data` (o backend grava o arquivo no MongoDB GridFS). Em **Documentos anexados**, cada item mostra o nome do arquivo, a descrição, o tamanho, a data de envio e quem enviou, com quatro ações:

  | Ação             | Rota                                    | O que acontece no navegador                                    |
  | :--------------- | :-------------------------------------- | :------------------------------------------------------------- |
  | Visualizar       | `GET .../anexos/{anexoId}/download`     | Abre o arquivo em uma nova aba (URL `blob:` criada em memória) |
  | Baixar           | `GET .../anexos/{anexoId}/download`     | Salva o arquivo com o nome original                            |
  | Editar descrição | `PATCH .../anexos/{anexoId}`            | Diálogo com o campo de descrição                               |
  | Excluir          | `DELETE .../anexos/{anexoId}`           | Diálogo de confirmação antes de apagar                         |

  Como nas outras telas de dados, um `403` mostra **Acesso não liberado** e um `401` pede novo login.
<img width="1883" height="812" alt="image" src="https://github.com/user-attachments/assets/ff47edb7-a103-4e17-956e-f1bcb0ca7ec4" />
<img width="1874" height="920" alt="image" src="https://github.com/user-attachments/assets/12b9e52e-d9cc-4c94-aa45-d5ab1c159c86" />
<img width="1829" height="923" alt="image" src="https://github.com/user-attachments/assets/a6a01de8-6279-4262-8ab0-4dbce965f428" />



- **Página 10: Registro de vacinação e próxima dose (RF-103 e RF-105)**: `lib/features/vacinacao/registro_vacinacao_screen.dart`. A tela abre pelo atalho **Registrar vacinação**, o quarto atalho do cartão **Dados de saúde** (depois de Anexos). Ela tem três partes, nesta ordem: o cartão com o nome da criança, o formulário de registro e o calendário vacinal logo abaixo, para o profissional preencher e conferir na mesma tela.

  **Formulário (RF-103):** campos **Vacina**, **Dose**, **Data da aplicação** (não aceita data futura) e **Lote**. A **unidade** e o **profissional** aparecem só para conferência e não são enviados: o corpo da requisição leva apenas vacina, dose, data e lote. Antes de gravar, a tela exige vacina, dose, data e lote, bloqueia data futura e avisa quando aquela dose já foi aplicada na criança. **Registrar** chama `POST /api/v1/crianca/{criancaId}/vacinacao`; se der certo, aparece uma mensagem de sucesso e o calendário é atualizado. Um `403` (acesso não liberado ou vencido) mostra uma mensagem e volta para a tela anterior, e um `401` encerra a sessão e volta ao login.

  **Calendário e próxima dose (RF-105):** o cartão do calendário usa o calendário nacional (`lib/core/config/calendario_vacinal.dart`) e o cálculo de `lib/features/vacinacao/situacao_calendario.dart`. Ele mostra as doses já **aplicadas**, as **em atraso** e só a **próxima dose** como "A vencer", em vez de listar o calendário inteiro. Tocar numa dose em atraso ou prevista preenche a vacina e a dose no formulário e leva a tela até ele.

  **Data de nascimento:** o cálculo precisa dela e o histórico de vacinas não traz esse dado. A tela busca em `GET /api/v1/crianca/{criancaId}` (rota exclusiva de profissional com acesso aprovado, usada via `CriancaApi.obter`). Se a busca falhar, a tela continua útil: lista só as doses aplicadas e avisa "Não foi possível obter a data de nascimento, por isso não dá para calcular as próximas doses."

<img width="900" alt="Tela de registro de vacinação com o formulário e o calendário vacinal" src="img/registro-vacinacao.png" />

- **Página 11: Alertas de campanha de vacinação (RF-110)**: `lib/features/campanha/alertas_campanha_screen.dart`, aberta pelo cartão **Alertas de campanha** no painel inicial. Permite ao profissional criar um alerta personalizado de campanha de vacinação e enviá-lo aos responsáveis das crianças elegíveis. O formulário **Gerar alerta de campanha de vacinação** tem os campos **Campanha / Vacina** (mínimo de 3 caracteres), **Faixa etária alvo** (`DropdownButtonFormField` com as opções Todas as idades, 0 a 2, 2 a 5, 5 a 10 e 10 a 15 anos), **Data de envio** (calendário que não aceita data passada), **Unidade(s)** (campo só de leitura, preenchido com o estabelecimento das claims do JWT), **Canal** (seletor com três opções: "App + E-mail", "Somente E-mail" e "Somente app") e **Mensagem** (mínimo de 10 caracteres). Na submissão, o formulário é validado e chama `POST /api/v1/campanha/alerta` (classe `CampanhaApi`), enviando o canal como inteiro (0, 1 ou 2). Em caso de sucesso, um _toast_ confirma o envio informando quantos responsáveis foram notificados e a tela volta ao painel; um erro do backend aparece na própria tela e um `401` encerra a sessão. O estabelecimento e o CNES não vão no corpo o backend os obtém do token, garantindo que o alerta é emitido pela unidade do profissional logado.

<img width="2519" height="875" alt="Image" src="https://github.com/user-attachments/assets/f8128316-520c-4f22-9977-378ebf350f30" />
<img width="2259" height="846" alt="Image" src="https://github.com/user-attachments/assets/806216f2-1b5c-4ea4-b43a-ab699d12dc8c" />
<img width="2541" height="946" alt="Image" src="https://github.com/user-attachments/assets/57d8be2b-a217-41b6-9292-6dd013ba4cc0" />
<img width="2243" height="741" alt="Image" src="https://github.com/user-attachments/assets/939d9477-ff65-4eea-b31c-7754d9d03434" />


## 2.2. Rotas e Estado de Autenticação

Quando o profissional entra, o portal guarda no navegador um "comprovante" de acesso (o token emitido pelo backend), junto com o tipo de usuário e a data de validade. A senha nunca fica salva. Esse registro fica no armazenamento local do navegador (`shared_preferences`, que na web usa o `localStorage`), então quem recarrega a página ou abre o portal de novo continua logado.

Antes de mostrar qualquer tela, o sistema lê esse registro e confere a validade: sessão válida abre direto o painel; sessão ausente, vencida ou corrompida abre o login (e o registro inválido é apagado). Como o painel só é montado depois dessa checagem, não existe caminho para a área privada de quem não está logado — é esse controle que faz o papel de guarda de rota (Route Guard).

Ao sair, o botão de logout apaga o registro do navegador e devolve o usuário ao login. O portal é uma página única: a troca entre as telas acontece dentro da própria aplicação, sem endereços separados como `/login` ou `/painel`.

**Navegação entre telas:** o painel é a base da pilha de navegação do Flutter (`Navigator`). As telas de busca, dados da criança, crescimento, marcos e anexos são empilhadas com `MaterialPageRoute` e o botão **Voltar** as desempilha; ao voltar, o painel recarrega a lista de solicitações. Todas as telas internas recebem a sessão (`LoginResponse`) por parâmetro e usam o mesmo `LayoutBase`, então a busca por CPF e o menu de perfil funcionam em qualquer uma delas.

**Encerramento da sessão:** a função `encerrarSessao` (`lib/features/login/encerrar_sessao.dart`) apaga a sessão e troca a pilha inteira pelo login (`pushAndRemoveUntil`), de modo que o botão Voltar do navegador não devolve o usuário a uma tela interna. Ela é chamada pelo botão **Sair** e quando a API responde `401` (token vencido ou inválido) no painel, na busca da criança, na tela de dados da criança e no histórico de vacinas. Nas telas de crescimento, marcos e anexos, o `401` (ou uma sessão já vencida ao abrir a tela, conferida por `AppSession.valida`) mostra a mensagem "Sua sessão expirou" na própria tela, e o usuário volta ao painel para ser levado ao login. O `ApiClient` já oferece o _callback_ `aoSessaoExpirada` para padronizar esse tratamento nas telas novas.

| Situação                                  | O que o portal faz                                                          |
| :---------------------------------------- | :-------------------------------------------------------------------------- |
| Abre o portal com sessão válida           | Vai direto para o painel                                                    |
| Abre o portal sem sessão ou com ela vencida | Mostra o login e apaga o registro inválido                                |
| API responde `401` no painel, na busca ou nos dados da criança | _Toast_ "Sua sessão expirou. Entre novamente." e volta ao login |
| API responde `401` em crescimento, marcos ou anexos | Mensagem de sessão expirada na própria tela                       |
| API responde `403` em dados de saúde      | Esconde os dados e mostra "Acesso não liberado" ou "Acesso encerrado"       |
| Liberação do responsável vence com a tela aberta | Um _timer_ local esconde os dados no horário exato, sem esperar a API |

O **controle de quem vê o quê** é do backend: o portal só esconde a interface, mas cada rota de dados de saúde confere no servidor o JWT e a liberação do responsável. Mesmo que alguém altere o código no navegador, a API devolve `403`.

---

# 3. Fluxo de Dados e Integração com Backend

_(Esta seção atende diretamente à rubrica **H35b**)_

## 3.1. Arquitetura de Comunicação Cliente-Servidor

O portal web é um dos dois clientes da API REST do ImuniKids (o outro é o aplicativo mobile do responsável). Ele roda inteiro no navegador e só conversa com a API por HTTP/JSON:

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
| `VacinacaoApi` (`vacinacao_api.dart`)       | `GET /crianca/{criancaId}/vacinacao` (RF-104), convertido em `List<Vacinacao>` (`core/models/vacinacao_models.dart`); `POST` na mesma rota para registrar uma dose (RF-103, método `registrar`) | `Authorization: Bearer <token>`; o backend só responde `200` com o acesso RF-111 aprovado e dentro do prazo |
| `CrescimentoApi` (`crescimento_api.dart`)   | `GET /crianca/{criancaId}/crescimento` (RF-108), convertido em `List<CrescimentoItem>` e ordenado pela data da consulta                                            | `Authorization: Bearer <token>` + liberação RF-111                                                          |
| `MarcosDesenvolvimentoApi` (`features/marcos_desenvolvimento/marcos_desenvolvimento_api.dart`) | `GET` e `POST /crianca/{criancaId}/marcos-desenvolvimento`; `PATCH` e `DELETE .../{marcoId}` (RF-109)                              | `Authorization: Bearer <token>` + liberação RF-111                                                          |
| `AnexosApi` (`features/anexos/anexos_api.dart`) | `GET` e `POST` (`multipart/form-data`) `/crianca/{criancaId}/anexos`; `GET .../{anexoId}/download` (bytes do arquivo); `PATCH` e `DELETE .../{anexoId}` (RF-112) | `Authorization: Bearer <token>` + liberação RF-111                                                          |
| `CampanhaApi` (`features/campanha/campanha_api.dart`) | `POST /api/v1/campanha/alerta` (RF-110): cria um alerta de campanha de vacinação para os responsáveis das crianças elegíveis pela faixa etária e canal escolhidos. Envia `campanhaVacina`, `faixaEtariaAlvo`, `dataEnvio` (UTC), `canal` (0 = App + E-mail, 1 = Somente E-mail, 2 = Somente app) e `mensagem`; converte a resposta em `AlertaCampanhaResponse` (`features/campanha/campanha_models.dart`) | `Authorization: Bearer <token>`; o backend exige o perfil de profissional e lê o CNES/estabelecimento das claims do JWT |


**Cliente HTTP comum (`ApiClient`, `lib/core/api/api_client.dart`):** reúne o que todos os serviços repetem — monta a URL a partir do `ApiConfig.baseUrl`, coloca o `Authorization: Bearer` quando há token, envia o corpo em JSON, aplica _timeout_ de 30 s, devolve `null` em `204`, chama `aoSessaoExpirada` em `401` com token e converte o erro do backend em `ApiException(statusCode, errorCode, message)`. É usado pelo `registrar` da vacinação e é a base para migrar os serviços mais antigos.

**Tratamento padronizado do `403`:** a extensão `AcessoNegado` (`lib/core/api/acesso_negado.dart`) transforma `AUTORIZACAO_EXPIRADA` e `AUTORIZACAO_NAO_CONCEDIDA` na mesma mensagem em todas as telas de dados de saúde.

**Assíncrono e estado local:** cada chamada é um `Future` com `async/await`. A tela guarda os estados `_carregando`, `_erro` e os dados em um `StatefulWidget` e chama `setState` quando a resposta chega, o que liga o indicador de progresso, a mensagem de erro ou o conteúdo. Os _timers_ (`Timer.periodic` de 5 s para o _polling_ e `Timer` para o fim da liberação) são cancelados no `dispose`, para não haver chamada depois que a tela fecha.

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

A qualidade do portal foi validada em três frentes, todas executadas localmente:

1. **Testes automatizados** com o `flutter_test`, que roda os widgets em memória (sem navegador) e permite tocar em botões, digitar e avançar o relógio. O backend é substituído por um `MockClient` do `package:http/testing`, que devolve respostas JSON fixas para cada rota. Assim os testes não dependem de rede, do MongoDB nem do DATASUS, e conferem também o que o portal **envia** (método, rota, cabeçalho `Authorization` e corpo).
2. **Análise estática** com `flutter analyze`, usando as regras do `flutter_lints` (`analysis_options.yaml`).
3. **Roteiro manual** no navegador com os dados de teste do seed (profissional, responsável e criança), descrito no [README do frontend](../src/frontend/README.md#2-roteiro-manual-fluxo-feliz), cobrindo o fluxo feliz e os cenários de erro (CNS inválido, senha incorreta, DATASUS fora do ar, CNS sem vínculos).

Os testes cobrem, para cada tela, os estados de carregando, vazio, erro e sucesso, além dos códigos de erro do backend (`400`, `401`, `403`, `404`, `409`, `429`). Nas telas com _polling_ ou prazo (autorização e dados da criança), o teste avança o relógio com `tester.pump(Duration(seconds: 5))` para conferir que a tela muda sozinha.

## 4.1. Arquivos de Testes

- **Ferramenta de Asserção de Interface**: `flutter_test` (widget tests) e `MockClient` do `package:http/testing` para simular o backend sem rede; `shared_preferences_platform_interface` para simular o `localStorage`.
- **Comando de Execução**: `flutter test` (executado em `src/frontend/`). Análise estática: `flutter analyze`.

| Arquivo                                                                                   | Testes |
| :---------------------------------------------------------------------------------------- | :----: |
| [test/widget_test.dart](../src/frontend/test/widget_test.dart)                             |   2    |
| [test/profissional_api_test.dart](../src/frontend/test/profissional_api_test.dart)         |   5    |
| [test/app_session_test.dart](../src/frontend/test/app_session_test.dart)                   |   4    |
| [test/api_client_test.dart](../src/frontend/test/api_client_test.dart)                     |   8    |
| [test/autorizacao_api_test.dart](../src/frontend/test/autorizacao_api_test.dart)           |   9    |
| [test/acesso_crianca_screen_test.dart](../src/frontend/test/acesso_crianca_screen_test.dart) |   6    |
| [test/painel_screen_test.dart](../src/frontend/test/painel_screen_test.dart)               |   6    |
| [test/dados_crianca_screen_test.dart](../src/frontend/test/dados_crianca_screen_test.dart) |   6    |
| [test/vacinacao_api_test.dart](../src/frontend/test/vacinacao_api_test.dart)               |   8    |
| [test/historico_vacinas_card_test.dart](../src/frontend/test/historico_vacinas_card_test.dart) |   5    |
| [test/situacao_calendario_test.dart](../src/frontend/test/situacao_calendario_test.dart)   |   6    |
| [test/crescimento_screen_test.dart](../src/frontend/test/crescimento_screen_test.dart)     |   9    |
| [test/registrar_crescimento_card_test.dart](../src/frontend/test/registrar_crescimento_card_test.dart) |   10   |
| [test/campanha_api_test.dart](../src/frontend/test/campanha_api_test.dart)                 |   5    |
| [test/alertas_campanha_screen_test.dart](../src/frontend/test/alertas_campanha_screen_test.dart) |   5    |
| [test/indicadores_painel_test.dart](../src/frontend/test/indicadores_painel_test.dart)     |   8    |
| [test/registro_vacinacao_screen_test.dart](../src/frontend/test/registro_vacinacao_screen_test.dart) |   6    |
| [test/marcos_desenvolvimento_models_test.dart](../src/frontend/test/marcos_desenvolvimento_models_test.dart) |   4    |
| [test/marcos_desenvolvimento_api_test.dart](../src/frontend/test/marcos_desenvolvimento_api_test.dart) |   5    |
| [test/marcos_desenvolvimento_screen_test.dart](../src/frontend/test/marcos_desenvolvimento_screen_test.dart) |   5    |
| [test/anexos_models_test.dart](../src/frontend/test/anexos_models_test.dart) |   4    |
| [test/anexos_api_test.dart](../src/frontend/test/anexos_api_test.dart) |   3    |
| [test/anexos_screen_test.dart](../src/frontend/test/anexos_screen_test.dart) |   1    |
| [test/layout_base_test.dart](../src/frontend/test/layout_base_test.dart) |   2    |
| **Total**                                                                                  | **132** |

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
| **Cartão Histórico de vacinas (RF-104)**     | Unitário (widget)            | Lista as doses da mais recente para a mais antiga com data, dose, lote e quem aplicou ("não informado" sem profissional); lista vazia mostra o aviso; 403 de autorização mostra o aviso e avisa a tela; 401 encerra a sessão; falha de rede oferece "Tentar novamente" e recarrega                                                                                                                                      | ⚠️ 4 de 5 (ver nota) |
| **Tela de acesso + histórico (RF-104)**      | Unitário (widget)            | Ao virar "Aprovado" o cartão mostra as vacinas; sem acesso aprovado a rota de vacinação não é chamada; 403 `AUTORIZACAO_EXPIRADA` refaz a busca, esconde o histórico e mostra "Expirado" com "Solicitar novamente"                                                                                                                                                                                                      |    ✔️ Passou    |
| **Cliente HTTP comum (`ApiClient`)**         | Unitário                     | Coloca o `Authorization: Bearer` só quando há token; envia o corpo em JSON; `204` devolve nulo; `401` com token chama `aoSessaoExpirada` e sem token (login) não chama; `403` vira `ApiException` com `errorCode` e mensagem; `200` que não é JSON vira "Resposta inesperada do servidor."                                                                                                                         |    ✔️ Passou    |
| **API — registro de vacina (RF-103)**        | Unitário                     | `POST /crianca/{criancaId}/vacinacao` com token e corpo (`vacina`, `dataAplicacao` em `AAAA-MM-DD`, `lote`, `dose`); 403 `ACESSO_NEGADO` e 404 `CRIANCA_NAO_ENCONTRADA` lançam `ApiException`                                                                                                                                                                                                                      |    ✔️ Passou    |
| **Calendário vacinal e próxima dose**        | Unitário                     | `somarMeses` não estoura o fim do mês e passa de ano; marca cada dose como aplicada, atrasada ou pendente; a próxima dose é a primeira não aplicada; compara nomes sem acento e sem diferença de maiúscula; sem histórico, a próxima é a primeira do calendário                                                                                                                                                       |    ✔️ Passou    |
| **Tela de dados da criança (painel → dados)** | Unitário (widget)           | Com acesso liberado mostra as vacinas e os atalhos de Crescimento, Marcos e Anexos; quando a liberação vence com a tela aberta, os dados ficam bloqueados; liberação já vencida abre bloqueada e não chama a API; `403` da API bloqueia os dados                                                                                                                                                                     |    ✔️ Passou    |
| **Tela de crescimento (RF-108)**             | Unitário (widget)            | Envia o token e mostra cabeçalho, última medição e histórico; trocar o indicador muda o título do gráfico; sem medições mostra o aviso; `403` sem autorização mostra a mensagem do responsável; `404` criança não encontrada; falha de conexão mostra o aviso e "Tentar novamente" recarrega; o formulário de registro aparece para o profissional (mesmo sem medições) e não aparece para o responsável; registrar uma medida envia o `POST` e recarrega o histórico                                                                                                           |    ✔️ Passou    |
| **Formulário de registro de medidas (RF-107)** | Unitário (widget) | Envia o `POST` com token e corpo certos, aceitando vírgula ou ponto; campos vazios ou fora dos limites mostram o aviso sem chamar a API; `403` (autorização expirada ou token de responsável), `400`, `404` e falha de conexão mostram a mensagem certa | ✔️ Passou |
| **API — alerta de campanha (RF-110)**        | Unitário                     | `POST /api/v1/campanha/alerta` com `Authorization: Bearer` e corpo (`campanhaVacina`, `faixaEtariaAlvo`, `dataEnvio` em UTC ISO, `canal` como inteiro, `mensagem`); 201 desserializa o alerta criado; canal E-mail devolve `responsaveisNotificadosCount = 0`; 400 `DADOS_INVALIDOS`, 401 `TOKEN_EXPIRADO` e 403 lançam `ApiException` | ✔️ Passou |
| **Tela de alertas de campanha (RF-110)**     | Unitário (widget)            | Renderiza o formulário (Campanha/Vacina, Faixa etária, Canal, Mensagem, botões Enviar/Retornar); mostra os rótulos de canal "App + E-mail", "Somente E-mail" e "Somente app"; a validação barra campanha com menos de 3 e mensagem com menos de 10 caracteres sem chamar a API; envio com sucesso mostra o _toast_ "Alerta enviado"; erro da API exibe a mensagem na tela | ✔️ Passou |
| **Indicador do painel (RF-113)** | Unitário + widget | Sem solicitações o número é 0; conta a criança com acesso aprovado hoje, inclusive quando a liberação já venceu; a mesma criança duas vezes conta uma só; pedido pendente, negado e acesso aprovado ontem não contam; o quadro mostra o número e o título "Crianças atendidas hoje" | ✔️ Passou |
| **Tela de registro de vacinação (RF-103 e RF-105)** | Unitário (widget) | Mostra a criança, o nascimento e a dose em atraso do calendário, e pede o histórico com o token; sem a data de nascimento avisa que não dá para calcular as próximas doses; tocar na dose em atraso e informar o lote envia o `POST` com vacina, data, lote e dose certos, mostra "Vacina registrada com sucesso." e a dose passa a "Aplicada"; salvar sem vacina e dose ou sem lote avisa e não chama a API; erro ao carregar oferece "Tentar novamente" e recarrega | ✔️ Passou |
| **Tela de anexos (RF-112)** | Unitário (Models, API e widget) | Converte os dados JSON dos anexos para o modelo; identifica arquivos PDF e imagens e formata seus tamanhos; valida a listagem, o download e a exclusão de anexos com envio do token de autorização; verifica a renderização da tela, que permite ao profissional consultar os documentos da criança, enviar novos arquivos, visualizar imagens e PDFs, baixar documentos, editar descrições e excluir anexos. | ✔️ Passou |
| **Tela de marcos de desenvolvimento da criança (RF-109)** | Unitário (Models, API e widget) | Verifica a funcionalidade da tela, que permite ao profissional registrar avaliações do desenvolvimento infantil, selecionar a faixa etária, informar a data da avaliação, cadastrar os marcos de desenvolvimento observados, indicar quais foram atingidos e adicionar observações. Também permite consultar o histórico de avaliações registradas, editar informações e excluir avaliações. Os testes validam a conversão e serialização dos modelos JSON, as operações de listagem, cadastro, atualização e exclusão pela API, o envio do token de autorização e o tratamento de erros HTTP, além da renderização da interface e do comportamento diante de uma sessão expirada. | ✔️ Passou |

**Resultado: 132 testes, todos passando** (`flutter test` → `All tests passed!`).

---

# 5. Instruções de Implantação e DevOps Web

_(Esta seção atende diretamente à rubrica **H35c**)_

## 5.1. Conteinerização da Aplicação Web

A interface Web do ImuniKids, desenvolvida em Flutter Web, é compilada durante o processo de build da aplicação utilizando Docker. Os arquivos estáticos gerados pela compilação são incorporados ao diretório wwwroot do backend ASP.NET Core 8, que fica responsável por disponibilizar a interface Web aos usuários.

A conteinerização da interface não utiliza um Dockerfile independente para o frontend nem um servidor Nginx dedicado. O processo de build e disponibilização está integrado à estrutura de conteinerização do backend.

- Tecnologia do Frontend Web: Flutter Web.
- Estratégia de compilação: Build multi-stage.
- Dockerfile responsável pelo processo: `[src/backend/Dockerfile)`.
- Diretório de disponibilização dos arquivos Web: wwwroot.
- Servidor responsável pela disponibilização: ASP.NET Core 8.

---

## 5.2. Proposta de Infraestrutura de Deploy e Automação de Builds

A implantação do Frontend Web do ImuniKids será planejada para disponibilizar a aplicação em um ambiente de hospedagem acessível pela internet, permitindo que os usuários utilizem o sistema por meio de um navegador.

Serviço de Hospedagem Planejado:

A plataforma de hospedagem do Frontend Web ainda será definida pelo grupo, considerando serviços compatíveis com aplicações estáticas geradas pelo Flutter Web.

Proposta de Fluxo Contínuo:

Como proposta de automação, pretende-se utilizar uma ferramenta de integração contínua vinculada ao repositório GitHub, permitindo automatizar a execução dos testes e a compilação da aplicação Web a cada atualização do código. Após a validação, os arquivos gerados poderão ser publicados no ambiente de hospedagem escolhido.

Tratamento de Variáveis e Integração:

A comunicação entre o Frontend Web e o backend ASP.NET Core 8 será realizada por meio de requisições HTTP/HTTPS à API REST. O endereço da API deverá ser configurado de acordo com o ambiente de execução, evitando sua fixação diretamente no código-fonte. As configurações de produção serão definidas durante a preparação da infraestrutura de implantação, garantindo a integração entre os serviços.

---

# 6. Referências Acadêmicas e de Engenharia

1. **NIELSEN, Jakob**. _Projetando Websites_: Usabilidade Desenvolvido por Jakob Nielsen. Rio de Janeiro: Campus, 2000.
2. **KRUG, Steve**. _Não me faça pensar_: Uma abordagem de bom senso à usabilidade na Web. Rio de Janeiro: Alta Books, 2014.
3. **FLUTTER**. _Flutter documentation — Web support_. Google. Disponível em: <https://docs.flutter.dev/platform-integration/web>.
4. **FLUTTER**. _Testing Flutter apps_ (unit, widget e integration tests). Disponível em: <https://docs.flutter.dev/testing/overview>.
5. **FLUTTER**. _Build and release a web app_. Disponível em: <https://docs.flutter.dev/deployment/web>.
6. **FORUI**. _Forui — Minimalistic UI library for Flutter_. Disponível em: <https://forui.dev/docs>.
7. **DART**. Pacotes `http` (<https://pub.dev/packages/http>), `shared_preferences` (<https://pub.dev/packages/shared_preferences>) e `file_picker` (<https://pub.dev/packages/file_picker>).
8. **MICROSOFT**. _Static files in ASP.NET Core_ e _Enable Cross-Origin Requests (CORS) in ASP.NET Core_. Disponível em: <https://learn.microsoft.com/aspnet/core/fundamentals/static-files> e <https://learn.microsoft.com/aspnet/core/security/cors>.
9. **DOCKER**. _Multi-stage builds_. Disponível em: <https://docs.docker.com/build/building/multi-stage/>.
10. **GITHUB**. _GitHub Actions documentation_. Disponível em: <https://docs.github.com/actions>.
11. **MICROSOFT**. _Azure Container Apps documentation_. Disponível em: <https://learn.microsoft.com/azure/container-apps/>.
12. **BRASIL. Ministério da Saúde**. _Calendário Nacional de Vacinação — Criança_. Disponível em: <https://www.gov.br/saude/pt-br/vacinacao/calendario>.
13. **BRASIL. Ministério da Saúde**. _Caderneta da Criança_ (curvas de crescimento e marcos do desenvolvimento). Brasília: Ministério da Saúde.
14. **BRASIL**. Lei nº 13.709, de 14 de agosto de 2018 — Lei Geral de Proteção de Dados Pessoais (LGPD).
15. **JONES, M.; BRADLEY, J.; SAKIMURA, N.** _RFC 7519 — JSON Web Token (JWT)_. IETF, 2015.
