# Treeal Palm

Prévia interna para revisão. Os fontes vêm dos pacotes de distribuição locais e do exemplo Java incluído na documentação. Confirme a versão homologada, a autorização de distribuição e as configurações de cada projeto antes da publicação.

## SDK

Consulte o [guia Android](sdk/1.1.0/treeal-palm-pos-sdk-1.1.0-documentation.md), o [PDF](sdk/1.1.0/treeal-palm-pos-sdk-1.1.0-documentation.pdf), a [lista de erros](sdk/1.1.0/treeal-palm-pos-sdk-1.1.0-error-list.csv) e o [histórico](sdk/CHANGELOG.md). O [AAR 1.1.0](sdk/1.1.0/treeal-palm-pos-sdk-1.1.0.aar) também acompanha cada projeto para permitir compilação independente.

## Exemplos de integração

O [exemplo Java](code-samples/java/) é a referência para a integração com o SDK. Implemente e valide as mudanças primeiro em Java. Depois, reproduza o comportamento em Kotlin, Flutter, React Native e nas jornadas afetadas, seguindo os padrões de cada plataforma. Cada projeto deve continuar funcionando de forma independente.

Abra o projeto da sua plataforma e consulte o README correspondente. Configure credenciais de teste localmente e valide a leitura em um terminal compatível.

- [Java](code-samples/java/) — demonstração Android 8.0.0 fornecida com o SDK. Nesta cópia, o Gradle usa a assinatura padrão de depuração. A assinatura de distribuição fica a cargo do integrador.
- [Kotlin](code-samples/kotlin/) — integração nativa Android.
- [Flutter](code-samples/flutter/) e [React Native](code-samples/react-native/) — integração com o SDK Android.

## Jornadas

| Aplicação | Flutter | React Native |
| --- | --- | --- |
| Estacionamento | [Projeto](jornadas/estacionamento/) | [Projeto](jornadas/estacionamento/react-native/) |
| Catraca | [Projeto](jornadas/catraca/flutter/) | [Projeto](jornadas/catraca/react-native/) |
| SUS | [Projeto](jornadas/sus/flutter/) | — |

Para incluir outra jornada, crie uma pasta em jornadas com os fontes, os pré-requisitos, os passos de execução e um roteiro de teste com dados fictícios.
