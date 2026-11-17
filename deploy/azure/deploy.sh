#!/usr/bin/env bash
# Deploy do ImuniKids (API .NET + Web Flutter) no Azure Container Apps.
#
# Pensado para a assinatura "Azure for Students" (login com o e-mail da PUC):
# não usa service principal nem ACR Tasks, só o login do próprio aluno.
#
#   1. Constrói a imagem com o Dockerfile do projeto (Docker local).
#   2. Envia a imagem para um Azure Container Registry (ACR).
#   3. Cria ou atualiza o Container App com os segredos (Mongo, JWT, SMTP).
#
# Uso (na raiz do repositório, no Git Bash, WSL, Linux ou macOS):
#   cp deploy/azure/.env.azure.example .env.azure   # preencha
#   az login                                         # e-mail da PUC
#   bash deploy/azure/deploy.sh
#
# Rodar de novo publica uma nova versão (nova revisão do Container App).
set -euo pipefail

# Git Bash: impede a conversão de "/subscriptions/..." em caminho do Windows.
export MSYS_NO_PATHCONV=1

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$RAIZ"

# --- Configuração -----------------------------------------------------------
if [[ -f .env.azure ]]; then
  set -a
  # shellcheck disable=SC1091
  source .env.azure
  set +a
fi

AZURE_LOCATION="${AZURE_LOCATION:-eastus}"
AZURE_RESOURCE_GROUP="${AZURE_RESOURCE_GROUP:-rg-imunikids}"
AZURE_ACR_NAME="${AZURE_ACR_NAME:-}"
AZURE_CONTAINERAPP_ENV="${AZURE_CONTAINERAPP_ENV:-imunikids-env}"
AZURE_CONTAINERAPP_NAME="${AZURE_CONTAINERAPP_NAME:-imunikids}"
AZURE_SUBSCRIPTION="${AZURE_SUBSCRIPTION:-}"
MONGODB_CONNECTION_STRING="${MONGODB_CONNECTION_STRING:-}"
MONGODB_DATABASE="${MONGODB_DATABASE:-imunikids}"
JWT_SECRET_KEY="${JWT_SECRET_KEY:-}"
SMTP_USUARIO="${SMTP_USUARIO:-}"
SMTP_SENHA="${SMTP_SENHA:-}"

erro() { echo "ERRO: $*" >&2; exit 1; }
passo() { echo; echo "==> $*"; }

# No Windows o az.cmd devolve "\r" no fim das linhas; remove para não
# corromper nomes, senhas e URLs lidos com -o tsv.
azq() { az "$@" | tr -d '\r'; }

# --- Pré-requisitos ---------------------------------------------------------
command -v az >/dev/null 2>&1 || erro "Azure CLI não encontrada. Instale: https://aka.ms/installazurecli"
command -v docker >/dev/null 2>&1 || erro "Docker não encontrado. Instale o Docker Desktop."
docker info >/dev/null 2>&1 || erro "O Docker não está rodando. Abra o Docker Desktop e tente de novo."

[[ -n "$AZURE_ACR_NAME" ]] || erro "Defina AZURE_ACR_NAME no .env.azure (nome único, só letras minúsculas e números, ex.: imunikidsgrupo4)."
[[ "$AZURE_ACR_NAME" =~ ^[a-z0-9]{5,50}$ ]] || erro "AZURE_ACR_NAME deve ter de 5 a 50 caracteres, só letras minúsculas e números."

az account show >/dev/null 2>&1 || erro "Faça login antes: az login (use o e-mail da PUC)."
if [[ -n "$AZURE_SUBSCRIPTION" ]]; then
  az account set --subscription "$AZURE_SUBSCRIPTION"
fi
echo "Assinatura: $(azq account show --query name -o tsv)"

passo "Registrando provedores e extensão do Container Apps (só demora na 1ª vez)"
az extension add --name containerapp --upgrade --only-show-errors --yes >/dev/null
az provider register --namespace Microsoft.App --wait >/dev/null
az provider register --namespace Microsoft.ContainerRegistry --wait >/dev/null

# --- Grupo de recursos e registro de imagens --------------------------------
passo "Grupo de recursos $AZURE_RESOURCE_GROUP ($AZURE_LOCATION)"
az group create --name "$AZURE_RESOURCE_GROUP" --location "$AZURE_LOCATION" -o none

if ! az acr show --name "$AZURE_ACR_NAME" --resource-group "$AZURE_RESOURCE_GROUP" -o none 2>/dev/null; then
  passo "Criando Container Registry $AZURE_ACR_NAME (SKU Basic)"
  az acr create --name "$AZURE_ACR_NAME" --resource-group "$AZURE_RESOURCE_GROUP" \
    --location "$AZURE_LOCATION" --sku Basic --admin-enabled true -o none
fi

ACR_SERVER="$(azq acr show --name "$AZURE_ACR_NAME" --query loginServer -o tsv)"
ACR_USUARIO="$(azq acr credential show --name "$AZURE_ACR_NAME" --query username -o tsv)"
ACR_SENHA="$(azq acr credential show --name "$AZURE_ACR_NAME" --query 'passwords[0].value' -o tsv)"

# --- Build e push da imagem -------------------------------------------------
TAG="$(git rev-parse --short HEAD 2>/dev/null || echo manual)-$(date +%Y%m%d%H%M%S)"
IMAGEM="$ACR_SERVER/imunikids:$TAG"

passo "Construindo a imagem $IMAGEM (o build do Flutter Web leva alguns minutos)"
docker build --platform linux/amd64 -f src/backend/Dockerfile -t "$IMAGEM" .

passo "Enviando a imagem para o ACR"
echo "$ACR_SENHA" | docker login "$ACR_SERVER" --username "$ACR_USUARIO" --password-stdin >/dev/null
docker push "$IMAGEM"

# --- Ambiente do Container Apps ---------------------------------------------
if ! az containerapp env show --name "$AZURE_CONTAINERAPP_ENV" --resource-group "$AZURE_RESOURCE_GROUP" -o none 2>/dev/null; then
  passo "Criando o ambiente $AZURE_CONTAINERAPP_ENV"
  # Sem Log Analytics para não gastar crédito; os logs continuam disponíveis
  # em tempo real com "az containerapp logs show".
  az containerapp env create --name "$AZURE_CONTAINERAPP_ENV" --resource-group "$AZURE_RESOURCE_GROUP" \
    --location "$AZURE_LOCATION" --logs-destination none -o none
fi

# --- Container App ----------------------------------------------------------
ENV_VARS=(
  "ASPNETCORE_ENVIRONMENT=Production"
  "MongoDb__ConnectionString=secretref:mongo-uri"
  "MongoDb__DatabaseName=$MONGODB_DATABASE"
  "Jwt__SecretKey=secretref:jwt-key"
)

if ! az containerapp show --name "$AZURE_CONTAINERAPP_NAME" --resource-group "$AZURE_RESOURCE_GROUP" -o none 2>/dev/null; then
  [[ -n "$MONGODB_CONNECTION_STRING" ]] || erro "Defina MONGODB_CONNECTION_STRING no .env.azure (string do MongoDB Atlas)."

  if [[ -z "$JWT_SECRET_KEY" ]]; then
    JWT_SECRET_KEY="$(openssl rand -hex 32 2>/dev/null || head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
    echo "Chave JWT gerada automaticamente (fica guardada como segredo no Container App)."
  fi

  SEGREDOS=("mongo-uri=$MONGODB_CONNECTION_STRING" "jwt-key=$JWT_SECRET_KEY")
  if [[ -n "$SMTP_USUARIO" && -n "$SMTP_SENHA" ]]; then
    SEGREDOS+=("smtp-senha=$SMTP_SENHA")
    ENV_VARS+=("Smtp__Usuario=$SMTP_USUARIO" "Smtp__Senha=secretref:smtp-senha")
  fi

  passo "Criando o Container App $AZURE_CONTAINERAPP_NAME"
  # max-replicas 1: o limite de buscas por CPF fica em memória e precisa de
  # uma única instância. min-replicas 0: desliga quando ninguém usa (economiza crédito).
  az containerapp create --name "$AZURE_CONTAINERAPP_NAME" --resource-group "$AZURE_RESOURCE_GROUP" \
    --environment "$AZURE_CONTAINERAPP_ENV" \
    --image "$IMAGEM" \
    --registry-server "$ACR_SERVER" --registry-username "$ACR_USUARIO" --registry-password "$ACR_SENHA" \
    --ingress external --target-port 8080 \
    --min-replicas 0 --max-replicas 1 \
    --cpu 0.5 --memory 1.0Gi \
    --secrets "${SEGREDOS[@]}" \
    --env-vars "${ENV_VARS[@]}" \
    -o none
else
  # Atualização: só troca os segredos que vierem preenchidos no .env.azure.
  SEGREDOS=()
  [[ -n "$MONGODB_CONNECTION_STRING" ]] && SEGREDOS+=("mongo-uri=$MONGODB_CONNECTION_STRING")
  [[ -n "$JWT_SECRET_KEY" ]] && SEGREDOS+=("jwt-key=$JWT_SECRET_KEY")
  if [[ -n "$SMTP_USUARIO" && -n "$SMTP_SENHA" ]]; then
    SEGREDOS+=("smtp-senha=$SMTP_SENHA")
    ENV_VARS+=("Smtp__Usuario=$SMTP_USUARIO" "Smtp__Senha=secretref:smtp-senha")
  fi

  if (( ${#SEGREDOS[@]} > 0 )); then
    passo "Atualizando segredos"
    az containerapp secret set --name "$AZURE_CONTAINERAPP_NAME" --resource-group "$AZURE_RESOURCE_GROUP" \
      --secrets "${SEGREDOS[@]}" -o none
  fi

  passo "Publicando a nova versão no Container App $AZURE_CONTAINERAPP_NAME"
  az containerapp update --name "$AZURE_CONTAINERAPP_NAME" --resource-group "$AZURE_RESOURCE_GROUP" \
    --image "$IMAGEM" \
    --set-env-vars "${ENV_VARS[@]}" \
    -o none
fi

URL="https://$(azq containerapp show --name "$AZURE_CONTAINERAPP_NAME" --resource-group "$AZURE_RESOURCE_GROUP" \
  --query properties.configuration.ingress.fqdn -o tsv)"

echo
echo "Deploy concluído."
echo "  Web-app : $URL"
echo "  API     : $URL/api/v1/..."
echo "  Mobile  : flutter build apk --release --dart-define=IMUNIKIDS_API_URL=$URL"
echo "  Logs    : az containerapp logs show -n $AZURE_CONTAINERAPP_NAME -g $AZURE_RESOURCE_GROUP --follow"
echo
echo "A 1ª requisição depois de um tempo parado pode levar alguns segundos (o container é ligado sob demanda)."
