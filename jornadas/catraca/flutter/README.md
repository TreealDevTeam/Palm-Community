# Treeal · Catraca Flutter

| Categoria | Indicadores |
| --- | --- |
| Tecnologias | ![Flutter 3.50.0](https://img.shields.io/badge/Flutter-3.50.0-02569B?logo=flutter&logoColor=white) ![Dart 3.14.0](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white) |
| Infraestrutura | ![Gradle 9.5.0](https://img.shields.io/badge/Gradle-9.5.0-02303A?logo=gradle&logoColor=white) ![AGP 9.1.1](https://img.shields.io/badge/AGP-9.1.1-3DDC84?logo=android&logoColor=white) |
| Compatibilidade | ![Android API 26+](https://img.shields.io/badge/Android-API%2026%2B-3DDC84?logo=android&logoColor=white) ![Treeal Palm POS SDK 1.1.0](https://img.shields.io/badge/Treeal%20Palm%20POS%20SDK-1.1.0-2563EB) |
| Qualidade | ![Testes flutter test](https://img.shields.io/badge/Testes-flutter%20test-64748B) |

Demonstração Flutter de acesso por identificação palmar, cadastro pelo terminal e cadastro por QR Code em Android POS.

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

A tela inicial inicia a identificação automaticamente. Uma palma identificada libera o acesso na interface por cinco segundos. Uma palma sem cadastro mostra acesso não permitido e permite voltar para uma nova leitura. Falhas técnicas têm tratamento próprio. A liberação é visual e não aciona hardware de catraca. Consulte [o fluxo da Catraca](docs/CATRACA.md).

A próxima versão declarada em `pubspec.yaml` é `1.0.1+2`. O app tem interface em português e inglês e usa o AAR Treeal Palm POS SDK 1.1.0 no módulo Android. O pacote Dart `palm_treeal_sdk` identifica o código deste aplicativo Flutter.

## Arquitetura

```mermaid
flowchart LR
    UI["Telas e GoRouter"] --> Controller["PalmOperationController"]
    Controller --> Dart["PalmSdk e contrato tipado"]
    Dart --> Bridge["MethodChannel e PalmSdkBridge"]
    Bridge --> SDK["AAR Treeal 1.1.0"]
    SDK --> POS["Leitor no POS"]
```

| Caminho | Responsabilidade |
| --- | --- |
| [`lib/app/`](lib/app/) | Rotas, composição, tema e widgets compartilhados. |
| [`lib/features/`](lib/features/) | Navegação, estados, captura, cadastro e resultados. |
| [`lib/core/sdk/`](lib/core/sdk/) | Adaptador de plataforma, contrato tipado e diagnóstico. |
| [`lib/l10n/`](lib/l10n/) | Textos traduzidos em ARB. |
| [`android/app/`](android/app/) | AAR, permissões, configuração do pacote e integração Kotlin. |

O canal `id.treeal.palm/sdk` liga Dart à ponte Android. O canal `id.treeal.palm/diagnostics` atende diagnóstico separado do fluxo de leitura.

---

## Stack e compatibilidade

| Componente | Versão ou configuração |
| --- | --- |
| Flutter e Dart | Flutter **3.50.0** em [`.fvmrc`](.fvmrc), com Dart **3.14.0** na referência. |
| Dependências Flutter | Material UI **1.9.0**, Riverpod, GoRouter, Flutter SVG e Intl. Consulte [`pubspec.yaml`](pubspec.yaml) e [`pubspec.lock`](pubspec.lock). |
| Toolchain Android | Gradle Wrapper **9.5.0**, AGP declarado **9.1.1**, Kotlin declarado **2.4.0** e alvo Java/Kotlin **17**. |
| Android SDK | Mínimo API 26. O Flutter define compilação, destino e NDK. A referência usa API 36 para compilação e destino. |
| Identificador Android | `com.treeal.palm_catraca_sdk`. |
| Leitor | Android POS compatível com bibliotecas ARM de 32 e 64 bits. O manifesto Android declara `INTERNET`. |

Instale Flutter, Android Studio ou as ferramentas de linha de comando do Android, SDK Platform 36 e Platform Tools. Confira JDK, Build Tools e NDK na [toolchain do projeto](docs/TOOLCHAIN.md). Um emulador serve para verificar interface e navegação.

## Configuração e execução

Execute na raiz para resolver dependências, gerar traduções, listar dispositivos e testar a interface. Substitua `ANDROID_DEVICE_ID` pelo identificador exibido por `flutter devices`.

```bash
flutter doctor -v
flutter pub get
flutter gen-l10n
flutter devices
flutter run -d ANDROID_DEVICE_ID -t lib/main_dev.dart
```

Para operar o leitor, crie `treeal-credentials.dev.json` na raiz com valores de homologação e passe o arquivo na compilação. O padrão `treeal-credentials*.json` é ignorado pelo Git.

```json
{
  "TREEAL_API_KEY": "<chave de homologação>",
  "TREEAL_API_SECRET": "<segredo de homologação>"
}
```

```bash
flutter run -d ANDROID_DEVICE_ID -t lib/main_dev.dart --dart-define-from-file=treeal-credentials.dev.json
```

Instale com o terminal em **AP USB**, depuração USB ativada e autorizada. Após a instalação, encerre a sessão de depuração, mude para **Module USB Host** com depuração USB desligada conforme o manual do POS e reabra o aplicativo pelo ícone com acesso à rede. O ADB por USB fica indisponível nesse modo. Alterar as credenciais exige recompilar. No Android Studio, use uma configuração Flutter para `lib/main_dev.dart` com o mesmo argumento adicional.

---

## Contrato e erros

Ao cancelar uma operação ativa, a ponte Android invalida os retornos pendentes, solicita `cancelCurrentOperation()` e fecha a instância. No POS, interrompa a leitura e reinicie o fluxo. Confirme que a identificação anterior não interfere na nova tentativa.

O [contrato Dart](lib/core/sdk/palm_contract.dart) distingue identificação, cadastro pelo terminal e cadastro por QR. A ponte Android também tem `readQrCode`, mas a interface não oferece leitura avulsa. Ao cancelar, o canal fecha a instância do SDK e invalida retornos pendentes.

**Teste no POS.** Interrompa uma leitura automática e confirme que a espera pela próxima palma recomeça sem reutilizar o resultado anterior.

| Contrato | Uso |
| --- | --- |
| `PalmSdk.execute(operation, input: ..., onPhase: ...)` | Opera com `PalmOperation.identify`, `enrollByTerminal` ou `enrollByQrCode`. O cadastro pelo terminal recebe `RegistrationInput` válido. |
| `PalmPhase` | O SDK Dart encaminha `palm` e `qr` ao callback. A interface também representa o estado inicial. |
| `PalmResult` | Contém `identification` e `outcome`, que pode ser `identified`, `enrolled` ou `alreadyEnrolled` conforme a operação. |
| `PalmFailure` | Traz `code` e classificação `kind`. Quando disponíveis, preserva `errorCode`, `vendorCode` e `httpStatusCode`. |
| `PalmSdk.cancel()` | Cancela a operação no canal. A tela coordena início e cancelamento para evitar operações concorrentes. |

O exemplo usa o adaptador disponível no app. Receba `sdk` do fluxo que controla a operação, como o provider já usado pelo aplicativo.

```dart
import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';

Future<PalmResult> identificarPalma(PalmSdk sdk) {
  return sdk.execute(PalmOperation.identify);
}
```

Capture `PalmFailure` para tratar separadamente `NOT_ENROLLED`, `NOT_CONFIGURED`, `QUALITY_FAILED` e `OPERATION_TIMEOUT`. Ausência de nome ou documento no cadastro por QR é possível, pois o `PalmEnrollment` do AAR retorna apenas o ID. Consulte o [contrato de integrações](INTEGRACAO_SDK.md) e o [contrato Dart](docs/PALM_CONTRACT.md).

## Build e verificação

```bash
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug -t lib/main_dev.dart
```

O APK fica em `build/app/outputs/flutter-apk/app-debug.apk`. Acrescente `--dart-define-from-file=treeal-credentials.dev.json` ao build de homologação quando precisar do leitor. A variante release usa a assinatura Treeal configurada por variáveis de ambiente. Consulte o [guia de assinatura e distribuição](../../../docs/ANDROID-RELEASES.md). Os testes em [`test/`](test/) cobrem contrato, estado, validação e navegação usando um adaptador falso. Use a [matriz de validação em POS](docs/VALIDACAO_POS.md) para o hardware.

## Segurança e limitações

| Sintoma | Verificação |
| --- | --- |
| Nenhum dispositivo em `flutter devices` | Confira AP USB, depuração autorizada e cabo de dados antes de instalar. |
| `NOT_CONFIGURED` | Confira as duas chaves no arquivo local e recompile com `--dart-define-from-file`. |
| Leitor indisponível após instalação | Confira o modo do módulo USB, a conectividade e a compatibilidade do POS. |

> [!IMPORTANT]
> As credenciais usadas na compilação podem ser extraídas do APK. Restrinja a distribuição de APKs de homologação e mantenha valores reais fora do Git e dos logs.

A ponte de leitura está no Android. Os arquivos de outras plataformas não fornecem suporte ao leitor. Os pontos Dart `main_dev.dart`, `main_stg.dart` e `main_prod.dart` não configuram flavors Android nem escolhem credenciais ou endpoints. Antes de distribuir, confira a assinatura, o provisionamento e a [validação no POS](docs/VALIDACAO_POS.md).

---

## Licença

O checkout não fornece um arquivo de licença. Confirme com a Treeal as condições de uso e distribuição.
