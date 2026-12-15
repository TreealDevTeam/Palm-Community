# Contrato das operações de palma

Esta é a primeira etapa da refatoração registrada em REVISAO_TECNICA.md. O protocolo MethodChannel e o AAR Android 1.1.0 permanecem os mesmos.

## Entrada para as telas

Use PalmSdk.execute com PalmOperation e, quando necessário, RegistrationInput:

- identify: identificação de uma palma já cadastrada; envia readPalm ao Android.
- enrollByTerminal: cadastro com formulário; exige RegistrationInput válido antes de chamar o leitor.
- enrollByQrCode: cadastro com identidade fornecida pelo QR; não recebe dados do formulário.

O método retorna Future<PalmResult>. O callback onPhase recebe PalmPhase.palm ou PalmPhase.qr. A apresentação começa em PalmPhase.initializing. Eventos de fases desconhecidas são ignorados pelo adaptador; não provocam sucesso nem troca arbitrária de tela.

## Resultado

PalmResult contém outcome e identification. Os estados aceitos dependem da operação:

| Operação | Resultados aceitos |
| --- | --- |
| identify | identified |
| enrollByTerminal | enrolled, alreadyEnrolled |
| enrollByQrCode | enrolled, alreadyEnrolled |

A resposta precisa conter userId não vazio e, quando presente, userName deve ser String. Status ausente, desconhecido ou incompatível com a operação resulta em PalmFailure de tipo invalidResponse. A identidade anterior é descartada nesse caso.

alreadyEnrolled não representa novo cadastro. O roteador mantém o encaminhamento desse caso para identificação.

O SDK 1.1.0 não retorna nome em PalmEnrollment. Após cadastro por QR, nome vazio é um dado ausente real, não falha da tela; não reutilize nome de outro atendimento e não invente um valor. O SDK também não fornece documento/CPF nesse resultado.

## Falhas e diagnóstico

PalmFailure preserva:

- operation: operação solicitada.
- code: código original do canal, inclusive códigos desconhecidos.
- kind: categoria tipada usada para selecionar a mensagem traduzida.
- errorCode, vendorCode e httpStatusCode: inteiros opcionais enviados pelo Android.

A representação textual contém somente operação e códigos permitidos. Mensagem textual e campos arbitrários recebidos do fornecedor não são copiados para o diagnóstico. Não acrescente credenciais, conteúdo de QR, nome, telefone ou biometria aos logs.

PalmOperationController reporta a falha ao error_reporter existente. O reporter atual usa debugPrint; monitoramento e diagnóstico persistente no POS continuam pendentes. O flag enableLogs ainda não controla esse reporter e não deve ser apresentado como garantia de desativação de logs.

Erros desconhecidos são classificados como unavailable, mas o code original é preservado quando vier do canal. Falta do plugin nativo produz UNSUPPORTED_PLATFORM. A tela mantém as mensagens e as ações de recuperação já existentes.

## Compatibilidade e limites desta etapa

O método run ainda existe como transporte de baixo nível para informações do módulo, leitura isolada de QR e compatibilidade dos testes existentes. Código novo das telas biométricas deve usar execute. A interface tipada completa para consulta do módulo e QR isolado ainda não foi extraída.

A coordenação está em features/palm_operation/presentation/palm_operation_controller.dart. PalmOperationState expõe fase, operação em andamento, falha e resultado; o controller ignora callbacks após cancelamento ou dispose. A página nessa mesma feature renderiza o estado e executa a navegação. O caminho antigo core/sdk/palm_operation_page.dart contém apenas um reexport para compatibilidade.

O roteador passa PalmResult via extra às rotas de sucesso. SuccessPage exige Identification no construtor; não observa mais identificationProvider nem lastIdentification. Sem resultado, as rotas voltam ao início. lastIdentification e o provider legado ainda existem para compatibilidade, mas não são usados pelas telas de produção.

cancel e a regra de uma operação ativa permanecem no serviço existente. Esta etapa não altera timeout do leitor, configurações USB, inicialização, credenciais, assinatura ou ciclo de vida Android.

## Verificação

palm_contract_test.dart cobre dados ausentes no cadastro por QR, preservação segura dos códigos, rejeição de resultado incompatível, entrada inválida e cancelamento/concorrência com liberação para nova operação.

Os testes Flutter não comprovam leitura física. Após atualizar o APK, validar no POS identificação, cadastro por terminal, cadastro por QR, palma já cadastrada, falha, cancelamento e retomada.
