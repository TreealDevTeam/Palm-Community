# Validação física no POS

Em 17/11/2026, após as duas etapas de refatoração, o usuário relatou funcionamento no POS. Não houve discriminação de todos os cenários, firmware ou evidências; os itens abaixo continuam sem aprovação individual registrada. Não preencher retrospectivamente como se fossem testes acompanhados.

Para cada execução, registre:

- Data, responsável e commit/versão do APK.
- Modelo, Android, serial interno de referência e versões do módulo/ROM/SDK.
- Ambiente de homologação e identificação da configuração de credenciais, sem valores secretos.
- Resultado esperado, observado e evidência sem dados pessoais ou conteúdo de QR.

| Cenário | Resultado esperado | Situação |
| --- | --- | --- |
| Iniciar sem credenciais | Mensagem de configuração ausente; sem sucesso fictício | Pendente de registro físico |
| Identificar palma cadastrada | Identidade daquela operação | Pendente de registro físico |
| Identificar palma nova | Erro de palma não cadastrada | Pendente de registro físico |
| Cadastro Device com palma nova | Cadastro confirmado pelo callback do SDK | Pendente de registro físico |
| Cadastro com palma já cadastrada | Identificação, sem alegar novo cadastro | Pendente de registro físico |
| Cadastro QR | Captura, espera por QR Treeal e conclusão real | Pendente de registro físico |
| Resultado QR sem nome | ID real; nome indisponível, sem nome anterior | Pendente de registro físico |
| Captura ruim / timeout | Mensagem e ação de recuperação previstas | Pendente de registro físico |
| Falha de rede/API | Falha tipada e recuperação, sem sucesso | Pendente de registro físico |
| Cancelar durante inicialização/palma/QR | Operação interrompida; novo fluxo possível | Pendente de registro físico |
| Sair e retornar ao app durante operação | Cancelamento previsível; sem callback antigo navegando | Pendente de registro físico |
| Informações do sistema e retomada | Dados ou falha identificável; verificar recuperação | Pendente de registro físico |
| Formulário com teclado aberto | Campos e confirmação acessíveis | Pendente de registro físico |
| Idiomas pt/en e texto ampliado | Interface utilizável | Pendente de registro físico |
| Erro de cadastro NOT_ENROLLED | Tela de erro; conclusão manual ou após 5 s | Pendente de registro físico |

Para instalação, usar AP USB e depuração ativada. Para leitura, seguir o manual: Module USB Host e depuração desligada. Após instalar, abrir pelo ícone no POS. O cabo não é necessário para operação autônoma.

O QR de ativação do equipamento, citado no procedimento do fornecedor para 04 Demo App, não é o QR de identidade usado no cadastro por QR. Se necessário, confirmar o provisionamento com o fornecedor antes de diagnosticar falha de cadastro.

Quando a depuração por USB estiver desligada, ADB não fica disponível por esse canal. O reporter atual não persiste diagnóstico: registrar a mensagem/código disponível e não inventar uma causa a partir do texto genérico. Testes de rede podem executar operações reais; use ambiente e identidades de homologação autorizados.
