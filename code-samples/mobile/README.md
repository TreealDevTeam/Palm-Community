# Treeal · Palm Mobile

Integração Android baseada no Treeal Palm Mobile SDK 1.0.0. É independente do Palm POS SDK: usa a câmera do telefone para o pré-cadastro biométrico e conversa com um endpoint Mobile.

## Conteúdo

- [Jornada Mobile Java 3.0.0](../../jornadas/mobile/android/README.md)
- [SDK Mobile 1.0.0 e documentação](sdk/1.0.0/)
- [Histórico do SDK Mobile](sdk/CHANGELOG.md)

O SDK é um AAR binário fechado fornecido pela Treeal. O repositório não contém seu código-fonte.

## Requisitos

- Android 8.0 (API 26) ou superior, compileSdk 35 e Java 17.
- Permissão de câmera durante a captura e acesso à rede.
- `APP_NAME` cadastrado previamente com a Treeal.
- Backend da aplicação para autenticar o usuário e preparar os parâmetros assinados de curta duração.

O app deve solicitar a permissão da câmera em tempo de execução. A assinatura e o pacote precisam estar habilitados para o ambiente Mobile utilizado.

## Segurança da integração

O backend deve obter as credenciais Basic Authentication e solicitar a preparação do payload. A documentação informa que o SDK recebe os parâmetros preparados para iniciar o pré-cadastro. Não inclua credenciais de servidor no aplicativo nem gere a assinatura no aparelho.

Consulte o [guia Mobile](sdk/1.0.0/treeal-palm-mobile-sdk-1.0.0-documentation.md) e valide a integração em um ambiente autorizado.
