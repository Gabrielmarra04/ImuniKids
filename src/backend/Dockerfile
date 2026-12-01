# syntax=docker/dockerfile:1

# ---- Frontend web (Flutter) ----
# Usa a release oficial do Flutter na versão exigida pela Forui (3.47+).
FROM debian:bookworm-slim AS web

ARG FLUTTER_VERSION=3.47.7

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        unzip \
        xz-utils \
        zip \
        libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL \
        "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
        -o /tmp/flutter.tar.xz \
    && tar xf /tmp/flutter.tar.xz -C /opt \
    && rm /tmp/flutter.tar.xz \
    && git config --global --add safe.directory /opt/flutter

ENV PATH="/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:${PATH}"

WORKDIR /web

# Cache de dependências: copia apenas os manifests primeiro.
COPY src/frontend/pubspec.yaml src/frontend/pubspec.lock ./
RUN flutter pub get

COPY src/frontend/ ./
# same-origin: o próprio backend serve o Flutter na raiz "/" do container.
RUN flutter build web --release --dart-define=IMUNIKIDS_API_URL=same-origin \
    && cp web/flutter_service_worker_stub.js build/web/flutter_service_worker.js

# ---- Backend (.NET) ----
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY src/backend/backend.csproj ./
RUN --mount=type=cache,target=/root/.nuget/packages \
    dotnet restore backend.csproj

COPY src/backend/ ./
# Sem --no-restore: se o cache de pacotes (--mount=type=cache) foi limpo mas a
# camada do restore acima veio do cache do Docker, o publish baixa o que faltar
# em vez de falhar com NETSDK1064 (pacote nao encontrado).
RUN --mount=type=cache,target=/root/.nuget/packages \
    dotnet publish backend.csproj -c Release -o /app/publish /p:UseAppHost=false

# ---- Runtime ----
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

COPY --from=build --chown=app:app /app/publish .
COPY --from=web --chown=app:app /web/build/web ./wwwroot

USER app

EXPOSE 8080
ENTRYPOINT ["dotnet", "backend.dll"]
