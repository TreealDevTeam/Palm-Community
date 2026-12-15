# Treeal · Catraca React Native

| Categoria | Indicadores |
| --- | --- |
| Tecnologias | ![React Native 0.88.1](https://img.shields.io/badge/React%20Native-0.88.1-087EA4?logo=react&logoColor=white) ![React 19.3.0](https://img.shields.io/badge/React-19.3.0-087EA4?logo=react&logoColor=white) |
| Infraestrutura | ![Gradle 9.4.1](https://img.shields.io/badge/Gradle-9.4.1-02303A?logo=gradle&logoColor=white) ![Node.js 22.13+ na linha 22](https://img.shields.io/badge/Node.js-22.13%2B%20na%20linha%2022-339933?logo=nodedotjs&logoColor=white) |
| Compatibilidade | ![Android API 26+](https://img.shields.io/badge/Android-API%2026%2B-3DDC84?logo=android&logoColor=white) ![Treeal Palm POS SDK 1.1.0](https://img.shields.io/badge/Treeal%20Palm%20POS%20SDK-1.1.0-2563EB) |
| Qualidade | ![Testes Jest local](https://img.shields.io/badge/Testes-Jest%20local-64748B) |

Demonstração React Native de leitura automática e acesso visual por identificação de palma em Android POS.

---

## Sumário

- [Visão geral](#visão-geral)
- [Arquitetura](#arquitetura)
- [Stack e compatibilidade](#stack-e-compatibilidade)
- [Configuração e execução](#configuração-e-execução)
- [Contrato e erros](#contrato-e-erros)
- [Build e verificação](#build-e-verificação)
- [Segurança e limitações](#segurança-e-limitações)
- [Licença](#licença)

---

## Visão geral

> [!NOTE]
> A branch `main` contém somente este README. A implementação descrita abaixo está presente no diretório local analisado e precisa estar disponível para executar os comandos.

Na demonstração, a entrada inicia a leitura automaticamente. Uma palma cadastrada libera o acesso visual por cinco segundos. Uma palma desconhecida leva à tela de acesso não permitido, que permite voltar para nova leitura. A interface também oferece cadastro pelo terminal ou por QR Code. A liberação é visual e não envia comando para catraca física.

## Arquitetura

```mermaid
flowchart LR
    App["App.tsx"] --> RN["NativeModules.PalmSdk"]
    RN --> Bridge["PalmSdkModule.kt"]
    Bridge --> SDK["Treeal Palm POS SDK 1.1.0"]
    SDK --> POS["Leitor do POS"]
    Bridge -->|"PalmPhase e resultados"| App
```

| Caminho | Responsabilidade |
| --- | --- |
| `App.tsx` | Estados da interface, chamadas da ponte, navegação e consumo dos eventos. |
| `CatracaScreens.tsx` e `ScanScreen.tsx` | Telas e instruções de leitura da demonstração. |
| `android/app/src/main/java/com/palmterminalrn/PalmSdkModule.kt` | Registro da ponte Kotlin, inicialização do SDK, operações, callbacks e cancelamento. |
| `android/app/libs/treeal-palm-pos-sdk-1.1.0.aar` | SDK Android com o leitor integrado. |

---

## Stack e compatibilidade

| Componente | Versão ou configuração |
| --- | --- |
| JavaScript | React Native 0.88.1, React 19.3.0, TypeScript e Hermes habilitado. |
| Node.js e npm | Use Node 22.13 ou superior na linha 22. O pacote React Native resolvido requer pelo menos 22.13 nessa linha. |
| Android | API mínima 26 no app, compilação e destino API 36, Build Tools 36.0.0 e NDK 28.2.13676358. |
| Gradle e Java | Wrapper 9.4.1, Kotlin declarado 2.2.0 e JDK 17 como referência de build. |
| Identificador | `com.treeal.palm_catraca_sdk.rn`. |
| Versão do app | `versionName` 1.0 e `versionCode` 1. |
| Manifesto | `INTERNET` e declaração opcional de USB Host. A captura depende do módulo do POS. |

Instale Android Studio, a plataforma Android e os componentes acima. Configure `JAVA_HOME` e a localização do Android SDK. O emulador pode ser usado para verificar a interface. A ponte biométrica deste projeto está no Android.

## Configuração e execução

Execute os comandos em um checkout que contenha `package-lock.json` e o projeto Android. Com o dispositivo conectado e a depuração habilitada, confirme a conexão com `adb devices`. Passe as credenciais ao processo Gradle pelo ambiente.

```powershell
$env:TREEAL_API_KEY = "<chave de homologação>"
$env:TREEAL_API_SECRET = "<segredo de homologação>"
npm ci
npm run android
```

Use `npm start` para iniciar o Metro separadamente, se necessário. Sem credenciais, a interface pode abrir, mas a operação do SDK retorna `NOT_CONFIGURED`. Para leitura no POS, instale em **AP USB** com depuração habilitada. Depois da instalação, siga o manual do equipamento para mudar para **Module USB Host**, desligar a depuração USB e abrir o aplicativo no próprio POS.

---

## Contrato e erros

Ao cancelar uma operação ativa, a ponte Android invalida os retornos pendentes, solicita `cancelCurrentOperation()` e fecha a instância. No POS, interrompa a leitura e reinicie o fluxo. Confirme que a identificação anterior não interfere na nova tentativa.

| Chamada da ponte | Entrada e resultado |
| --- | --- |
| `execute('readPalm', {})` | Retorna `status: 'identified'`, `userId` e `userName` quando disponível. `NOT_ENROLLED` indica palma sem cadastro. |
| `execute('enrollByTerminal', input)` | Recebe `name`, `email` e `phone`. Retorna `enrolled` ou `alreadyEnrolled`. |
| `execute('enrollByQrCode', {})` | Retorna `enrolled` ou `alreadyEnrolled`. O nome pode estar ausente. |
| `execute('getModuleInfo', {})` | Retorna `serialNumber`, `moduleAppVersion`, `deviceRomVersion` e `sdkVersion`. |
| `cancel()` | Fecha a instância do SDK e encerra a operação pendente. |

A ponte envia `PalmPhase` com `phase` igual a `palm` ou `qr` durante o cadastro. A interface remove a assinatura do evento no descarte. As promessas são rejeitadas com o código da falha, incluindo `NOT_CONFIGURED`, `OPERATION_IN_PROGRESS`, `UNSUPPORTED_OPERATION` ou códigos do AAR. Erros do SDK podem carregar `errorCode`, `vendorCode` e `httpStatusCode`.

### Identificação e retomada

O [módulo Android](android/app/src/main/java/com/palmterminalrn/PalmSdkModule.kt) inicializa o SDK sob demanda. No aplicativo, trate a rejeição da promessa no fluxo que coordena a tela. O exemplo abaixo deixa a falha chegar ao chamador.

```typescript
import {NativeModules} from 'react-native';

async function identificar() {
  const resultado = await NativeModules.PalmSdk.execute('readPalm', {});
  return resultado.userId;
}
```

Para interromper a captura, chame `await NativeModules.PalmSdk.cancel()` na ação de saída. A operação interrompida recebe `CANCELLED`. A ponte ignora respostas de leitura e eventos de progresso de operações anteriores. O cadastro por QR usa `enrollByQrCode`. A ponte não oferece leitura avulsa de QR.

**Teste no POS.** Com a leitura automática ativa, interrompa uma captura e confirme que a catraca retoma a espera sem processar o resultado anterior.

## Build e verificação

O Android Gradle Plugin usa a chave de depuração padrão do ambiente. Nenhum arquivo de assinatura acompanha os fontes. Uma instalação anterior assinada por outra chave pode impedir a atualização no terminal.

```powershell
npm run lint
npm test -- --runInBand
Set-Location android
.\gradlew.bat :app:assembleRelease
```

A saída é `android/app/build/outputs/apk/release/app-release.apk` a partir da raiz. O release inclui o bundle JavaScript, abre sem Metro e usa assinatura de debug para homologação. A estrutura local inclui testes Jest. Valide o leitor e o cadastro em hardware, pois os testes de JavaScript não executam o AAR. O checkout não fornece pipeline versionado de publicação.

## Segurança e limitações

> [!IMPORTANT]
> As credenciais usadas no build entram no `BuildConfig` e podem ser extraídas do APK. Use credenciais de homologação e restrinja a circulação dos artefatos.

Confirme os modelos de POS e firmware compatíveis com a Treeal. A assinatura de produção e o provisionamento por cliente não estão documentados no checkout.

---

## Licença

O checkout não fornece um arquivo de licença. Confirme com a Treeal as condições de uso e distribuição.
