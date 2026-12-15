# Ambiente de referência

O ambiente de desenvolvimento foi configurado em Ubuntu x86_64. Outros sistemas operacionais precisam executar as mesmas verificações antes de serem considerados suportados para build.

| Ferramenta/componente | Referência |
| --- | --- |
| Flutter | 3.50.0 stable |
| Dart incluído no Flutter | 3.14.0 |
| Material UI oficial | 1.9.0, dependência direta |
| Gradle Wrapper | 9.5.0 |
| AGP declarado | 9.1.1 |
| Kotlin plugin declarado | 2.4.0 |
| Java usado no ambiente local | JBR do Android Studio, 25.0.4 |
| Target de bytecode Java/Kotlin | 17 |
| Android mínimo | API 26 |
| Android compileSdk/targetSdk | definidos pelo Flutter; nesta referência, API 36 |
| Android Build Tools | 36.0.0 |
| Android NDK | 28.2.13676358, selecionado pelo Flutter |
| Treeal AAR | 1.1.0 |

Não confunda o target de bytecode 17 com a versão do JDK que executa o Gradle. O Kotlin efetivo pode diferir da declaração por resolução dos plugins; consulte a saída do build. AGP/Kotlin ainda geram avisos de suporte futuro do Flutter. Eles não são os diagnósticos Dart corrigidos nesta etapa.

## Selecionar Flutter

O arquivo .fvmrc registra Flutter 3.50.0. Se sua equipe já usa FVM, execute fvm install e os comandos por fvm flutter / fvm dart. FVM não é dependência obrigatória: uma instalação manual dessa versão também serve.

Confira flutter --version e flutter doctor -v. Configure o Flutter SDK path no Android Studio para a mesma instalação. Não versionar android/local.properties com caminhos pessoais.

O pubspec define a série 3.50 como suportada para este código. A referência testada é exatamente 3.50.0. Mudar o Flutter pode mudar compileSdk, targetSdk, NDK e resolução de dependências: faça isso em uma alteração separada, execute análise/testes/build e valide no POS.

## Android SDK

Instale Android SDK Platform-Tools, Command-line Tools, plataforma API 36 e Build Tools 36.0.0 no SDK Manager. O Gradle pode instalar o NDK necessário no primeiro build, conforme as licenças e a configuração da máquina.

Execute flutter doctor -v e confira as instruções locais para licenças. O primeiro build pode demorar por downloads; não confunda isso com um timeout do leitor.

## Dependências e verificações

Versionar pubspec.lock e usar flutter pub get. Evitar pub upgrade indiscriminado durante instalação de clientes.

Da raiz:

```sh
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug -t lib/main_dev.dart
```

Essas verificações não precisam de credenciais reais. O APK sem defines deve abrir a interface e informar ausência de configuração ao tentar usar o leitor.

A aprovação do build debug não aprova release. A assinatura de produção e o mecanismo de credenciais precisam ser configurados antes da distribuição.
