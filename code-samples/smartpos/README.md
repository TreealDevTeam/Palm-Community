# Treeal · Palm SmartPOS

Integração Android Java de referência para terminais SmartPOS com leitor de palma. Esta pasta contém a demo 10.0.0 e os pacotes binários do Palm POS SDK 1.1.0, 1.2.0 e 1.3.0. O código-fonte do SDK é fechado.

## Conteúdo

- [Jornada SmartPOS Java 10.0.0](../../jornadas/smartpos/android/README.md)
- [SDK POS 1.3.0, guia e erros](sdk/1.3.0/)
- [Histórico do SDK POS](sdk/CHANGELOG.md)
- [Pacotes anteriores](sdk/)

As versões 1.1.0 e 1.2.0 foram encontradas no diretório `old` do pacote recebido. Sua presença aqui não certifica homologação ou suporte vigente.

## Requisitos do SDK 1.3.0

- Android 8.0 (API 26) ou superior.
- SmartPOS homologado com leitor de palma.
- Internet para cadastro pelo terminal.
- `apiKey` e `apiSecret` de homologação fornecidas pela Treeal.

Para operar o leitor, configure `Module USB Host` e mantenha a depuração USB desligada. A documentação explica como alternar o modo de desenvolvimento.

## Integração e licença

Consulte o [guia completo](sdk/1.3.0/treeal-palm-pos-sdk-1.3.0-documentation.md) e a [lista de erros](sdk/1.3.0/treeal-palm-pos-sdk-1.3.0-error-list.csv). O AAR é fechado e distribuído sem código-fonte. Este repositório não contém uma licença de redistribuição. Confirme os termos vigentes com a Treeal.
