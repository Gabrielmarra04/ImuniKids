# 💻 Módulo Frontend Web (Portal do Profissional de Saúde)

Aplicação web do ImuniKids para o **profissional de saúde** (UBS/CNES), construída em **Flutter Web** e consumindo a API do backend em [src/backend](../backend).

---

## 🧱 Stack

| Camada | Tecnologia |
| :--- | :--- |
| Interface | **Flutter Web** (Dart) |
| Biblioteca de UI | **Forui** `^0.27.6` — a mesma do app mobile (`FTextField`, `FSelect`, `FButton`, `FScaffold`, `FHeader`, `FToaster`) |
| Tema | cor principal da marca **`#1C6B6B`** (`lib/core/config/brand_colors.dart` + `lib/app.dart`) |
| HTTP | pacote `http` |
| Sessão | `shared_preferences` (localStorage no navegador) |

> O objetivo é compartilhar a mesma linguagem visual do app mobile (Forui), mudando apenas o alvo (Web) e o fluxo de autenticação do profissional.

## 🚀 Como executar

### Opção A — Docker (recomendado para testar a entrega)

Na **raiz do repositório**:

```bash
docker compose up -d --build
```

O Dockerfile da API tem um estágio Flutter que executa `flutter build web` e copia o resultado para o `wwwroot` do backend. Assim, **o próprio backend serve o Flutter Web na raiz `/`**:

- Front: **http://localhost:5050/**
- API/Swagger: `http://localhost:5050/swagger`

Como o front e a API ficam na mesma origem, as chamadas usam caminhos relativos (`/api/...`) — sem CORS e sem configurar IP.

> O primeiro build baixa a imagem do SDK Flutter e compila o web (pode levar alguns minutos). Os seguintes usam cache.
>
> **Cache do navegador:** o build troca o service worker do Flutter por um *stub* que não faz cache e se desregistra (`web/flutter_service_worker_stub.js`); o `index.html` também limpa registros/caches antigos. Se você já abriu uma versão anterior, faça um **hard refresh** (`Ctrl+Shift+R`) uma vez. O zoom do navegador deve estar em 100% (`Ctrl+0`) para o texto renderizar na resolução nativa.

### Opção B — Desenvolvimento local (hot reload)

1. **Requisitos:** Flutter 3.47+ e o backend no Docker na porta 5050 (`docker compose up -d` sem `--build`).
2. **Setup:**
   ```bash
   cd src/frontend
   flutter pub get
   ```
3. **Execução** (navegador Chrome, porta fixa para casar com o CORS):
   ```bash
   flutter run -d chrome --web-port=5173
   ```
   Ou, para servir sem abrir o navegador (útil para testes automatizados):
   ```bash
   flutter run -d web-server --web-hostname=127.0.0.1 --web-port=5173
   ```
4. **Backend em outro endereço** (ex.: IP da máquina na rede):
   ```bash
   flutter run -d chrome --dart-define=IMUNIKIDS_API_URL=http://192.168.15.117:5050
   ```
5. **Qualidade:** `flutter analyze` e `flutter test`.

> Em desenvolvimento, o backend precisa permitir a origem do front (`Cors:AllowedOrigins`). Em Development já estão liberadas `http://localhost:5173` e `http://127.0.0.1:5173` (e qualquer porta local, já que o `flutter run -d chrome` pode escolher outra).

### Opção C — Sem Docker (`dotnet run --launch-profile http`)

Nesse modo a API sobe em **http://localhost:5149** (definido em `src/backend/Properties/launchSettings.json`) e **não serve o Flutter na raiz `/`** — o `wwwroot` só é preenchido pelo build do Docker. O front roda separado:

1. **MongoDB** (necessário para o login): use o Mongo que você já tem. Se for o container do `docker-compose`, basta iniciá-lo; se não tiver nenhum, suba um:
   ```bash
   # se já usa o compose:
   docker start imunikids-mongo

   # ou, se ainda não tiver um Mongo:
   docker run -d --name imunikids-mongo -p 127.0.0.1:27017:27017 \
     -e MONGO_INITDB_ROOT_USERNAME=admin \
     -e MONGO_INITDB_ROOT_PASSWORD=admin123 \
     mongo:7
   ```
   ```powershell
   $env:MongoDb__ConnectionString = "mongodb://admin:admin123@127.0.0.1:27017/imunikids_dev?authSource=admin"
   ```
   > O database usado em Development é `imunikids_dev` (`appsettings.Development.json`). Se você tem um Mongo local **sem** autenticação, pode usar `mongodb://localhost:27017` (o valor padrão do appsettings).
2. **JWT:** configure o user-secret uma vez, conforme o [README do backend](../backend/README.md#3-configurar-o-segredo-do-jwt-uma-vez-por-máquina).
3. **API:**
   ```bash
   cd src/backend
   dotnet run --launch-profile http
   ```
   Swagger: `http://localhost:5149/swagger`.
4. **Front (hot reload):**
   ```bash
   cd src/frontend
   flutter run -d chrome --web-port=5173 \
     --dart-define=IMUNIKIDS_API_URL=http://localhost:5149
   ```
   O CORS em Development aceita qualquer porta local.

#### Script automático (Windows)

O script [`build_flutter_end_start_backend.cmd`](build_flutter_end_start_backend.cmd) automatiza a Opção C: compila o Flutter Web (`same-origin`), recria `src/backend/wwwroot/` com o build e inicia `dotnet run --launch-profile http`:

```bat
src\frontend\build_flutter_end_start_backend.cmd
```

- O `wwwroot` é **recriado a cada execução** (artefato de build, não versionado).
- Requisitos: Flutter 3.47+ no PATH, .NET SDK 8.0.418 e MongoDB acessível.
- Se o Mongo for o do Docker (com autenticação), defina a connection string antes de rodar:
  ```bat
  set "MongoDb__ConnectionString=mongodb://admin:admin123@127.0.0.1:27017/imunikids_dev?authSource=admin"
  src\frontend\build_flutter_end_start_backend.cmd
  ```
- Ao final, front e API ficam em **http://localhost:5149/** (Swagger em `/swagger`).

**Quer o Flutter servido na raiz `/` sem Docker?** Compile com `same-origin` e copie para o `wwwroot` do backend:

```bash
cd src/frontend
flutter build web --release --dart-define=IMUNIKIDS_API_URL=same-origin
```

```powershell
# na raiz do repositório
New-Item -ItemType Directory -Force src/backend/wwwroot | Out-Null
Copy-Item -Recurse -Force src/frontend/build/web/* src/backend/wwwroot/
```

Depois rode a API normalmente e acesse **http://localhost:5149/** — o `Program.cs` detecta o `wwwroot/index.html` e ativa o SPA + fallback (`/painel` etc.).

## 🔐 Fluxo de login do profissional

Implementado em `lib/features/login/login_screen.dart`:

1. O profissional digita o **CNS** (somente números, até 15 dígitos).
2. Ao completar 15 dígitos, o app chama `POST /api/v1/auth/profissional/consulta-cns`.
3. A resposta traz o nome do profissional e os **vínculos ativos**, exibidos no **select de estabelecimento (CNES)**.
4. A senha só é liberada **depois** da escolha do estabelecimento.
5. Ao entrar, o app chama `POST /api/v1/auth/profissional/login` (`{ cns, cnes, senha }`), persiste o JWT e abre o painel.

O painel (`lib/features/painel/painel_screen.dart`) é um esqueleto: mostra nome, estabelecimento/CNES e CNS extraídos do JWT, além de logout. Sem sessão válida, o app abre no login.

## 🧪 Profissional de teste

O backend cria automaticamente um profissional de teste no startup (somente em Development), via `Seed:TestProfissional` em [src/backend/appsettings.Development.json](../backend/appsettings.Development.json):

| Campo | Valor |
| :--- | :--- |
| CNS | `700406463990141` (real, existe no DATASUS) |
| Senha | `Teste123` |
| Estabelecimento | escolha qualquer vínculo ativo retornado pela consulta |

> O login do profissional **revalida CNS × CNES no DATASUS**, então o serviço do DATASUS precisa estar acessível no momento do teste.
>
> A tela de login exibe esses dados de teste logo abaixo do formulário. Os dados (CNS, senha e instruções) usam `SelectableText`, permitindo selecionar e copiar no navegador.

### Criança e responsável de teste (autorização de acesso, RF-111)

Também em Development, o seed cria um responsável e uma criança vinculada a ele (`Seed:TestResponsavel` e `Seed:TestCrianca`):

| Conta | Dados |
| :--- | :--- |
| Responsável | `responsavel@imunikids.com` / senha `Teste123` |
| Criança | Helena Silva, CPF `529.982.247-25`, nascida em 10/05/2024 |

Roteiro: entre como profissional, busque o CPF `52998224725` no cabeçalho e clique em **Solicitar acesso**. Como o app mobile ainda não tem a tela de resposta, aprove pelo Swagger:

1. `POST /api/v1/auth/responsavel/login` com o e-mail e a senha acima, e use o token em **Authorize**.
2. `PATCH /api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` com `{ "status": "aprovado" }`. Os dois ids aparecem na resposta de `GET /api/v1/responsavel/{responsavelId}/autorizacao?status=pendente` (o `responsavelId` é o `sub` do token).

Em até 5 segundos a tela da criança e o cartão **Solicitações de acesso** do painel inicial mudam sozinhos para **Aprovado**.

## 🧪 Como testar

### 1. Preparar o ambiente

**Opção A — build completo no Docker (recomendado):**

```bash
# na raiz do repositório
docker compose up -d --build   # Mongo + API + Flutter Web compilado
```

Abra **`http://localhost:5050/`**. A API deve registrar o seed no boot:

```bash
docker logs imunikids-api --tail 50
# "Profissional de teste criado automaticamente: CNS 700406463990141."
# ou "Profissional de teste já existe, nada a fazer: CNS 700406463990141."
```

**Opção B — desenvolvimento com hot reload:**

```bash
docker compose up -d            # apenas Mongo + API
cd src/frontend
flutter pub get
flutter run -d chrome --web-port=5173
```

Abra `http://localhost:5173`.

### 2. Roteiro manual (fluxo feliz)

| Passo | Ação | Resultado esperado |
| :---: | :--- | :--- |
| 1 | Digitar o CNS `700406463990141` | Após a consulta (pode levar alguns segundos), o select é habilitado e a descrição mostra o nome do profissional |
| 2 | Abrir o select de estabelecimento | Lista de vínculos ativos (SMART MED, Mackenzie, Santa Casa…) |
| 3 | Selecionar um estabelecimento | O campo de senha é habilitado |
| 4 | Digitar a senha `Teste123` | — |
| 5 | Clicar em **Entrar** | Redireciona ao painel com nome, estabelecimento, CNES, CNS e validade da sessão |
| 6 | Recarregar a página | Continua no painel (sessão persistida no navegador) |
| 7 | Clicar no ícone de logout (canto superior direito) | Volta para a tela de login e limpa a sessão |

### 3. Cenários de erro

| Cenário | Como reproduzir | Resultado esperado |
| :--- | :--- | :--- |
| CNS inválido | Digitar `111111111111111` (15 dígitos, DV inválido) | Mensagem abaixo do campo: “O CNS deve conter 15 digitos e possuir digito verificador valido.” |
| Senha incorreta | CNS válido + estabelecimento + senha errada | Toast “CNS ou senha incorretos.” (HTTP 401) |
| DATASUS indisponível | Sem acesso ao DATASUS | Erro informando indisponibilidade (HTTP 503), sem travar a tela |
| CNS sem vínculos ativos | CNS válido sem vínculos | “Nenhum vínculo ativo encontrado para este CNS.” |

> O login reconsulta o DATASUS para validar o CNES; em redes lentas a resposta pode demorar (timeout de 60s no app).

### 4. Testes automatizados

```bash
flutter analyze     # análise estática
flutter test
```

| Arquivo | Cobertura |
| :--- | :--- |
| `test/profissional_api_test.dart` | contrato de `consulta-cns` e `login` (200, 400 `CNS_INVALIDO`, 401 `CREDENCIAIS_INVALIDAS`) com `MockClient` |
| `test/app_session_test.dart` | persistência da sessão, expiração, limpeza e ausência de registro |
| `test/widget_test.dart` | renderização da tela de login e validação de CNS vazio sem acesso à rede |
| `test/autorizacao_api_test.dart` | contrato da busca por CPF, da solicitação e da situação do acesso (RF-111): token no cabeçalho, 200/201, 409 `SOLICITACAO_PENDENTE`, 429 `LIMITE_DE_BUSCAS_EXCEDIDO`, 401 `TOKEN_EXPIRADO` |
| `test/acesso_crianca_screen_test.dart` | tela de acesso à criança: solicitar, acompanhar a cada 5 s até aprovar, pedido negado e CPF sem criança |
| `test/painel_screen_test.dart` | cartão "Solicitações de acesso" do painel: os quatro status, filtro por status, paginação de 5 em 5, acompanhamento do pedido pendente e lista vazia |

### 5. Servir sem abrir o navegador (automação)

```bash
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=5173
```

Acesse `http://127.0.0.1:5173`. Para testes com Playwright/Selenium, clique no placeholder **“Enable accessibility”** para expor a árvore semântica do Flutter.

## 📁 Estrutura

```
lib/
├── main.dart                    # carrega a sessão e inicia o app
├── app.dart                     # MaterialApp + FTheme (#1C6B6B) + rotas
├── core/
│   ├── api/profissional_api.dart    # consulta-cns e login (+ erros tipados)
│   ├── api/autorizacao_api.dart     # busca por CPF e autorização de acesso (RF-111)
│   ├── config/api_config.dart       # URL base + --dart-define
│   ├── config/brand_colors.dart     # #1C6B6B
│   ├── models/profissional_models.dart
│   ├── models/autorizacao_models.dart
│   └── session/app_session.dart     # JWT persistido + claims
└── features/
    ├── acesso_crianca/acesso_crianca_screen.dart  # busca por CPF → solicitar → acompanhar (RF-111)
    ├── login/login_screen.dart      # CNS → CNES → senha → login
    └── painel/painel_screen.dart    # painel inicial: situação dos acessos (RF-111) + logout
```

## 🧭 Rotas do backend utilizadas

| Método | Rota | Uso |
| :--- | :--- | :--- |
| `POST` | `/api/v1/auth/profissional/consulta-cns` | busca nome e vínculos (CNES) pelo CNS |
| `POST` | `/api/v1/auth/profissional/login` | autentica com CNS + CNES + senha |
| `POST` | `/api/v1/crianca/busca` | localiza a criança pelo CPF e traz a última autorização do profissional (RF-111) |
| `POST` | `/api/v1/crianca/{criancaId}/autorizacao` | solicita ao responsável o acesso aos dados (RF-111) |
| `GET` | `/api/v1/crianca/{criancaId}/autorizacao/{autorizacaoId}` | acompanha a situação do pedido a cada 5 s (RF-111) |
| `GET` | `/api/v1/profissional/autorizacao` | lista no painel a situação do acesso a cada criança solicitada (RF-111) |

Wireframes e escopo da etapa: [docs/frontend-web.md](../../docs/frontend-web.md).
