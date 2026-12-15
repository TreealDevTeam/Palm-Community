# Treeal · Palm SDK Kotlin

| Categoria | Indicadores |
| --- | --- |
| Tecnologias | ![Kotlin integrado ao AGP](https://img.shields.io/badge/Kotlin%20KGP-2.2.10-7F52FF?logo=kotlin&logoColor=white) ![Android Gradle Plugin 9.2.1](https://img.shields.io/badge/AGP-9.2.1-3DDC84?logo=android&logoColor=white) |
| Infraestrutura | ![Gradle Wrapper 9.4.1](https://img.shields.io/badge/Gradle%20Wrapper-9.4.1-02303A?logo=gradle&logoColor=white) ![JDK 17 mínimo](https://img.shields.io/badge/JDK-17%20m%C3%ADnimo-ED8B00) |
| Compatibilidade | ![Android API 26 ou superior](https://img.shields.io/badge/Android-API%2026%2B-3DDC84?logo=android&logoColor=white) ![Treeal Palm POS SDK 1.1.0](https://img.shields.io/badge/Treeal%20Palm%20POS%20SDK-1.1.0-2563EB) |
| Qualidade | ![Validação biométrica em POS](https://img.shields.io/badge/Valida%C3%A7%C3%A3o%20biom%C3%A9trica-POS%20f%C3%ADsico-64748B) |

Aplicativo Android nativo de referência para integrar o **Treeal Palm POS SDK** em Kotlin. O Palm Terminal usa o leitor do POS para identificar usuários pela palma e cadastrar biometrias pelo terminal ou por QR Code.

---

## Sumário

- [Visão geral](#visão-geral) · [Funcionalidades](#funcionalidades) · [Branches](#branches)
- [Arquitetura](#arquitetura) · [Estrutura do projeto](#estrutura-do-projeto)
- [Stack e versões](#stack-e-versões) · [Pré-requisitos](#pré-requisitos) · [Compatibilidade](#compatibilidade)
- [Instalação e integração](#instalação-e-integração) · [Configuração](#configuração) · [Permissões Android](#permissões-android)
- [Como utilizar o SDK](#como-utilizar-o-sdk) · [Fluxo de funcionamento](#fluxo-de-funcionamento)
- [Referência da API pública](#referência-da-api-pública) · [Callbacks e eventos](#callbacks-e-eventos) · [Tratamento de erros](#tratamento-de-erros)
- [Como rodar localmente](#como-rodar-localmente) · [Build e distribuição](#build-e-distribuição)
- [Testes](#testes) · [CI/CD](#cicd)
- [Segurança e privacidade](#segurança-e-privacidade) · [Limitações e pontos de atenção](#limitações-e-pontos-de-atenção)
- [Troubleshooting](#troubleshooting) · [Versionamento](#versionamento) · [Licença](#licença)

---

## Visão geral

O repositório reúne um único módulo Android, `:app`, e o binário [Treeal Palm POS SDK 1.1.0](app/libs/treeal-palm-pos-sdk-1.1.0.aar). O módulo compila um APK. O AAR distribui a biblioteca reutilizável, incluindo a API pública, os recursos Android e as bibliotecas nativas do leitor. O checkout contém o código-fonte do aplicativo e permite verificar o contrato da biblioteca pelas assinaturas do AAR.

## Funcionalidades

O [PalmReader](app/src/main/java/com/treeal/palmterminal/kotlin/PalmReader.kt) coordena as operações com o leitor. Ao cancelar, invalida os retornos pendentes e fecha a instância. A próxima operação inicializa o SDK novamente.

| Fluxo | Comportamento no aplicativo |
| --- | --- |
| Escanear palma | Exibe o ID e, quando disponível, o nome do usuário identificado. Uma palma sem cadastro tem uma tela específica. |
| Novo registro pelo dispositivo | Coleta nome, e-mail e telefone, solicita a palma e apresenta o resultado do cadastro. |
| Novo registro por QR Code | Atualiza as instruções conforme o SDK solicita a palma ou a etapa de QR Code. A tela orienta o usuário a ler o QR Code no celular e aguardar a conclusão. |
| Configurações → Ler QR Code | Mostra o texto lido, sem abrir links nem cadastrar a palma. Voltar encerra a operação e limpa o conteúdo da tela. |
| Configurações → Informações do sistema | Exibe a versão do SDK e consulta número de série, versão do aplicativo do módulo e ROM. |
| Idioma | Alterna a interface entre português e inglês. |
| Cancelamento | Permite sair das telas de operação ativa, fecha a instância do SDK e retorna ao início. |

## Branches

A documentação corresponde à branch `main`, que acompanha `origin/main`. São as referências local e remota presentes no checkout analisado.

---

## Arquitetura

```mermaid
flowchart LR
    UI["MainActivity · Android Views"] --> Reader["PalmReader · adaptação de callbacks"]
    Reader --> SDK["TreealPalmSdk · AAR 1.1.0"]
    SDK --> POS["Módulo biométrico do POS · integração Tencent"]
    SDK --> Backend["Cliente de backend do SDK · sessão de cadastro"]
    SDK -->|"Eventos, resultados e erros"| Reader
    Reader -->|"Atualização na thread principal"| UI
```

| Componente | Responsabilidade |
| --- | --- |
| [`MainActivity`](app/src/main/java/com/treeal/palmterminal/kotlin/MainActivity.kt) | Renderiza a interface com Android Views, valida o formulário, acompanha o estado das telas e controla navegação, idioma e temporizadores. |
| [`PalmReader`](app/src/main/java/com/treeal/palmterminal/kotlin/PalmReader.kt) | Adaptador interno em Kotlin. Inicializa o SDK sob demanda, reutiliza a instância pronta, impede operações simultâneas e encaminha os callbacks assíncronos à thread principal. |
| `TreealPalmSdk` | Fachada do AAR para inicializar o leitor, ler palma ou QR, cadastrar biometria, consultar o módulo e liberar recursos. O binário inclui integração Tencent e resolução da porta serial do leitor. |
| `TreealBackendClient` | Contrato de integração de backend exposto pelo AAR. A fachada encaminha o cliente para o fluxo de cadastro pelo terminal. O aplicativo usa o cliente padrão e não fornece uma implementação própria. |

As operações biométricas são delegadas ao AAR. A interface do app recebe eventos e resultados tipados, sem manipular imagens ou templates biométricos diretamente.

## Estrutura do projeto

```text
.
├── app/
│   ├── build.gradle
│   ├── libs/treeal-palm-pos-sdk-1.1.0.aar
│   └── src/main/
│       ├── AndroidManifest.xml
│       ├── assets/                        # Imagens e fontes da interface
│       ├── java/com/treeal/palmterminal/kotlin/
│       │   ├── MainActivity.kt
│       │   └── PalmReader.kt
│       └── res/                           # Ícones do aplicativo
├── gradle/wrapper/
├── gradle.properties
├── gradlew
├── gradlew.bat
├── settings.gradle
└── README.md
```

---

## Stack e versões

| Componente | Versão ou configuração |
| --- | --- |
| Kotlin | Kotlin integrado ao AGP. A dependência padrão do Kotlin Gradle Plugin (KGP) para AGP 9.2 é **2.2.10**. O projeto não fixa uma versão de Kotlin separadamente. |
| Android Gradle Plugin | **9.2.1**, plugin `com.android.application`. |
| Gradle | **9.4.1**, via Wrapper. |
| Java | **JDK 17** como mínimo do AGP. O módulo não declara toolchain Java nem `jvmTarget` próprios. |
| Android SDK | `compileSdk 36`, `targetSdk 36` e `minSdk 26`. |
| UI | `android.app.Activity` e Android Views. |
| SDK biométrico | **1.1.0**, dependência local em AAR e única dependência declarada em `app/build.gradle`. |
| Repositórios de build | Google e Maven Central para dependências. O Gradle Plugin Portal também está configurado para resolução de plugins. |

Fontes de configuração e requisitos do build. [`app/build.gradle`](app/build.gradle) · [`settings.gradle`](settings.gradle) · [Gradle Wrapper](gradle/wrapper/gradle-wrapper.properties) · [Notas do AGP 9.2](https://developer.android.com/build/releases/agp-9-2-0-release-notes)

## Pré-requisitos

- JDK 17 ou uma versão superior compatível com a toolchain. Configure o Gradle JDK no Android Studio ou `JAVA_HOME` para uso pelo terminal.
- Android SDK Platform 36 e Android SDK Build Tools disponíveis no SDK local. Use `sdk.dir` em `local.properties` ou configure `ANDROID_HOME`.
- Android Studio compatível com AGP 9.2 para sincronização pela IDE, ou Gradle Wrapper pelo terminal.
- Acesso aos repositórios configurados para a primeira resolução das dependências, se o cache local estiver vazio.
- Terminal Android POS compatível com o leitor palmar, credenciais autorizadas e conectividade para homologar os fluxos integrados.

## Compatibilidade

| Aspecto | Requisito |
| --- | --- |
| Android mínimo | Android 8.0, API 26, no APK e no manifesto do AAR. |
| Arquiteturas nativas do AAR | `arm64-v8a` e `armeabi-v7a`. |
| Aplicativo | `com.treeal.palmterminal.kotlin`, identificador próprio para coexistir com as variantes Flutter e React Native. |
| Captura biométrica | POS físico compatível. A API mínima e a ABI, por si só, não comprovam acesso ao leitor. |

> [!NOTE]
> A lista de modelos POS, versões de firmware homologadas e requisitos de provisionamento do leitor não está documentada neste checkout.

---

## Instalação e integração

Para usar o SDK em outro aplicativo Android, coloque o AAR na pasta `libs/` do módulo consumidor. O exemplo usa o mesmo DSL Groovy e as mesmas APIs Android do projeto. Em um módulo existente, incorpore as linhas aos blocos correspondentes.

```groovy
android {
    compileSdk 36

    defaultConfig {
        minSdk 26
        targetSdk 36
        ['TREEAL_API_KEY', 'TREEAL_API_SECRET'].each { name ->
            buildConfigField 'String', name, groovy.json.JsonOutput.toJson(System.getenv(name) ?: '')
        }
    }

    buildFeatures {
        buildConfig true
    }
}

dependencies {
    implementation files('libs/treeal-palm-pos-sdk-1.1.0.aar')
}
```

Com o AGP 9.2.1 do projeto, o suporte a Kotlin já vem integrado ao plugin Android. O AAR é consumido como arquivo local. O checkout não define coordenadas Maven nem tarefas de publicação do SDK.

## Configuração

| Variável de ambiente do Gradle | Uso |
| --- | --- |
| `TREEAL_API_KEY` | Primeiro argumento de `TreealPalmSdk.create(apiKey, apiSecret)`. |
| `TREEAL_API_SECRET` | Segundo argumento de `TreealPalmSdk.create(apiKey, apiSecret)`. |

O Gradle copia os valores para o `BuildConfig` no build. Se uma variável estiver ausente, o campo correspondente recebe uma string vazia. O APK é gerado, mas o adaptador retorna `NOT_CONFIGURED` ao solicitar uma operação. Forneça os valores ao processo do Gradle por um mecanismo seguro e recompile ao alterá-los. O módulo não oferece configuração de ambiente ou URL de backend pela interface.

> [!IMPORTANT]
> `BuildConfig` incorpora os valores ao APK. Use essa configuração com credenciais de homologação e restrinja o acesso aos artefatos gerados.

## Permissões Android

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-feature android:name="android.hardware.usb.host" android:required="false" />
</manifest>
```

`INTERNET` é uma permissão normal do Android e dispensa solicitação em tempo de execução. A declaração de USB Host é um recurso opcional do manifesto. O aplicativo não declara `CAMERA` nem implementa solicitação Android de permissão USB ou de câmera. Confira o manifesto mesclado do seu aplicativo ao integrar o AAR.

---

## Como utilizar o SDK

O exemplo usa o `BuildConfig` gerado no namespace do aplicativo de referência. Em outro projeto, ajuste a declaração de pacote ou importe o `BuildConfig` do módulo consumidor. Chame `lerPalma()` a partir de uma ação da interface, como o clique de um botão.

```kotlin
package com.treeal.palmterminal.kotlin

import android.app.Activity
import android.widget.Toast
import id.treeal.palm.TreealPalmSdk
import id.treeal.palm.api.PalmIdentity
import id.treeal.palm.api.PalmReadCallback
import id.treeal.palm.api.TreealInitializationCallback
import id.treeal.palm.api.TreealPalmError

class ExemploLeituraActivity : Activity() {
    private var sdk: TreealPalmSdk? = null

    fun lerPalma() {
        if (sdk != null) return
        val apiKey = BuildConfig.TREEAL_API_KEY
        val apiSecret = BuildConfig.TREEAL_API_SECRET
        if (apiKey.isBlank() || apiSecret.isBlank()) {
            mostrar("Configure as credenciais de homologação.")
            return
        }

        val instancia = TreealPalmSdk.create(apiKey, apiSecret)
        sdk = instancia
        instancia.initialize(applicationContext, object : TreealInitializationCallback {
            override fun onReady() = runOnUiThread {
                if (sdk !== instancia) return@runOnUiThread
                instancia.readPalm(object : PalmReadCallback {
                    override fun onPalm(value: PalmIdentity) =
                        concluir(instancia, "Palma identificada")

                    override fun onNotEnrolled() =
                        concluir(instancia, "Palma sem cadastro")

                    override fun onError(error: TreealPalmError) =
                        concluir(instancia, "Falha na leitura: ${error.code.name}")
                })
            }

            override fun onError(error: TreealPalmError) =
                concluir(instancia, "Falha na inicialização: ${error.code.name}")
        })
    }

    private fun concluir(instancia: TreealPalmSdk, mensagem: String) = runOnUiThread {
        if (sdk === instancia) {
            cancelarLeitura()
            mostrar(mensagem)
        }
    }

    private fun mostrar(mensagem: String) {
        Toast.makeText(this, mensagem, Toast.LENGTH_SHORT).show()
    }

    fun cancelarLeitura() {
        val anterior = sdk
        sdk = null
        anterior?.close()
    }

    override fun onDestroy() {
        cancelarLeitura()
        super.onDestroy()
    }
}
```

`onPalm` entrega `PalmIdentity`, com `userId`, `userName` e `token`. O app usa ID e nome para a interface. Para uma integração que reutiliza a instância, consulte [`PalmReader.start()` e `cancel()`](app/src/main/java/com/treeal/palmterminal/kotlin/PalmReader.kt), que também tratam exceções síncronas e ignoram callbacks de operações anteriores.

No trecho a seguir, `sdk` já recebeu `onReady()`. Execute uma operação por vez. Os callbacks são recebidos pelas funções passadas pelo aplicativo integrador. Encaminhe atualizações de tela à thread principal, como no exemplo de leitura.

```kotlin
import id.treeal.palm.TreealPalmSdk
import id.treeal.palm.api.PalmEnrollment
import id.treeal.palm.api.PalmEnrollmentCallback
import id.treeal.palm.api.PalmEnrollmentRequest
import id.treeal.palm.api.PalmIdentity
import id.treeal.palm.api.PalmQrEnrollmentCallback
import id.treeal.palm.api.TreealPalmError

fun cadastrarNoTerminal(
    sdk: TreealPalmSdk,
    name: String,
    email: String,
    phone: String,
    aoAguardarPalma: () -> Unit,
    aoJaCadastrado: (PalmIdentity) -> Unit,
    aoConcluir: (PalmEnrollment) -> Unit,
    aoFalhar: (TreealPalmError) -> Unit
) {
    sdk.enrollByTerminal(
        PalmEnrollmentRequest(name, email, phone),
        object : PalmEnrollmentCallback {
            override fun onWaitingForPalm() = aoAguardarPalma()
            override fun onAlreadyEnrolled(value: PalmIdentity) = aoJaCadastrado(value)
            override fun onEnrollmentComplete(value: PalmEnrollment) = aoConcluir(value)
            override fun onError(error: TreealPalmError) = aoFalhar(error)
        }
    )
}

fun cadastrarPorQrCode(
    sdk: TreealPalmSdk,
    aoAguardarPalma: () -> Unit,
    aoAguardarQr: () -> Unit,
    aoJaCadastrado: (PalmIdentity) -> Unit,
    aoConcluir: (PalmEnrollment) -> Unit,
    aoFalhar: (TreealPalmError) -> Unit
) {
    sdk.enrollByQrCode(object : PalmQrEnrollmentCallback {
        override fun onWaitingForPalm() = aoAguardarPalma()
        override fun onWaitingForQrCode() = aoAguardarQr()
        override fun onAlreadyEnrolled(value: PalmIdentity) = aoJaCadastrado(value)
        override fun onEnrollmentComplete(value: PalmEnrollment) = aoConcluir(value)
        override fun onError(error: TreealPalmError) = aoFalhar(error)
    })
}
```

### Leitura avulsa e informações do módulo

Em [MainActivity](app/src/main/java/com/treeal/palmterminal/kotlin/MainActivity.kt), cada botão inicia uma operação independente. A consulta da versão usa o método estático do SDK. Os demais dados chegam pelo callback do módulo.

```kotlin
// Ações de botões distintos em MainActivity
val lerCodigo = { operate(PalmOperation.READ_QR) }
val consultarModulo = { operate(PalmOperation.MODULE_INFO) }
val versao = reader.version()
```

O callback de sucesso entrega `QrContent` ou `ModuleInfo` nessas operações. Os fluxos de identificação e cadastro continuam entregando `Identity`. Em caso de falha, confira o código exibido, volte às configurações e tente novamente.

## Fluxo de funcionamento

```mermaid
sequenceDiagram
    participant UI as MainActivity
    participant R as PalmReader
    participant S as TreealPalmSdk
    UI->>R: start(operation, enrollment, callbacks)
    alt Primeira operação ou após cancelamento
        R->>S: create(apiKey, apiSecret) e initialize()
        S-->>R: onReady() ou onError(error)
    end
    opt SDK pronto
        alt Leitura
            R->>S: readPalm(callback)
        else Cadastro pelo terminal
            R->>S: enrollByTerminal(request, callback)
        else Cadastro por QR Code
            R->>S: enrollByQrCode(callback)
        else QR avulso
            R->>S: readQrCode(callback)
        else Informações do módulo
            R->>S: getModuleInfo(callback)
        end
        S-->>R: Eventos de espera e resultado ou erro
        R-->>UI: Atualiza a tela na thread principal
    end
    opt Cancelamento ou destruição da Activity
        UI->>R: cancel()
        opt Operação em andamento
            R->>S: cancelCurrentOperation()
        end
        R->>S: close()
    end
```

1. O usuário seleciona a operação. No cadastro pelo terminal, o app valida nome, e-mail e telefone antes de chamar o SDK.
2. `PalmReader` valida as credenciais e inicia ou reutiliza o SDK. Uma falha na inicialização encerra a tentativa e descarta a instância.
3. O leitor e o SDK executam a operação. Os callbacks orientam a interface ou entregam identidade, cadastro concluído ou erro.
4. O app exibe o resultado ou a falha. Ao cancelar uma operação ativa ou destruir a Activity, o adaptador fecha a instância e invalida callbacks pendentes.

---

## Referência da API pública

As assinaturas abaixo foram verificadas em `classes.jar` dentro do AAR. A fachada fica em `id.treeal.palm`. Os callbacks, modelos e erros ficam em `id.treeal.palm.api`.

| Método de `TreealPalmSdk` | Contrato exposto | Uso no app |
| --- | --- | --- |
| `create(String, String): TreealPalmSdk` | Cria a fachada com chave e segredo. | Sim |
| `initialize(Context, TreealInitializationCallback)` | Inicializa o SDK. Aguarde `onReady()` antes de operar. | Sim |
| `readPalm(PalmReadCallback)` | Solicita a identificação palmar. | Sim |
| `enrollByTerminal(PalmEnrollmentRequest, PalmEnrollmentCallback)` | Solicita cadastro com os dados informados no terminal. | Sim |
| `enrollByQrCode(PalmQrEnrollmentCallback)` | Solicita cadastro mediado por QR Code. | Sim |
| `close()` | Libera a instância e os recursos associados. | Sim |
| `cancelCurrentOperation()` | Solicita cancelamento da operação ativa antes de fechar a instância. | Sim |
| `readQrCode(QrCodeCallback)` | Solicita uma leitura de QR independente do fluxo de cadastro. | Sim |
| `getModuleInfo(TreealModuleInfoCallback)` | Consulta informações do módulo. | Sim |
| `getVersion(): String` | Método estático que retorna a versão do SDK. | Sim |
| `setBackendClient(TreealBackendClient): TreealPalmSdk` | Configura um cliente de backend próprio. | Não |
| `createAdvancedMode(): AdvancedTreealPalmSdk` | Método estático que cria a fachada avançada com tipos da integração Tencent. | Não |

| Tipo | Dados ou operações |
| --- | --- |
| `PalmEnrollmentRequest` | Construtor `(userName, email, phone)` e getters para os três campos. |
| `PalmIdentity` | `userId`, `userName` e `token`. |
| `PalmEnrollment` | `userId` da identidade cadastrada. |
| `TreealModuleInfo` | `serialNumber`, `moduleAppVersion` e `deviceRomVersion`. |
| `TreealBackendClient` | `createEnrollmentSession(request, callback)`, `startQrEnrollment(request, callback)` e `deletePalm(userId, callback)` no contrato binário. |
| `AdvancedTreealPalmSdk` | `init`, `startPalmEx`, `startScanOnly`, `stopPalm`, `enrollPalm`, `verifyPalm`, `rejectVerify`, `setPalmCallback`, `setModuleStateListener`, `setPalmBehavior`, `setScanMode`, `queryModuleInfo`, `queryPalmBehavior` e `release`. |

A exposição de métodos no AAR confirma suas assinaturas. O checkout não contém exemplos de integração para o modo avançado ou para um cliente de backend próprio.

## Callbacks e eventos

Todos os callbacks públicos listados têm `onError(TreealPalmError)`.

| Callback | Eventos de progresso | Resultados |
| --- | --- | --- |
| `TreealInitializationCallback` | — | `onReady()` |
| `PalmReadCallback` | — | `onPalm(PalmIdentity)`, `onNotEnrolled()` |
| `PalmEnrollmentCallback` | `onWaitingForPalm()` | `onAlreadyEnrolled(PalmIdentity)`, `onEnrollmentComplete(PalmEnrollment)` |
| `PalmQrEnrollmentCallback` | `onWaitingForPalm()`, `onWaitingForQrCode()` | `onAlreadyEnrolled(PalmIdentity)`, `onEnrollmentComplete(PalmEnrollment)` |
| `QrCodeCallback` | — | `onQrCode(String)` |
| `TreealModuleInfoCallback` | — | `onModuleInfo(TreealModuleInfo)` |

O app mostra `onAlreadyEnrolled` como identificação bem-sucedida. Somente `onEnrollmentComplete` leva à confirmação de novo cadastro. No cadastro pelo terminal, o app exibe o nome coletado no formulário. No cadastro por QR Code, o resultado de novo cadastro exibe o ID.

## Tratamento de erros

`TreealPalmError` expõe `code` (`TreealPalmErrorCode`), `errorCode`, `vendorCode`, `httpStatusCode` e `message`. O adaptador usa `error.code.name` para selecionar o resultado de interface e apresenta uma mensagem genérica para a maioria das falhas.

| Sinal | Como interpretar neste projeto |
| --- | --- |
| `NOT_CONFIGURED` | Código do adaptador quando uma ou ambas as credenciais estão em branco. |
| `OPERATION_IN_PROGRESS` | O adaptador rejeita um segundo pedido enquanto a operação está ativa. O enum do AAR também contém esse código. |
| `NOT_ENROLLED` | O adaptador converte `onNotEnrolled()` nesse código. A leitura tem uma tela específica para palma sem cadastro. |
| `DEVICE_NOT_READY` | O AAR pode retornar esse código. O adaptador também o usa ao capturar uma `Exception` ou um `LinkageError` em criação, inicialização ou início da operação. |
| Outros códigos do AAR | `NOT_INITIALIZED`, `INITIALIZATION_FAILED`, `CONNECTION_FAILED`, `DEVICE_BUSY`, `QUALITY_FAILED`, `CANCELLED`, `OPERATION_TIMEOUT`, `LICENSE_ERROR`, `PROTOCOL_ERROR`, `TENCENT_ERROR`, `API_ERROR`, `BACKEND_OPERATION_NOT_CONFIGURED` e `INVALID_STATE`. |

Os códigos listados descrevem o enum público. As condições exatas de emissão de cada código e a tabela de códigos do fornecedor não estão documentadas no repositório.

---

## Como rodar localmente

1. Abra a raiz do checkout no Android Studio ou em um terminal com o JDK e o Android SDK configurados.
2. Injete `TREEAL_API_KEY` e `TREEAL_API_SECRET` no ambiente que executará o Gradle, se for testar a biometria.
3. Conecte o POS de homologação com depuração USB habilitada e confirme a conexão com `adb devices`. O `adb` faz parte do Android SDK Platform Tools.
4. Instale a variante de depuração e abra **Palm Terminal Kotlin** no dispositivo.

```powershell
.\gradlew.bat :app:installDebug
```

```bash
./gradlew :app:installDebug
```

## Build e distribuição

| Artefato | Tarefa Gradle | Saída |
| --- | --- | --- |
| APK de depuração | `:app:assembleDebug` | `app/build/outputs/apk/debug/app-debug.apk` |
| APK de homologação | `:app:assembleRelease` | `app/build/outputs/apk/release/app-release.apk` |
| Biblioteca de integração | AAR incluído no repositório | `app/libs/treeal-palm-pos-sdk-1.1.0.aar` |

```powershell
.\gradlew.bat :app:assembleRelease
adb install -r app/build/outputs/apk/release/app-release.apk
```

> [!WARNING]
> A variante `release` usa `signingConfigs.debug`. O APK resultante destina-se à homologação. A configuração de assinatura e o processo de publicação em produção não estão definidos neste checkout.

## Testes

Em Configurações, leia um QR com texto fictício e confira o conteúdo. Volte e inicie outra leitura. Saia antes da captura e abra Informações do sistema. Confirme que o QR anterior não aparece e compare os dados exibidos com os do terminal. Teste também o caminho sem credenciais e a troca de idioma.

O checkout não contém `src/test`, `src/androidTest` nem dependências de teste declaradas. Use `:app:lintDebug` para análise estática e `:app:testDebugUnitTest` para a tarefa de teste unitário da variante. Sem fontes de teste, a tarefa não oferece cobertura automatizada dos fluxos.

```powershell
.\gradlew.bat :app:lintDebug :app:testDebugUnitTest
```

> [!NOTE]
> Na validação deste checkout, `:app:lintDebug` falhou com `GestureBackNavigation` no override de `onBackPressed()`. A Activity também registra `OnBackInvokedDispatcher` a partir da API 33. Confira o gesto de voltar no POS e consulte `app/build/reports/lint-results-debug.html` para os detalhes da análise.

No POS de homologação, valide leitura de palma cadastrada e não cadastrada, cadastro pelo terminal e por QR Code, retorno de palma já cadastrada e cancelamento enquanto a operação aguarda interação. Confira também o comportamento com credenciais ausentes e em falhas de conexão do terminal.

## CI/CD

O checkout não contém configuração versionada de pipeline, publicação de APK ou distribuição do AAR. A existência de automações externas não pôde ser confirmada.

---

## Segurança e privacidade

- As credenciais são recebidas por variáveis de ambiente durante o build e incorporadas ao APK. Restrinja a distribuição de builds que contenham credenciais.
- O cadastro pelo terminal entrega nome, e-mail e telefone ao SDK. O código da interface mantém o formulário e o resultado em memória e não implementa persistência de dados biométricos. O manifesto do aplicativo declara `android:allowBackup="false"`.
- O AAR pode retornar um `token` em `PalmIdentity`. O app de referência não o utiliza. Trate credenciais, tokens e identificadores como dados sensíveis e evite incluí-los em logs ou capturas de suporte.
- O checkout não estabelece contratos de endpoints, modelo de retenção de biometria ou política de privacidade do serviço. Esses detalhes precisam de confirmação junto ao responsável pelo SDK antes de uma integração em produção.

## Limitações e pontos de atenção

- A validação de ponta a ponta depende do POS, da configuração do leitor e dos serviços do SDK. O repositório não contém o código-fonte da biblioteca que executa a captura e o processamento.
- O lint sinaliza `Aligned16KB` para a biblioteca nativa `arm64-v8a/libpalm_manager.so` do AAR 1.1.0. A compatibilidade do leitor com dispositivos que usam páginas de memória de 16 KB precisa ser verificada em hardware.
- O formulário exige nome não vazio, e-mail aceito por `Patterns.EMAIL_ADDRESS` e telefone com 10 a 11 caracteres no campo numérico. Essa validação pertence à interface do app. As regras aplicadas pelo serviço não estão descritas.
- O formulário retorna ao início após 40 segundos e as telas de resultado ou falha após 5 segundos. Esses tempos são da interface e não representam timeouts das operações do SDK.
- A versão do SDK é consultada localmente. Os dados do módulo exigem inicialização com credenciais e acesso ao leitor.

## Troubleshooting

| Sintoma | Verificação |
| --- | --- |
| O Gradle não encontra o JDK ou a plataforma Android | Verifique o Gradle JDK ou `JAVA_HOME` e a localização do Android SDK. Confirme o Wrapper 9.4.1 com `gradlew.bat --version` e a instalação da plataforma 36. |
| A operação falha logo ao iniciar | Confirme se as duas variáveis estavam disponíveis ao Gradle no momento do build. Após ajustar os valores, gere e reinstale o APK. |
| O leitor não inicializa | Confirme que o dispositivo é um POS compatível, que a ABI corresponde às bibliotecas ARM do AAR e que o leitor está disponível no terminal. |
| A leitura informa que a palma está sem cadastro | Cadastre a palma por um dos fluxos disponíveis e repita a leitura no ambiente de homologação. |
| O cadastro exibe erro genérico | Verifique a conexão do POS e a autorização das credenciais. Ao depurar uma integração direta, inspecione `TreealPalmError.code` e, quando disponíveis, os códigos do fornecedor e HTTP. |
| O APK não atualiza a instalação existente | Confira se o APK instalado com o mesmo `applicationId` usa a mesma chave de assinatura do novo artefato. |

## Versionamento

| Componente | Versão verificada no checkout |
| --- | --- |
| Aplicativo Android | `versionName = '1.0'` e `versionCode = 1`. |
| Biblioteca biométrica | `treeal-palm-pos-sdk-1.1.0.aar`. |

A versão do aplicativo é definida independentemente da versão do AAR. O checkout analisado não possui tags Git nem política de versionamento publicada em seus arquivos.

## Licença

O checkout não contém arquivo de licença nem termos de redistribuição do AAR. Confirme com a Treeal as condições aplicáveis ao código e ao binário.
