# Treeal · Palm Estacionamento

![Flutter](https://img.shields.io/badge/Flutter-Android-02569B)
![Dart](https://img.shields.io/badge/Dart-frontend-0175C2)

App Flutter para a demonstração de acesso ao estacionamento pela palma. As telas seguem o [protótipo original](index.html), com identificação e cadastro biométricos pelo SDK PALM do POS.

## Sumário

- [Execução no Android](#execução-no-android)
- [Fluxo da PoC](#fluxo-da-poc)
- [Validação](#validação)
- [Licença](#licença)

## Execução no Android

Use um Flutter SDK com Dart compatível com o `pubspec.yaml`, o SDK do Android e um dispositivo ou emulador Android disponível. Na raiz do repositório, execute:

```powershell
flutter pub get
flutter run
```

Para gerar um APK com o leitor configurado, use um arquivo local autorizado com as chaves `TREEAL_API_KEY` e `TREEAL_API_SECRET`.

```powershell
flutter build apk --debug --dart-define-from-file=CAMINHO_DO_ARQUIVO_JSON
```

O arquivo é gerado em `build/app/outputs/flutter-apk/app-debug.apk`. Para instalar via ADB, configure o POS em **AP USB** com depuração USB ativada. Para usar o leitor, mude para **Module USB Host**, desligue a depuração USB e abra o aplicativo no POS com acesso à rede.

## Fluxo da PoC

1. Toque em **Ler palma** e aproxime a mão do leitor do POS.
2. Se o SDK informar que a palma ainda não está vinculada, preencha nome e placa e apresente a mão novamente para concluir o cadastro biométrico. Para a demonstração, o campo de placa aceita texto livre e guarda o valor como foi digitado.
3. Na tela **Palma identificada**, confira o nome e a placa e toque em **Confirmar acesso**. A tela é somente de consulta e informa quando ainda não há placa vinculada.
4. Na tela **Acesso liberado**, toque em **Nova identificação** para reiniciar a demonstração.

O app armazena nome e placa no POS por ID PALM. A liberação de acesso é representada pela confirmação na tela.

O app mostra em milissegundos os tempos da leitura, do cadastro e da confirmação. A medição do cadastro começa ao enviar o formulário e inclui a captura biométrica quando necessária.

## Integração com o leitor

O [PalmReader](lib/palm_reader.dart) usa o canal Android `id.treeal.palm/sdk`. O fluxo deste aplicativo Flutter oferece identificação e cadastro pelo terminal. Um resultado nulo indica que a palma ainda não tem cadastro. Outras falhas do canal chegam como `PlatformException`.

```dart
import 'palm_reader.dart';

Future<bool> temCadastro(PalmReader leitor) async {
  final pessoa = await leitor.identify();
  return pessoa != null;
}
```

Use `await leitor.cancel()` ao abandonar a captura. Depois de cancelar, inicie uma nova leitura e confira se a placa exibida pertence à identificação atual.

## Validação

Ao cancelar uma operação ativa, a ponte Android invalida os retornos pendentes, solicita `cancelCurrentOperation()` e fecha a instância. No POS, interrompa a leitura e reinicie o fluxo. Confirme que a identificação anterior não interfere na nova tentativa.

```powershell
flutter analyze
flutter test
```

No POS, teste uma palma já cadastrada e uma palma nova. Depois de cadastrar a nova palma, volte ao início e repita a leitura para verificar a recuperação do nome e da placa.

## Licença

O projeto ainda não possui um arquivo de licença.
