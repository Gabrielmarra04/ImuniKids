# 📦 Módulo de Backend (APIs)

Este diretório deve conter todo o código-fonte da API central e serviços distribuídos do projeto.

---

## 🚀 Orientações de Desenvolvimento

Para manter a organização e a qualidade do projeto, garanta que:
1. Os códigos estejam organizados em camadas limpas (ex: Controllers, Services, Models, Repositories).
2. Não sejam utilizados dados estáticos ou JSONs simulados ("mocado") nas lógicas de resposta, as requisições devem persistir e consultar em seu Banco de Dados distribuído.
3. Seus arquivos de testes unitários ou de integração residam nesta pasta.

## 🛠️ Como Executar a Aplicação

### 1. Requisitos prévios

- **.NET SDK 8.0.418** (versão fixada no [`global.json`](../../global.json) da raiz do repositório). Se a sua máquina não tiver essa versão, o `dotnet` acusa erro de SDK; baixe-a no site da Microsoft.
- **MongoDB**: ainda não é necessário para a API subir, mas será para os endpoints que gravam dados. Veja a seção [MongoDB local](#mongodb-local).

### 2. Setup do projeto

Sincronize o repositório (`git pull`) e, dentro de `src/backend`:

```bash
dotnet clean
dotnet restore
```

### 3. Configurar o segredo do JWT (uma vez por máquina)

A chave que assina os tokens JWT **não fica no Git**. Cada pessoa cria a sua, na própria máquina, com os *user-secrets* do .NET. Sem isso a API não sobe e exibe `Configuração 'Jwt:SecretKey' não foi definida`.

**PowerShell** (na raiz do repositório):

```powershell
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$key = ($bytes | ForEach-Object { $_.ToString("x2") }) -join ""
dotnet user-secrets set "Jwt:SecretKey" $key --project src/backend
```


Para conferir que ficou salvo (o valor aparece no terminal, não compartilhe a saída):

```bash
dotnet user-secrets list --project src/backend
```

O `--project src/backend` permite rodar o comando de qualquer pasta. Issuer, Audience e tempo de expiração do token não são segredo e ficam no `appsettings.json`.

### 4. Execução

Dentro de `src/backend`:

```bash
dotnet run --launch-profile http
```

- Swagger: <http://localhost:5149/swagger>
- Perfil `https` (`dotnet run --launch-profile https`): <https://localhost:7150/swagger>. Se o navegador reclamar do certificado, rode uma vez `dotnet dev-certs https --trust`.

### 5. Execução com Docker (API + MongoDB)

Alternativa ao `dotnet run`: sobe a API e o MongoDB juntos via Docker Compose, sem instalar o Mongo na máquina. Requer o Docker Desktop em execução.

**Uma vez por máquina**, crie o `.env` na raiz do repositório com a chave do JWT (no Docker ela vem dessa variável, não dos *user-secrets*):

```powershell
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$key = ($bytes | ForEach-Object { $_.ToString("x2") }) -join ""
Set-Content -Path .env -Value "JWT_SECRET_KEY=$key"
```

Na raiz do repositório:

```bash
docker compose up -d --build
```

- Swagger: <http://localhost:5050/swagger>
- MongoDB exposto apenas em `127.0.0.1:27017` (usuário `admin` / senha `admin123`, padrão de desenvolvimento) — veja a [seção 6](#6-acessar-o-mongodb-do-docker-compass) para a URL de conexão

Comandos úteis:

```bash
docker compose logs -f api   # acompanha os logs da API
docker compose down          # para os containers (os dados do Mongo ficam no volume)
docker compose up -d --build # reaplica depois de mudar o código
```

### 6. Acessar o MongoDB do Docker (Compass)

Se a conexão for com o MongoDB do **Docker** (caso do Compass rodando na sua máquina), a URL é:

```
mongodb://admin:admin123@127.0.0.1:27017/imunikids?authSource=admin
```

- O host é `127.0.0.1`, **não** `mongo`: o nome `mongo` só existe dentro da rede do Docker — é o endereço que a própria API usa internamente no `docker-compose.yml`.
- `authSource=admin` é obrigatório: o usuário `admin` é o root criado por `MONGO_INITDB_ROOT_USERNAME` e fica no banco `admin`, não no `imunikids`.
- Se você alterou `MONGO_ROOT_USERNAME`/`MONGO_ROOT_PASSWORD` no `.env`, ajuste usuário e senha na URL.

No Compass, os mesmos dados em campos: host `127.0.0.1`, porta `27017`, usuário `admin`, senha `admin123`, *Authentication Database* `admin`.

---

## 🔐 Como proteger um endpoint com JWT

A API já valida o token em toda requisição (configuração no `Program.cs`). Para exigir autenticação em um endpoint novo, decore a action com `[Authorize]`:

```csharp
[Authorize] // exige um token valido, de qualquer perfil
[HttpGet("criancas/{criancaId}")]
public async Task<IActionResult> Obter(string criancaId, CancellationToken cancellationToken)
```

Para restringir por perfil, use o papel (`role`) gravado no token:

```csharp
[Authorize(Roles = TiposUsuario.Profissional)]
[HttpPost("{criancaId}/vacinacao")]
public async Task<IActionResult> Registrar(string criancaId, [FromBody] RegistrarVacinacaoRequest request, CancellationToken cancellationToken)
```

> Os exemplos são ilustrativos. A constante `TiposUsuario` fica em `ImuniKids.Backend.Models` e, para `ClaimTypes`, importe `System.Security.Claims`.

- Sem token, com token vencido ou adulterado → `401 Unauthorized`.
- Com token válido, mas perfil diferente do exigido → `403 Forbidden`.
- Endpoints públicos (login, primeiro acesso, consulta-cns) usam `[AllowAnonymous]`, como no `AuthProfissionalController`.

### Quem está chamando?

Nunca confie em um id vindo do corpo da requisição: leia a identidade do token. Os campos disponíveis são:

| Campo do token | Como ler no controller | O que é |
| :--- | :--- | :--- |
| `sub` | `User.FindFirstValue(ClaimTypes.NameIdentifier)` | id do usuário autenticado |
| `tipoUsuario` | `User.FindFirstValue("tipoUsuario")` | `profissional` ou `responsavel` |
| `cns` | `User.FindFirstValue("cns")` | CNS do profissional |
| `cnes` | `User.FindFirstValue("cnes")` | unidade escolhida no login |
| `nome` / `estabelecimento` | `User.FindFirstValue("nome")` / `User.FindFirstValue("estabelecimento")` | dados para exibição e registro |

```csharp
[Authorize(Roles = TiposUsuario.Profissional)]
[HttpPost("{criancaId}/vacinacao")]
public async Task<IActionResult> Registrar(string criancaId, [FromBody] RegistrarVacinacaoRequest request, CancellationToken cancellationToken)
{
    var profissionalId = User.FindFirstValue(ClaimTypes.NameIdentifier);
    var cnes = User.FindFirstValue("cnes");
    // ...
}
```

> O token diz **quem é** o usuário. **O que ele pode fazer** com um recurso específico (ex.: responsável só acessa criança vinculada a ele; profissional só com autorização aprovada — RNF-204) é regra de negócio do service de cada endpoint.

### Endpoints com dados de saúde da criança (RF-111)

Todo endpoint que lê ou grava dados de uma criança (Endpoints 3 a 8 do `contexto.md`: carteira, vacinação, crescimento e marcos) deve passar pelo `AcessoCriancaService`. Ele aplica a regra do RF-111: o responsável vinculado sempre acessa; o profissional só acessa com a autorização do responsável aprovada e dentro das 2 horas.

```csharp
// No service do endpoint
var acesso = await _acessoCrianca.VerificarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);
if (acesso.Status != StatusAcessoCrianca.Permitido)
{
    return /* resultado de falha levando acesso.Status */;
}

var crianca = acesso.Crianca!; // liberada para este usuario

// No controller, para qualquer status diferente de Permitido
return RespostasAcessoCrianca.Negar(this, resultado.Status);
```

`RespostasAcessoCrianca.Negar` já devolve o código certo: `404 CRIANCA_NAO_ENCONTRADA`, `403 AUTORIZACAO_NAO_CONCEDIDA`, `403 AUTORIZACAO_EXPIRADA` ou `403 ACESSO_NEGADO`. O `VacinacaoService` é um exemplo completo. Se o service carrega a criança com projeção própria (como o `CrescimentoService`), use a regra pura `AcessoCriancaService.Avaliar(crianca, usuarioId, tipoUsuario, agora)` e inclua `Responsaveis` e `AutorizacoesAcesso` na projeção.

A validade (`Autorizacao:DuracaoHoras`, padrão `2`) e o limite de buscas por CPF (`Autorizacao:LimiteBuscasPorMinuto`, padrão `30`) ficam no `appsettings.json`.

### Testando no Swagger

1. Faça login (`POST /api/v1/auth/profissional/login`) e copie o campo `token` da resposta.
2. Clique em **Authorize**, cole **apenas o token** (sem a palavra `Bearer` — a interface adiciona o prefixo sozinha) e confirme.
3. Chame o endpoint protegido; sem o passo 2 a resposta é `401`.

No Swagger, só os endpoints com `[Authorize]` aparecem com o cadeado; os públicos (login, primeiro acesso, consulta-cns) ficam sem ele.

O token expira em 480 minutos, ou 8 horas (`Jwt:ExpiracaoMinutos`); vencido, faça login novamente.
