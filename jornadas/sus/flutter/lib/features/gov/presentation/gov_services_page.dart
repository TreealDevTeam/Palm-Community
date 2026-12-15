import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/widgets/gov_scaffold.dart';
import 'package:palm_treeal_sdk/features/gov/presentation/gov_service_menu.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';
import 'package:palm_treeal_sdk/features/palm_operation/presentation/palm_operation_page.dart';
import 'package:palm_treeal_sdk/features/success/domain/identification.dart';

enum _Medicine {
  rivotril('Rivotril (clonazepam)', 'Já retirado há 10 dias às 14:40', alreadyWithdrawn: true),
  escitalopram('Escitalopram (Lexapro)', 'Disponível para este mês: cartela com 6 comprimidos'),
  fexofenadina('Fexofenadina (Allegra)', 'Já retirado há 10 dias às 14:45', alreadyWithdrawn: true),
  teriparatida('Teriparatida', 'Disponível para este mês: cartela com 20 comprimidos');

  const _Medicine(this.name, this.description, {this.alreadyWithdrawn = false});

  final String name;
  final String description;
  final bool alreadyWithdrawn;
}

final _withdrawalsProvider =
    NotifierProvider<_Withdrawals, Map<String, Set<_Medicine>>>(_Withdrawals.new);

class _Withdrawals extends Notifier<Map<String, Set<_Medicine>>> {
  @override
  Map<String, Set<_Medicine>> build() => const {};

  void record(String userId, Set<_Medicine> selection) {
    state = {...state, userId: {...?state[userId], ...selection}};
  }
}

enum _View { services, appointment, appointmentConfirmed, medications, exams, examConfirmed }

class GovServicesPage extends ConsumerStatefulWidget {
  const GovServicesPage({required this.identification, super.key});

  final Identification identification;

  @override
  ConsumerState<GovServicesPage> createState() => _GovServicesPageState();
}

class _GovServicesPageState extends ConsumerState<GovServicesPage> {
  _View _view = _View.services;
  final _selected = <_Medicine>{};
  bool _authenticating = false;
  String? _specialty;

  String get _name {
    final name = widget.identification.name.trim();
    return name.isEmpty ? 'Pessoa identificada' : name;
  }

  void _show(_View view) => setState(() {
    _view = view;
    _selected.clear();
  });

  Future<bool> _confirmPalm() async {
    if (_authenticating) return false;
    setState(() => _authenticating = true);
    final result = await Navigator.of(context).push<PalmResult>(
      MaterialPageRoute<PalmResult>(
        builder: (scanContext) => PalmOperationPage(
          operation: PalmOperation.identify,
          onCompleted: (result) => Navigator.of(scanContext).pop(result),
          onCancel: () => Navigator.of(scanContext).pop(),
        ),
      ),
    );
    if (!mounted) return false;
    setState(() => _authenticating = false);
    if (result == null) return false;
    if (result.identification.id == widget.identification.id) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Use a mesma palma que iniciou o atendimento.')),
    );
    return false;
  }

  Future<void> _withdraw() async {
    final selection = Set<_Medicine>.of(_selected);
    if (selection.isEmpty || !await _confirmPalm() || !mounted) return;
    ref.read(_withdrawalsProvider.notifier).record(widget.identification.id, selection);
    setState(_selected.clear);
  }

  Future<void> _schedule(String specialty) async {
    if (!await _confirmPalm() || !mounted) return;
    _specialty = specialty;
    _show(_View.examConfirmed);
  }

  Widget _action(String label, VoidCallback? onPressed) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: FilledButton(
      onPressed: _authenticating ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );

  List<Widget> _medications(Set<_Medicine> withdrawn) => [
    const Text('Aqui está a lista dos medicamentos que você pode retirar.'),
    for (final medicine in _Medicine.values)
      if (medicine.alreadyWithdrawn || withdrawn.contains(medicine))
        ListTile(
          leading: const Icon(Icons.check_circle_outline),
          title: Text(medicine.name),
          subtitle: Text(medicine.alreadyWithdrawn ? medicine.description : 'Já retirado'),
        )
      else
        CheckboxListTile(
          title: Text(medicine.name),
          subtitle: Text(medicine.description),
          value: _selected.contains(medicine),
          onChanged: _authenticating ? null : (checked) => setState(() {
            if (checked == true) {
              _selected.add(medicine);
            } else {
              _selected.remove(medicine);
            }
          }),
        ),
    _action('OK', _selected.isEmpty ? null : _withdraw),
  ];

  @override
  Widget build(BuildContext context) {
    final withdrawn = ref.watch(_withdrawalsProvider)[widget.identification.id] ?? const <_Medicine>{};
    final (title, children) = switch (_view) {
      _View.services => ('Serviços do SUS', <Widget>[
        GovServiceMenu(
          name: _name,
          onAppointment: () => _show(_View.appointment),
          onMedications: () => _show(_View.medications),
          onExams: () => _show(_View.exams),
        ),
      ]),
      _View.appointment => ('Consulta Médica – Entrada', <Widget>[
        Text('$_name: sua consulta é hoje com Dr. Alberto às 18:00. Você confirma?'),
        _action('Sim', () => _show(_View.appointmentConfirmed)),
        _action('Não', () => _show(_View.services)),
      ]),
      _View.appointmentConfirmed => ('Consulta confirmada', <Widget>[
        const Text('Consulta com Dr. Alberto hoje às 18:00 confirmada. Fique atento à chamada de seu nome.'),
        _action('Voltar aos serviços', () => _show(_View.services)),
      ]),
      _View.medications => ('Retirada de Medicamentos', _medications(withdrawn)),
      _View.exams => ('Agendamento de Exames', <Widget>[
        _action('Clínico Geral', () => _schedule('Clínico Geral')),
        _action('Gastro', () => _schedule('Gastro')),
      ]),
      _View.examConfirmed => ('Agendamento confirmado', <Widget>[
        Text(_specialty ?? ''),
        const Text('Sua consulta está agendada para quarta-feira, dia 28 de janeiro.'),
        _action('Voltar aos serviços', () => _show(_View.services)),
      ]),
    };
    return PopScope(
      canPop: _view == _View.services,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_authenticating) _show(_View.services);
      },
      child: GovScaffold(
        leading: BackButton(
          color: AppColors.primary,
          onPressed: () {
            if (_view == _View.services) {
              Navigator.of(context).maybePop();
            } else if (!_authenticating) {
              _show(_View.services);
            }
          },
        ),
        body: ListView(
          key: ValueKey(_view),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          children: [
            if (_view == _View.services)
              ...children
            else ...[
              GovBluePanel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Sistema Único de Saúde · SUS',
                      style: TextStyle(color: Color(0xFFD4E5FF), fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_name, style: Theme.of(context).textTheme.titleMedium),
                    if (widget.identification.document.isNotEmpty)
                      Text(widget.identification.document),
                    const SizedBox(height: 12),
                    ...children,
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Demonstração · Dados de atendimento simulados',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textDark, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
