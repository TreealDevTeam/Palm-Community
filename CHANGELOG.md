# Treeal Palm · Histórico dos aplicativos

## Alterações ainda sem versão

- [Demo SmartPOS 10.0.0 e SDK POS 1.3.0](code-samples/smartpos/) e [demo Palm Mobile 3.0.0 e SDK Mobile 1.0.0](code-samples/mobile/) adicionados como integrações Android independentes. Os SDKs são binários fechados fornecidos pela Treeal. Builds e credenciais foram excluídos dos fontes.

- Catraca e Estacionamento em React Native — removida a dependência de uma chave de depuração dentro do projeto. O Gradle usa a configuração padrão do ambiente.

- Catraca, Estacionamento e SUS — as pontes Android passam a solicitar o cancelamento explícito antes de fechar o leitor quando há uma operação pendente.

- [Flutter](code-samples/flutter/README.md) e [React Native](code-samples/react-native/README.md) — Configurações permite ler o conteúdo de um QR Code sem cadastrar uma palma. No React Native, a tela de informações passa a consultar o módulo e a versão do SDK.
- Kotlin, Flutter e React Native — nos exemplos, o cancelamento de uma captura ativa solicita a interrupção ao SDK antes de fechar a instância. Cada exemplo mantém sua proteção contra retornos atrasados.

- [Exemplo Kotlin](code-samples/kotlin/README.md) — Configurações oferece leitura avulsa de QR Code e consulta número de série, versão do aplicativo do módulo, ROM e versão do SDK. O cadastro por QR continua em Novo registro.

- [Exemplo React Native](code-samples/react-native/README.md) — uma resposta tardia de palma sem cadastro de uma leitura cancelada deixou de encerrar a leitura seguinte. Eventos de progresso antigos também são descartados.
- [Estacionamento React Native](jornadas/estacionamento/react-native/README.md) — o cadastro ignora eventos de palma e QR de operações anteriores. O vínculo entre usuário e placa permanece inalterado.

Essas correções mantêm o SDK 1.1.0. Consulte o [histórico do SDK](sdk/CHANGELOG.md) para mudanças no AAR.
