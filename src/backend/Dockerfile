# syntax=docker/dockerfile:1

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY backend.csproj ./
RUN --mount=type=cache,target=/root/.nuget/packages \
    dotnet restore backend.csproj

COPY . ./
RUN --mount=type=cache,target=/root/.nuget/packages \
    dotnet publish backend.csproj -c Release -o /app/publish --no-restore /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

COPY --from=build --chown=app:app /app/publish .
USER app

EXPOSE 8080
ENTRYPOINT ["dotnet", "backend.dll"]
