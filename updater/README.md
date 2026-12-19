# Treeal Updater

Aplicativo Android privado para listar, baixar e instalar ou atualizar APKs usados nos terminais Treeal. O MVP usa Java nativo e layouts Android; a instalação final sempre passa pela confirmação do instalador do Android.

## Catálogo

O catálogo público é `catalog.json`, publicado junto ao Palm Community. O Updater consulta a versão hospedada no branch `main` e usa uma cópia incluída no APK quando estiver sem rede.

Cada entrada tem estes campos:

| Campo | Uso |
| --- | --- |
| `id` | Identificador estável da jornada |
| `name` e `description` | Texto mostrado no Updater |
| `iconKey` | Ícone vetorial próprio: `parking`, `turnstile`, `mobile`, `smartpos` ou `sus` |
| `packageName` | Identificador Android do aplicativo |
| `latestVersion` e `versionCode` | Versão oferecida e comparação com a instalada |
| `apkUrl` | URL HTTPS do APK publicado em um GitHub Release |
| `sha256` | Hash SHA-256 do APK para validar o download |
| `sizeBytes` | Tamanho esperado em bytes |
| `releaseNotes` | Resumo da versão |

O Estacionamento está cadastrado na versão `1.0.0`. A URL pública do GitHub Release, o SHA-256 e o tamanho precisam acompanhar cada nova publicação. Outros apps ficam disponíveis depois que suas entradas e assets de APK forem adicionados.

Para liberar uma versão, publique o APK como asset de um GitHub Release; preencha `apkUrl`, `sha256`, `sizeBytes`, versão e notas em `catalog.json`. O APK precisa manter o mesmo `applicationId` e ser assinado com a chave Treeal compatível com a instalação anterior. Ao adicionar uma jornada, inclua também o pacote em `<queries>` no `AndroidManifest.xml` para o Updater poder detectar instalações existentes no Android 11 ou posterior. Copie o catálogo atualizado para `android/app/src/main/assets/catalog.json` antes de gerar um novo APK do Updater, para manter uma lista de contingência quando estiver sem conexão.

## Gerar o APK release no Windows

No PowerShell, a partir da pasta `Palm-Community`:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\updater\android\build-release.ps1
```

O script solicita as senhas da keystore e da chave `treeal-release` sem gravá-las no repositório. O APK e o SHA-256 ficam em `updater/android/app/build/outputs/apk/release/`.

Na primeira instalação, o Android pode pedir para permitir instalação de apps pelo Treeal Updater. Depois disso, cada instalação ou atualização ainda pede confirmação no instalador do Android.
