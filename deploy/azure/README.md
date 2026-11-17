# Deploy na Azure (Azure for Students)

Como publicar o ImuniKids usando a assinatura **Azure for Students**, ativada com o e-mail institucional da PUC Minas.

## Arquitetura em produção

```
                      HTTPS (*.azurecontainerapps.io)
 Navegador (Web) ─┐
                  ├──► Azure Container Apps ──► MongoDB Atlas (M0)
 App Android ─────┘    (API .NET 8 + Web Flutter       (TLS, usuário/senha)
                        no mesmo container)
                               ▲
                               │ imagem Docker
                     Azure Container Registry
```

| Componente | Serviço | Custo estimado |
|---|---|---|
| API + Web-app | Azure Container Apps (plano Consumption, escala até 0) | Coberto pela cota gratuita mensal do Container Apps no uso de um projeto acadêmico |
| Imagens Docker | Azure Container Registry, SKU Basic | Cerca de US$ 5/mês, pagos com o crédito de estudante |
| Banco | MongoDB Atlas M0 | Gratuito |
| Mobile | APK distribuído pelo GitHub Releases | Gratuito |

O Azure for Students dá **US$ 100 de crédito por 12 meses, sem cartão de crédito**. Quando o crédito acaba, os recursos são desativados, sem cobrança.

## Por que esse desenho

- **Container Apps**: usa o `src/backend/Dockerfile` sem alterações. O HTTPS já vem pronto, e o container desliga quando ninguém está usando.
- **Script rodado pelo próprio aluno, sem GitHub Actions**: o deploy automático pelo GitHub exige um *service principal* no Entra ID, e contas de universidade normalmente não podem criar um. O script usa apenas o `az login` com o e-mail da PUC.
- **Build da imagem no Docker local**: o build em nuvem (ACR Tasks) costuma ser bloqueado em assinaturas de estudante.
- **MongoDB Atlas em vez de Cosmos DB**: é MongoDB de verdade, então os índices e as consultas funcionam igual ao `docker-compose`. Ao criar o cluster, dá para escolher a Azure como provedor.

## Pré-requisitos (uma vez só)

1. Ativar a assinatura em <https://azure.microsoft.com/free/students> com o e-mail `@sga.pucminas.br`.
2. Instalar a [Azure CLI](https://aka.ms/installazurecli) e o [Docker Desktop](https://www.docker.com/products/docker-desktop/), e deixar o Docker aberto.
3. No Windows, rodar o script pelo **Git Bash**. Também funciona no WSL, no Linux e no macOS.

> Só **um** integrante da equipe precisa fazer o deploy, porque os recursos ficam na assinatura dele. Para dar acesso aos colegas, adicione-os com o papel *Contributor* no grupo de recursos: Portal → Grupo de recursos → Controle de acesso (IAM).

## 1. Banco: MongoDB Atlas

1. Em <https://www.mongodb.com/atlas>, crie um cluster **M0 (Free)**. Se quiser, escolha **Azure** como provedor, na mesma região do deploy.
2. Em **Database Access**, crie um usuário com o papel `readWrite` no banco `imunikids` e uma senha forte.
3. Em **Network Access**, adicione `0.0.0.0/0`. O Container Apps não tem IP de saída fixo, então não dá para liberar só um endereço; a proteção fica por conta do usuário e da senha.
4. Em **Connect → Drivers**, copie a string `mongodb+srv://...`.

## 2. Configuração

Na raiz do repositório:

```bash
cp deploy/azure/.env.azure.example .env.azure
```

Preencha pelo menos `AZURE_ACR_NAME` (um nome único, por exemplo `imunikidsgrupo4`) e `MONGODB_CONNECTION_STRING`. O `.env.azure` não é versionado.

## 3. Deploy

```bash
az login
bash deploy/azure/deploy.sh
```

Na primeira vez, o script cria o grupo de recursos, o Container Registry, o ambiente e o Container App, e gera uma chave JWT aleatória. No fim, ele mostra a URL pública, por exemplo `https://imunikids.<hash>.eastus.azurecontainerapps.io`.

**Para publicar uma nova versão**, basta rodar o mesmo comando de novo. Ele gera uma imagem nova e cria uma nova revisão do app, mantendo os segredos atuais. Para trocar um segredo, preencha o valor no `.env.azure` antes de rodar. Se deixar `JWT_SECRET_KEY` vazio, a chave atual é mantida.

### Variáveis que o app recebe

| Variável | Origem |
|---|---|
| `ASPNETCORE_ENVIRONMENT` | `Production` (o Swagger fica desligado) |
| `MongoDb__ConnectionString` | segredo `mongo-uri` |
| `MongoDb__DatabaseName` | `MONGODB_DATABASE` |
| `Jwt__SecretKey` | segredo `jwt-key` |
| `Smtp__Usuario` / `Smtp__Senha` | `SMTP_USUARIO` / segredo `smtp-senha` (opcionais) |

## 4. Mobile

Gere o APK apontando para a URL que o script mostrou. Com essa variável definida, o app não faz a varredura da rede Wi-Fi:

```bash
cd src/mobile
flutter build apk --release --dart-define=IMUNIKIDS_API_URL=https://imunikids.<hash>.eastus.azurecontainerapps.io
```

O APK fica em `src/mobile/build/app/outputs/flutter-apk/app-release.apk`. Publique-o em uma *Release* do GitHub para quem for avaliar.

## Operação

```bash
# Logs em tempo real
az containerapp logs show -n imunikids -g rg-imunikids --follow

# Deixar sempre ligado no dia da apresentação (gasta mais crédito)
az containerapp update -n imunikids -g rg-imunikids --min-replicas 1

# Voltar a desligar quando ninguém estiver usando
az containerapp update -n imunikids -g rg-imunikids --min-replicas 0

# Apagar TUDO na Azure ao fim do semestre (não tem volta)
az group delete -n rg-imunikids --yes
```

## Problemas comuns

| Erro | Causa e solução |
|---|---|
| `RequestDisallowedByAzure` / *disallowed by policy* | A assinatura de estudante só libera algumas regiões. Veja quais são em Portal → **Policy** → *Assignments* → "Allowed resource deployment regions" e troque `AZURE_LOCATION`. |
| `The registry name ... is already in use` | O `AZURE_ACR_NAME` precisa ser único no mundo. Escolha outro. |
| O app não sobe e o log mostra `Jwt:SecretKey ausente` | O segredo `jwt-key` está vazio. Preencha `JWT_SECRET_KEY` no `.env.azure` e rode o script de novo. |
| Timeout ao conectar no Mongo | Falta liberar `0.0.0.0/0` em *Network Access* no Atlas, ou o usuário ou a senha da string estão errados. |
| A primeira requisição demora | O container estava desligado (`min-replicas 0`). Abra a URL alguns minutos antes de usar. |
