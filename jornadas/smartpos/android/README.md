# Treeal Palm Demo

Aplicativo de exemplo Android para os fluxos públicos do SDK Treeal Palm:

- leitura de palma;
- orientações de posicionamento da palma durante a captura;
- finalização de pré-cadastro realizado via mobile;
- leitura de QR Code;
- cadastro pelo terminal;
- cadastro por QR Code.

## Configuração

Copie `treeal.properties.example` para `treeal.properties` na raiz do projeto e informe
as credenciais fornecidas pela Treeal:

```properties
TREEAL_API_KEY=sua-chave
TREEAL_API_SECRET=seu-segredo
```

`treeal.properties` não é versionado. Para pipelines, propriedades Gradle
(`-PTREEAL_API_KEY=...`) ou variáveis de ambiente com os mesmos nomes têm prioridade.

O AAR distribuído com o projeto está em `app/libs/treeal-palm-pos-sdk-1.3.0.aar`.

## Build

```bash
./gradlew :app:assembleDebug
```

O APK debug é gerado em `app/build/outputs/apk/debug/`. Na versão atual, o
arquivo é `treeal-palm-demo-v10.0.0-debug.apk`.
