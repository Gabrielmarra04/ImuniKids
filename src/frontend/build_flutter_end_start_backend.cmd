@echo off
setlocal EnableExtensions

rem ==========================================================================
rem ImuniKids - build do Flutter Web + copia para o backend + dotnet run
rem
rem O que faz:
rem   1. executa "flutter build web" (same-origin) em src/frontend;
rem   2. recria src/backend/wwwroot com o build gerado;
rem   3. inicia a API com "dotnet run --launch-profile http".
rem
rem Requisitos:
rem   - Flutter 3.47+ no PATH;
rem   - .NET SDK 8.0.418 (versao fixada em global.json);
rem   - MongoDB acessivel (appsettings.Development.json ou MongoDb__ConnectionString).
rem
rem Uso (a partir de qualquer diretorio):
rem   src\frontend\build_flutter_end_start_backend.cmd
rem
rem Exemplo com o Mongo do docker-compose (com autenticacao):
rem   set "MongoDb__ConnectionString=mongodb://admin:admin123@127.0.0.1:27017/imunikids_dev?authSource=admin"
rem   src\frontend\build_flutter_end_start_backend.cmd
rem ==========================================================================

set "FRONTEND_DIR=%~dp0"
for %%I in ("%FRONTEND_DIR%..\..") do set "REPO_ROOT=%%~fI"
set "BACKEND_DIR=%REPO_ROOT%\src\backend"
set "WWWROOT=%BACKEND_DIR%\wwwroot"

where flutter >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Flutter nao encontrado no PATH.
    exit /b 1
)

where dotnet >nul 2>&1
if errorlevel 1 (
    echo [ERRO] .NET SDK nao encontrado no PATH.
    exit /b 1
)

echo [1/3] Compilando o Flutter Web...
pushd "%FRONTEND_DIR%" || exit /b 1
call flutter build web --release --dart-define=IMUNIKIDS_API_URL=same-origin
if errorlevel 1 (
    echo [ERRO] Falha no build do Flutter Web.
    popd
    exit /b 1
)
copy /Y "web\flutter_service_worker_stub.js" "build\web\flutter_service_worker.js" >nul

echo [2/3] Copiando o build para "%WWWROOT%"...
if exist "%WWWROOT%" rmdir /s /q "%WWWROOT%"
mkdir "%WWWROOT%" 2>nul
xcopy "%FRONTEND_DIR%build\web\*" "%WWWROOT%\" /E /I /Y >nul
if errorlevel 1 (
    echo [ERRO] Falha ao copiar o build para o wwwroot.
    popd
    exit /b 1
)
popd

echo [3/3] Iniciando o backend em http://localhost:5149 ...
echo      Front:   http://localhost:5149/
echo      Swagger: http://localhost:5149/swagger
cd /d "%BACKEND_DIR%" || exit /b 1
dotnet run --launch-profile http

endlocal
