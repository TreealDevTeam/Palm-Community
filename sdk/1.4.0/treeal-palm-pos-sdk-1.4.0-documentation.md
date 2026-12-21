# Treeal Palm SDK — Guia de integração Android

Este documento descreve a integração do Treeal Palm SDK em aplicações Android Java para terminais SmartPOS compatíveis.

O SDK possui duas interfaces:

- **Interface simplificada (`TreealPalmSdk`)**: API de alto nível recomendada para novas integrações. Controla a sessão, a captura e os fluxos de cadastro.
- **Interface avançada (`AdvancedTreealPalmSdk`)**: API de nível mais baixo, indicada para aplicações que precisam de comportamentos não convencionais. Ela exige mais código para executar fluxos básicos e dá ao integrador maior controle sobre a operação.

Para novas integrações, use a interface simplificada.

## 1. Requisitos

- Android `minSdkVersion 26` (Android 8.0) ou superior.
- Aplicação compilada com Java 8 ou superior.
- Terminal SmartPOS homologado com leitor de palma.
- Acesso à internet para o cadastro pelo terminal.
- Credenciais Treeal (`apiKey` e `apiSecret`) fornecidas pela Treeal.

O AAR distribuído contém todas as dependências necessárias para a integração. Adicione somente o arquivo fornecido pela Treeal ao projeto consumidor.

### Estado do dispositivo e depuração

O leitor de palma funciona somente quando o dispositivo está configurado com:

- `Debugging - USB Mode Switch: Module USB Host`
- `Debugging - USB debugging: OFF`

Para acessar o modo de desenvolvimento, ADB e outras ferramentas de diagnóstico, altere temporariamente o dispositivo para:

- `Debugging - USB Mode Switch: AP USB`
- `Debugging - USB debugging: ON`

Antes de testar novamente a leitura de palma, restaure a configuração de operação do leitor: `Module USB Host` com `USB debugging: OFF`.

## 2. Adicionar o AAR ao projeto

Copie `treeal-palm-pos-sdk-1.4.0.aar` para, por exemplo, `app/libs/`.

No `build.gradle` do módulo da aplicação:

```groovy
dependencies {
    implementation files('libs/treeal-palm-pos-sdk-1.4.0.aar')
}
```

No `AndroidManifest.xml`, inclua a permissão de rede:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Imports usados nos exemplos:

```java
import id.treeal.palm.TreealPalmSdk;
import id.treeal.palm.api.*;
```

## 3. Inicialização

Crie uma única instância do SDK e inicialize-a antes de iniciar qualquer operação de palma ou QR.

```java
String apiKey = "<fornecida-pela-treeal>";
String apiSecret = "<fornecido-pela-treeal>";

TreealPalmSdk palmSdk = TreealPalmSdk.create(
        apiKey,
        apiSecret
);

palmSdk.initialize(getApplicationContext(), new TreealInitializationCallback() {
    @Override
    public void onReady() {
        // O leitor está pronto para uso.
    }

    @Override
    public void onError(TreealPalmError error) {
        // A inicialização falhou. Exiba ou trate error.
        handlePalmError(error);
    }
});
```

### Boas práticas para credenciais

As credenciais são fornecidas pela Treeal. Não as registre em logs, não as exponha em mensagens de erro e não as envie para serviços que não pertençam à sua infraestrutura. Em aplicações de produção, utilize o mecanismo de configuração segura adotado pelo seu aplicativo.

## 4. Informações do sistema

Use `getModuleInfo` para consultar informações somente de leitura do leitor:

```java
palmSdk.getModuleInfo(new TreealModuleInfoCallback() {
    @Override
    public void onModuleInfo(TreealModuleInfo moduleInfo) {
        String serialNumber = moduleInfo.getSerialNumber();
        String moduleAppVersion = moduleInfo.getModuleAppVersion();
        String deviceRomVersion = moduleInfo.getDeviceRomVersion();
    }

    @Override
    public void onError(TreealPalmError error) {
        handlePalmError(error);
    }
});
```

Para consultar a versão do SDK em uso:

```java
String sdkVersion = TreealPalmSdk.getVersion();
```

## 5. Ler uma palma cadastrada

Chame `readPalm` quando o usuário iniciar uma identificação por palma.

```java
palmSdk.readPalm(new PalmReadCallback() {
    @Override
    public void onPalm(PalmIdentity identity) {
        String userId = identity.getUserId();
        String userName = identity.getUserName();

        // Prossiga com a regra de negócio da aplicação.
    }

    @Override
    public void onNotEnrolled() {
        // A palma não possui cadastro no módulo.
    }

    @Override
    public void onPalmPositionHint(PalmPositionHint hint, int vendorCode, String vendorMessage) {
        // Exiba a orientação enquanto o módulo captura a mão.
        // Por exemplo: MOVE_CLOSER, MOVE_FURTHER, ALIGN_PALM ou HOLD_STILL.
        // vendorCode e vendorMessage preservam o detalhe enviado pelo leitor.
    }

    @Override
    public void onPhoneVerificationRequired(int timeoutSeconds, boolean isRetry) {
        // A pessoa possui um pré-registro e precisa confirmar o telefone.
        // Exiba uma entrada numérica para os quatro últimos dígitos.
        // isRetry indica que a confirmação anterior não foi aceita.
    }

    @Override
    public void onError(TreealPalmError error) {
        handlePalmError(error);
    }
}, false);
```

`onPalmPositionHint` é opcional e pode ser chamado várias vezes durante uma
captura. Ele também está disponível em `PalmEnrollmentCallback` e
`PalmQrEnrollmentCallback`, para uso durante os dois fluxos de cadastro. O SDK
entrega os eventos na thread principal. Os tipos disponíveis são
`MOVE_CLOSER`, `MOVE_FURTHER`, `HOLD_STILL`, `ALIGN_PALM`, `PRESENT_PALM`,
`PULL_SLEEVE` e `RETRY`. Os avisos do fabricante que apenas indicam início ou
sucesso não são encaminhados como ajustes de posicionamento.

### Leitura contínua por proximidade

Para manter o módulo em reconhecimento por proximidade, use `true` no segundo
parâmetro. O callback permanece ativo e pode receber várias identificações,
palmas não cadastradas, dicas de posicionamento e erros enquanto o modo estiver
ligado.

```java
palmSdk.readPalm(new PalmReadCallback() {
    @Override
    public void onPalm(PalmIdentity identity) {
        // Chamado a cada palma reconhecida.
    }

    @Override
    public void onNotEnrolled() {
        // Chamado quando uma palma sem cadastro for apresentada.
    }

    @Override
    public void onError(TreealPalmError error) {
        // Trate o evento de erro. O módulo pode voltar a aguardar outra palma.
    }
}, true);
```

Para encerrar o modo contínuo:

```java
palmSdk.stopContinuousPalmRead();
```

Também é possível usar `cancelCurrentOperation()`. Ao inicializar o SDK, a
leitura contínua é sempre desativada e o leitor é configurado para reconhecimento
normal. Se um cadastro for iniciado enquanto esse modo estiver ativo, o SDK o
suspende temporariamente e o restaura ao término do cadastro.

### Confirmação de pré-registro por telefone

Em determinados fluxos, depois da leitura da palma, o módulo pode solicitar a
confirmação dos quatro últimos dígitos do telefone da pessoa. Isso é indicado
por `onPhoneVerificationRequired`. Não há identificador de sessão nem outro
dado interno a ser tratado pela aplicação.

Após coletar os quatro dígitos, envie-os ao SDK:

```java
String lastFourDigits = "1234";
palmSdk.verifyPhoneTail(lastFourDigits);
```

Chame o método somente após `onPhoneVerificationRequired`. O valor deve conter
exatamente quatro números. Se a confirmação não for aceita, o callback poderá
ser chamado novamente com `isRetry` igual a `true`. Respeite o tempo recebido
em `timeoutSeconds`; caso ele se esgote, a operação é encerrada.

`PalmIdentity` contém:

| Campo | Descrição |
| --- | --- |
| `getUserId()` | Identificador retornado pelo módulo. |
| `getUserName()` | Nome retornado pelo módulo, quando disponível. |

## 6. Cadastro pelo terminal

No cadastro pelo terminal, o usuário apresenta a palma e a aplicação informa nome, e-mail e telefone. O SDK realiza automaticamente a autorização necessária para concluir o cadastro.

```java
PalmEnrollmentRequest request = new PalmEnrollmentRequest(
        "Nome do usuário",
        "usuario@empresa.com", // opcional
        "+5511999999999"       // opcional
);

palmSdk.enrollByTerminal(request, new PalmEnrollmentCallback() {
    @Override
    public void onWaitingForPalm() {
        // Solicite ao usuário que posicione a palma.
    }

    @Override
    public void onPalmPositionHint(PalmPositionHint hint, int vendorCode, String vendorMessage) {
        // Atualize a orientação de posicionamento da palma.
    }

    @Override
    public void onAlreadyEnrolled(PalmIdentity identity) {
        // Uma palma já cadastrada foi reconhecida.
        // Nenhum novo cadastro foi criado nesta operação.
    }

    @Override
    public void onEnrollmentComplete(PalmEnrollment enrollment) {
        String userId = enrollment.getUserId();
        // Cadastro concluído.
    }

    @Override
    public void onError(TreealPalmError error) {
        handlePalmError(error);
    }
});
```

## 7. Cadastro por QR Code

No cadastro por QR, a aplicação não fornece dados do usuário. A identidade é definida pelo QR Code gerado previamente por uma aplicação ou pela API Treeal e lido pelo próprio módulo.

```java
palmSdk.enrollByQrCode(new PalmQrEnrollmentCallback() {
    @Override
    public void onWaitingForPalm() {
        // Solicite ao usuário que posicione a palma.
    }

    @Override
    public void onPalmPositionHint(PalmPositionHint hint, int vendorCode, String vendorMessage) {
        // Atualize a orientação de posicionamento da palma.
    }

    @Override
    public void onWaitingForQrCode() {
        // A palma foi aceita; solicite a apresentação do QR de identidade.
    }

    @Override
    public void onAlreadyEnrolled(PalmIdentity identity) {
        // Uma palma conhecida foi lida antes da etapa de QR.
    }

    @Override
    public void onEnrollmentComplete(PalmEnrollment enrollment) {
        String userId = enrollment.getUserId();
        // Cadastro por QR concluído.
    }

    @Override
    public void onError(TreealPalmError error) {
        handlePalmError(error);
    }
});
```

### Gerar QR Code para demonstração

Para demonstração, gere o QR Code por uma das opções abaixo:

1. Pelo portal [demo.treeal.id](https://demo.treeal.id).
2. Pela API Treeal, usando as mesmas credenciais utilizadas na inicialização do SDK:

```http
POST https://api.treeal.id/v1/palms/qrcode
Content-Type: application/json
Authorization: Basic <credenciais-treeal>

{
  "user_name": "string"
}
```

O resultado retornado pela API é uma `String`. Renderize esse valor como uma imagem QR Code e apresente-a ao leitor durante a etapa `onWaitingForQrCode()`.

Consulte a [documentação da API Treeal](https://api.treeal.id/docs) para detalhes de autenticação, campos disponíveis e resposta da requisição.

## 8. Ler um QR Code através do módulo

Para leitura de QR sem captura de palma, use `readQrCode`.

```java
palmSdk.readQrCode(new QrCodeCallback() {
    @Override
    public void onQrCode(String scanCode) {
        // Use o conteúdo do QR Code na regra de negócio.
    }

    @Override
    public void onError(TreealPalmError error) {
        handlePalmError(error);
    }
});
```

## 9. Cancelar uma operação e encerrar o SDK

Há somente uma operação ativa por vez. Para interrompê-la:

```java
palmSdk.cancelCurrentOperation();
```

Ao encerrar o componente que possui a instância do SDK:

```java
@Override
protected void onDestroy() {
    palmSdk.close();
    super.onDestroy();
}
```

Não inicie uma nova leitura ou cadastro antes do callback terminal da operação atual (`onPalm`, `onNotEnrolled`, `onAlreadyEnrolled`, `onEnrollmentComplete` ou `onError`). Caso contrário, o SDK retorna `OPERATION_IN_PROGRESS`.

## 10. Tratamento de erros

Todos os callbacks da interface simplificada são entregues na thread principal. Trate erros em um ponto comum da aplicação:

```java
private void handlePalmError(TreealPalmError error) {
    TreealPalmErrorCode code = error.getCode();
    int errorCode = error.getErrorCode();
    int vendorCode = error.getVendorCode();
    int httpStatusCode = error.getHttpStatusCode();
    String message = error.getMessage();

    // Exiba uma mensagem adequada ou registre o diagnóstico de forma segura.
}
```

Principais categorias de `TreealPalmErrorCode`:

| Código | Significado |
| --- | --- |
| `INITIALIZATION_FAILED` | Não foi possível iniciar o módulo. |
| `CONNECTION_FAILED` | Falha de comunicação com o módulo. |
| `DEVICE_BUSY` | O módulo já está ocupado. |
| `DEVICE_NOT_READY` | Módulo ainda não está pronto ou ativado. |
| `QUALITY_FAILED` | Qualidade da captura insuficiente. |
| `NOT_ENROLLED` | Palma sem cadastro. |
| `OPERATION_TIMEOUT` | Operação excedeu o tempo de segurança do SDK. |
| `API_ERROR` | Falha na API Treeal. O detalhe está na mensagem e, quando disponível, em `getHttpStatusCode()`. O código numérico é sempre `900000`. |
| `LICENSE_ERROR` | Problema de licença ou ativação do módulo. |
| `TENCENT_ERROR` | Erro específico do leitor sem categoria equivalente. |

Use `getErrorCode()` como código numérico principal: ele retorna o código do leitor para erros do leitor e `900000` para qualquer erro da API Treeal. `getVendorCode()` permanece reservado ao código original do leitor. Para erros da API Treeal, use `getHttpStatusCode()` para consultar o status HTTP quando ele estiver disponível.

O catálogo completo dos códigos de erros é distribuído em `error-catalog.csv` junto a documentação entregue.

## 11. Interface avançada

Use a interface avançada somente quando a aplicação precisar controlar diretamente o leitor. Nesse modo, a aplicação é responsável por conduzir a sessão, os callbacks e a comunicação com a API Treeal.

```java
import com.tencent.palm.PalmConfig;
import com.tencent.palm.callback.InitCallback;
import com.tencent.palm.callback.PalmCallback;
import com.tencent.palm.callback.ResultType;
import com.tencent.palm.constant.PalmTipType;
import com.tencent.palm.constant.VerifyMethod;
import com.tencent.palm.model.PalmBehaviorConfig;
import com.tencent.palm.model.PalmResult;
import com.tencent.palm.model.RequireEnrollInfo;
import id.treeal.palm.AdvancedTreealPalmSdk;
import id.treeal.palm.TreealPalmSdk;

AdvancedTreealPalmSdk advancedSdk = TreealPalmSdk.createAdvancedMode();

// Forneça a configuração adequada ao modelo de terminal homologado.
// A obtenção dessa configuração é responsabilidade da integração avançada.
PalmConfig config = createPalmConfigForTerminal();

advancedSdk.init(getApplicationContext(), config, new InitCallback() {
    @Override
    public void onSuccess() {
        advancedSdk.setPalmCallback(new PalmCallback() {
            @Override
            public void onRequireEnrollInfo(String sessionId, RequireEnrollInfo info) {
                // A aplicação chama sua API Treeal, recebe sessionKey e executa:
                // advancedSdk.enrollPalm(sessionId, sessionKey);
            }

            @Override
            public void onStartSuccess(String sessionId, PalmBehaviorConfig config) { }

            @Override
            public void onResult(int errorCode, String sessionId, boolean isBindPalm,
                    ResultType resultType, PalmResult palmResult, String scanCode,
                    int serverCode) { }

            @Override
            public void onPalmTip(int code, String message, PalmTipType type) { }

            @Override
            public void onPalmOptPass(String sessionId) { }

            @Override
            public void onPalmAgainToEnroll(String sessionId) { }

            @Override
            public void onRequireVerify(String sessionId, int timeoutSeconds,
                    boolean retry, VerifyMethod method) { }
        });

        advancedSdk.startPalmEx();
    }

    @Override
    public void onError(int errorCode, String message) {
        // Trate o código retornado pelo leitor.
    }
});
```

Métodos disponíveis no modo avançado:

```java
void init(Context context, PalmConfig config, InitCallback callback);
int startPalmEx();
int startPalmEx(ScanMode scanMode);
int startScanOnly();
void stopPalm(ResultCallback callback);
int enrollPalm(String sessionId, String sessionKey);
int verifyPalm(String sessionId, VerifyData verifyData);
int rejectVerify(String sessionId, int errorCode);
void setPalmCallback(PalmCallback callback);
void setModuleStateListener(ModuleStateListener listener);
void setPalmBehavior(String key, String value, ResultCallback callback);
void setScanMode(ScanMode scanMode, ResultCallback callback);
void queryModuleInfo(ModuleInfoCallback callback);
void queryPalmBehavior(BehaviorConfigCallback callback);
void release();
```
