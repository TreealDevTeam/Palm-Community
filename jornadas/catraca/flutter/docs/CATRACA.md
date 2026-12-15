# Treeal Catraca — demonstração

Projeto independente: treeal.mobile.palm.catraca.sdk.flutter.
A cópia inclui o código atual da base, inclusive as refatorações ainda não commitadas. O aplicativo original permanece na sua pasta.

## Identidade

- Android applicationId: com.treeal.palm_catraca_sdk.
- Nome no POS: Treeal Catraca. Os dois aplicativos podem ser instalados juntos.
- Pacote Dart e namespace Kotlin preservados internamente: palm_treeal_sdk / com.treeal.palm_treeal_sdk. Não representam o identificador de instalação.
- Nenhuma credencial local foi copiada.
- Histórico Git independente da base. Repositório: [TreealDevTeam/treeal.mobile.palm.catraca.sdk.flutter](https://github.com/TreealDevTeam/treeal.mobile.palm.catraca.sdk.flutter), branch main.
- O suporte do leitor continua restrito ao POS Android homologado.

## Executar usando as credenciais existentes

No terminal:

```sh
cd /home/rubens-barriquelo/Documents/work_project/treeal.mobile.palm.catraca.sdk.flutter
flutter devices
flutter run -d ID_DO_POS -t lib/main_dev.dart --dart-define-from-file=../treeal.mobile.palm.sdk.flutter/treeal-credentials.dev.json
```

Substitua ID_DO_POS pelo identificador listado. O comando usa o arquivo privado do projeto anterior sem duplicá-lo.
Como alternativa, crie seu arquivo local ignorado conforme o README.

Instale com AP USB e depuração USB ativada e autorizada. Após a instalação, pressione q no terminal; para leitura, configure Module USB Host / USB debugging OFF conforme o manual do POS e abra o ícone Treeal Catraca. Não desligue a depuração antes de instalar.

## Fluxo

1. A entrada inicia PalmOperation.identify automaticamente.
2. Somente PalmResult validado com outcome identified permite a tela de acesso liberado.
3. Por decisão de produto para demonstração, identificação equivale a permissão. Não existe consulta de autorização adicional nem abertura física de relé/catraca.
4. NOT_ENROLLED mostra acesso não permitido. Fechar volta à entrada e inicia nova leitura.
5. Falhas técnicas (timeout, conexão, credenciais, qualidade) mostram a causa e tentativa quando aplicável; não representam uma recusa de autorização.
6. Acesso liberado permanece por cinco segundos, depois retorna à leitura. O temporizador somente encerra a apresentação; nunca cria sucesso biométrico.
7. Novo registro cancela e aguarda a operação corrente antes de abrir as opções Dispositivo / QR Code.
8. Cadastro e resultados de cadastro permanecem como na base; terminar retorna à leitura inicial.
9. Configurações também encerram a leitura antes de consultar o módulo.

## Código

- lib/features/access/presentation/access_scan_page.dart: entrada visual.
- lib/features/access/presentation/access_result_page.dart: resultados e retorno.
- lib/features/palm_operation/presentation/palm_operation_page.dart: operação, cancelamento e erros.
- lib/app/router/app_router.dart: política de demonstração e destinos.
- lib/l10n/app_pt.arb e app_en.arb: textos novos.

## Imagens

As telas PNG fornecidas foram preservadas em assets/images/turnstile_*_reference.png.
O widget recorta apenas a ilustração da catraca dessas referências; textos e botões são componentes reais traduzidos.
O recorte pressupõe as mesmas posições da referência e proporção de tela 1:2. Substituir futuramente por ilustrações isoladas PNG/SVG elimina essa dependência do tamanho da exportação.

## Validar no POS

- Instalar junto ao aplicativo original e conferir os dois ícones.
- Abrir Treeal Catraca com credenciais e verificar leitura sem tocar em botão.
- Palma cadastrada: Entre..., retorno automático em cinco segundos.
- Palma desconhecida: Acesso não permitido, Fechar, nova leitura.
- Novo registro durante leitura: nenhuma operação simultânea; testar Dispositivo e QR.
- Cancelar cadastro, concluir cadastro e voltar das configurações: nova leitura.
- Leitor desconectado e timeout: erro técnico com recuperação, sem simular acesso.
- Conferir enquadramento, imagens e textos em português e inglês.

Validação física deste novo projeto ainda precisa ser feita. Testes Flutter usam SDK falso.
O APK de verificação local foi compilado sem credenciais; para leitura real, execute o comando de instalação acima.
Os avisos de suporte futuro a AGP/Kotlin são herdados da base; a atualização da toolchain é um trabalho separado.

## Verificação local — 18/11/2026

- flutter analyze: sem problemas.
- flutter test: 66 testes aprovados, incluindo leitura automática, permissão/recusa, recuperação de timeout, imagens decodificadas e espera pelo cancelamento antes do cadastro.
- dart format --output=none --set-exit-if-changed lib test: 75 arquivos, nenhuma alteração necessária.
- flutter build apk --debug -t lib/main_dev.dart: APK gerado sem credenciais em build/app/outputs/flutter-apk/app-debug.apk.
