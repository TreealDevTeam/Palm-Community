# Integração do leitor de palma

## Estado da integração

O app usa `treeal-palm-pos-sdk-1.1.0.aar`, incluído em `android/app/libs/`. Esta versão contém as classes Tencent e as bibliotecas nativas ARM de 32 e 64 bits. O Android exige versão 8.0/API 26 ou superior. O manifesto inclui acesso à internet.

A documentação e o catálogo de erros fornecidos estão em `docs/sdk/`. O PDF, o APK de demonstração e o ZIP com o código de exemplo estão em `docs/sdk/downloads/`. O APK é uma demonstração instalável, não um projeto com código-fonte. O ZIP contém código-fonte Java do aplicativo de exemplo; o manual também apresenta trechos de integração.

O canal `id.treeal.palm/sdk` conecta o Flutter à interface simplificada TreealPalmSdk:

- Inicialização sob demanda, quando uma operação é solicitada com credenciais.
- Identificação com `readPalm`, usando o identificador e o nome reais. O SDK não fornece CPF; campos ausentes mostram Indisponível.
- Cadastro pelo terminal: formulário → confirmação → captura real da palma → resultado. O manual exige dados antes da captura. A tela de loading aparece enquanto o SDK inicia; `onWaitingForPalm` abre a instrução de captura.
- Cadastro por QR: captura da palma → `onWaitingForQrCode` → instrução para apresentar o QR ao módulo → resultado. É uma única operação nativa, mantida durante a mudança de instrução.
- Palmas já cadastradas seguem para identificação, sem afirmar que houve novo cadastro.
- Leitura isolada de QR disponível no serviço por `readQrCode`; o cadastro usa `enrollByQrCode`.
- Cancelamento ao sair da operação e fechamento do SDK ao aplicativo ir para segundo plano ou ao destruir o engine. Callbacks de uma sessão encerrada são ignorados.
- Apenas uma operação ativa. Erros têm mensagens em português e inglês e permitem nova tentativa quando aplicável.
- Consulta de série, versão do aplicativo do módulo, ROM e SDK na tela de informações do sistema quando há credenciais. Sem elas, esses dados permanecem indisponíveis. O diagnóstico de presença das bibliotecas continua independente das credenciais.

A apresentação usa PalmOperationController e passa PalmResult diretamente à tela de sucesso; consulte docs/PALM_CONTRACT.md. No cadastro por QR, PalmEnrollment retorna somente userId: o nome não é fornecido nesse callback. CPF também não é fornecido.

Os temporizadores de sucesso e a identidade fictícia foram removidos. Tempos de animação, formulário e conclusão das telas permanecem.

## Credenciais de homologação

Builds comuns não contêm credenciais e exibem “O leitor de palma ainda não foi configurado” ao tentar uma operação. Não há inicialização do leitor nesse estado.

As credenciais já foram usadas na homologação local; não são distribuídas com o código-fonte. Cada integrador deve obter sua configuração autorizada. Crie localmente `treeal-credentials.dev.json` na raiz, que está ignorado pelo Git:

```json
{
  "TREEAL_API_KEY": "<apiKey fornecida pela Treeal>",
  "TREEAL_API_SECRET": "<apiSecret fornecido pela Treeal>"
}
```

Execute:

```sh
flutter run -t lib/main_dev.dart --dart-define-from-file=treeal-credentials.dev.json
```

Ou gere o APK:

```sh
flutter build apk --debug -t lib/main_dev.dart --dart-define-from-file=treeal-credentials.dev.json
```

Trocar credenciais requer recompilar. O mecanismo é de configuração local de build: valores compilados em um aplicativo podem ser extraídos. Antes da distribuição de produção, definir com a Treeal o provisionamento apropriado das credenciais por terminal. Não adicionar credenciais ao Git nem a logs. Mensagens textuais do fornecedor não são repassadas à interface; os códigos numéricos de leitor/API e status HTTP permanecem nos detalhes da falha do canal.

## Validação no POS

A compilação e os testes automatizados verificam o empacotamento Android, o contrato Flutter/canal e a navegação com callbacks controlados. Não comprovam funcionamento físico do leitor ou autenticação na API.

Com as credenciais e o terminal homologado, testar identificação, palma não cadastrada, cadastro por terminal, cadastro por QR, palma já cadastrada, captura ruim, falha de rede, timeout, cancelamento, segundo plano, retomada e informações do módulo.

O manual exige para leitura:

- `Debugging - USB Mode Switch: Module USB Host`
- `Debugging - USB debugging: OFF`

Para instalação e diagnóstico por ADB, usar temporariamente `AP USB` e `USB debugging: ON`; depois restaurar a configuração de leitura. O emulador não substitui o POS e o AAR só contém bibliotecas nativas ARM.

O QR de identidade deve ser gerado pelo portal `demo.treeal.id` ou pela API Treeal, conforme o manual. Gerar esse QR não faz parte do fluxo deste terminal.

## Registro da validação

Após as refatorações, o usuário relatou funcionamento no POS em 17/11/2026, sem detalhar todos os cenários. A matriz em [docs/VALIDACAO_POS.md](docs/VALIDACAO_POS.md) separa esse relato da homologação formal. Em 18/11/2026 começou a migração de imports Material; essa nova alteração visual exige validação física própria.

## Diagnóstico inicial

- Sem dispositivo em flutter devices: conferir AP USB, depuração, autorização e cabo de dados antes de instalar.
- POS desaparece após desligar depuração: esperado; abrir o app já instalado pelo ícone.
- NOT_CONFIGURED: verificar defines no build; a simples presença do JSON não configura o app.
- Leitor indisponível: mensagem genérica; não inferir automaticamente erro de credencial ou hardware. Registrar os códigos retornados quando disponíveis.
- QR não lido: usar QR de identidade Treeal e apresentá-lo ao módulo de palma. QR de ativação do POS é outro fluxo do fornecedor. Comparar com o demo no mesmo equipamento e configuração.
- Erro 306 durante cadastro: registrar operação, códigos e versão do módulo; esse retorno não deve ser convertido em sucesso no Flutter.

Não registrar credenciais ou conteúdo de QR ao pedir suporte.
