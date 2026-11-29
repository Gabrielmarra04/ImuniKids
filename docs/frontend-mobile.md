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

| Rubrica Curricular | ID Tarefa | Atividade Semanal | Descrição Detalhada da Tarefa                                        | Estudante Responsável | GitHub Username | Status de Entrega | Evidência/Seção Temática                                                | Autoria Git |
| :----------------: | :-------: | :---------------: | :------------------------------------------------------------------- | :-------------------- | :-------------: | :---------------: | :---------------------------------------------------------------------- | :---------: |
|      **H38b**      |  `T4.1`   |     `ATV4.1`      | Configuração Inicial e Estrutura do App (Expo, Flutter CLI, etc.)    | Melquizedeque S. Lobo |    `zdekdev`    |   `✔️ Entregue`   | [Instalação/README](../src/mobile/README.md)                            |     [ ]     |
|      **H38b**      |  `T4.2`   |     `ATV4.1`      | Desenvolvimento da Navegação Nativa (Tabs, Drawer, Stack)            | Todos     |   `username2`   |  `✔️ Entregue` | [Seção 2.1](#21-telas-desenvolvidas-e-fluxos-de-gestos)                 |     [ ]     |
|      **H38b**      |  `T4.3`   |     `ATV4.1`      | Implementação das Interfaces de Usuário Principais do App            | Todos     |   `username3`   |  `✔️ Entregue` | [Seção 2.1](#21-telas-desenvolvidas-e-fluxos-de-gestos)                 |     [ ]     |
|      **H38b**      |  `T4.4`   |     `ATV4.1`      | Integração com Recursos Físicos (GPS, Câmera, Local Storage)         | Todos    |   `username4`   |  `✔️ Entregue` | [Seção 2.2](#22-integracao-de-hardware-e-recursos-nativos)              |     [ ]     |
|      **H35b**      |  `T4.5`   |     `ATV4.1`      | Sincronismo Remoto das Rota de APIs no Mobile (Axios, Offline-First) | Todos     |   `username5`   |  `✔️ Entregue` | [Seção 3.2](#32-servico-de-integracao-de-rede)                          |     [ ]     |
|      **H38c**      |  `T4.6`   |     `ATV4.2`      | Desenvolvimento de Testes Móveis de Componentes ou Usabilidade       | Todos     |   `username6`   | `✔️ Entregue` | [Seção 4.1](#41-suite-de-testes-mobile)                                 |     [ ]     |
|      **H35c**      |  `T4.7`   |     `ATV4.1`      | Proposta de Pipeline de Build Móvel e Provisionamento                | Todos     |   `username1`   |  `✔️ Entregue` | [Seção 5.1](#51-proposta-de-pipeline-de-build-e-empacotamento-nativo)   |     [ ]     |
|      **H38c**      |  `T4.8`   |     `ATV4.2`      | Roteiro de Emulação e Instruções de Execução Local do App            | Todos     |   `username5`   |  `✔️ Entregue` | [Seção 5.2](#52-disponibilizacao-de-ambiente-de-teste-e-emulacao-local) |     [ ]     |

---

# 1. Escopo e Diretrizes da Interface Móvel

O aplicativo móvel ImuniKids foi desenvolvido utilizando Flutter, com a linguagem Dart, permitindo sua execução em dispositivos Android e iOS a partir de uma única base de código.

A aplicação é destinada exclusivamente aos responsáveis pelas crianças, permitindo o acesso às informações de saúde, acompanhamento do desenvolvimento infantil, gerenciamento de anexos e documentos e demais funcionalidades disponíveis ao perfil.

A comunicação com o backend, desenvolvido em ASP.NET Core 8, ocorre por meio de APIs REST, responsáveis pela troca e atualização de dados.

A interface prioriza a navegação intuitiva, a facilidade de interação por toque, a padronização visual, a responsividade e a apresentação de mensagens de orientação ao usuário.

---

# 2. Desenvolvimento de Telas e Sensores Móveis

_(Esta seção atende diretamente à rubrica **H38b**)_

Abaixo detalhe como as interfaces visuais e os comportamentos nativos físicos foram implementados nos diretórios de código em [src/mobile/](../src/mobile/).

## 2.1. Telas Desenvolvidas e Fluxos de Gestos

Descreva as telas desenvolvidas e como o encadeamento de fluxo de gestos foi construído na prática.

- **Página 1: Login / Autenticação Móvel**: o app abre nesta tela quando não há sessão válida, com os campos **E-mail** e **Senha** (com botão de mostrar/ocultar). Ao tocar em **Entrar**, os campos são validados, o app envia `POST /api/v1/auth/responsavel/login` e, com credenciais válidas, persiste a sessão e abre a tela inicial; em caso de falha, exibe um aviso e permanece na tela.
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

| Aba Histórico | Visualização da consulta | Consulta com vacinas |
| :-----------: | :----------------------: | :------------------: |
| <img src="img/mobile-rf119-historico.png" width="220" alt="Aba Histórico do João: linha do tempo com data, profissional, unidade e resumo de cada consulta, da mais recente para a mais antiga"> | <img src="img/mobile-rf119-consulta.png" width="220" alt="Consulta de 14 de agosto de 2026 às 09:42 com a Dra. Ana Ribeiro na UBS Centro: crescimento, marcos do desenvolvimento e anexo para baixar"> | <img src="img/mobile-rf119-consulta-vacinas.png" width="220" alt="Consulta de 5 de setembro de 2025 às 08:30 na Policlínica Regional Leste: três vacinas aplicadas com dose e lote, crescimento e anexo"> |

- **Página 10: Notificações (RF-106)**: aberta pelo **sino** no cabeçalho da Home (que mostra uma bolinha quando há notificações não lidas). A tela chama `GET /api/v1/responsavel/notificacoes` e lista os avisos do responsável: **alertas de campanha de vacinação** (dose pendente, campanhas) e **pedidos de acesso** de profissionais de saúde aos dados da criança (RF-111). Cada notificação mostra o ícone de sino, o título, a mensagem e uma bolinha quando não lida. Ao tocar numa notificação, ela é marcada como lida (`PATCH /api/v1/responsavel/notificacoes/{id}/lida`). Nos **pedidos de acesso**, a notificação traz a dica "Toque para responder": ao tocar, o app busca a solicitação pendente da criança (`GET /api/v1/responsavel/{responsavelId}/autorizacao?status=pendente`) e abre um modal **Permitir / Não permitir**; a resposta é enviada por `PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` com o status `aprovado` ou `negado`, e um aviso confirma o resultado. Se o pedido já foi respondido ou expirou, mostra "Pedido indisponível".

Notificações (RF-106), no aparelho real (Samsung, Android):

| Lista de notificações | Modal Permitir / Não permitir | Acesso liberado |
| :-------------------: | :---------------------------: | :-------------: |
| <img src="https://github.com/user-attachments/assets/6a7171ad-d83a-4692-ba49-164761f89f5d" width="220" alt="Lista de notificações com o sininho aberto"> | <img src="https://github.com/user-attachments/assets/506b7057-c685-4193-9b1b-a4523e709b09" width="220" alt="Modal perguntando se permite o acesso do profissional aos dados da criança"> | <img src="https://github.com/user-attachments/assets/ec025475-6211-41d9-82cb-727882014858" width="220" alt="Aviso de acesso liberado após permitir"> |

- **Página 11: Alteração de senha do responsavel (RF-118)**: acessada pelo botão Alterar senha na tela de Perfil do responsável. A tela permite que o responsável altere a senha de sua própria conta, informando seu e-mail, a nova senha e a confirmação da nova senha. O e-mail é preenchido inicialmente com o endereço cadastrado no perfil, mas pode ser editado. Os campos de senha possuem opção para visualizar ou ocultar os caracteres digitados. Antes do envio, o aplicativo valida o preenchimento dos campos, verifica se a nova senha possui pelo menos 6 caracteres e confirma se as duas senhas são iguais. Ao confirmar, o aplicativo envia uma requisição POST /api/v1/auth/responsavel/recuperar-senha, com os campos email e novaSenha.

Alteração de senha (RF-118), no aparelho real (Samsung, Android):

| Aleterar senha 
| :-------------------: |
|<img width="431" height="846" alt="Captura de tela 2026-11-29 192205" src="https://github.com/user-attachments/assets/f7e12b2f-3819-4aab-9629-e32c0eca045b" /> | 

- **Página 12: Anexos e documentos da criança (RF-112)**: acessada pela opção Anexos na área de informações da criança. A tela permite que o usuário consulte e gerencie os documentos vinculados à criança. São apresentados os arquivos já cadastrados, com opções para visualizar, baixar, editar e excluir cada anexo. Para adicionar um novo documento, o usuário seleciona um arquivo disponível no dispositivo e realiza o envio pelo aplicativo. Ao visualizar um anexo, o aplicativo apresenta seu conteúdo quando compatível. A opção de download permite salvar o arquivo no dispositivo, mantendo seu nome e tipo de conteúdo. Na exclusão, o usuário pode remover o documento da lista de anexos da criança.

Anexos e documentos da criança (RF-112), no aparelho real (Samsung, Android):

| Tela de anexos | Opções na tela de anexos |  
| :-------------------: |:-------------------: |
| <img width="426" height="860" alt="Captura de tela 2026-11-29 193259" src="https://github.com/user-attachments/assets/4ca1d875-0160-4e0a-8e70-e270cba5e329" /> |<img width="428" height="860" alt="Captura de tela 2026-11-29 193519" src="https://github.com/user-attachments/assets/a0f838d2-9af3-4355-8bcb-3e7a2f88ddb0" />

- **Página 13: Marcos do desenvolvimento (RF-109)**: acessada pelo botão Ver avaliações no card Marcos do desenvolvimento, localizado na tela inicial (Home), abaixo do card de Crescimento. O card apresenta um resumo da última avaliação registrada para a criança selecionada, exibindo a faixa etária avaliada e a quantidade de marcos atingidos em relação ao total de marcos avaliados. Ao selecionar a opção Ver avaliações, o aplicativo abre a tela de detalhes, que apresenta o histórico das avaliações de desenvolvimento registradas pelo profissional de saúde. Cada avaliação exibe a faixa etária, a data de realização, a descrição dos marcos avaliados e seus respectivos resultados, indicando quais foram atingidos e quais não foram atingidos. A tela também apresenta as observações registradas pelo profissional de saúde. As informações são consultadas por meio de uma requisição `GET /api/v1/crianca/{criancaId}/marcos-desenvolvimento` , considerando a criança selecionada na Home. O responsável possui acesso somente à visualização dos registros, não podendo cadastrar ou alterar avaliações.

Marcos do desenvolvimento (RF-109), no aparelho real (Samsung, Android):

| Card de marcos de desenvolvimento | Tela de marco de desenvolvimento |  
| :-------------------: | :-------------------: |
| <img width="419" height="863" alt="Captura de tela 2026-11-29 194206" src="https://github.com/user-attachments/assets/300b9665-d9a8-4544-b81d-7ee1cd82eed4" />  | <img width="421" height="839" alt="Captura de tela 2026-11-29 194218" src="https://github.com/user-attachments/assets/4705a300-8a29-4bc4-b4cf-a278afeae173" />



## 2.2. Integração de Hardware e Recursos Nativos

O aplicativo mobile utiliza recursos nativos do dispositivo para seleção, armazenamento e gerenciamento de arquivos, além de recursos de persistência local e comunicação em rede.

## 2.2.1. Seleção e gerenciamento de arquivos

A biblioteca `file_picker` permite selecionar arquivos armazenados no dispositivo nos formatos PDF, JPG, JPEG e PNG, respeitando o limite
de 10 MB por arquivo. Os documentos selecionados podem ser enviados ao backend por meio da API REST.

O aplicativo também disponibiliza as seguintes operações:

- Listagem, edição e exclusão de anexos;
- Download de arquivos disponibilizados pelo backend;
- Salvamento dos arquivos baixados em um local escolhido pelo usuário;
- Visualização de imagens diretamente na interface, com possibilidade
  de ampliação.
  
## 2.2.2. Persistência local de sessão

A biblioteca shared_preferences, utilizada por meio de `SharedPreferencesAsync`, armazena localmente as informações necessárias
à manutenção da sessão:

- Token de autenticação JWT;
- Tipo de usuário;
- Data e horário de expiração do token;
- Endereço do servidor da API.
  
A senha do usuário não é armazenada localmente. Os dados da sessão são removidos quando ocorre o encerramento ou a invalidação da sessão.

## 2.2.3. Descoberta automática do servidor

O aplicativo possui um mecanismo de descoberta automática do backend na rede local. Por meio de `NetworkInterface.list()`, identifica os
endereços IPv4 privados do dispositivo, priorizando interfaces Wi-Fi, e verifica os hosts da sub-rede na porta 5050.

A identificação do servidor ocorre por meio de uma requisição à rota de autenticação. Também é possível configurar manualmente o endereço da API utilizando a variável `IMUNIKIDS_API_URL`.

## 2.2.4. Permissão e configuração de rede no Android

O aplicativo declara a permissão INTERNET no `AndroidManifest.xml`, necessária para a comunicação com o backend.

Nos arquivos de configuração dos ambientes debug e profile, o atributo `android:usesCleartextTraffic="true"` permite o tráfego HTTP,
utilizado durante os testes com o servidor local.

---.

# 3. Conectividade e Integração de Dados Móveis

_(Esta seção atende diretamente à rubrica **H35b**)_

## .Arquitetura de Comunicação

O front-end mobile do ImuniKids foi desenvolvido em Flutter, utilizando Dart, e realiza a comunicação com o backend ASP.NET Core 8 por meio de APIs REST.

A integração foi organizada em uma camada de serviços de API, localizada em `lib/core/api`, responsável por concentrar as operações de comunicação com o servidor. Foram implementados serviços específicos para os diferentes módulos do aplicativo, como autenticação, cadastro e consulta de crianças, vacinação, crescimento, marcos do desenvolvimento, histórico, notificações, anexos e perfil do responsável.

Essa organização separa as operações de acesso aos dados da construção das interfaces, permitindo que cada funcionalidade utilize os serviços correspondentes.

## .Configuração da Conexão e Consumo das APIs

A comunicação com o backend utiliza o pacote `http`, declarado nas dependências do projeto. Para padronizar as requisições, foi implementada a classe `ApiClient`, responsável por:

- Construir as requisições a partir do endereço do servidor e da rota da API;
- Executar operações utilizando os métodos HTTP GET, POST, PUT, PATCH e DELETE;
- Configurar os cabeçalhos das requisições;
- Serializar os dados enviados em formato JSON;
- Processar e decodificar as respostas recebidas;
- Aplicar limites de tempo para a execução das requisições;
- Centralizar o tratamento das respostas e dos erros HTTP.

O endereço do backend é obtido por meio da classe `ApiConfig`. O aplicativo possui um mecanismo de descoberta do servidor na rede local, que identifica endereços IPv4 privados e verifica a disponibilidade do serviço na porta 5050. Também existe a possibilidade de configurar diretamente o endereço por meio da variável de ambiente `IMUNIKIDS_API_URL`.

Após a identificação do servidor, seu endereço é utilizado pelas classes responsáveis pelas chamadas às APIs.

## .Integração dos Dados entre o Aplicativo e o Backend

Cada módulo do aplicativo possui serviços responsáveis pelas operações correspondentes às suas funcionalidades. Entre as integrações implementadas estão:

- **Autenticação:** cadastro e login do responsável, com envio das credenciais ao backend.
- **Crianças:** cadastro, edição, consulta individual e listagem das crianças vinculadas ao responsável.
- **Vacinação:** consulta dos registros de vacinação associados à criança.
- **Crescimento:** consulta do histórico de medições e organização dos registros por data.
- **Marcos do desenvolvimento:** consulta das avaliações dos marcos do desenvolvimento infantil.
- **Histórico:** consulta dos registros de histórico da criança.
- **Notificações:** consulta das notificações e envio de respostas às solicitações de autorização de acesso.
- **Anexos e documentos:** envio, listagem, edição, exclusão e download de arquivos vinculados à criança.
- **Perfil:** consulta e atualização dos dados do responsável.

As informações estruturadas são transmitidas em JSON. Para operações com arquivos, como o envio de documentos, é utilizada a comunicação multipart, com identificação do tipo de conteúdo do arquivo.

As respostas recebidas são convertidas em modelos Dart por meio de métodos como `fromJson` e `toJson`, permitindo que os dados sejam utilizados pelas respectivas funcionalidades do aplicativo.

## .Autenticação e Gerenciamento da Sessão

A autenticação do responsável é realizada por meio dos serviços de cadastro e login. Após o login, o aplicativo armazena as informações necessárias para manter a sessão, incluindo o token JWT, o tipo de usuário, a validade do token e o endereço do servidor.

Essa persistência é realizada utilizando o pacote `shared_preferences`, por meio da implementação `SharedPreferencesAsync`.

Nas requisições que exigem autenticação, o token é enviado no cabeçalho HTTP:

`Authorization: Bearer {token}`

O cliente HTTP também permite configurar um callback para identificar respostas HTTP 401, indicando uma sessão expirada ou inválida.

Quando isso ocorre, o aplicativo executa o fluxo de encerramento da sessão, limpa os dados armazenados e direciona o responsável novamente para a tela de login.

A senha do usuário não é armazenada na persistência local da sessão.

## .Tratamento de Respostas e Erros

O tratamento das respostas do servidor é realizado principalmente pela classe `ApiClient`, com a utilização da classe `ApiException` para representar erros retornados pelas APIs.

As respostas HTTP são verificadas de acordo com seus códigos de status. Respostas de sucesso são processadas pelo aplicativo, enquanto respostas de erro são interpretadas para identificar informações como código e mensagem retornados pelo backend.

A estrutura de tratamento contempla:

- Respostas HTTP de sucesso, incluindo operações sem conteúdo de retorno, como HTTP 204;
- Erros de autenticação e autorização;
- Dados inválidos ou respostas inesperadas;
- Mensagens de erro disponibilizadas pelo backend;
- Falhas de comunicação e tempo limite excedido;
- Encerramento da sessão quando identificada uma resposta HTTP 401.

As telas utilizam essas informações para apresentar mensagens de orientação ao responsável, além de controlar estados de carregamento e falha durante as operações de comunicação.

## .Atualização e Apresentação dos Dados

O fluxo de integração entre o front-end e o backend ocorre conforme a operação realizada pelo usuário. Nas consultas, o aplicativo solicita os dados ao servidor, processa as respostas e converte as informações para os modelos utilizados pelas interfaces.

Nas operações de cadastro, edição, exclusão e atualização, o aplicativo envia os dados correspondentes à API e trata o resultado retornado pelo backend.

As telas também realizam novas consultas quando necessário para atualizar as informações apresentadas. Na tela inicial, por exemplo, a seleção de uma criança permite carregar os dados relacionados ao registro selecionado, atualizando os componentes correspondentes.

Dessa forma, a comunicação entre o aplicativo mobile e o backend integra as operações de consulta e alteração de dados às interfaces do ImuniKids, permitindo que as informações sejam apresentadas conforme as respostas dos serviços disponibilizados pela API.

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

**Card "Minhas crianças" e cadastro/edição da criança (T4.5, RF-102).** O card fixo da home usa o resumo de crianças que já vem em `GET /api/v1/responsavel/home`, sem chamada extra; a criança selecionada fica no estado da Home e alimenta o conteúdo das abas.

O cadastro e a edição usam a `CriancaApi` (`lib/core/api/crianca_api.dart`), que passa pelo `ApiClient` com o JWT no `Authorization: Bearer`, corpo JSON e timeout de 15 s:

- `POST /api/v1/crianca/cadastro` para criar a criança;
- `GET /api/v1/crianca/{criancaId}` para carregar CPF, sexo e alergia e abrir o formulário de edição preenchido;
- `PUT /api/v1/crianca/{criancaId}` para salvar a edição;
- `GET /api/v1/crianca` lista as crianças do responsável (já implementado no cliente, disponível para novas telas).

Antes de enviar, a tela valida nome (3–120 caracteres), data real e não futura, sexo, 11 dígitos do CPF e alergia (até 200). `400 DADOS_INVALIDOS`/`CPF_INVALIDO` e `409 CRIANCA_JA_CADASTRADA` aparecem no próprio campo do CPF; os demais erros viram aviso e `401` encerra a sessão. Ao concluir, o app volta para a home e recarrega os dados, então o card já mostra a criança criada ou atualizada. Não há retry automático nem fila offline: em caso de falha, o usuário tenta novamente pela própria tela.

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

A tela fica em `carteira_vacinal.dart` e é usada pela `ProximaDoseScreen` e pela aba **Carteira** da home.

**CrescimentoApi (T4.5, RF-108).** O cartão e a tela de detalhes leem as medições da criança pela `CrescimentoApi` (`lib/core/api/crescimento_api.dart`), que usa o `ApiClient` (JWT no `Authorization: Bearer`, timeout de 30 s):

- `GET /api/v1/crianca/{criancaId}/crescimento` lista as medições (data da consulta, idade em meses, peso, altura, perímetro cefálico e IMC);
- o back-end responde da mais recente para a mais antiga, e o app reordena da mais antiga para a mais recente para desenhar o gráfico, mantendo a ordem recebida quando duas medições têm a mesma data;
- o gráfico tem um ponto por medição, e o eixo horizontal mostra a data da consulta;
- `401` encerra a sessão; `403` mostra "Você não tem acesso aos dados desta criança."; `404` mostra "Criança não encontrada."; falha de conexão mostra aviso e o botão **Tentar novamente**;
- o app só lê: as medidas são registradas pelo profissional de saúde na versão web, por isso o responsável não tem formulário de registro.

**NotificacaoApi (T4.6, RF-106).** A tela de notificações usa a `NotificacaoApi` (`lib/core/api/notificacao_api.dart`), que passa pelo `ApiClient` (JWT no `Authorization: Bearer`, timeout de 15 s):

- `GET /api/v1/responsavel/notificacoes` lista as notificações do responsável (aceita o filtro `?somenteNaoLidas=true`), convertidas em `Notificacao` (`lib/core/models/notificacao_models.dart`), com o `tipo` lido como número (0 = vacina atrasada, 1 = campanha, 2 = pedido de acesso);
- `PATCH /api/v1/responsavel/notificacoes/{id}/lida` marca uma notificação como lida;
- `GET /api/v1/responsavel/{responsavelId}/autorizacao?status=pendente` encontra a solicitação de acesso pendente de uma criança, para responder ao pedido;
- `PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` responde o pedido com `{ "status": "aprovado" }` ou `{ "status": "negado" }`.
- `401` encerra a sessão; demais erros viram `ApiException` com a mensagem do backend, exibida em aviso na tela. Não há retry automático nem fila offline: a lista é recarregada ao puxar para baixo ou ao reabrir a tela.

---

# 4. Estratégia e Relatório de Testes Móveis

_(Esta seção atende diretamente à rubrica **H38c**)_

[Explique a abordagem de testes focados na usabilidade móvel. Se houveram testes automatizados de componentes ou testes dinâmicos de renderização física, detalhe localmente.]

A estratégia combina testes automatizados no Flutter com validação instrumentada em aparelho real. Os automatizados cobrem os contratos das APIs, a persistência da sessão e a renderização/validação das telas (login, cadastro do responsável, card e cadastro/edição da criança, perfil, vacinas e crescimento), sem depender de rede (descoberta do servidor e cliente HTTP isolados). A validação ponta a ponta foi feita em aparelho Android real (realme RMX3081): descoberta do servidor na rede Wi-Fi, login contra o backend em Docker, reabertura do app direto no painel, logout, navegação até o cadastro, seleção de parentesco e validação dos campos do formulário.

## 4.1. Suíte de Testes Mobile

- **Ferramenta de Teste Utilizada**: `flutter_test` (SDK do Flutter), com `MockClient` do pacote `http` e `InMemorySharedPreferencesAsync` para isolar rede e armazenamento.
- **Comando de Execução**: `flutter test` (análise estática com `flutter analyze`).
- **Resultado da última execução**: 119 testes, todos passando; `flutter analyze` sem issues.

### Tabela de Cobertura de Testes Mobile:

| Tela / Módulo Móvel                          | Tipo de Teste (Unitário/Instrumentado) | Comportamento Validado                                                                                                                                                                                                                                                                                                                                                                                                     | Status da Suíte |
| :------------------------------------------- | :------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------: |
| **Tela de Login**                            | Componente (widget test)               | Renderização dos campos, validação de e-mail/senha vazios sem acesso à rede, navegação ao cadastro pelo link "Criar conta" e layout em tela pequena (320×568)                                                                                                                                                                                                                                                              |    ✔️ Passou    |
| **Tela de Criar conta**                      | Componente (widget test)               | Renderização do app bar e dos campos (incluindo o `FSelect` de parentesco), validação de todos os campos sem acesso à rede e layout em tela pequena (320×568)                                                                                                                                                                                                                                                              |    ✔️ Passou    |
| **Tela Cadastro da criança (RF-102)**        | Componente (widget test)               | `cadastro_crianca_screen_test.dart` (4 casos): desenha foto, nome, nascimento, sexo, CPF, alergia e anexos; no modo edição abre preenchido (nome, data, sexo, CPF e alergia) com botão **Salvar**; **Voltar** retorna à tela anterior; layout em tela pequena (320×568)                                                                                                                                                    |    ✔️ Passou    |
| **Card Minhas crianças (RF-116)**            | Componente (widget test)               | `minhas_criancas_card_test.dart` (2 casos): perfis à esquerda e botão **+** fixo à direita; estado vazio com mensagem e botão **+**                                                                                                                                                                                                                                                                                        |    ✔️ Passou    |
| **Tela inicial — card fixo e abas (RF-116)** | Componente (widget test)               | `home_screen_test.dart` (12 casos): saudação com o nome da API; card por criança com nome/idade e seleção; abas e **Em breve**; a aba **Carteira** recebe a criança selecionada; edição abre o cadastro preenchido (`GET`); estado vazio; erro e **Tentar novamente**; nome editado no perfil recarrega sem novo login                                                                                                     |    ✔️ Passou    |
| **Tela Meu perfil (RF-117)**                 | Componente (widget test)               | `perfil_screen_test.dart` (6 casos): exibe os dados formatados; o telefone abre com máscara; editar envia o `PUT` normalizado (telefone só com dígitos) e atualiza a tela com o aviso; `409` mostra o erro no campo e mantém o modal; validação local bloqueia nome curto, e-mail inválido e telefone sem DDD sem chamar a API; **Cancelar** fecha sem salvar; sem servidor mostra o erro e **Tentar novamente** recarrega |    ✔️ Passou    |
| **AuthApi**                                  | Unitário                               | Login: payload e tratamento de 200/400/401 (`ApiException`). Cadastro: payload e tratamento de 201/409/400                                                                                                                                                                                                                                                                                                                 |    ✔️ Passou    |
| **AppSession**                               | Unitário                               | Persistência, expiração, registro inválido e logout; a URL do servidor salva no login é mantida após o logout (RF-117)                                                                                                                                                                                                                                                                                                     |    ✔️ Passou    |
| **ApiClient**                                | Unitário                               | Token no cabeçalho, corpo JSON no POST, `204` sem corpo, 401 com e sem token (`aoSessaoExpirada`), 403 com `errorCode` e resposta que não é JSON                                                                                                                                                                                                                                                                           |    ✔️ Passou    |
| **HomeApi (RF-116/RF-117)**                  | Unitário                               | `home_api_test.dart` (4 casos): `GET /api/v1/responsavel/home` com `Authorization: Bearer` e leitura do nome do responsável e das notificações não lidas; nome com acento em UTF-8; `401` avisa a sessão expirada; resposta que não é objeto JSON vira `ApiException`                                                                                                                                                      |    ✔️ Passou    |
| **CriancaApi (RF-102)**                      | Unitário                               | `crianca_api_test.dart` (4 casos): `POST /api/v1/crianca/cadastro` com Bearer e payload; `PUT /api/v1/crianca/{id}` para editar; `GET /api/v1/crianca/{id}` para abrir a edição preenchida; `GET /api/v1/crianca` lista as crianças do responsável                                                                                                                                                                         |    ✔️ Passou    |
| **CrescimentoApi (RF-108)**                  | Unitário                               | `crescimento_api_test.dart` (6 casos): GET na rota da criança com token; ordem da medição mais antiga para a mais recente; mesma data mantém a ordem recebida; lista vazia; `403` vira `ApiException` com o código; resposta que não é lista vira erro                                                                                                                                                                     |    ✔️ Passou    |
| **Cartão de crescimento (RF-108)**           | Componente (widget test)               | `crescimento_card_test.dart` (7 casos): resumo com medições e botão de detalhes; sem criança não chama o servidor; sem medições explica que o registro é do profissional; falha com **Tentar novamente**; `403` sem acesso; `401` encerra a sessão; botão abre os detalhes                                                                                                                                                 |    ✔️ Passou    |
| **Detalhes do crescimento (RF-108)**         | Componente (widget test)               | `crescimento_detalhes_screen_test.dart` (5 casos): gráfico, última medição e histórico completo; somente leitura; trocar o indicador muda o título do gráfico; sem medições mostra aviso; falha com **Tentar novamente**                                                                                                                                                                                                   |    ✔️ Passou    |
| **PerfilApi (RF-117)**                       | Unitário                               | `perfil_api_test.dart` (7 casos): `GET` com `Authorization: Bearer`, desserialização e formatação de CPF/telefone; `PUT` envia só `nomeCompleto`, `email` e `telefone`; `401`, `404` (sem corpo), `409 EMAIL_JA_CADASTRADO` e `400 DADOS_INVALIDOS` viram `ApiException` com mensagem amigável                                                                                                                             |    ✔️ Passou    |
| **VacinacaoApi**                             | Unitário                               | GET na rota da criança com token, lista de vacinas, lista vazia, resposta inesperada, 403 e 401                                                                                                                                                                                                                                                                                                                            |    ✔️ Passou    |
| **Calendário vacinal**                       | Unitário                               | `somarMeses` (fim do mês), situação de cada dose (aplicada, atrasada, pendente) e escolha da próxima dose                                                                                                                                                                                                                                                                                                                  |    ✔️ Passou    |
| **Fluxo de login (ponta a ponta)**           | Instrumentado (manual, via adb)        | Descoberta do servidor, login real no backend Docker, reabertura direto no painel e logout                                                                                                                                                                                                                                                                                                                                 |    ✔️ Passou    |
| **Fluxo de cadastro (ponta a ponta)**        | Instrumentado (manual, via adb)        | Navegação login → criar conta, abertura do select de parentesco e validação dos campos no aparelho                                                                                                                                                                                                                                                                                                                         |    ✔️ Passou    |
| **Perfil (ponta a ponta)**                   | Instrumentado (manual, via adb)        | Emulador Android 17 + backend local com MongoDB: abrir o perfil pelo cabeçalho, editar o nome, salvar e conferir a alteração gravada no banco                                                                                                                                                                                                                                                                              |    ✔️ Passou    |
| **Tela Próxima dose (RF-105)**               | Componente (widget test)               | `proxima_dose_screen_test.dart` (4 casos): mostra o nome, o nascimento, a próxima dose atrasada e as doses aplicadas; sem vacinas aplicadas, a próxima é a primeira do calendário; erro `403` mostra a mensagem e **Tentar novamente** busca de novo; sem conexão mostra aviso amigável                                                                                                                                    |    ✔️ Passou    |
| **Próxima dose (ponta a ponta)**             | Instrumentado (manual)                 | Emulador Android 17 + backend local com MongoDB: a tela abre para a criança de teste, lê os dados e o histórico pela API e mostra a próxima dose e o calendário                                                                                                                                                                                                                                                            |    ✔️ Passou    |
| **NotificacaoApi (RF-106)**                  | Unitário                               | `notificacao_api_test.dart` (15 casos): `GET /notificacoes` com `Authorization: Bearer`, leitura do `tipo` como número e texto, filtro `somenteNaoLidas`, lista vazia; `PATCH .../lida`; busca da autorização pendente da criança; `PATCH` de resposta (aprovar/negar); `401` e `403` viram `ApiException` | ✔️ Passou |
| **Tela de Notificações (RF-106)**            | Componente (widget test)               | `notificacoes_screen_test.dart` (6 casos): lista as notificações com título e mensagem; estado vazio; erro com **Tentar novamente**; tocar numa campanha marca como lida; tocar no pedido de acesso abre o modal **Permitir / Não permitir**; pedido sem pendência avisa "Pedido indisponível" | ✔️ Passou |
| **Módulo alteração de senha do responsavel (RF-118)**            | Unitário               | `recuperar_senha_api_test.dart` (4 casos): Valida a solicitação de alteração de senha, incluindo envio dos dados, sucesso (HTTP 204), dados inválidos (HTTP 400), conta não encontrada (HTTP 404) e erro inesperado (HTTP 500). | ✔️ Passou |
| **Módulo Marcos do Desenvolvimento (RF-109)**            | Unitário               | `marcos_desenvolvimento_api_test.dart` (4 casos): (3 casos): Valida o retorno de avaliações de marcos do desenvolvimento, incluindo resposta válida com dados da avaliação, retorno de lista vazia quando não existem avaliações e tratamento de resposta em formato inválido (ApiException). | ✔️ Passou |
| **Módulo de anexos e documentos da criança (RF-112)**            | Unitário               | `anexo_api_test.dart` anexo_api_test.dart (15 casos): Valida a listagem de anexos, incluindo retorno de dados e lista vazia; envio de arquivos por requisição multipart; atualização de nome e descrição; exclusão; download de arquivos; tratamento de erros HTTP 401, 403 e resposta inválida; conversão de dados JSON e formatação do tamanho dos arquivos. | ✔️ Passou |

---

# 5. Instruções de Implantação e DevOps Móvel

_(Esta seção atende diretamente à rubrica **H35c**)_

Esta seção apresenta os procedimentos utilizados para preparar o ambiente de desenvolvimento, executar e testar o aplicativo móvel ImuniKids. O aplicativo foi desenvolvido em Flutter e sua execução local é realizada por meio do Flutter SDK, utilizando emuladores ou dispositivos Android.

## 5.1. Proposta de Pipeline de Build e Empacotamento Nativo

[Instruções teóricas de como configurar o empacotamento automatizado do app. Explique como seria planejado o pipeline de automação para gerar artefatos de teste (.apk, .ipa) ou usar canais modernos de nuvem para compilação.]

O aplicativo ImuniKids utiliza Flutter e Dart para o desenvolvimento mobile. O processo de compilação é realizado por meio das ferramentas disponibilizadas pelo próprio Flutter SDK.

As dependências necessárias para a execução do aplicativo estão declaradas no arquivo pubspec.yaml, sendo instaladas por meio do comando: flutter pub get

A verificação do código e a execução dos testes automatizados são realizadas utilizando os comandos: flutter analyze e flutter test

Esses procedimentos permitem verificar a integridade do código e validar as funcionalidades implementadas durante o desenvolvimento.

## 5.2.1. Pré-requisitos

Para preparar o ambiente de desenvolvimento, são necessários: 

- Flutter SDK; Dart SDK compatível com a versão declarada no projeto;
- Android Studio;
- Android SDK e ferramentas de emulação;
- Git;
- Docker e Docker Compose para execução do backend.

## 5.2.2. Obtenção do Código-Fonte

Após clonar o repositório do projeto, acessar o diretório do aplicativo mobile: 

cd pmv-ads-2026-2-e4-proj-infra-t4-ImuniKids/src/mobile

Instalar as dependências declaradas no projeto: flutter pub get

Verificar a configuração do ambiente Flutter: flutter doctor

## 5.2.3. Inicialização do Backend

Para realizar os testes integrados, o backend e o banco de dados devem estar em execução.

Na pasta raiz do repositório, executar:

docker compose up -d

Verificar o estado dos containers:

docker compose ps

A API do ImuniKids é disponibilizada na porta 5050 do computador host, por meio do mapeamento configurado no Docker.

---

## 5.2. Disponibilização de Ambiente de Teste e Emulação Local

A execução do aplicativo em ambiente de emulação utiliza o Android Studio.

O procedimento consiste em:

1- Abrir o Android Studio.
2- Iniciar um emulador Android configurado.
3- Aguardar a inicialização completa do dispositivo.
4- Acessar o diretório src/mobile pelo terminal.
5- Verificar se o Flutter reconhece o emulador: flutter devices

Com o emulador iniciado, executar o aplicativo utilizando:

flutter run --dart-define=IMUNIKIDS_API_URL=http://10.0.2.2:5050

O endereço 10.0.2.2 permite que o emulador Android acesse o computador host, onde o backend está disponibilizado na porta 5050.

O parâmetro IMUNIKIDS_API_URL permite configurar diretamente o endereço do servidor utilizado pelo aplicativo, dispensando a descoberta automática do backend.

## 5.2.5. Configuração da Conexão com o Backend

O aplicativo possui um mecanismo de descoberta automática do servidor, implementado na classe ApiConfig.

Esse mecanismo identifica endereços IPv4 privados disponíveis na rede local e verifica a presença do backend na porta 5050.

Quando necessário, o endereço do servidor também pode ser informado diretamente por meio da variável IMUNIKIDS_API_URL.

Dessa forma, o aplicativo consegue estabelecer a comunicação com o backend durante os testes locais, conforme a configuração de rede utilizada.

## 5.2.6. Execução dos Testes e Encerramento do Ambiente

Com o aplicativo e o backend em execução, são realizados testes de navegação, autenticação, consulta e atualização das informações disponibilizadas pelas APIs.

Os testes automatizados do aplicativo mobile são executados por meio do comando: flutter test

Para acompanhar os registros de execução da API, utilizar: docker compose logs -f api

Ao finalizar os testes, a execução do aplicativo pode ser interrompida pelo terminal com Ctrl + C.

Para interromper os containers do backend: docker compose stop

---

# 6. Referências Acadêmicas e de Engenharia

[Registre os livros, manuais ou diretrizes de design móvel utilizados (ex: Material Design da Google ou Human Interface Guidelines da Apple).]

1. **GOOGLE**. _Material Design Guidelines_. Disponível em: <https://m3.material.io/>.
2. **APPLE**. _Human Interface Guidelines_. Disponível em: <https://developer.apple.com/design/human-interface-guidelines/>.
3. [Adicione referências de manuais e documentações oficiais das tecnologias híbridas ou nativas aplicadas].
