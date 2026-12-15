# Guia de integração — Treeal Palm Mobile SDK

## Requisitos

- Android 8.0 ou superior (`minSdk 26`), `compileSdk 35`, Java 17\.
- Permissão de câmera no momento da captura e acesso à rede.
- Pacote e assinatura do APK habilitados para o ambiente de palma utilizado.

Antes de usar o SDK, informe à Treeal o `APP_NAME` da aplicação. Esse identificador é validado no servidor para impedir o uso por aplicativos não autorizados. O cadastro do `APP_NAME` é feito junto à Treeal e não exige um parâmetro adicional na integração do SDK.

## Adicionar o SDK

Copie `treeal-palm-mobile-sdk-1.0.0.aar` para `app/libs/` e adicione:

```groovy
dependencies {
    implementation files('libs/treeal-palm-mobile-sdk-1.0.0.aar')
    implementation 'org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0'
    implementation 'com.squareup.okhttp3:okhttp:4.12.0'
    implementation 'com.squareup.okhttp3:logging-interceptor:4.12.0'
    implementation 'org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3'
    implementation 'com.google.protobuf:protobuf-java:3.22.3'
    implementation 'androidx.appcompat:appcompat:1.7.0'
    implementation 'androidx.activity:activity-ktx:1.10.1'
    implementation 'androidx.camera:camera-core:1.4.2'
    implementation 'androidx.camera:camera-camera2:1.4.2'
    implementation 'androidx.camera:camera-lifecycle:1.4.2'
    implementation 'androidx.camera:camera-video:1.4.2'
}
```

&nbsp;

Adicione apenas o AAR Treeal indicado acima. O manifesto do SDK já declara `INTERNET`, `ACCESS_NETWORK_STATE` e `CAMERA`; o app precisa solicitar a permissão de câmera em tempo de execução antes de iniciar o cadastro.

## Fluxo simplificado

Inicialize uma vez na thread principal:

```java
TreealPalmMobileSdk sdk = TreealPalmMobileSdk.getInstance();
sdk.initialize(getApplicationContext());
```

Seu app deve obter do seu servidor os campos `app_id`, `user_id`, `user_name`, `phone_no`, `timestamp`, `nonce` e `signature`. Repasse os valores sem descriptografar ou assinar no aparelho:

```java
TreealPalmAuth auth = new TreealPalmAuth(
    appId, userId, userName, phoneNo, timestamp, nonce, signature
);
sdk.enroll(activity, auth, new TreealPalmCallback() {
    @Override public void onSuccess() {
        // Pré-cadastro concluído.
    }

    @Override public void onError(TreealPalmError error) {
        int code = error.getCode();
        String message = error.getMessage();
    }
});
```

`initialize`, `enroll` e `close` devem ser chamados na thread principal. O callback de conclusão também chega nessa thread. Não inicie duas capturas ao mesmo tempo. Chame `sdk.close()` ao destruir a tela; isso encerra a sessão e cancela qualquer callback pendente. Uma nova tela pode chamar `initialize` novamente.

O wrapper abre a sessão, inicia a captura, devolve o resultado e fecha a sessão. A interface de captura nativa aparece brevemente durante a operação. Código `0` representa sucesso; em `onError`, códigos negativos são falhas do wrapper e códigos positivos preservam o diagnóstico do mecanismo de captura. Trate o código como sinal de controle, e a mensagem somente como informação para diagnóstico ou exibição adequada.

## Credenciais e assinatura

**Em produção, `apiKey` e `apiSecret` devem existir somente no servidor.** Esse servidor deve restringir a operação de autenticação a usuários autorizados, chamar a API Treeal e entregar ao app apenas o payload assinado de curta duração. O wrapper não recebe credenciais da API e não assina, criptografa ou gera o payload.

O aplicativo `tpp_mobile_demo_app` chama `POST https://api.treeal.id/v1/palms/mobile_sdk` diretamente para demonstrar o fluxo. Nesse exemplo, as credenciais vêm de variáveis de ambiente e são incorporadas no APK durante o build. **Esse padrão é apenas para sandbox e não deve ser usado em um app distribuído.**

&nbsp;
