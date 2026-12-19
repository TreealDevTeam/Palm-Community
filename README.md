# Treeal · Palm

SDKs Android, exemplos com código-fonte e jornadas de demonstração da biometria de palma da Treeal. Para navegar pelo projeto, comece pelo [SDK e histórico de versões](sdk/README.md), pelos [exemplos de integração](#escolha-uma-integração) ou pelas [jornadas](#jornadas).

> **Atenção:** esta coleção inclui o SDK binário AAR. Antes de distribuir os arquivos ou usar em produção, confirme que sua organização tem autorização para compartilhar o SDK e obtenha credenciais de homologação com a Treeal.

## Sumário

- [Escolha uma integração](#escolha-uma-integração)
- [SDK e documentação](#sdk-e-documentação)
- [Funcionalidades dos exemplos](#funcionalidades-dos-exemplos)
- [Jornadas](#jornadas)
- [Requisitos e credenciais](#requisitos-e-credenciais)
- [Validação](#validação)
- [Fórum da comunidade](#fórum-da-comunidade)
- [Versões e licença](#versões-e-licença)

## Escolha uma integração

O exemplo Java é a referência para o uso direto do SDK. Os demais exemplos demonstram como conectar o AAR a cada tecnologia. Cada pasta tem instruções, configuração e limitações próprias.

| Integração | Guia e código |
| --- | --- |
| Java Android | [Exemplo Java](code-samples/java/) |
| Kotlin Android | [Exemplo Kotlin](code-samples/kotlin/) |
| Flutter para Android POS | [Exemplo Flutter](code-samples/flutter/) |
| React Native para Android POS | [Exemplo React Native](code-samples/react-native/) |

## SDKs e documentação

O Palm POS SDK e o Palm Mobile SDK são produtos distintos. Os AARs são bibliotecas fechadas fornecidas pela Treeal. A coleção inclui os pacotes e suas documentações.

O [índice dos SDKs](sdk/README.md) reúne os pacotes, os guias em PDF e os históricos de versão.

- [Palm POS 1.3.0, guia e erros](code-samples/smartpos/sdk/1.3.0/)
- [Histórico do Palm POS](code-samples/smartpos/sdk/CHANGELOG.md)
- [Palm Mobile SDK 1.0.0 e guia](code-samples/mobile/sdk/1.0.0/)
- [Histórico do Palm Mobile](code-samples/mobile/sdk/CHANGELOG.md)
- [Palm POS 1.1.0 e guia](sdk/1.1.0/)
- [Histórico do Palm POS desta coleção](sdk/CHANGELOG.md)
- [Histórico dos exemplos](CHANGELOG.md)

As integrações SmartPOS e Mobile têm seus próprios SDKs e versões. Consulte os [pacotes SmartPOS](code-samples/smartpos/sdk/) e os [pacotes Mobile](code-samples/mobile/sdk/).

## Funcionalidades dos exemplos

A tabela mostra o que o aplicativo ou sua integração oferece. Uma chamada existente na ponte nativa, sem ação correspondente na tela, não é apresentada como função disponível ao usuário.

| Operação | Java | Kotlin | Flutter | React Native |
| --- | --- | --- | --- | --- |
| Identificar uma palma | Sim | Sim | Sim | Sim |
| Cadastrar no terminal | Sim | Sim | Sim | Sim |
| Cadastrar por QR Code | Sim | Sim | Sim | Sim |
| Ler QR Code sem cadastrar | Método disponível, botão oculto | Configurações | Configurações | Configurações |
| Consultar informações do módulo | Sim | Configurações | Configurações | Configurações |
| Consultar versão do SDK | Sim | Configurações | Configurações | Configurações |
| Pré-cadastro móvel com câmera | — | — | — | — |
| Cancelar uma operação | Sim | Sim | Sim | Sim |

Consulte os README individuais para ver o fluxo, os dados retornados, os erros e a forma de executar cada projeto.

## Jornadas

As jornadas são aplicações de demonstração que combinam a integração Palm com um fluxo de produto. Elas não representam, por si só, uma solução pronta para produção.

| Jornada | Flutter | React Native | Android Java |
| --- | --- | --- | --- |
| Estacionamento | [Projeto](jornadas/estacionamento/) | [Projeto](jornadas/estacionamento/react-native/) | - |
| Catraca | [Projeto](jornadas/catraca/flutter/) | [Projeto](jornadas/catraca/react-native/) | - |
| Atendimento SUS | [Projeto](jornadas/sus/flutter/) | - | - |
| SmartPOS | - | - | [Jornada](jornadas/smartpos/), [SDK POS](code-samples/smartpos/sdk/) |
| Mobile | - | - | [Jornada](jornadas/mobile/), [SDK Mobile](code-samples/mobile/sdk/) |
As jornadas SmartPOS e Mobile são demos Android Java. A jornada Mobile inicia o pré-cadastro pela câmera e depende de autenticação preparada por um backend. Os SDKs binários e seus changelogs ficam em `code-samples`.

## Requisitos e credenciais

Os projetos usam o SDK Android distribuído como AAR e precisam de um terminal POS compatível para validar a leitura biométrica. Cada README informa os requisitos específicos de Android, Java, Flutter ou React Native.

Configure credenciais de homologação pelo mecanismo indicado no README da plataforma. Nunca coloque chaves reais em commits, exemplos ou APKs compartilhados. Credenciais compiladas em um aplicativo podem ser extraídas do pacote.

## Validação

Os testes automatizados de cada projeto verificam partes do aplicativo e de seus adaptadores. A leitura biométrica e os fluxos completos dependem do equipamento, das credenciais e dos serviços disponíveis. Consulte o README individual e valide as operações em um POS de homologação antes de integrar a um produto.

## Fórum da comunidade

Use o [GitHub Discussions do Palm Community](https://github.com/TreealDevTeam/Palm-Community/discussions) para compartilhar dúvidas e experiências de integração. O [guia rápido em PDF](output/pdf/manual-colaborador-palm-community.pdf) indica quais links enviar ao cliente e quando envolver a equipe Treeal.

## Versões e licença

Os pacotes POS 1.1.0, 1.2.0 e 1.3.0 e o Mobile 1.0.0 vêm dos diretórios compartilhados das demos. As datas e comparações completas de versões anteriores ainda não foram confirmadas. Consulte os changelogs de cada integração.

Este repositório não inclui um arquivo de licença. Consulte a Treeal sobre os termos de uso e redistribuição do SDK e dos exemplos antes de copiá-los ou incorporá-los a outro produto.
