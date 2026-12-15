# Treeal Palm Mobile Demo

Aplicativo Android de demonstração para o Treeal Palm Mobile SDK. O AAR usado pelo projeto já está em `app/libs/`.

## Fluxo

1. Inicializa o SDK Treeal e solicita permissão de câmera.
2. Envia nome e telefone para `POST https://api.treeal.id/v1/palms/mobile_sdk`.
3. Recebe da API os parâmetros de autenticação preparados e inicia o pré-cadastro de palma.
4. Exibe sucesso ou o código e a mensagem de erro.

O SDK não recebe credenciais da API, não assina nem criptografa o payload.

## Credenciais de sandbox

Para compilar o APK de teste, forneça as credenciais Basic Authentication por variáveis de ambiente:

```bash
export TREEAL_API_KEY='...'
export TREEAL_API_SECRET='...'
./gradlew :app:assembleDebug
```

As credenciais são incorporadas no APK de teste. **Não distribua esse APK com credenciais reais.** Em produção, mantenha as credenciais somente no servidor, restrinja a operação de autenticação a usuários autorizados e entregue ao app apenas o payload de curta duração já preparado.

## Build

Requisitos: JDK 17 e Android SDK API 35. Execute `./gradlew :app:assembleDebug`; o APK será gerado em `app/build/outputs/apk/debug/`.

O build `debug` usa a chave incluída no projeto para testes. O build `release` não é assinado. Para distribuir um aplicativo próprio, use uma chave de produção e habilite o pacote e a assinatura para o ambiente de palma utilizado.
