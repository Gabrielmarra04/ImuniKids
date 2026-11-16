# 📱 Módulo Mobile (Aplicação Móvel)

Este diretório contém todo o código-fonte da aplicação móvel do **responsável pela criança**, desenvolvida em **Flutter** para smartphones.

---

## 🚀 Orientações de Desenvolvimento

Para manter a organização e a qualidade do projeto, garanta que:

1. O código use as lógicas do ecossistema mobile (Flutter) consumindo os endpoints da [backend](../../src/backend).
2. O aplicativo seja responsivo, de acordo com os fluxos e wireframes desenhados em [docs/frontend-mobile.md](../../docs/frontend-mobile.md).
3. Seja descrita a configuração de compilação ou build necessária.

## 🎨 Biblioteca de Interface — Forui

A interface do app usa **[Forui](https://forui.dev/docs)** (widgets `F*`, inspirado em shadcn/ui).

- Versão: `^0.27.6` — exige **Flutter 3.47+**.
- Importe `package:forui/forui.dart` para os widgets (`FButton`, `FTextField`, `FScaffold`, `FHeader`, `FToaster`…) e `package:material_ui/material_ui.dart` para `MaterialApp`/`Theme`/`Text` (o Forui se apoia nesse pacote; **não** importe `package:flutter/material.dart` junto deles).
- Setup base em `lib/app.dart`: temas `FTheme.neutral.light/dark.touch` + `toApproximateMaterialTheme()` + `FToaster`/`FTooltipGroup` no `builder` do `MaterialApp`.
- Ícones: `FLucideIcons` (embutido em `forui`).

## 🩷 Cor da Marca

`#1C6B6B` é a cor principal (`ImuniColors.primary` em `lib/core/config/brand_colors.dart`), aplicada ao tema Forui em `lib/app.dart` via `FColors.copyWith` + factory `FThemeData(...)`:

- **Botão** (`FButton` variante primary): fundo na cor da marca; hover/pressed/disabled derivam de `colors.primary` automaticamente.
- **Wordmark "ImuniKids"**: ícone `FLucideIcons.stethoscope` em `primary` + texto em `ImuniColors.accent` (`#F59E0B`), como no portal web — a cor de destaque fica restrita à marca (contraste baixo para texto de corpo).
- **Títulos**: telas usam `context.theme.colors.primary` (login) e delta de estilo no `FHeader` (home).
- **Links/CTAs de texto**: usar sempre `context.theme.colors.primary` — implementado em `lib/core/widgets/imuni_link.dart` (`ImuniLink`): "Não tem conta · Criar conta" no login e "Já tenho conta · Entrar" no cadastro.

## 📝 Cadastro de Responsável (RF-102 — fase 2)

O link **Não tem conta · Criar conta**, no rodapé do login, abre
`lib/features/cadastro/criar_conta_screen.dart`. A tela usa `FHeader.nested`
com o título alinhado à esquerda (`ImuniKids - Criar conta`, marca em
`ImuniColors.accent`) e botão de voltar, formulário direto no corpo (sem
cartão) em uma coluna centralizada de até 440 dp, e o parentesco é um
`FSelect` com a lista predefinida (`_parentescos`) — CPF e parentesco ocupam
uma linha inteira cada.
O formulário (nome completo, CPF, parentesco, e-mail, telefone, senha e
confirmação) repete no cliente os limites do backend
(`AuthResponsavelService`): nome 3–120, parentesco 3–40, CPF com 11 dígitos,
telefone com DDD (10 ou 11), e-mail válido e senha com ao menos 6 caracteres.

O `POST /api/v1/auth/responsavel/cadastro` responde `201` **sem token**: ao
concluir, a tela volta para o login com o e-mail pré-preenchido, e o JWT é
obtido no login. `409` (e-mail/CPF já cadastrado) é exibido no `FToast` com a
mensagem do backend.

## ⚡ Usuário de Teste Pré-preenchido

A tela de login já abre com as credenciais da conta de teste (RF-102) preenchidas (`lib/core/config/test_credentials.dart` — **remover antes do release**):

| Campo  | Valor                       |
| :----- | :-------------------------- |
| E-mail | `responsavel@imunikids.com` |
| Senha  | `Teste123`                  |

> A conta é criada **automaticamente pelo backend** no startup, caso ainda não exista (`Seed:TestResponsavel` em `src/backend` — ligado apenas em Development). Basta subir o backend — pelo Docker Compose ou pelo `dotnet run` (ver [Execução sem Docker](#-execução-sem-docker-dotnet-run--mongodb-local)).

## 🗺️ Descoberta Dinâmica do Servidor na Rede Wi-Fi

O backend ASP.NET Core roda em **Docker no PC** e publica a porta `5050` no host (`netstat`: `TCP 0.0.0.0:5050 LISTENING`); Swagger em `http://localhost:5050/swagger/index.html`.

O app **não usa IP fixo**: `lib/core/config/api_config.dart` executa o esquema de teste rápido:

1. Lê os IPv4 privados das interfaces do aparelho (`NetworkInterface.list`; Wi-Fi `wlan*` primeiro).
2. Varre cada sub-rede `/24` (hosts `.1`–`.254`) na porta `5050`, com 48 conexões simultâneas e timeout de 400ms por host.
3. Identifica o servidor pelo contrato da rota `POST /api/v1/auth/responsavel/login`: corpo vazio responde **400 `DADOS_INVALIDOS`** (rota inexistente responde 404 — comportamento verificado contra o backend real).
4. Exibe o IP encontrado na tela de login (`Servidor conectado: http://<ip>:5050`).

Qualquer integrante da equipe, na mesma rede Wi-Fi do servidor, roda o app e ele encontra o backend sozinho — sem `adb reverse` e sem editar IP. Para forçar um endereço específico (CI, servidor remoto):

```shell
flutter run --dart-define=IMUNIKIDS_API_URL=http://<ip>:5050
```

Como o servidor local é `http://` (sem TLS), o `AndroidManifest.xml` tem `android:usesCleartextTraffic="true"` — aceitável apenas para ambiente de desenvolvimento.

## 🛠️ Como Executar a Aplicação

1. **Requisitos Prévios**: Flutter SDK 3.47+ (vínculo com a Forui), Android SDK com `adb` (em `%LOCALAPPDATA%\Android\Sdk\platform-tools`) e Docker com o backend no ar (`docker ps`).
2. **Setup do Projeto**: `flutter pub get` (dependências principais: `forui ^0.27.6`, `http ^1.6.0`, `material_ui ^1.8.0`, `shared_preferences ^2.5.6`).
3. **Execução** (em `src/mobile`): `flutter run` — com o **aparelho/emulador na mesma rede Wi-Fi do servidor**, a varredura encontra a API automaticamente. Para forçar a URL: `flutter run --dart-define=IMUNIKIDS_API_URL=http://<ip-do-pc>:5050`.
4. **Testes**: `flutter test` (unitários/componentes) e `flutter analyze`.

## 💻 Execução sem Docker (`dotnet run` + MongoDB local)

Para quem tem o **MongoDB instalado na máquina** (serviço do Windows na porta `27017`, visualizado pelo MongoDB Compass) e não usa Docker.

### 1. Backend

```bash
cd src/backend
dotnet run --launch-profile http
```

- A API sobe em **`http://localhost:5149`** (Swagger em `http://localhost:5149/swagger`).
- Em Development ela usa `mongodb://localhost:27017`, banco **`imunikids_dev`** (é esse que aparece no Compass), e cria a conta de teste do responsável no startup.

### 2. App no emulador Android (recomendado)

O emulador enxerga o `localhost` do PC pelo endereço especial **`10.0.2.2`**, então basta apontar a URL — sem firewall e sem IP da rede:

```bash
cd src/mobile
flutter run -d emulator-5554 --dart-define=IMUNIKIDS_API_URL=http://10.0.2.2:5149
```

A tela de login deve exibir `Servidor conectado: http://10.0.2.2:5149`. A primeira compilação (Gradle) leva alguns minutos; as seguintes são rápidas.

### 3. App em celular físico (mesma Wi-Fi)

A descoberta automática procura a porta **5050**, então suba o backend aberto para a rede nessa porta:

```bash
cd src/backend
dotnet run --launch-profile http --urls http://0.0.0.0:5050
```

Depois rode `flutter run` sem `--dart-define`. Na primeira vez, aceite o aviso do Firewall do Windows para **redes privadas**.

### Emulador não abre? (Windows)

Se o VS Code/Android Studio mostrar _"The Android emulator exited with code 1"_ e `emulator -accel-check` disser que não há hipervisor, falta a **virtualização**:

1. Ative a virtualização na BIOS/UEFI do PC (**SVM Mode** em AMD, **Intel VT-x** em Intel).
2. Ative a **Plataforma do Hipervisor do Windows** (PowerShell como Administrador) e reinicie:
   ```powershell
   Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform, VirtualMachinePlatform -All
   ```
3. Confira: `& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -accel-check` deve responder `WHPX ... is installed and usable`.

### Rodando pelo VS Code (F5)

Com as extensões **Dart** e **Flutter** instaladas, crie `.vscode/launch.json` na **raiz do repositório** (a pasta `.vscode/` é ignorada pelo Git, então cada integrante cria a sua):

```jsonc
{
  "version": "0.2.0",
  "configurations": [
    // Frontend web (portal do profissional) — Chrome na porta 5173
    {
      "name": "frontend",
      "cwd": "src\\frontend",
      "request": "launch",
      "type": "dart",
      "deviceId": "chrome",
      "args": [
        "--web-port=5173",
        "--dart-define=IMUNIKIDS_API_URL=http://localhost:5149",
      ],
    },
    // Mobile no emulador Android (10.0.2.2 = localhost do PC)
    {
      "name": "mobile",
      "cwd": "src\\mobile",
      "request": "launch",
      "type": "dart",
      "args": ["--dart-define=IMUNIKIDS_API_URL=http://10.0.2.2:5149"],
    },
    // Mobile em celular físico na mesma Wi-Fi (backend com --urls http://0.0.0.0:5050)
    {
      "name": "mobile (celular físico)",
      "cwd": "src\\mobile",
      "request": "launch",
      "type": "dart",
    },
    // Profile/release não rodam em emulador — use com o celular físico
    {
      "name": "mobile (profile mode)",
      "cwd": "src\\mobile",
      "request": "launch",
      "type": "dart",
      "flutterMode": "profile",
    },
    {
      "name": "mobile (release mode)",
      "cwd": "src\\mobile",
      "request": "launch",
      "type": "dart",
      "flutterMode": "release",
    },
  ],
}
```

Fluxo: suba o backend (`dotnet run --launch-profile http`), escolha o dispositivo na barra de status do VS Code, selecione a configuração em **Run and Debug** e aperte **F5**. Salvar um arquivo aplica o _hot reload_.

## 🧩 Escopo Atual (RF — requisitos funcionais)

Responsável pelo módulo: **Melquizedeque S. Lobo (`zdekdev`)** — RF-101/RF-102.

| Fase | Entrega                                                                                                                  |   RF   | Status |
| :--- | :----------------------------------------------------------------------------------------------------------------------- | :----: | :----: |
| 1    | Tela de login do responsável (`POST /api/v1/auth/responsavel/login`)                                                     | RF-102 |   ✅   |
| 1    | Tela inicial vazia (esqueleto de navegação)                                                                              | RF-116 |   ✅   |
| 2    | Cadastro de responsável (`POST /api/v1/auth/responsavel/cadastro`)                                                       | RF-102 |   ✅   |
| 2    | Vinculação de criança ao responsável                                                                                     | RF-102 |   ⏳   |
| 3    | Conteúdo da tela inicial (crianças vinculadas, carteira, histórico, notificações, perfil)                                | RF-116 |   ⏳   |
| 3    | Recuperação de senha                                                                                                     | RF-118 |   ⏳   |
| 3    | Perfil do responsável: consulta e edição de nome/e-mail/telefone (`GET`/`PUT /api/v1/responsavel/perfil`) — Gabriel Yuri | RF-117 |   ✅   |

### 👤 Perfil do responsável (RF-117)

- **Acesso**: ícone de perfil no cabeçalho da tela inicial (ao lado do logout).
- **Tela "Meu perfil"** (`features/perfil/perfil_screen.dart`): carrega `GET /api/v1/responsavel/perfil` com o JWT da sessão e mostra nome, e-mail, CPF (`000.000.000-00`), parentesco e telefone (`(00) 00000-0000`). Sem servidor ou sem rede, mostra a mensagem e o botão **Tentar novamente**.
- **Modal "Editar dados"**: **nome**, **e-mail** e **telefone** são editáveis (CPF e parentesco não). Valida no app com as mesmas regras do backend (nome de 3 a 120 caracteres, e-mail válido, telefone com DDD de 10 ou 11 dígitos — aceita máscara e envia só os dígitos) e envia `PUT /api/v1/responsavel/perfil`. Se nada mudou, fecha sem chamar a API. E-mail de outra conta (`409`) aparece como erro no próprio campo; ao salvar, a tela é atualizada e aparece o aviso "Perfil atualizado". O novo e-mail passa a ser o login.
- **Sessão expirada** (`401`): limpa a sessão e volta para o login.
- **Nome na tela inicial**: a Home mostra "Olá, {primeiro nome}" e o nome completo, vindos de `GET /api/v1/responsavel/home` (o backend lê o nome no banco, não no token). Ao voltar da tela "Meu perfil" a Home recarrega, então o nome editado aparece na hora, sem novo login.
- **Endereço do servidor**: o login agora salva a URL do servidor (`AppSession.salvarServidor`); a tela de perfil usa, nesta ordem, o `--dart-define=IMUNIKIDS_API_URL`, a URL salva e, por último, a varredura da rede Wi-Fi. Assim o perfil funciona mesmo quando o app reabre direto na tela inicial.

Estrutura do código:

```
lib/
├── main.dart                     # bootstrap
├── app.dart                      # MaterialApp + temas Forui
├── core/
│   ├── config/api_config.dart    # esquema de descoberta do servidor
│   ├── api/auth_api.dart         # POST /api/v1/auth/responsavel/login
│   ├── api/perfil_api.dart       # GET/PUT /api/v1/responsavel/perfil (RF-117)
│   ├── api/home_api.dart         # GET /api/v1/responsavel/home (nome do responsável)
│   ├── api/api_exception.dart    # erros tipados {errorCode, message}
│   ├── models/login_models.dart  # espelhos dos DTOs do backend
│   ├── models/perfil_models.dart # perfil do responsável (RF-117)
│   ├── models/home_models.dart   # dados da tela inicial
│   └── session/app_session.dart  # JWT + URL do servidor persistidos
│   ├── api/auth_api.dart         # POST /api/v1/auth/responsavel/{cadastro,login}
│   ├── api/api_exception.dart    # erros tipados {errorCode, message}
│   ├── models/login_models.dart  # espelhos dos DTOs do backend (login + cadastro)
│   └── widgets/                  # ImuniCard (cartão) e ImuniLink (links de rodapé)
└── features/
    ├── login/login_screen.dart         # RF-102 (fase 1)
    ├── cadastro/criar_conta_screen.dart # RF-102 (fase 2)
    └── home/home_screen.dart           # RF-116 (esqueleto)
    ├── login/login_screen.dart   # RF-102 (fase 1)
    ├── home/home_screen.dart     # RF-116 (esqueleto): saudação com o nome + atalho para o perfil
    └── perfil/perfil_screen.dart # RF-117: tela "Meu perfil" + modal "Editar dados"
```
