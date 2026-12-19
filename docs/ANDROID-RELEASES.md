# Builds Android para o Treeal Updater

Para preservar as classes nativas do leitor Palm em builds release com R8, siga o [guia de regras do Palm POS SDK](PALM-SDK-ANDROID-RELEASE.md).

As jornadas Android podem ser distribuídas diretamente pelo Treeal Updater, sem publicação em uma loja. Builds de distribuição usam uma chave de assinatura controlada pela Treeal. Builds de depuração continuam disponíveis para desenvolvimento.

## Assinatura

Configure a chave de assinatura fora do repositório. Não versione o keystore, senhas ou credenciais de API. Use a mesma chave de assinatura em todas as versões de cada app durante toda a vida útil dele.

Antes de criar a primeira versão release, confirme se há instalações debug em uso. O Android só aceita a atualização quando o application ID e o certificado de assinatura forem compatíveis; se forem diferentes, será necessário remover a instalação anterior e isso apaga os dados locais do app. Consulte [como o Android trata atualizações](https://developer.android.com/google/play/app-updates).

Defina estas variáveis no terminal antes do build:

```powershell
$env:TREEAL_RELEASE_STORE_FILE = 'C:\caminho-seguro\treeal-release.jks'
$env:TREEAL_RELEASE_STORE_PASSWORD = '<senha-do-keystore>'
$env:TREEAL_RELEASE_KEY_ALIAS = 'treeal-release'
$env:TREEAL_RELEASE_KEY_PASSWORD = '<senha-da-chave>'
```

Se a Treeal ainda não tiver uma chave de distribuição para esses apps, gere uma vez em um local seguro e faça backup antes de usá-la:

```powershell
keytool -genkeypair -v -keystore 'C:\caminho-seguro\treeal-release.jks' -alias treeal-release -keyalg RSA -keysize 4096 -validity 10000
```

O caminho e as senhas são lidos pelo Gradle. Se a chave não estiver disponível ou as credenciais estiverem incorretas, o build release falha; ele não usa a chave debug como alternativa. Guarde cópias seguras do keystore e das senhas, pois perder a chave impede atualizações compatíveis.

## Projetos e comandos

Execute o comando na pasta indicada. Os caminhos abaixo são relativos à raiz do repositório.

| App | Pasta do projeto | Comando | APK gerado |
| --- | --- | --- | --- |
| Estacionamento · Flutter | Raiz do repositório | `.\scripts\build-parking-release.ps1 -CredentialsFilePath 'CAMINHO_DO_ARQUIVO_JSON'` | `jornadas/estacionamento/build/app/outputs/flutter-apk/app-release.apk` |
| Estacionamento · React Native | `jornadas/estacionamento/react-native/android` | `gradlew :app:assembleRelease` | `app/build/outputs/apk/release/app-release.apk` |
| Catraca · Flutter | Raiz do repositório | `.\scripts\build-turnstile-flutter-release.ps1 -CredentialsFilePath 'CAMINHO_DO_ARQUIVO_JSON'` | `jornadas/catraca/flutter/build/app/outputs/flutter-apk/app-release.apk` |
| Catraca · React Native | `jornadas/catraca/react-native/android` | `gradlew :app:assembleRelease` | `app/build/outputs/apk/release/app-release.apk` |
| Atendimento SUS · Flutter | Raiz do repositório | `.\scripts\build-sus-release.ps1 -CredentialsFilePath 'CAMINHO_DO_ARQUIVO_JSON'` | `jornadas/sus/flutter/build/app/outputs/flutter-apk/app-release.apk` |
| SmartPOS · Android | `jornadas/smartpos/android` | `gradlew :app:assembleRelease` | `app/build/outputs/apk/release/treeal-palm-demo-v10.0.0-release.apk` |
| Mobile · Android | `jornadas/mobile/android` | `gradlew :app:assembleRelease` | `app/build/outputs/apk/release/treeal-palm-mobile-demo-v3.0.0-release.apk` |

Nos apps Flutter de Estacionamento, Catraca e SUS, os scripts pedem a senha da keystore sem exibi-la e passam o JSON local ao build sem imprimir os valores. Builds Flutter que usam `--dart-define-from-file` incorporam esses valores no APK. Nos demais comandos Gradle, use `.\gradlew.bat` no PowerShell do Windows. A configuração do Updater deve usar somente APKs aprovados para distribuição.
