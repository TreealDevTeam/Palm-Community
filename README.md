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

## Cobertura dos exemplos Android

Esta matriz descreve o código dos exemplos com o SDK 1.1.0. “Ponte” indica uma chamada nativa disponível ao aplicativo. A validação de ponta a ponta depende de um POS compatível.

| Operação | Java | Kotlin | Flutter | React Native |
| --- | --- | --- | --- | --- |
| Identificar palma | Sim | Sim | Sim | Sim |
| Cadastrar no terminal | Sim | Sim | Sim | Sim |
| Cadastrar por QR | Sim | Sim | Sim | Sim |
| Ler QR avulso | Método com botão oculto | Configurações | Configurações | Configurações |
| Consultar módulo e versão | Sim | Configurações | Configurações | Configurações |
| Cancelar | Interrompe a operação | Interrompe e fecha | Interrompe e fecha | Interrompe e fecha |

Para integrar uma função, abra o README da plataforma na lista acima. Veja também o [histórico dos aplicativos](CHANGELOG.md). As jornadas usam apenas as operações necessárias ao fluxo de cada aplicação.

## Jornadas

Os projetos React Native usam a assinatura de depuração padrão do ambiente para homologação. Os pacotes de fontes não incluem chaves de assinatura.

As cinco implementações abaixo solicitam ao SDK a interrupção da operação pendente antes de fechar o leitor. A leitura avulsa de QR dos exemplos é independente dos fluxos de cadastro.

| Aplicação | Flutter | React Native |
| --- | --- | --- |
| Estacionamento | [Projeto](jornadas/estacionamento/) | [Projeto](jornadas/estacionamento/react-native/) |
| Catraca | [Projeto](jornadas/catraca/flutter/) | [Projeto](jornadas/catraca/react-native/) |
| SUS | [Projeto](jornadas/sus/flutter/) | — |

Para incluir outra jornada, crie uma pasta em jornadas com os fontes, os pré-requisitos, os passos de execução e um roteiro de teste com dados fictícios.
