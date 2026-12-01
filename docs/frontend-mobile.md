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

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa                                                                             | Estudante Responsável | GitHub Username | Status de Entrega | Evidência/Seção Temática                                                | Autoria Git |
| :----------------: | :-------: | :---------------: | :-------------------------------------------------------------------------------------------------------- | :-------------------- | :-------------: | :---------------: | :---------------------------------------------------------------------- | :---------: |
|      **H38b**      |  `T4.1`   |     `ATV4.1`      | Configuração Inicial e Estrutura do App (Expo, Flutter CLI, etc.)                                         | Melquizedeque S. Lobo |    `zdekdev`    |   `✔️ Entregue`   | [Instalação/README](../src/mobile/README.md)                            |     [ ]     |
|      **H38b**      |  `T4.2`   |     `ATV4.1`      | Desenvolvimento da Navegação Nativa (Tabs, Drawer, Stack)                                                 | Todos                 |   `username2`   |   `✔️ Entregue`   | [Seção 2.1](#21-telas-desenvolvidas-e-fluxos-de-gestos)                 |     [ ]     |
|      **H38b**      |  `T4.3`   |     `ATV4.1`      | Implementação das Interfaces de Usuário Principais do App                                                 | Todos                 |   `username3`   |   `✔️ Entregue`   | [Seção 2.1](#21-telas-desenvolvidas-e-fluxos-de-gestos)                 |     [ ]     |
|      **H38b**      |  `T4.4`   |     `ATV4.1`      | Integração com Recursos Nativos (Seletor de Arquivos, Armazenamento Local, Salvamento de Arquivos e Rede) | Todos                 |   `username4`   |   `✔️ Entregue`   | [Seção 2.2](#22-integracao-de-hardware-e-recursos-nativos)              |     [ ]     |
|      **H35b**      |  `T4.5`   |     `ATV4.1`      | Sincronismo Remoto das Rota de APIs no Mobile (Axios, Offline-First)                                      | Todos                 |   `username5`   |   `✔️ Entregue`   | [Seção 3.2](#32-servico-de-integracao-de-rede)                          |     [ ]     |
|      **H38c**      |  `T4.6`   |     `ATV4.2`      | Desenvolvimento de Testes Móveis de Componentes ou Usabilidade                                            | Todos                 |   `username6`   |   `✔️ Entregue`   | [Seção 4.1](#41-suite-de-testes-mobile)                                 |     [ ]     |
|      **H35c**      |  `T4.7`   |     `ATV4.1`      | Proposta de Pipeline de Build Móvel e Provisionamento                                                     | Todos                 |   `username1`   |   `✔️ Entregue`   | [Seção 5.1](#51-proposta-de-pipeline-de-build-e-empacotamento-nativo)   |     [ ]     |
|      **H38c**      |  `T4.8`   |     `ATV4.2`      | Roteiro de Emulação e Instruções de Execução Local do App                                                 | Todos                 |   `username5`   |   `✔️ Entregue`   | [Seção 5.2](#52-disponibilizacao-de-ambiente-de-teste-e-emulacao-local) |     [ ]     |

---

# 1. Escopo e Diretrizes da Interface Móvel

O aplicativo móvel ImuniKids foi desenvolvido utilizando Flutter, com a linguagem Dart, permitindo sua execução em dispositivos Android e iOS a partir de uma única base de código.

A aplicação é destinada exclusivamente aos responsáveis pelas crianças, permitindo o acesso às informações de saúde, acompanhamento do desenvolvimento infantil, gerenciamento de anexos e documentos e demais funcionalidades disponíveis ao perfil.

A comunicação com o backend, desenvolvido em ASP.NET Core 8, ocorre por meio de APIs REST, responsáveis pela troca e atualização de dados.

A interface prioriza a navegação intuitiva, a facilidade de interação por toque, a padronização visual, a responsividade e a apresentação de mensagens de orientação ao usuário.

---

# 2. Desenvolvimento de Telas e Sensores Móveis

_(Esta seção atende diretamente à rubrica **H38b**)_

Esta seção descreve as telas e os recursos nativos implementados em [src/mobile/](../src/mobile/).

## 2.1. Telas Desenvolvidas e Fluxos de Gestos

O app abre no **Login** quando não há sessão válida e direto na **Home** quando há. A Home concentra a navegação:

- **Barra de cima**: saudação, **sino** (abre Notificações) e **menu** (abre Meu perfil ou Sair).
- **Card "Minhas crianças"**: fixo, com rolagem horizontal. Tocar num perfil seleciona a criança; o **+** e o **lápis** abrem o cadastro.
- **Barra de baixo**: abas **Início**, **Carteira**, **Histórico** e **Anexos**, que mostram os dados da criança selecionada.

As telas secundárias (perfil, alterar senha, notificações, detalhes do crescimento, dos marcos e da consulta) abrem empilhadas sobre a Home e voltam pelo botão de voltar do app ou pelo gesto/botão nativo do Android. As listas de Histórico, Notificações e Anexos recarregam ao **puxar para baixo**.

- **Página 1: Login / Autenticação Móvel**: o app abre nesta tela quando não há sessão válida, com os campos **E-mail** e **Senha** (com botão de mostrar/ocultar). Ao tocar em **Entrar**, os campos são validados, o app envia `POST /api/v1/auth/responsavel/login` e, com credenciais válidas, persiste a sessão e abre a tela inicial; em caso de falha, exibe um aviso e permanece na tela. O link **Esqueceu a senha · Recuperar** abre a recuperação de senha por código enviado ao e-mail (Página 11).
- **Página 2: Cadastro de responsável (Criar conta, RF-102)**: aberta pelo link **Criar conta** no login, reúne nome, CPF, parentesco (`FSelect` com opções predefinidas), e-mail, telefone, senha e confirmação, validando os mesmos limites do backend. Em **Criar conta**, envia `POST /api/v1/auth/responsavel/cadastro`; com `201` volta ao login com o e-mail preenchido e `400`/`409` viram aviso em `FToast`. Botão de voltar, link **Já tenho conta · Entrar** e gesto nativo retornam ao login.

Evidências capturadas em aparelho real (realme RMX3081, Android 13):

|                                                                    Login do responsável                                                                     |                                                                             Criar conta                                                                             |                                                              Select de parentesco                                                              |
| :---------------------------------------------------------------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------: |
| <img src="img/mobile-login.png" width="220" alt="Tela de login do responsável: marca ImuniKids, campos de e-mail e senha, botão Entrar e link Criar conta"> | <img src="img/mobile-cadastro.png" width="220" alt="Tela Criar conta: app bar com voltar e título, formulário de nome, CPF, parentesco, e-mail, telefone e senhas"> | <img src="img/mobile-cadastro-parentesco.png" width="220" alt="Select de parentesco aberto com as opções Mãe, Pai, Avó, Avô, Tia, Tio e Irmã"> |

- **Página 3: Perfil do responsável (RF-117)**: aberta pelo **menu** de três barras da tela inicial, na opção **Meu perfil**. A tela **Meu perfil** chama `GET /api/v1/responsavel/perfil` com o token da sessão e mostra nome, e-mail, CPF, parentesco e telefone (CPF e telefone formatados). O botão **Editar dados** abre um modal com **nome**, **e-mail** e **telefone** já preenchidos: o app valida os campos (nome de 3 a 120 caracteres, e-mail válido, telefone com DDD de 10 ou 11 dígitos, enviado só com os dígitos), envia `PUT /api/v1/responsavel/perfil` e, com sucesso, fecha o modal, atualiza a tela e exibe o aviso "Perfil atualizado". Se o e-mail já pertence a outra conta (`409`), o erro aparece no próprio campo e o modal continua aberto; **Cancelar** fecha sem salvar; com a sessão expirada (`401`), o app limpa a sessão e volta ao login. CPF e parentesco são somente leitura.

Perfil do responsável (RF-117), no emulador Android (API 37) contra o backend local com MongoDB:

|                                Meu perfil                                 |                                Modal "Editar dados"                                |                                      Após salvar                                       |
| :-----------------------------------------------------------------------: | :--------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------: |
| <img src="img/mobile-rf117-perfil.png" width="220" alt="Tela Meu perfil"> | <img src="img/mobile-rf117-editar-dados.png" width="220" alt="Modal Editar dados"> | <img src="img/mobile-rf117-perfil-atualizado.png" width="220" alt="Perfil atualizado"> |

- **Página 4: Próxima dose (RF-105)**: recebe o id da criança e mostra o nome, a data de nascimento e um cartão com a próxima dose (vacina, dose, data prevista e se está atrasada ou no prazo). Abaixo, lista o calendário de vacinação com a situação de cada dose (aplicada, atrasada ou prevista). Enquanto carrega, mostra um indicador de progresso e se houver erro, mostra a mensagem e o botão **Tentar novamente**.

O mesmo conteúdo foi reaproveitado (`carteira_vacinal.dart`) na aba **Carteira** da home, para a criança selecionada no card "Minhas crianças".

Próxima dose (RF-105), no emulador Android (Pixel 8 Pro) contra o backend local com MongoDB:

|                                               Próxima dose                                               |                                             Calendário de vacinação                                             |
| :------------------------------------------------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------------: |
| <img src="img/mobile-proxima-dose.png" width="220" alt="Tela Próxima dose com o cartão da próxima dose"> | <img src="img/mobile-proxima-dose-calendario.png" width="220" alt="Calendário com doses aplicadas e atrasadas"> |

- **Página 5: Card "Minhas crianças" (home, RF-116)**: fixo entre o app bar e o conteúdo das abas, reúne os perfis das crianças vinculadas ao responsável (nome e idade), destaca a criança selecionada (que alimenta as abas Carteira, Histórico e Anexos) e mantém o botão **+** sempre à direita. A lista rola horizontalmente com degradê antes do botão; o lápis abre o cadastro preenchido para edição. A barra inferior mantém as abas Início, Carteira, Histórico e Anexos.

Card "Minhas crianças" na home, no aparelho real (realme RMX3081, Android 13) contra o backend em Docker:

|                                                                Home com o card "Minhas crianças"                                                                 |
| :--------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img src="img/mobile-home-criancas.png" width="220" alt="Home do responsável com o card Minhas crianças, perfis com idade, botão de editar e botão + tracejado"> |

- **Página 6: Cadastro da criança (RF-102)**: aberta pelo **+** do card (nova criança) ou pelo **lápis** de um perfil (edição, com os dados preenchidos). Reúne foto, nome completo, data de nascimento, sexo, CPF e alergia. O app valida nome (3–120), data real e não futura, sexo, 11 dígitos do CPF e alergia (até 200) antes de enviar `POST /api/v1/crianca/cadastro`; no modo edição envia `PUT /api/v1/crianca/{criancaId}`. `400`/`409` aparecem nos campos/aviso e, ao concluir, volta para a home recarregada.

Cadastro da criança, no aparelho real (realme RMX3081, Android 13) contra o backend em Docker:

|                                                                         Cadastro da criança                                                                         |
| :-----------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img src="img/mobile-cadastro-crianca.png" width="220" alt="Tela Cadastro - Nova criança com foto, nome, data de nascimento, sexo, CPF, alergia e botão Continuar"> |

- **Página 7: Crescimento (RF-108)**: na aba **Início** da Home, o cartão **Crescimento** mostra a curva de **peso** da criança selecionada, com um ponto por medição registrada e a data da consulta no eixo horizontal, e o resumo da **última medição** (data, peso e altura). Os dados vêm de `GET /api/v1/crianca/{criancaId}/crescimento`. Enquanto carrega, mostra um indicador de progresso; sem criança, convida a cadastrar uma; sem medições, explica que elas são registradas pelo profissional de saúde na consulta; em caso de erro, mostra a mensagem e o botão **Tentar novamente**. O botão **Detalhes do crescimento**, no canto inferior direito do cartão, abre a tela de detalhes, **somente leitura**: nome da criança, botões **Peso**, **Altura**, **IMC** e **Perímetro cefálico** que trocam o gráfico, a **última medição** completa (idade, peso, altura, IMC e perímetro cefálico) e o **histórico de medições**, da mais recente para a mais antiga. O responsável só visualiza; as medidas são registradas pelo profissional de saúde na versão web.

Cartão e tela de detalhes do crescimento (RF-108):

|                                                                           Cartão na Home                                                                            |                                                                 Detalhes: gráfico e última medição                                                                  |
| :-----------------------------------------------------------------------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img width="500" height="746" alt="Captura de Tela 2026-11-20 às 21 02 36" src="https://github.com/user-attachments/assets/7cfcf994-02e0-42ee-80fb-02484c8e1acc" /> | <img width="500" height="746" alt="Captura de Tela 2026-11-20 às 21 02 44" src="https://github.com/user-attachments/assets/bb2f43df-03d1-4b95-980c-597bb0c14706" /> |

- **Página 8: Barra de cima, menu e barra de baixo da Home (RF-116)**: a barra de cima mostra a saudação "Olá, [primeiro nome]!", com o nome do responsável vindo de `GET /api/v1/responsavel/home`, o **sino** de notificações, que ganha uma bolinha quando há notificações não lidas, e o **menu** de três barras. Ao tocar no menu, abre uma caixa logo abaixo do ícone com **Meu perfil**, que abre a tela do RF-117, e **Sair**, que encerra a sessão e volta ao login; novos botões entram nessa lista. A barra de baixo tem as abas **Início**, **Carteira**, **Histórico** e **Anexos**

Barra de cima, menu e barra de baixo da Home (RF-116), na pré-visualização local do app com dados de exemplo:

| Home com as barras
| :----------------:
| <img width="500" height="746" alt="Captura de Tela 2026-11-20 às 21 02 36" src="https://github.com/user-attachments/assets/d299cd4c-9144-4337-8284-924fce0ba629" /> |

- **Página 9: Histórico de consultas (RF-119)**: a aba **Histórico** mostra, para a criança selecionada no card fixo, o título **Histórico**, o primeiro nome e a idade atual, e uma **linha do tempo** com as consultas da mais recente para a mais antiga: data (ex.: "14 AGO 2026"), nome do profissional, estabelecimento de saúde (pelo CNES) e um resumo do que foi registrado (ex.: "1 vacina · crescimento · 1 anexo"). Os dados vêm de `GET /api/v1/crianca/{criancaId}/historico`. Puxar a lista para baixo recarrega; sem consultas, explica que elas aparecem quando o profissional registra dados; em erro, mostra a mensagem e **Tentar novamente**. Tocar numa consulta abre a **tela de detalhes** (somente leitura): botão **Histórico** para voltar, título com a data e o horário em que o responsável liberou o acesso (ex.: "14 de agosto de 2026 às 09:42"; só a data quando não há horário), a idade da criança na consulta, um cartão com o profissional e o estabelecimento (com CNES) e as seções que tiverem dados: **Vacinas aplicadas** (vacina, dose e lote), **Crescimento** (peso, altura, IMC e perímetro cefálico), **Marcos do desenvolvimento** (marcos atingidos, os não atingidos e a observação) e **Anexos** do profissional, com botão para baixar. Os ícones das seções são os mesmos do painel web.

Histórico de consultas (RF-119), no emulador Android:

|                                                                                          Aba Histórico                                                                                           |                                                                                        Visualização da consulta                                                                                        |                                                                                           Consulta com vacinas                                                                                            |
| :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img src="img/mobile-rf119-historico.png" width="220" alt="Aba Histórico do João: linha do tempo com data, profissional, unidade e resumo de cada consulta, da mais recente para a mais antiga"> | <img src="img/mobile-rf119-consulta.png" width="220" alt="Consulta de 14 de agosto de 2026 às 09:42 com a Dra. Ana Ribeiro na UBS Centro: crescimento, marcos do desenvolvimento e anexo para baixar"> | <img src="img/mobile-rf119-consulta-vacinas.png" width="220" alt="Consulta de 5 de setembro de 2025 às 08:30 na Policlínica Regional Leste: três vacinas aplicadas com dose e lote, crescimento e anexo"> |

- **Página 10: Notificações (RF-106)**: aberta pelo **sino** no cabeçalho da Home (que mostra uma bolinha quando há notificações não lidas). A tela chama `GET /api/v1/responsavel/notificacoes` e lista os avisos do responsável: **alertas de campanha de vacinação** (dose pendente, campanhas) e **pedidos de acesso** de profissionais de saúde aos dados da criança (RF-111). Cada notificação mostra o ícone de sino, o título, a mensagem e uma bolinha quando não lida. Ao tocar numa notificação, ela é marcada como lida (`PATCH /api/v1/responsavel/notificacoes/{id}/lida`). Nos **pedidos de acesso**, a notificação traz a dica "Toque para responder": ao tocar, o app busca a solicitação pendente da criança (`GET /api/v1/responsavel/{responsavelId}/autorizacao?status=pendente`) e abre um modal **Permitir / Não permitir**; a resposta é enviada por `PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` com o status `aprovado` ou `negado`, e um aviso confirma o resultado. Se o pedido já foi respondido ou expirou, mostra "Pedido indisponível".

Notificações (RF-106), no aparelho real (Samsung, Android):

|                                                                  Lista de notificações                                                                   |                                                                              Modal Permitir / Não permitir                                                                               |                                                                   Acesso liberado                                                                    |
| :------------------------------------------------------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img src="https://github.com/user-attachments/assets/6a7171ad-d83a-4692-ba49-164761f89f5d" width="220" alt="Lista de notificações com o sininho aberto"> | <img src="https://github.com/user-attachments/assets/506b7057-c685-4193-9b1b-a4523e709b09" width="220" alt="Modal perguntando se permite o acesso do profissional aos dados da criança"> | <img src="https://github.com/user-attachments/assets/ec025475-6211-41d9-82cb-727882014858" width="220" alt="Aviso de acesso liberado após permitir"> |

- **Página 11: Recuperação e alteração de senha do responsável (RF-118)**: a senha pode ser trocada de duas formas.
  - **Esqueci a senha (tela de login)**: o link **Esqueceu a senha · Recuperar**, abaixo do formulário de login, abre a tela [`RecuperarSenhaScreen`](../src/mobile/lib/features/recuperar_senha/recuperar_senha_screen.dart), já com o e-mail digitado no login.
    1. No passo 1, o responsável confirma o e-mail e toca em **Enviar código**. O app envia `POST /api/v1/auth/responsavel/recuperar-senha/solicitar`.
    2. No passo 2, a tela explica que, se o e-mail estiver cadastrado, chegará um código de 6 dígitos válido por 15 minutos. O responsável informa o **código** (teclado numérico, até 6 dígitos), a **nova senha** e a **confirmação**, e toca em **Redefinir senha**. O app envia `POST .../recuperar-senha/confirmar`.
    3. Com sucesso, a tela volta ao login com o e-mail preenchido, a senha antiga apagada e o aviso "Senha redefinida".
    - Os links **Não recebeu · Reenviar código** e **E-mail errado · Trocar e-mail** ficam no passo 2.
    - Código inválido ou expirado e excesso de tentativas (`429`) aparecem em `FToast`, e a tela continua no passo 2.
  - **Alterar senha (tela de perfil, logado)**: o botão **Alterar senha** abre a [`AlterarSenhaScreen`](../src/mobile/lib/features/perfil/alterar_senha_screen.dart), com **senha atual**, **nova senha** e **confirmação**. O app envia `PUT /api/v1/responsavel/perfil/senha` com o token. Senha atual errada aparece no próprio campo. `401` encerra a sessão e volta ao login.
  - Nas duas telas, o app valida antes do envio o mínimo de 6 caracteres e a igualdade entre a nova senha e a confirmação. Os campos de senha têm o botão de mostrar/ocultar do Forui.

Alteração de senha (RF-118), no aparelho real (Samsung, Android). A captura abaixo é da versão anterior da tela, que trocava a senha só com o e-mail; ela precisa ser refeita com as telas novas:

|                                                                         Alterar senha                                                                          |
| :------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img width="431" height="846" alt="Captura de tela 2026-11-29 192205" src="https://github.com/user-attachments/assets/f7e12b2f-3819-4aab-9629-e32c0eca045b" /> |

- **Página 12: Anexos e documentos da criança (RF-112)**: acessada pela opção Anexos na área de informações da criança. A tela permite que o usuário consulte e gerencie os documentos vinculados à criança. São apresentados os arquivos já cadastrados, com opções para visualizar, baixar, editar e excluir cada anexo. Para adicionar um novo documento, o usuário seleciona um arquivo disponível no dispositivo e realiza o envio pelo aplicativo. Ao visualizar um anexo, o aplicativo apresenta seu conteúdo quando compatível. A opção de download permite salvar o arquivo no dispositivo, mantendo seu nome e tipo de conteúdo. Na exclusão, o usuário pode remover o documento da lista de anexos da criança.

Anexos e documentos da criança (RF-112), no aparelho real (Samsung, Android):

|                                                                         Tela de anexos                                                                         |                                                                    Opções na tela de anexos                                                                    |
| :------------------------------------------------------------------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img width="426" height="860" alt="Captura de tela 2026-11-29 193259" src="https://github.com/user-attachments/assets/4ca1d875-0160-4e0a-8e70-e270cba5e329" /> | <img width="428" height="860" alt="Captura de tela 2026-11-29 193519" src="https://github.com/user-attachments/assets/a0f838d2-9af3-4355-8bcb-3e7a2f88ddb0" /> |

- **Página 13: Marcos do desenvolvimento (RF-109)**: acessada pelo botão Ver avaliações no card Marcos do desenvolvimento, localizado na tela inicial (Home), abaixo do card de Crescimento. O card apresenta um resumo da última avaliação registrada para a criança selecionada, exibindo a faixa etária avaliada e a quantidade de marcos atingidos em relação ao total de marcos avaliados. Ao selecionar a opção Ver avaliações, o aplicativo abre a tela de detalhes, que apresenta o histórico das avaliações de desenvolvimento registradas pelo profissional de saúde. Cada avaliação exibe a faixa etária, a data de realização, a descrição dos marcos avaliados e seus respectivos resultados, indicando quais foram atingidos e quais não foram atingidos. A tela também apresenta as observações registradas pelo profissional de saúde. As informações são consultadas por meio de uma requisição `GET /api/v1/crianca/{criancaId}/marcos-desenvolvimento` , considerando a criança selecionada na Home. O responsável possui acesso somente à visualização dos registros, não podendo cadastrar ou alterar avaliações.

Marcos do desenvolvimento (RF-109), no aparelho real (Samsung, Android):

|                                                               Card de marcos de desenvolvimento                                                                |                                                                Tela de marco de desenvolvimento                                                                |
| :------------------------------------------------------------------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img width="419" height="863" alt="Captura de tela 2026-11-29 194206" src="https://github.com/user-attachments/assets/300b9665-d9a8-4544-b81d-7ee1cd82eed4" /> | <img width="421" height="839" alt="Captura de tela 2026-11-29 194218" src="https://github.com/user-attachments/assets/4705a300-8a29-4bc4-b4cf-a278afeae173" /> |

## 2.2. Integração de Hardware e Recursos Nativos

O aplicativo usa os seguintes recursos nativos do dispositivo:

| Recurso nativo                   | Biblioteca / API                                | Uso no ImuniKids                                                           |
| :------------------------------- | :---------------------------------------------- | :------------------------------------------------------------------------- |
| Sistema de arquivos (seleção)    | `file_picker`                                   | Escolher PDF, JPG ou PNG do aparelho para anexar à criança (RF-112)        |
| Sistema de arquivos (salvamento) | `public_file_saver`                             | Salvar o anexo baixado na pasta que o usuário escolher (RF-112 e RF-119)   |
| Armazenamento local              | `shared_preferences` (`SharedPreferencesAsync`) | Manter a sessão (JWT, tipo de usuário, expiração) e o endereço do servidor |
| Interfaces de rede               | `dart:io` (`NetworkInterface`, `HttpClient`)    | Descobrir o backend na rede Wi-Fi local                                    |
| Rede (permissão do Android)      | `AndroidManifest.xml` (`INTERNET`)              | Comunicação com a API REST                                                 |

### 2.2.1. Seleção e gerenciamento de arquivos

A biblioteca `file_picker` abre o seletor de arquivos do sistema, filtrado para os formatos PDF, JPG, JPEG e PNG. Antes do envio, o app confere a extensão e o tamanho (limite de **10 MB**, `AnexoSelecaoArquivo.limiteBytes`). O arquivo é enviado ao backend em uma requisição multipart, com o tipo de conteúdo identificado.

O aplicativo também disponibiliza as seguintes operações:

- Listagem, edição (nome e descrição) e exclusão de anexos, com confirmação antes de excluir;
- Download de arquivos disponibilizados pelo backend;
- Salvamento do arquivo baixado pelo diálogo nativo do sistema (`PublicFileSaver` com `useDialog: true`), mantendo o nome e o tipo de conteúdo;
- Visualização de imagens na própria interface, com ampliação por gesto de pinça (`InteractiveViewer`). PDFs podem ser baixados, mas ainda não são exibidos dentro do app.

### 2.2.2. Persistência local de sessão

A biblioteca `shared_preferences`, utilizada por meio de `SharedPreferencesAsync` ([app_session.dart](../src/mobile/lib/core/session/app_session.dart)), armazena localmente:

- Token de autenticação JWT;
- Tipo de usuário;
- Data e horário de expiração do token;
- Endereço do servidor da API.

A senha do usuário não é armazenada localmente. Ao sair ou quando a sessão é invalidada (token expirado ou resposta `401`), o token, o tipo de usuário e a expiração são removidos. O endereço do servidor é mantido, para que o próximo login não precise repetir a descoberta na rede.

### 2.2.3. Descoberta automática do servidor

Em desenvolvimento, o app encontra o backend na rede local sem IP fixo ([api_config.dart](../src/mobile/lib/core/config/api_config.dart)):

1. Lê os IPv4 privados do aparelho com `NetworkInterface.list()`, priorizando as interfaces Wi-Fi (`wlan*`).
2. Varre cada sub-rede `/24` (hosts `.1` a `.254`) na porta **5050**, com 48 sondas simultâneas e timeout de 400 ms por host.
3. Considera encontrado o host que responde `POST /api/v1/auth/responsavel/login` com corpo vazio com `400`, `401` ou `403` (uma rota inexistente responderia `404`).

Quando a variável `IMUNIKIDS_API_URL` é informada no build (`--dart-define` ou `--dart-define-from-file`), a varredura não é executada. É assim que o APK de produção aponta para a API na Azure (ver [5.3](#53-ambiente-de-produção-azure)).

### 2.2.4. Permissão e configuração de rede no Android

O aplicativo declara a permissão `INTERNET` no `AndroidManifest.xml` principal. Nos manifests dos modos **debug** e **profile**, o atributo `android:usesCleartextTraffic="true"` libera HTTP para o backend local em Docker. O build de **release** aceita somente HTTPS.

### 2.2.5. Recursos previstos e não implementados

O [contexto do projeto](contexto.md) previa recursos nativos que não entraram nesta etapa:

- **Notificações push (FCM/APNs)**: as notificações (RF-106) são consultadas na API ao abrir a tela, sem push;
- **Armazenamento seguro (`flutter_secure_storage`)**: o token fica no `shared_preferences`, restrito ao diretório do app.

---

# 3. Conectividade e Integração de Dados Móveis

_(Esta seção atende diretamente à rubrica **H35b**)_

O front-end mobile do ImuniKids foi desenvolvido em Flutter (Dart) e se comunica com o backend ASP.NET Core 8 por meio de APIs REST, trocando dados em JSON (e multipart no envio de arquivos).

## 3.1. Arquitetura de Comunicação Síncrona / Assíncrona

Toda a comunicação segue o modelo **requisição/resposta síncrono** sobre HTTP: o app envia a requisição e aguarda a resposta da API, que lê e grava no MongoDB. No lado do app, cada chamada é **assíncrona** (`Future` com `async`/`await`), então a interface continua respondendo enquanto a requisição está em andamento e mostra um indicador de carregamento.

O app **não tem modo offline nem fila de sincronização**: sem conexão, a tela mostra a mensagem de erro e o botão **Tentar novamente**, e os dados são buscados de novo na próxima abertura ou ao puxar a lista para baixo.

### 3.1.1. Camada de serviços

A integração fica em `lib/core/api`, com um serviço por módulo. As telas (`lib/features`) não montam requisições: chamam o serviço, que devolve modelos Dart (`lib/core/models`, convertidos com `fromJson`/`toJson`) ou lança `ApiException`.

```mermaid
flowchart LR
    subgraph App["App Flutter (src/mobile)"]
        T["Telas<br/>lib/features"] --> S["Serviços<br/>lib/core/api"]
        S --> C["ApiClient<br/>(JWT, JSON, timeout, erros)"]
        S -. "AuthApi, PerfilApi,<br/>RecuperarSenhaApi, AnexoApi" .-> H["http.Client próprio"]
        T --> SE["AppSession<br/>shared_preferences"]
        T --> CF["ApiConfig<br/>descoberta / IMUNIKIDS_API_URL"]
    end
    C -- "HTTP(S) + Authorization: Bearer" --> API["API REST<br/>ASP.NET Core 8"]
    H -- "HTTP(S)" --> API
    API --> DB[("MongoDB")]
```

### 3.1.2. Fluxo de uma requisição autenticada

```mermaid
sequenceDiagram
    participant Tela as Tela (Flutter)
    participant Servico as Serviço (ex.: CrescimentoApi)
    participant Cliente as ApiClient
    participant API as API ASP.NET Core
    participant DB as MongoDB

    Tela->>Tela: Mostra indicador de carregamento
    Tela->>Servico: listar(criancaId)
    Servico->>Cliente: get(/api/v1/crianca/{id}/crescimento)
    Cliente->>API: GET + Authorization: Bearer {token}
    alt Resposta em até 15 s
        API->>DB: Consulta os dados da criança
        DB-->>API: Documentos
        alt 2xx
            API-->>Cliente: 200 + JSON
            Cliente-->>Servico: Corpo decodificado
            Servico-->>Tela: List<CrescimentoItem>
            Tela->>Tela: Desenha gráfico e lista
        else 401 (token expirado ou inválido)
            API-->>Cliente: 401
            Cliente->>Tela: aoSessaoExpirada()
            Tela->>Tela: Limpa a sessão e volta ao login
        else 403 / 404 / 4xx / 5xx
            API-->>Cliente: Erro {errorCode, message}
            Cliente-->>Tela: ApiException
            Tela->>Tela: Mostra a mensagem e "Tentar novamente"
        end
    else Sem rede ou tempo limite excedido
        Cliente-->>Tela: TimeoutException / SocketException
        Tela->>Tela: Mostra aviso de conexão e "Tentar novamente"
    end
```

### 3.1.3. Endereço do servidor

O endereço do backend é resolvido nesta ordem:

1. `IMUNIKIDS_API_URL` definida no build (`--dart-define` ou `--dart-define-from-file=config/producao.json`);
2. Endereço salvo na sessão (`AppSession.carregarServidor`), gravado no último login;
3. Descoberta automática na rede local (`ApiConfig.discoverBaseUrl`, ver [2.2.3](#223-descoberta-automática-do-servidor)).

### 3.1.4. Autenticação e gerenciamento da sessão

O login (`POST /api/v1/auth/responsavel/login`) devolve o JWT, o tipo de usuário e a data de expiração, que são salvos pela `AppSession`. Ao abrir o app, `main.dart` carrega a sessão: se o token existe e não expirou, o app abre direto na Home; caso contrário, abre o login e limpa o registro.

Nas requisições autenticadas, o token vai no cabeçalho:

```http
Authorization: Bearer {token}
```

O backend não oferece renovação de token. Quando ele expira, a API responde `401` e o app encerra a sessão e volta ao login.

## 3.2. Serviço de Integração de Rede

### 3.2.1. Tratamento das oscilações de rede

| Situação                      | Comportamento do app                                                                                                                                                                          |
| :---------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Rede lenta                    | Cada serviço tem um tempo limite (15 s na maioria; ver [3.2.3](#323-serviços-por-módulo)). Ao estourar, a requisição é cancelada e a tela mostra o aviso de conexão.                          |
| Sem conexão / servidor fora   | A exceção de rede é capturada pela tela, que mostra a mensagem e o botão **Tentar novamente**. No login, sem servidor localizado, o app reinicia a descoberta.                                |
| Re-tentativa                  | **Manual**: botão **Tentar novamente**, puxar a lista para baixo (Histórico, Notificações e Anexos) ou reabrir a tela. Não há re-tentativa automática, para não repetir gravações (POST/PUT). |
| Token expirado (`401`)        | O `ApiClient` chama o callback `aoSessaoExpirada`, e a tela limpa a sessão e volta ao login. Fazem isso a Home, os cards de Crescimento e Marcos, o Histórico, as Notificações e o Perfil.    |
| Sem permissão (`403`) / `404` | Mensagem específica, por exemplo "Você não tem acesso aos dados desta criança." ou "Criança não encontrada."                                                                                  |
| Resposta fora do contrato     | Corpo que não é JSON, ou com formato diferente do esperado, vira `ApiException` com "Resposta inesperada do servidor."                                                                        |

### 3.2.2. ApiClient e tratamento de respostas

O [`ApiClient`](../src/mobile/lib/core/api/api_client.dart) é o cliente HTTP compartilhado pelos serviços. Ele:

- monta a URL a partir do endereço do servidor (`baseUrl`) e da rota;
- executa GET, POST, PUT, PATCH e DELETE;
- envia `Authorization: Bearer {token}` quando há sessão e `Content-Type: application/json` quando há corpo;
- aplica o tempo limite configurado (padrão de **30 s**; cada serviço pode definir outro);
- devolve o corpo JSON decodificado nas respostas 2xx e `null` no `204 No Content`;
- trata 2xx sem corpo como resposta inesperada;
- chama `aoSessaoExpirada` em `401` quando a requisição tinha token;
- converte os erros em [`ApiException`](../src/mobile/lib/core/api/api_exception.dart), com `statusCode`, `errorCode` e `message` lidos do corpo `{errorCode, message}` do backend (ou `title`, ou uma mensagem genérica com o status HTTP).

`AuthApi`, `PerfilApi`, `RecuperarSenhaApi` e `AnexoApi` usam um `http.Client` próprio, com o mesmo formato de erro (`ApiException`). A `AnexoApi` precisa disso para o envio multipart e para devolver os bytes do download.

### 3.2.3. Serviços por módulo

| Serviço                                                                                  |       RF        | Rotas consumidas                                                                                                                                                                                                                                                                  | Cliente       |             Tempo limite              |
| :--------------------------------------------------------------------------------------- | :-------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------ | :-----------------------------------: |
| [`AuthApi`](../src/mobile/lib/core/api/auth_api.dart)                                    |     RF-102      | `POST /api/v1/auth/responsavel/cadastro`<br>`POST /api/v1/auth/responsavel/login`                                                                                                                                                                                                 | `http.Client` | Padrão do `http` (sem limite próprio) |
| [`RecuperarSenhaApi`](../src/mobile/lib/core/api/recuperar_senha_api.dart)               |     RF-118      | `POST /api/v1/auth/responsavel/recuperar-senha/solicitar`<br>`POST /api/v1/auth/responsavel/recuperar-senha/confirmar`                                                                                                                                                             | `http.Client` |                 30 s                  |
| [`PerfilApi`](../src/mobile/lib/core/api/perfil_api.dart)                                | RF-117 / RF-118 | `GET /api/v1/responsavel/perfil`<br>`PUT /api/v1/responsavel/perfil`<br>`PUT /api/v1/responsavel/perfil/senha`                                                                                                                                                                                                              | `http.Client` |                 30 s                  |
| [`HomeApi`](../src/mobile/lib/core/api/home_api.dart)                                    |     RF-116      | `GET /api/v1/responsavel/home`                                                                                                                                                                                                                                                    | `ApiClient`   |                 15 s                  |
| [`CriancaApi`](../src/mobile/lib/core/api/crianca_api.dart)                              |     RF-102      | `POST /api/v1/crianca/cadastro`<br>`GET /api/v1/crianca`<br>`GET /api/v1/crianca/{criancaId}`<br>`PUT /api/v1/crianca/{criancaId}`                                                                                                                                                | `ApiClient`   |                 15 s                  |
| [`VacinacaoApi`](../src/mobile/lib/core/api/vacinacao_api.dart)                          | RF-104 / RF-105 | `GET /api/v1/crianca/{criancaId}/vacinacao`                                                                                                                                                                                                                                       | `ApiClient`   |                 30 s                  |
| [`CrescimentoApi`](../src/mobile/lib/core/api/crescimento_api.dart)                      |     RF-108      | `GET /api/v1/crianca/{criancaId}/crescimento`                                                                                                                                                                                                                                     | `ApiClient`   |                 15 s                  |
| [`MarcosDesenvolvimentoApi`](../src/mobile/lib/core/api/marcos_desenvolvimento_api.dart) |     RF-109      | `GET /api/v1/crianca/{criancaId}/marcos-desenvolvimento`                                                                                                                                                                                                                          | `ApiClient`   |                 15 s                  |
| [`HistoricoApi`](../src/mobile/lib/core/api/historico_api.dart)                          |     RF-119      | `GET /api/v1/crianca/{criancaId}/historico`                                                                                                                                                                                                                                       | `ApiClient`   |                 15 s                  |
| [`NotificacaoApi`](../src/mobile/lib/core/api/notificacao_api.dart)                      | RF-106 / RF-111 | `GET /api/v1/responsavel/notificacoes`<br>`PATCH /api/v1/responsavel/notificacoes/{id}/lida`<br>`GET /api/v1/responsavel/{responsavelId}/autorizacao?status=pendente`<br>`PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}`                                          | `ApiClient`   |                 15 s                  |
| [`AnexoApi`](../src/mobile/lib/core/api/anexo_api.dart)                                  | RF-112 / RF-119 | `GET /api/v1/crianca/{criancaId}/anexos`<br>`POST /api/v1/crianca/{criancaId}/anexos` (multipart)<br>`PATCH /api/v1/crianca/{criancaId}/anexos/{anexoId}`<br>`DELETE /api/v1/crianca/{criancaId}/anexos/{anexoId}`<br>`GET /api/v1/crianca/{criancaId}/anexos/{anexoId}/download` | `http.Client` |                 15 s                  |

### 3.2.4. Detalhes de cada integração

**AuthApi — cadastro e login (T4.5, RF-102).** O cadastro envia nome, CPF, parentesco, e-mail, telefone e senha e recebe `201` **sem token**: o app volta ao login com o e-mail preenchido. O login recebe o JWT e a expiração, que são salvos pela `AppSession`. `400` e `409` viram `ApiException` com a mensagem do backend, exibida em `FToast`.

**HomeApi e card "Minhas crianças" (T4.5, RF-116).** `GET /api/v1/responsavel/home` traz o nome do responsável, a quantidade de notificações não lidas (bolinha no sino) e o resumo das crianças vinculadas. O card fixo usa esse resumo, sem chamada extra; a criança selecionada fica no estado da Home e alimenta as abas.

**CriancaApi — cadastro e edição da criança (T4.5, RF-102).**

- `POST /api/v1/crianca/cadastro` cria a criança;
- `GET /api/v1/crianca/{criancaId}` carrega CPF, sexo e alergia para abrir o formulário de edição preenchido;
- `PUT /api/v1/crianca/{criancaId}` salva a edição;
- `GET /api/v1/crianca` lista as crianças do responsável (já implementado no cliente, disponível para novas telas).

Antes de enviar, a tela valida nome (3 a 120 caracteres), data real e não futura, sexo, 11 dígitos do CPF e alergia (até 200). `400 DADOS_INVALIDOS`/`CPF_INVALIDO` e `409 CRIANCA_JA_CADASTRADA` aparecem no próprio campo do CPF; os demais erros viram aviso. Ao concluir, o app volta para a Home e recarrega os dados, então o card já mostra a criança criada ou atualizada.

**VacinacaoApi e próxima dose (T4.5, RF-104 e RF-105).** A `VacinacaoApi` busca as vacinas aplicadas da criança (`GET /api/v1/crianca/{criancaId}/vacinacao`). A próxima dose é calculada no próprio app, sem endpoint novo no backend:

- `calendario_vacinal.dart` guarda as vacinas do calendário e a idade (em meses) em que cada dose deve ser tomada;
- `situacao_calendario.dart` calcula a data prevista de cada dose a partir da data de nascimento e compara com as vacinas aplicadas (pelo nome da vacina e da dose);
- cada dose fica como `aplicada`, `atrasada` (data prevista já passou) ou `pendente` (data ainda vai chegar), e a lista é ordenada pela data prevista;
- a próxima dose é a primeira da lista que ainda não foi aplicada. Se houver dose atrasada, ela vem primeiro. Se todas estiverem aplicadas, não há próxima dose.

A tela fica em `carteira_vacinal.dart` e é usada pela aba **Carteira** da Home e pela `ProximaDoseScreen`.

**CrescimentoApi (T4.5, RF-108).**

- `GET /api/v1/crianca/{criancaId}/crescimento` lista as medições (data da consulta, idade em meses, peso, altura, perímetro cefálico e IMC);
- o backend responde da mais recente para a mais antiga, e o app reordena da mais antiga para a mais recente para desenhar o gráfico, mantendo a ordem recebida quando duas medições têm a mesma data;
- `401` encerra a sessão; `403` mostra "Você não tem acesso aos dados desta criança."; `404` mostra "Criança não encontrada."; falha de conexão mostra aviso e o botão **Tentar novamente**;
- o app só lê: as medidas são registradas pelo profissional de saúde na versão web.

**MarcosDesenvolvimentoApi (T4.5, RF-109).** `GET /api/v1/crianca/{criancaId}/marcos-desenvolvimento` devolve as avaliações (faixa etária, data, lista de marcos com `descricao` e `atingido`, e observações), convertidas em `AvaliacaoMarcosDesenvolvimento`. O card da Home mostra a última avaliação e a tela de detalhes mostra todas, na ordem enviada pelo backend. `401` encerra a sessão; `403` e `404` mostram mensagens específicas. O responsável só visualiza.

**HistoricoApi (T4.5, RF-119).** `GET /api/v1/crianca/{criancaId}/historico` devolve as consultas da criança, da mais recente para a mais antiga, convertidas em `ConsultaHistorico` (data e horário da liberação do acesso, profissional, estabelecimento com CNES, idade na consulta, vacinas, crescimento, marcos e anexos). Consultas antigas podem vir sem horário e sem unidade, e o app mostra só o que existe. Na tela de detalhes, o botão de baixar anexo usa a `AnexoApi`. `401` encerra a sessão.

**NotificacaoApi (T4.5, RF-106 e RF-111).**

- `GET /api/v1/responsavel/notificacoes` lista as notificações do responsável (aceita o filtro `?somenteNaoLidas=true`), convertidas em `Notificacao`, com o `tipo` lido como número (0 = vacina atrasada, 1 = campanha, 2 = pedido de acesso) ou texto;
- `PATCH /api/v1/responsavel/notificacoes/{id}/lida` marca uma notificação como lida;
- `GET /api/v1/responsavel/{responsavelId}/autorizacao?status=pendente` encontra a solicitação de acesso pendente da criança;
- `PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` responde o pedido com `{ "status": "aprovado" }` ou `{ "status": "negado" }`;
- `401` encerra a sessão; demais erros viram `ApiException` com a mensagem do backend, exibida em aviso na tela.

**AnexoApi (T4.5, RF-112).** O envio usa `http.MultipartRequest` com o arquivo no campo `Arquivo` (tipo de conteúdo definido com `http_parser`) e a descrição opcional em `DescricaoAnexo`. A edição envia `nomeArquivo` e `descricaoAnexo` por `PATCH`; a exclusão usa `DELETE`; o download devolve os bytes da resposta, que são salvos pelo `public_file_saver`. As respostas de erro viram `ApiException`.

**PerfilApi (T4.5, RF-117).** `GET /api/v1/responsavel/perfil` traz nome, e-mail, CPF, parentesco e telefone. `PUT /api/v1/responsavel/perfil` envia apenas `nomeCompleto`, `email` e `telefone` (só dígitos). `401` limpa a sessão e volta ao login; `409 EMAIL_JA_CADASTRADO` aparece no campo de e-mail; `400 DADOS_INVALIDOS` e `404` viram mensagens amigáveis.

**RecuperarSenhaApi (T4.5, RF-118).** Recuperação em dois passos, sem token:
- `solicitarCodigo` envia `email` para `.../recuperar-senha/solicitar` e espera `202`. O backend responde igual para e-mails com ou sem conta.
- `confirmar` envia `email`, `codigo` e `novaSenha` para `.../recuperar-senha/confirmar` e espera `204`.
- `400 CODIGO_INVALIDO`, `400 DADOS_INVALIDOS`, `429` (limite por IP) e demais status viram `ApiException`. As mensagens, com acentuação, são escolhidas no app pelo `errorCode`.

**PerfilApi.alterarSenha (RF-118).** `PUT /api/v1/responsavel/perfil/senha` com `senhaAtual` e `novaSenha` e o token. `204` confirma. `400 SENHA_ATUAL_INCORRETA` vira a mensagem "A senha atual está incorreta.", e `401` segue o tratamento de sessão expirada do perfil.

---

# 4. Estratégia e Relatório de Testes Móveis

_(Esta seção atende diretamente à rubrica **H38c**)_

A estratégia combina testes automatizados no Flutter com validação manual em emulador e aparelho real:

- **Testes unitários** dos serviços de API, da sessão e do cálculo do calendário vacinal. A rede é simulada com `MockClient`, então os testes verificam rota, método, cabeçalho `Authorization`, corpo enviado e tratamento de cada status HTTP sem depender do backend.
- **Testes de componente (widget tests)** das telas: renderização, validação dos formulários sem chamar a rede, estados de carregamento, vazio e erro, navegação entre telas e layout em tela pequena (320×568).
- **Validação instrumentada (manual)** em emulador Android e aparelho real (realme RMX3081 e Samsung): descoberta do servidor na rede Wi-Fi, login contra o backend em Docker, reabertura do app direto na Home, logout e os fluxos de cada funcionalidade, registrados nas capturas da [seção 2.1](#21-telas-desenvolvidas-e-fluxos-de-gestos).

## 4.1. Suíte de Testes Mobile

- **Ferramenta de teste utilizada**: `flutter_test` (SDK do Flutter), com `MockClient` do pacote `http` e `InMemorySharedPreferencesAsync` para isolar rede e armazenamento.
- **Comando de execução**: `flutter test` (análise estática com `flutter analyze`), dentro de `src/mobile`.
- **Resultado da última execução (29/11/2026)**: **153 testes** em 25 arquivos, todos passando; `flutter analyze` sem issues.

### Tabela de Cobertura de Testes Mobile:

| Tela / Módulo Móvel                          | Tipo de Teste (Unitário/Instrumentado) | Comportamento Validado                                                                                                                                                                                                                                                                                                                                                                                                                                               | Status da Suíte |
| :------------------------------------------- | :------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------: |
| **Tela de Login**                            | Componente (widget test)               | `widget_test.dart` (4 casos): renderização dos campos, validação de e-mail/senha vazios sem acesso à rede, navegação ao cadastro pelo link "Criar conta", link "Esqueceu a senha" abre a recuperação com o e-mail digitado e layout em tela pequena (320×568)                                                                                                                                                                                                                                                                   |    ✔️ Passou    |
| **Tela de Criar conta**                      | Componente (widget test)               | `criar_conta_screen_test.dart` (3 casos): renderização do app bar e dos campos (incluindo o `FSelect` de parentesco), validação de todos os campos sem acesso à rede e layout em tela pequena (320×568)                                                                                                                                                                                                                                                              |    ✔️ Passou    |
| **Tela Cadastro da criança (RF-102)**        | Componente (widget test)               | `cadastro_crianca_screen_test.dart` (4 casos): desenha foto, nome, nascimento, sexo, CPF e alergia; no modo edição abre preenchido (nome, data, sexo, CPF e alergia) com botão **Salvar**; **Voltar** retorna à tela anterior; layout em tela pequena (320×568)                                                                                                                                                                                                      |    ✔️ Passou    |
| **Card Minhas crianças (RF-116)**            | Componente (widget test)               | `minhas_criancas_card_test.dart` (2 casos): perfis à esquerda e botão **+** fixo à direita; estado vazio com mensagem e botão **+**                                                                                                                                                                                                                                                                                                                                  |    ✔️ Passou    |
| **Tela inicial — card fixo e abas (RF-116)** | Componente (widget test)               | `home_screen_test.dart` (12 casos): saudação com o nome da API; menu com **Meu perfil** e **Sair**; card por criança com nome/idade e seleção; trocar a criança troca o cartão de crescimento; as quatro abas, com a **Carteira** recebendo a criança selecionada e o **Histórico** mostrando as consultas; **+** e lápis abrem o cadastro (edição preenchida via `GET`); estado vazio; erro e **Tentar novamente**; nome editado no perfil recarrega sem novo login |    ✔️ Passou    |
| **Tela Meu perfil (RF-117)**                 | Componente (widget test)               | `perfil_screen_test.dart` (6 casos): exibe os dados formatados; o telefone abre com máscara; editar envia o `PUT` normalizado (telefone só com dígitos) e atualiza a tela com o aviso; `409` mostra o erro no campo e mantém o modal; validação local bloqueia nome curto, e-mail inválido e telefone sem DDD sem chamar a API; **Cancelar** fecha sem salvar; sem servidor mostra o erro e **Tentar novamente** recarrega                                           |    ✔️ Passou    |
| **Tela Próxima dose (RF-105)**               | Componente (widget test)               | `proxima_dose_screen_test.dart` (4 casos): mostra o nome, o nascimento, a próxima dose atrasada e as doses aplicadas; sem vacinas aplicadas, a próxima é a primeira do calendário; erro `403` mostra a mensagem e **Tentar novamente** busca de novo; sem conexão mostra aviso amigável                                                                                                                                                                              |    ✔️ Passou    |
| **Cartão de crescimento (RF-108)**           | Componente (widget test)               | `crescimento_card_test.dart` (7 casos): resumo com medições e botão de detalhes; sem criança não chama o servidor; sem medições explica que o registro é do profissional; falha com **Tentar novamente**; `403` sem acesso; `401` encerra a sessão; botão abre os detalhes                                                                                                                                                                                           |    ✔️ Passou    |
| **Detalhes do crescimento (RF-108)**         | Componente (widget test)               | `crescimento_detalhes_screen_test.dart` (5 casos): gráfico, última medição e histórico completo; somente leitura; trocar o indicador muda o título do gráfico; sem medições mostra aviso; falha com **Tentar novamente**                                                                                                                                                                                                                                             |    ✔️ Passou    |
| **Tela Histórico de consultas (RF-119)**     | Componente (widget test)               | `historico_screen_test.dart` (7 casos): lista as consultas com data, profissional e unidade; tocar na consulta abre o resumo com data e horário; consulta antiga mostra só a data e as vacinas; baixar anexo usa o download e avisa quando salva; sem consultas mostra o aviso; erro mostra a mensagem e tenta de novo; sessão expirada chama o aviso                                                                                                                |    ✔️ Passou    |
| **Tela de Notificações (RF-106)**            | Componente (widget test)               | `notificacoes_screen_test.dart` (6 casos): lista as notificações com título e mensagem; estado vazio; erro com **Tentar novamente**; tocar numa campanha marca como lida; tocar no pedido de acesso abre o modal **Permitir / Não permitir**; pedido sem pendência avisa "Pedido indisponível"                                                                                                                                                                       |    ✔️ Passou    |
| **AuthApi (RF-102)**                         | Unitário                               | `auth_api_test.dart` (6 casos): login com payload e tratamento de 200/400/401 (`ApiException`); cadastro com payload e tratamento de 201/409/400                                                                                                                                                                                                                                                                                                                     |    ✔️ Passou    |
| **AppSession**                               | Unitário                               | `app_session_test.dart` (6 casos): persistência, expiração, registro inválido e logout; a URL do servidor salva no login é mantida após o logout (RF-117)                                                                                                                                                                                                                                                                                                            |    ✔️ Passou    |
| **ApiClient**                                | Unitário                               | `api_client_test.dart` (8 casos): token no cabeçalho, corpo JSON no POST, `204` sem corpo, 401 com e sem token (`aoSessaoExpirada`), 403 com `errorCode` e resposta que não é JSON                                                                                                                                                                                                                                                                                   |    ✔️ Passou    |
| **HomeApi (RF-116/RF-117)**                  | Unitário                               | `home_api_test.dart` (4 casos): `GET /api/v1/responsavel/home` com `Authorization: Bearer` e leitura do nome do responsável e das notificações não lidas; nome com acento em UTF-8; `401` avisa a sessão expirada; resposta que não é objeto JSON vira `ApiException`                                                                                                                                                                                                |    ✔️ Passou    |
| **CriancaApi (RF-102)**                      | Unitário                               | `crianca_api_test.dart` (4 casos): `POST /api/v1/crianca/cadastro` com Bearer e payload; `PUT /api/v1/crianca/{id}` para editar; `GET /api/v1/crianca/{id}` para abrir a edição preenchida; `GET /api/v1/crianca` lista as crianças do responsável                                                                                                                                                                                                                   |    ✔️ Passou    |
| **PerfilApi (RF-117)**                       | Unitário                               | `perfil_api_test.dart` (10 casos): `GET` com `Authorization: Bearer`, desserialização e formatação de CPF/telefone; `PUT` envia só `nomeCompleto`, `email` e `telefone`; `401`, `404` (sem corpo), `409 EMAIL_JA_CADASTRADO` e `400 DADOS_INVALIDOS` viram `ApiException` com mensagem amigável; `alterarSenha` faz `PUT /perfil/senha` com token (`204`), `400 SENHA_ATUAL_INCORRETA` e `401`                                                                                                                                                                       |    ✔️ Passou    |
| **VacinacaoApi (RF-104/RF-105)**             | Unitário                               | `vacinacao_api_test.dart` (5 casos): GET na rota da criança com token, lista de vacinas, lista vazia, resposta inesperada, 403 e 401                                                                                                                                                                                                                                                                                                                                 |    ✔️ Passou    |
| **Calendário vacinal (RF-105)**              | Unitário                               | `situacao_calendario_test.dart` (6 casos): `somarMeses` (fim do mês), situação de cada dose (aplicada, atrasada, pendente) e escolha da próxima dose                                                                                                                                                                                                                                                                                                                 |    ✔️ Passou    |
| **CrescimentoApi (RF-108)**                  | Unitário                               | `crescimento_api_test.dart` (6 casos): GET na rota da criança com token; ordem da medição mais antiga para a mais recente; mesma data mantém a ordem recebida; lista vazia; `403` vira `ApiException` com o código; resposta que não é lista vira erro                                                                                                                                                                                                               |    ✔️ Passou    |
| **HistoricoApi (RF-119)**                    | Unitário                               | `historico_api_test.dart` (5 casos): busca o histórico da criança com o token; consulta de registro antigo vem sem horário e sem unidade; erro do servidor vira `ApiException` com o status; formatação de datas, hora e idade; medidas sem casa decimal desnecessária                                                                                                                                                                                               |    ✔️ Passou    |
| **NotificacaoApi (RF-106)**                  | Unitário                               | `notificacao_api_test.dart` (15 casos): `GET /notificacoes` com `Authorization: Bearer`, leitura do `tipo` como número e texto, filtro `somenteNaoLidas`, lista vazia; `PATCH .../lida`; busca da autorização pendente da criança; `PATCH` de resposta (aprovar/negar); `401` e `403` viram `ApiException`                                                                                                                                                           |    ✔️ Passou    |
| **RecuperarSenhaApi (RF-118)**               | Unitário                               | `recuperar_senha_api_test.dart` (6 casos): `solicitarCodigo` envia só o `email` (`202`), `400` e `429` viram `ApiException`; `confirmar` envia `email`, `codigo` e `novaSenha` (`204`), `400 CODIGO_INVALIDO` e erro inesperado (HTTP 500) |    ✔️ Passou    |
| **Tela Recuperar senha (RF-118)**            | Componente (widget test)               | `recuperar_senha_screen_test.dart` (4 casos): fluxo completo (e-mail do login → enviar código → código e nova senha → volta ao login com o e-mail); código sem 6 dígitos e confirmação diferente não chamam o servidor; código inválido mostra aviso e mantém o passo 2; sem servidor avisa e não avança |    ✔️ Passou    |
| **MarcosDesenvolvimentoApi (RF-109)**        | Unitário                               | `marcos_desenvolvimento_api_test.dart` (3 casos): resposta válida com os dados da avaliação; lista vazia quando não existem avaliações; resposta em formato inválido vira `ApiException`                                                                                                                                                                                                                                                                             |    ✔️ Passou    |
| **AnexoApi (RF-112)**                        | Unitário                               | `anexo_api_test.dart` (15 casos): listagem com dados e lista vazia; envio de arquivo por requisição multipart; atualização de nome e descrição; exclusão; download; erros HTTP 401, 403 e resposta inválida; conversão do JSON e formatação do tamanho do arquivo                                                                                                                                                                                                    |    ✔️ Passou    |
| **Fluxo de login (ponta a ponta)**           | Instrumentado (manual, via adb)        | Aparelho real (realme RMX3081): descoberta do servidor, login real no backend Docker, reabertura direto no painel e logout                                                                                                                                                                                                                                                                                                                                           |    ✔️ Passou    |
| **Fluxo de cadastro (ponta a ponta)**        | Instrumentado (manual, via adb)        | Aparelho real: navegação login → criar conta, abertura do select de parentesco e validação dos campos                                                                                                                                                                                                                                                                                                                                                                |    ✔️ Passou    |
| **Perfil (ponta a ponta)**                   | Instrumentado (manual, via adb)        | Emulador Android 17 (API 37) + backend local com MongoDB: abrir o perfil pelo menu, editar o nome, salvar e conferir a alteração gravada no banco                                                                                                                                                                                                                                                                                                                    |    ✔️ Passou    |
| **Próxima dose (ponta a ponta)**             | Instrumentado (manual)                 | Emulador Android (Pixel 8 Pro) + backend local com MongoDB: a tela abre para a criança de teste, lê os dados e o histórico pela API e mostra a próxima dose e o calendário                                                                                                                                                                                                                                                                                           |    ✔️ Passou    |

---

# 5. Instruções de Implantação e DevOps Móvel

_(Esta seção atende diretamente à rubrica **H35c**)_

Esta seção descreve como o aplicativo é compilado, empacotado e distribuído, a proposta de automação desse processo, a execução local para testes e o ambiente de produção.

## 5.1. Proposta de Pipeline de Build e Empacotamento Nativo

### 5.1.1. Processo atual (manual)

Hoje o app é distribuído como **APK assinado**, gerado manualmente por um integrante e publicado em uma _Release_ do GitHub. O passo a passo completo está em [deploy/mobile/README.md](../deploy/mobile/README.md):

1. **Chave de assinatura**: criada uma única vez com `keytool` (`upload-keystore.jks`). O arquivo `android/key.properties` aponta para a chave e guarda as senhas; ambos estão no `.gitignore`. O [`build.gradle.kts`](../src/mobile/android/app/build.gradle.kts) usa essa chave no build de release quando o `key.properties` existe, e a chave de debug quando não existe.
2. **Versão**: a cada nova versão, o campo `version` do `pubspec.yaml` é incrementado (por exemplo, `1.0.0+1` → `1.0.1+2`). O número depois do `+` precisa sempre subir, senão o Android recusa a atualização.
3. **Build** apontando para a API de produção:

   ```bash
   cd src/mobile
   flutter build apk --release --dart-define-from-file=config/producao.json
   ```

   O APK sai em `src/mobile/build/app/outputs/flutter-apk/app-release.apk`. O [`proguard-rules.pro`](../src/mobile/android/app/proguard-rules.pro) impede que o R8 remova classes do plugin `shared_preferences` usadas em tempo de execução.

4. **Publicação**: o APK é anexado a uma Release com a tag `mobile-vX.Y.Z` (mesma versão do `pubspec.yaml`), de onde os avaliadores baixam e instalam.

### 5.1.2. Pipeline automatizado proposto (GitHub Actions)

A proposta é automatizar o processo acima com GitHub Actions, em dois gatilhos:

- **Pull request ou push na `main` que altere `src/mobile/**`\*\*: roda a verificação de qualidade (análise estática e testes), bloqueando o merge se algo falhar.
- **Tag `mobile-v*`**: além da verificação, gera o APK assinado e cria a Release com o arquivo anexado.

```mermaid
flowchart LR
    A["Push / PR em src/mobile"] --> B["flutter pub get"]
    B --> C["flutter analyze"]
    C --> D["flutter test"]
    D -->|"tag mobile-v*"| E["Restaura a keystore<br/>dos GitHub Secrets"]
    E --> F["flutter build apk --release<br/>--dart-define-from-file=config/producao.json"]
    F --> G["Release no GitHub<br/>com o APK"]
    D -->|"PR / push"| H["Status do check no PR"]
```

A chave de assinatura fica nos **GitHub Secrets** (o `.jks` em base64 e as senhas), nunca no repositório. Exemplo do workflow proposto (`.github/workflows/mobile.yml`):

```yaml
name: mobile

on:
  pull_request:
    paths: ["src/mobile/**"]
  push:
    branches: [main]
    paths: ["src/mobile/**"]
    tags: ["mobile-v*"]

jobs:
  qualidade:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: src/mobile
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: "3.47.9"
          channel: stable
          cache: true
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test

  release-android:
    needs: qualidade
    if: startsWith(github.ref, 'refs/tags/mobile-v')
    runs-on: ubuntu-latest
    permissions:
      contents: write
    defaults:
      run:
        working-directory: src/mobile
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "17"
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: "3.47.9"
          channel: stable
          cache: true
      - name: Restaura a chave de assinatura
        run: |
          echo "${{ secrets.ANDROID_KEYSTORE_BASE64 }}" | base64 -d > android/upload-keystore.jks
          cat > android/key.properties <<EOF
          storePassword=${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
          keyPassword=${{ secrets.ANDROID_KEY_PASSWORD }}
          keyAlias=upload
          storeFile=../upload-keystore.jks
          EOF
      - run: flutter pub get
      - run: flutter build apk --release --dart-define-from-file=config/producao.json
      - uses: softprops/action-gh-release@v2
        with:
          files: src/mobile/build/app/outputs/flutter-apk/app-release.apk
```

Evoluções possíveis do pipeline:

- gerar também o **App Bundle** (`flutter build appbundle`) para publicação na Google Play;
- distribuir o APK para testadores pelo **Firebase App Distribution**, em vez de Release;
- publicar o relatório de cobertura com `flutter test --coverage`.

### 5.1.3. iOS e lojas de aplicativos (fora do escopo)

O código Flutter também compila para iOS, mas o build (`flutter build ipa`) exige macOS com Xcode e uma conta Apple Developer (US$ 99/ano). No pipeline, seria um job em `runs-on: macos-latest` com os certificados de assinatura nos Secrets. A Google Play exige conta de desenvolvedor (US$ 25), política de privacidade e revisão. Por isso, nesta etapa, a distribuição é feita apenas por APK.

## 5.2. Disponibilização de Ambiente de Teste e Emulação Local

### 5.2.1. Pré-requisitos

- Flutter SDK 3.47 ou superior (exigido pelo Forui `^0.27.6`), que já inclui o Dart SDK compatível com o `pubspec.yaml`;
- Android Studio, com Android SDK e emulador;
- Git;
- Docker e Docker Compose, para executar o backend e o MongoDB.

### 5.2.2. Obtenção do código-fonte

Após clonar o repositório, acessar o diretório do aplicativo, instalar as dependências e verificar o ambiente:

```bash
cd pmv-ads-2026-2-e4-proj-infra-t4-ImuniKids/src/mobile
flutter pub get
flutter doctor
```

### 5.2.3. Inicialização do backend

Para os testes integrados, o backend e o banco de dados devem estar em execução. Na pasta raiz do repositório, copiar o `.env.example` para `.env` e preencher a variável `JWT_SECRET_KEY` (pode ser gerada com `openssl rand -hex 32`); sem ela, o Docker Compose não sobe a API. Em seguida:

```bash
docker compose up -d
docker compose ps
```

A API fica disponível na porta **5050** do computador host (mapeamento `5050:8080` do `docker-compose.yml`). Em desenvolvimento, o backend cria automaticamente a conta de teste do responsável, que vem preenchida no login dos builds de debug.

### 5.2.4. Execução no emulador Android

1. Abrir o Android Studio e iniciar um emulador Android.
2. Aguardar a inicialização completa do dispositivo.
3. No terminal, em `src/mobile`, conferir se o Flutter reconhece o emulador e executar o app:

   ```bash
   flutter devices
   flutter run --dart-define=IMUNIKIDS_API_URL=http://10.0.2.2:5050
   ```

O endereço `10.0.2.2` permite que o emulador acesse o computador host. O parâmetro `IMUNIKIDS_API_URL` informa o servidor diretamente e dispensa a descoberta automática.

### 5.2.5. Execução em aparelho físico (descoberta automática)

Com o aparelho conectado por USB (depuração USB ativada) e na **mesma rede Wi-Fi** do computador que roda o backend, basta executar:

```bash
flutter run
```

O app procura o backend na rede local pela porta 5050 (ver [2.2.3](#223-descoberta-automática-do-servidor)) e mostra no login o endereço encontrado. Na primeira execução, pode ser necessário liberar a porta no firewall do Windows para redes privadas.

### 5.2.6. Execução dos testes e encerramento do ambiente

Com o app e o backend em execução, são feitos os testes manuais de navegação, autenticação, consulta e atualização. Os testes automatizados e a análise estática rodam em `src/mobile`:

```bash
flutter analyze
flutter test
```

Para acompanhar os logs da API e encerrar o ambiente:

```bash
docker compose logs -f api
docker compose stop
```

A execução do app é interrompida no terminal com `Ctrl + C`.

## 5.3. Ambiente de Produção (Azure)

Em produção, o app instalado pelo APK se conecta à API publicada na Azure ([deploy/azure/README.md](../deploy/azure/README.md)):

```mermaid
flowchart LR
    APP["Celular Android<br/>(APK de release)"] -- "HTTPS" --> ACA["Azure Container Apps<br/>API ASP.NET Core 8<br/>(src/backend/Dockerfile)"]
    ACA --> ATLAS[("MongoDB Atlas")]
```

**Como o app encontra a API em cada build:**

| Build                                                                      | Endereço da API                                                                                                |
| :------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------- |
| `flutter run` (debug)                                                      | Descoberta automática na rede Wi-Fi (Docker local, porta 5050, HTTP), ou `--dart-define=IMUNIKIDS_API_URL=...` |
| `flutter build apk --release --dart-define-from-file=config/producao.json` | URL fixa da Azure, definida em [`src/mobile/config/producao.json`](../src/mobile/config/producao.json)         |

**Diferenças do APK de release em relação ao desenvolvimento:**

- aceita **somente HTTPS**: o tráfego HTTP só é liberado nos manifests de debug e profile;
- o login abre com os campos **vazios**: as credenciais de teste só são preenchidas em modo debug (`kDebugMode`);
- quando gerado com o `key.properties`, é assinado com a chave de upload da equipe, o que permite instalar versões novas por cima das anteriores;
- não executa a varredura da rede local, pois a URL vem do `producao.json`.

**Para avaliar o app em produção:**

1. Baixar o APK na Release do GitHub (tag `mobile-vX.Y.Z`) e instalá-lo no Android, permitindo "Instalar apps desconhecidos".
2. Usar dados móveis ou qualquer rede: o app não depende do Docker local.
3. Criar uma conta em **Criar conta** e fazer login. A primeira requisição pode levar alguns segundos, porque o Container App desliga quando ninguém está usando e liga sob demanda.

Se o Container App for recriado e a URL mudar, basta atualizar o `producao.json` e gerar um novo APK.

---

# 6. Referências Acadêmicas e de Engenharia

1. **GOOGLE**. _Material Design Guidelines_. Disponível em: <https://m3.material.io/>.
2. **APPLE**. _Human Interface Guidelines_. Disponível em: <https://developer.apple.com/design/human-interface-guidelines/>.
3. **FLUTTER**. _Flutter documentation_. Disponível em: <https://docs.flutter.dev/>.
4. **FLUTTER**. _Build and release an Android app_. Disponível em: <https://docs.flutter.dev/deployment/android>.
5. **FLUTTER**. _Testing Flutter apps_. Disponível em: <https://docs.flutter.dev/testing/overview>.
6. **DART**. _Asynchronous programming: futures, async, await_. Disponível em: <https://dart.dev/libraries/async/async-await>.
7. **FORUI**. _Forui documentation_. Disponível em: <https://forui.dev/docs>.
8. **PUB.DEV**. _http_, _shared_preferences_, _file_picker_ e _public_file_saver_. Disponível em: <https://pub.dev/>.
9. **ANDROID DEVELOPERS**. _Network security configuration_. Disponível em: <https://developer.android.com/privacy-and-security/security-config>.
10. **GITHUB**. _GitHub Actions documentation_. Disponível em: <https://docs.github.com/actions>.
11. **MICROSOFT**. _Azure Container Apps documentation_. Disponível em: <https://learn.microsoft.com/azure/container-apps/>.
