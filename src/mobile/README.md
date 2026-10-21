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
- **Títulos**: telas usam `context.theme.colors.primary` (login) e delta de estilo no `FHeader` (home).
- **Links/CTAs de texto**: usar sempre `context.theme.colors.primary` (entra com o "Criar conta"/"Esqueci a senha" da fase 2).

## ⚡ Usuário de Teste Pré-preenchido

A tela de login já abre com as credenciais da conta de teste (RF-102) preenchidas (`lib/core/config/test_credentials.dart` — **remover antes do release**):

| Campo | Valor |
| :--- | :--- |
| E-mail | `responsavel@imunikids.com` |
| Senha | `Teste123` |

> A conta é criada **automaticamente pelo backend** no startup, caso ainda não exista (`Seed:TestResponsavel` em `src/backend` — ligado apenas em Development). Basta subir o Docker Compose.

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

## 🧩 Escopo Atual (RF — requisitos funcionais)

Responsável pelo módulo: **Melquizedeque S. Lobo (`zdekdev`)** — RF-101/RF-102.

| Fase | Entrega | RF | Status |
| :--- | :--- | :---: | :---: |
| 1 | Tela de login do responsável (`POST /api/v1/auth/responsavel/login`) | RF-102 | ✅ |
| 1 | Tela inicial vazia (esqueleto de navegação) | RF-116 | ✅ |
| 2 | Cadastro de responsável + vinculação de criança | RF-102 | ⏳ |
| 3 | Conteúdo da tela inicial (crianças vinculadas, carteira, histórico, notificações, perfil) | RF-116 | ⏳ |
| 3 | Recuperação de senha | RF-118 | ⏳ |

Estrutura do código:

```
lib/
├── main.dart                     # bootstrap
├── app.dart                      # MaterialApp + temas Forui
├── core/
│   ├── config/api_config.dart    # esquema de descoberta do servidor
│   ├── api/auth_api.dart         # POST /api/v1/auth/responsavel/login
│   ├── api/api_exception.dart    # erros tipados {errorCode, message}
│   └── models/login_models.dart  # espelhos dos DTOs do backend
└── features/
    ├── login/login_screen.dart   # RF-102 (fase 1)
    └── home/home_screen.dart     # RF-116 (esqueleto)
```
