# Deploy do app mobile (Android)

O app do responsável é distribuído como **APK assinado** e publicado em uma *Release* do GitHub. Ele se conecta à API publicada na Azure ([deploy/azure](../azure/README.md)).

```
 Celular (APK) ──HTTPS──► Azure Container Apps (API) ──► MongoDB Atlas
```

## Como o app encontra a API

| Build | URL da API |
|---|---|
| `flutter run` (debug, desenvolvimento) | Varre a rede Wi-Fi atrás do Docker local (porta 5050, HTTP) |
| `flutter build apk --release --dart-define-from-file=config/producao.json` | URL fixa da Azure, definida em [`src/mobile/config/producao.json`](../../src/mobile/config/producao.json) |

Diferenças do APK de release:
- aceita **só HTTPS**. O HTTP fica liberado apenas nos manifests de debug e profile;
- abre o login com os campos **vazios**, sem as credenciais de teste;
- leva o nome **ImuniKids** na tela inicial do Android.

Se o Container App for recriado e a URL mudar, atualize o `producao.json`. A URL atual aparece com:

```bash
az containerapp show -n imunikids -g rg-imunikids --query properties.configuration.ingress.fqdn -o tsv
```

## 1. Criar a chave de assinatura (uma vez só, por UM integrante)

Para o Android aceitar instalar uma versão nova por cima da anterior, todas as versões precisam ser assinadas **com a mesma chave**. A chave e as senhas **nunca vão para o git**: `key.properties` e `*.jks` já estão no `.gitignore`.

No Git Bash, dentro de `src/mobile/android`:

```bash
keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

> Se aparecer `keytool: command not found`, use o keytool que vem com o Android Studio:
> `"/c/Program Files/Android/Android Studio/jbr/bin/keytool" -genkeypair ...`

O comando pede uma senha e alguns dados (nome, organização, cidade). Depois crie `src/mobile/android/key.properties`:

```properties
storePassword=<senha que você digitou>
keyPassword=<mesma senha>
keyAlias=upload
storeFile=../upload-keystore.jks
```

**Guarde o `upload-keystore.jks` e a senha em um lugar seguro**, como o gerenciador de senhas da equipe ou um drive privado. Sem eles, não é possível publicar atualizações do app.

> Sem o `key.properties`, o build ainda funciona, mas é assinado com a chave de *debug*. Isso serve para testar, não para distribuir. O `flutter build` não mostra esse aviso, então confira quem assinou o APK depois do build:
>
> ```bash
> "$LOCALAPPDATA/Android/sdk/build-tools/36.0.0/apksigner.bat" verify --print-certs build/app/outputs/flutter-apk/app-release.apk
> ```
>
> Troque `36.0.0` pela versão que existir em `Android/sdk/build-tools`. Se `Signer #1 certificate DN` mostrar `CN=Android Debug`, o APK saiu com a chave de debug. O `keytool -printcert -jarfile` **não serve** para essa conferência: ele só entende a assinatura v1, e o Flutter assina com a v2, então o keytool responde que o arquivo não está assinado.
>
> Se o `keytool` não for reconhecido no terminal, use o que vem com o Android Studio: `"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"`.

## 2. Gerar o APK

```bash
cd src/mobile
flutter build apk --release --dart-define-from-file=config/producao.json
```

O APK sai em `src/mobile/build/app/outputs/flutter-apk/app-release.apk`.

**Para cada nova versão**, aumente o número em `pubspec.yaml`. Por exemplo, `version: 1.0.0+1` passa para `1.0.1+2`. O número depois do `+` precisa sempre subir, senão o Android recusa a atualização.

## 3. Testar em um celular

1. Copie o APK para o celular, por cabo, Drive ou WhatsApp, ou instale direto com o celular conectado:

   ```bash
   flutter install --release
   ```

2. No Android, permita **"Instalar apps desconhecidos"** para o app usado para abrir o arquivo.
3. Desligue o Wi-Fi e use os **dados móveis**, para ter certeza de que o app está usando a Azure e não o Docker local.
4. Crie uma conta em **Criar conta** e faça login. A primeira requisição pode levar alguns segundos, porque o container da Azure liga sob demanda.

### Se o app fechar ou travar ao abrir

Veja os logs do app com o celular conectado por USB:

```bash
flutter logs
```

Se aparecer `NoSuchMethodError ... SharedPreferencesAsyncApiRegistrar`, o build de release ficou com código antigo de outra versão do plugin `shared_preferences_android`. Faça um build limpo:

```bash
flutter clean
flutter pub get
flutter build apk --release --dart-define-from-file=config/producao.json
```

O arquivo [`android/app/proguard-rules.pro`](../../src/mobile/android/app/proguard-rules.pro) impede que o otimizador do Android (R8) remova essas classes do plugin.

## 4. Publicar no GitHub Releases

1. No GitHub do repositório, vá em **Releases → Draft a new release**.
2. Em **Choose a tag**, crie `mobile-v1.0.0`, usando a mesma versão do `pubspec.yaml`.
3. Título: `ImuniKids Mobile 1.0.0`. Na descrição, inclua o que mudou e a URL da API.
4. Arraste o `app-release.apk` para a área de anexos. Se quiser, renomeie para `imunikids-1.0.0.apk`.
5. Clique em **Publish release**.

Quem for avaliar baixa o APK pela página da Release e instala.

## Fora do escopo

- **Google Play**: exige conta de desenvolvedor (US$ 25), política de privacidade e revisão. Para essa publicação, gere um `.aab` com `flutter build appbundle --release --dart-define-from-file=config/producao.json`.
- **iOS**: exige um Mac com Xcode e uma conta Apple Developer (US$ 99/ano).
