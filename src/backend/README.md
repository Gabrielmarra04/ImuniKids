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
- MongoDB exposto apenas em `127.0.0.1:27017` (usuário `admin` / senha `admin123`, padrão de desenvolvimento)

Comandos úteis:

```bash
docker compose logs -f api   # acompanha os logs da API
docker compose down          # para os containers (os dados do Mongo ficam no volume)
docker compose up -d --build # reaplica depois de mudar o código
```
