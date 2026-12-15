# Treeal · Palm Demo Java

Aplicativo de exemplo Android para os fluxos públicos do SDK Treeal Palm:

- leitura de palma;
- leitura de QR Code;
- cadastro pelo terminal;
- cadastro por QR Code.

## Configuração

Abra a pasta deste exemplo no Android Studio com JDK 17 e Android SDK 34. A aplicação requer Android 8.0 (API 26) ou superior e um POS compatível para usar o leitor. Crie `treeal.properties` ao lado de `settings.gradle` com credenciais de teste.

```properties
TREEAL_API_KEY=sua-chave
TREEAL_API_SECRET=seu-segredo
```

O Gradle consulta primeiro as propriedades do projeto, depois `treeal.properties` e por fim as variáveis de ambiente. Os valores entram no APK por meio de `BuildConfig`. Mantenha as credenciais e o APK configurado em ambiente de homologação.

O AAR distribuído com o projeto está em `app/libs/treeal-palm-pos-sdk-1.1.0.aar`.

## Identificação e cancelamento

[PalmHelper](app/src/main/java/id/treeal/pos/demo/PalmHelper.java) cria a instância e inicia o SDK. Após a inicialização, [HomeActivity](app/src/main/java/id/treeal/pos/demo/ui/HomeActivity.java) solicita a leitura. Dentro dessa atividade, o callback atualiza a tela conforme o resultado.

```java
PalmHelper.getInstance().getSdk().readPalm(new PalmReadCallback() {
    @Override public void onPalm(PalmIdentity identity) { showRecognition(identity); }
    @Override public void onNotEnrolled() { show(PalmNotEnrolledFragment.newInstance()); }
    @Override public void onError(TreealPalmError error) { showError(error, false); }
});
```

Use `cancelPalm()` para interromper a operação. Ao finalizar a atividade, o aplicativo fecha a instância. A tela inicial oferece cadastro por QR. A leitura avulsa existe em `startQrRead()`, mas [HomeFragment](app/src/main/java/id/treeal/pos/demo/ui/fragment/HomeFragment.java) oculta o botão correspondente.

## Build e teste no POS

```bash
sh gradlew :app:assembleDebug
```

No Windows, execute `.\gradlew.bat :app:assembleDebug` na pasta do exemplo. Para instalar em um POS conectado, use a tarefa `:app:installDebug`. Se a inicialização falhar, confira as propriedades e o dispositivo. Teste uma palma cadastrada e outra sem cadastro. Cancele uma leitura, inicie outra e confirme que só a segunda atualiza a tela.
