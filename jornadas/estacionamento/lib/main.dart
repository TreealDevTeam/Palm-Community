import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'palm_reader.dart';
import 'vehicle_plate_repository.dart';

const _forest = Color(0xff10251d);
const _lime = Color(0xfff8df22);
const _paper = Color(0xfff3f5f1);
const _ink = Color(0xff15261f);
const _muted = Color(0xff52645b);
const _line = Color(0xffdbe3db);
const _selected = Color(0xffe8f1e9);
const _venue = 'Centro de Inovação da Microsoft';

void main() => runApp(const ParkingApp());

class ParkingApp extends StatelessWidget {
  const ParkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Treeal Palm · Estacionamento',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _forest),
        scaffoldBackgroundColor: _paper,
        fontFamily: 'Clash',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xffaebdb3)),
          ),
          prefixIconColor: _muted,
          labelStyle: const TextStyle(
            color: _muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      home: const _ParkingScreen(),
    );
  }
}

enum _Step { identify, registration, review, granted }

typedef _Driver = ({String name, String? plate});

class _ParkingScreen extends StatefulWidget {
  const _ParkingScreen();

  @override
  State<_ParkingScreen> createState() => _ParkingScreenState();
}

class _ParkingScreenState extends State<_ParkingScreen>
    with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _plate = TextEditingController();
  final _scroll = ScrollController();
  final _reader = const PalmReader();
  final _repository = const PosVehiclePlateRepository();
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  _Step _step = _Step.identify;
  bool _busy = false;
  bool _readingPalm = false;
  PalmIdentity? _identity;
  String? _error;
  _Driver? _driver;
  Duration? _scanTime;
  Duration? _registrationTime;
  Duration? _confirmationTime;

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    _scroll.dispose();
    _sweep.dispose();
    super.dispose();
  }

  void _show(_Step step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _scan() async {
    if (_busy) return;
    final timer = Stopwatch()..start();
    _startOperation(readingPalm: true);
    try {
      final identity = await _reader.identify();
      if (!mounted) return;
      _scanTime = timer.elapsed;
      _identity = identity;
      _endCapture();
      if (identity != null) {
        await _showRecognized(identity);
      } else {
        _show(_Step.registration);
      }
    } on PlatformException catch (error) {
      if (mounted && error.code != 'CANCELLED') _error = _operationError(error);
    } on MissingPluginException {
      if (mounted) {
        _error = 'O leitor de palma está indisponível neste dispositivo.';
      }
    } finally {
      _finishOperation();
    }
  }

  Future<void> _register() async {
    if (_busy || !_form.currentState!.validate()) return;
    final timer = Stopwatch()..start();
    final name = _name.text.trim();
    final plate = _plate.text;
    FocusScope.of(context).unfocus();
    _startOperation(readingPalm: _identity == null);
    try {
      final identity = _identity ?? await _reader.enroll(name);
      if (!mounted) return;
      _identity = identity;
      _endCapture();
      if (identity.alreadyEnrolled) {
        await _showRecognized(identity);
        return;
      }
      await _repository.saveProfile(identity.id, name, plate);
      if (!mounted) return;
      _driver = (name: name, plate: plate);
      _registrationTime = timer.elapsed;
      _show(_Step.review);
    } on PlatformException catch (error) {
      if (mounted && error.code != 'CANCELLED') _error = _operationError(error);
    } on MissingPluginException {
      if (mounted) _error = 'O cadastro está indisponível neste dispositivo.';
    } finally {
      _finishOperation();
    }
  }

  Future<void> _showRecognized(PalmIdentity identity) async {
    final profile = await _repository.findProfile(identity.id);
    if (!mounted) return;
    final savedName = profile?.name.trim() ?? '';
    final name = savedName.isEmpty ? identity.name : savedName;
    _driver = (
      name: name.isEmpty ? 'Nome indisponível' : name,
      plate: profile?.plate,
    );
    _show(_Step.review);
  }

  void _startOperation({required bool readingPalm}) {
    setState(() {
      _busy = true;
      _readingPalm = readingPalm;
      _error = null;
    });
    if (readingPalm && !MediaQuery.disableAnimationsOf(context)) {
      _sweep.repeat(reverse: true);
    }
  }

  void _endCapture() {
    _sweep.reset();
    setState(() => _readingPalm = false);
  }

  void _finishOperation() {
    if (!mounted) return;
    _sweep.reset();
    setState(() {
      _busy = false;
      _readingPalm = false;
    });
  }

  Future<void> _cancelCapture() async {
    try {
      await _reader.cancel();
    } on PlatformException catch (error) {
      if (mounted && _readingPalm) {
        setState(() => _error = _operationError(error));
      }
    }
  }

  void _confirm() {
    final timer = Stopwatch()..start();
    _show(_Step.granted);
    _confirmationTime = timer.elapsed;
  }

  Future<void> _showDiagnostics() async {
    if (_busy) return;
    final moduleInfo = _reader.getModuleInfo();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Diagnóstico do leitor'),
        content: FutureBuilder<Map<String, Object?>>(
          future: moduleInfo,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              final details = error is PlatformException &&
                      error.details is Map
                  ? error.details as Map
                  : const <Object?, Object?>{};
              return _diagnosticDetails([
                (
                  'Credenciais',
                  _reader.isConfigured ? 'Configuradas' : 'Ausentes',
                ),
                (
                  'Resultado',
                  error is PlatformException
                      ? error.code
                      : error.runtimeType.toString(),
                ),
                if (details['errorCode'] != null)
                  ('Código SDK', '${details['errorCode']}'),
                if (details['vendorCode'] != null)
                  ('Código do módulo', '${details['vendorCode']}'),
                if (details['httpStatusCode'] != null)
                  ('HTTP', '${details['httpStatusCode']}'),
                if (details['nativeError'] != null)
                  ('Erro Android', '${details['nativeError']}'),
              ]);
            }
            final info = snapshot.data!;
            return _diagnosticDetails([
              (
                'Credenciais',
                _reader.isConfigured ? 'Configuradas' : 'Ausentes',
              ),
              (
                'Série do módulo',
                '${info['serialNumber'] ?? 'Indisponível'}',
              ),
              (
                'Versão ROM',
                '${info['deviceRomVersion'] ?? 'Indisponível'}',
              ),
              (
                'Versão do módulo',
                '${info['moduleAppVersion'] ?? 'Indisponível'}',
              ),
              (
                'Versão do Palm SDK',
                '${info['sdkVersion'] ?? 'Indisponível'}',
              ),
            ]);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Widget _diagnosticDetails(List<(String, String)> entries) =>
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, value) in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('$label: $value'),
              ),
          ],
        ),
      );

  void _restart() {
    _name.clear();
    _plate.clear();
    _driver = null;
    _identity = null;
    _error = null;
    _scanTime = null;
    _registrationTime = null;
    _confirmationTime = null;
    _show(_Step.identify);
  }

  @override
  Widget build(BuildContext context) {
    if (_readingPalm || (_busy && _step == _Step.identify)) {
      return _CaptureScreen(
        enrolling: _step == _Step.registration,
        reading: _readingPalm,
        sweep: _sweep,
        onCancel: _cancelCapture,
        error: _error,
      );
    }
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final wide = viewport.maxWidth > 730;
            final brand = _Brand(
              wide: wide,
              showArt: _step == _Step.identify,
              sweep: _sweep,
              artSize: wide
                  ? 360
                  : (viewport.maxHeight * .33).clamp(112.0, 260.0),
            );
            final content = Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide
                    ? (viewport.maxWidth * .045).clamp(32.0, 80.0)
                    : 24,
                vertical: wide ? 32 : 26,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 550),
                  child: Container(
                    width: double.infinity,
                    padding: wide ? const EdgeInsets.all(32) : EdgeInsets.zero,
                    decoration: wide
                        ? BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _line),
                          )
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...switch (_step) {
                          _Step.identify => _identify(),
                          _Step.registration => _registration(),
                          _Step.review => _access(granted: false),
                          _Step.granted => _access(granted: true),
                        },
                        if (_scanTime case final scanTime?) ...[
                          const SizedBox(height: 22),
                          const Divider(height: 1, color: _line),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              _timing('Leitura da palma', scanTime),
                              if (_registrationTime
                                  case final registrationTime?)
                                _timing('Cadastro', registrationTime),
                              if (_confirmationTime
                                  case final confirmationTime?)
                                _timing(
                                  'Confirmação de acesso',
                                  confirmationTime,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );

            if (wide) {
              return Row(
                children: [
                  SizedBox(width: viewport.maxWidth * .44, child: brand),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: viewport.maxHeight,
                        ),
                        child: content,
                      ),
                    ),
                  ),
                ],
              );
            }

            if (_step == _Step.identify) {
              return CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverToBoxAdapter(child: brand),
                  SliverFillRemaining(hasScrollBody: false, child: content),
                ],
              );
            }

            return SingleChildScrollView(
              controller: _scroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [brand, content],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _identify() => [
    Row(
      children: [
        Expanded(child: _heading('Acesso ao estacionamento')),
        IconButton(
          onPressed: _showDiagnostics,
          tooltip: 'Diagnóstico do leitor',
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    _intro(
      'Use sua palma para se identificar e confirmar a entrada do veículo.',
    ),
    _action('Ler palma', _busy ? null : _scan, icon: Icons.front_hand_outlined),
    ..._operationFeedback('Consultando cadastro…'),
  ];

  List<Widget> _operationFeedback(String processing) => [
    if (_busy || _error != null) ...[
      const SizedBox(height: 10),
      Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _error == null ? _selected : const Color(0xffffeeeb),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _error == null ? Icons.info_outline : Icons.error_outline,
                color: _error == null ? _forest : const Color(0xff912322),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _error ?? processing,
                  style: TextStyle(
                    color: _error == null ? _muted : const Color(0xff912322),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  ];

  List<Widget> _registration() => [
    _heading('Cadastre seu acesso'),
    _intro(
      'Esta palma ainda não está cadastrada. Informe seu nome e a placa para continuar.',
    ),
    Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            enabled: !_busy,
            maxLength: 100,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Nome',
              hintText: 'Ex.: Marina Costa',
              counterText: '',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Informe seu nome.' : null,
          ),
          const SizedBox(height: 15),
          TextFormField(
            controller: _plate,
            enabled: !_busy,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _register(),
            decoration: const InputDecoration(
              labelText: 'Placa do veículo',
              hintText: 'Digite a placa',
              prefixIcon: Icon(Icons.directions_car_outlined),
            ),
            validator: (value) => (value ?? '').trim().isEmpty
                ? 'Informe a placa do veículo.'
                : null,
          ),
          const SizedBox(height: 22),
          _action(
            'Cadastrar e continuar',
            _busy ? null : _register,
            icon: Icons.arrow_forward,
          ),
          ..._operationFeedback('Gravando cadastro…'),
          const SizedBox(height: 10),
          _action('Voltar ao início', _busy ? null : _restart, secondary: true),
        ],
      ),
    ),
  ];

  List<Widget> _access({required bool granted}) {
    final driver = _driver!;
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: granted ? _forest : _selected,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(
            granted ? Icons.check_rounded : Icons.verified_user_outlined,
            color: granted ? _lime : _forest,
            size: 31,
          ),
        ),
      ),
      const SizedBox(height: 18),
      _heading(granted ? 'Acesso liberado' : 'Palma identificada'),
      _intro(
        granted
            ? 'Identificação confirmada. Entrada autorizada na demonstração.'
            : _registrationTime == null
            ? driver.plate == null
                  ? 'A palma foi reconhecida. Este acesso ainda está sem placa vinculada.'
                  : 'Cadastro localizado. Confira os dados do veículo.'
            : 'Cadastro concluído. Confira os dados do veículo.',
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          color: _paper,
          border: Border.all(color: _line),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17),
          child: Column(
            children: [
              _ticketRow(Icons.person_outline, 'Nome', driver.name),
              const Divider(height: 1, color: _line),
              _ticketRow(
                Icons.directions_car_outlined,
                'Placa do veículo',
                driver.plate ?? 'Não vinculada',
                isPlate: driver.plate != null,
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 24),
      if (granted)
        _action('Nova identificação', _restart, icon: Icons.refresh)
      else ...[
        _action('Confirmar acesso', _confirm, icon: Icons.arrow_forward),
        const SizedBox(height: 10),
        _action('Voltar ao início', _restart, secondary: true),
      ],
    ];
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          color: _ink,
          fontFamily: 'Clash Display',
          fontWeight: FontWeight.w600,
          fontSize: (MediaQuery.sizeOf(context).width * .047).clamp(31.0, 53.0),
          height: 1.04,
        ),
      ),
    ),
  );

  Widget _intro(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Text(
      text,
      style: const TextStyle(color: _muted, fontSize: 17, height: 1.46),
    ),
  );

  Widget _timing(String label, Duration elapsed) {
    final milliseconds = (elapsed.inMicroseconds / 1000)
        .toStringAsFixed(2)
        .replaceAll('.', ',');
    return Text(
      '$label · $milliseconds ms',
      style: const TextStyle(color: _muted, fontSize: 12),
    );
  }

  Widget _ticketRow(
    IconData icon,
    String label,
    String value, {
    bool isPlate = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Icon(icon, color: _muted, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  color: _ink,
                  fontSize: isPlate ? 22 : 17,
                  letterSpacing: isPlate ? 1.8 : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _action(
    String label,
    VoidCallback? onPressed, {
    bool secondary = false,
    IconData? icon,
  }) {
    final style = ButtonStyle(
      foregroundColor: const WidgetStatePropertyAll(_forest),
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'Clash',
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final caption = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 10)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    return secondary
        ? OutlinedButton(
            onPressed: onPressed,
            style: style.copyWith(
              side: const WidgetStatePropertyAll(BorderSide(color: _line)),
            ),
            child: caption,
          )
        : FilledButton(
            onPressed: onPressed,
            style: style.copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.disabled)
                    ? const Color(0xffeae3a6)
                    : _lime,
              ),
            ),
            child: caption,
          );
  }
}

class _CaptureScreen extends StatelessWidget {
  const _CaptureScreen({
    required this.enrolling,
    required this.reading,
    required this.sweep,
    required this.onCancel,
    required this.error,
  });

  final bool enrolling;
  final bool reading;
  final Animation<double> sweep;
  final VoidCallback onCancel;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final status =
        error ??
        (reading
            ? enrolling
                  ? 'Cadastrando a palma'
                  : 'Leitor ativo · aguardando sua mão'
            : 'Palma capturada · consultando cadastro');
    return Scaffold(
      backgroundColor: _forest,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _TreealLogo(),
                        const SizedBox(height: 14),
                        Semantics(
                          header: true,
                          child: Text(
                            'Posicione sua mão',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Clash Display',
                              fontWeight: FontWeight.w600,
                              fontSize: viewport.maxHeight < 680 ? 32 : 38,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Centralize a palma no círculo verde do leitor.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Mantenha a mão parada até a tela mudar.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xffc6d2c3),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _PalmTarget(
                          size: (viewport.maxHeight * .43).clamp(130.0, 327.0),
                          scanning: reading,
                          sweep: sweep,
                        ),
                        const SizedBox(height: 14),
                        Semantics(
                          liveRegion: true,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xff203825),
                              border: Border.all(
                                color: const Color(0xff516846),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    error != null
                                        ? Icons.error_outline
                                        : reading
                                        ? Icons.front_hand_outlined
                                        : Icons.check_circle_outline,
                                    color: _lime,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 9),
                                  Flexible(
                                    child: Text(
                                      status,
                                      style: const TextStyle(
                                        color: _lime,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              disabledForegroundColor: const Color(0xff859488),
                              side: const BorderSide(color: Color(0xff677e50)),
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontFamily: 'Clash',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: reading ? onCancel : null,
                            child: const Text('Cancelar'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PalmTarget extends StatelessWidget {
  const _PalmTarget({
    required this.size,
    required this.scanning,
    required this.sweep,
  });

  final double size;
  final bool scanning;
  final Animation<double> sweep;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: size),
      child: AspectRatio(
        aspectRatio: 1,
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xff516846)),
              color: const Color(0xff1b3328),
            ),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final width = bounds.maxWidth;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: width * .81,
                      height: width * .81,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xff416154)),
                      ),
                    ),
                    SvgPicture.asset(
                      'assets/hand_print.svg',
                      width: width * .48,
                      colorFilter: const ColorFilter.mode(
                        _lime,
                        BlendMode.srcIn,
                      ),
                    ),
                    if (scanning)
                      AnimatedBuilder(
                        animation: sweep,
                        builder: (context, _) {
                          final line =
                              width *
                              (.32 +
                                  .36 *
                                      Curves.easeInOut.transform(sweep.value));
                          return Positioned(
                            top: line,
                            left: width * .12,
                            right: width * .12,
                            height: 1,
                            child: const ColoredBox(color: _lime),
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand({
    required this.wide,
    required this.showArt,
    required this.sweep,
    required this.artSize,
  });

  final bool wide;
  final bool showArt;
  final Animation<double> sweep;
  final double artSize;

  @override
  Widget build(BuildContext context) {
    final art = _PalmTarget(size: artSize, scanning: false, sweep: sweep);
    return ColoredBox(
      color: _forest,
      child: Padding(
        padding: wide
            ? EdgeInsets.all(
                (MediaQuery.sizeOf(context).width * .04).clamp(24.0, 64.0),
              )
            : const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: wide ? 24 : 18,
          children: [
            const Align(alignment: Alignment.centerLeft, child: _TreealLogo()),
            if (showArt)
              if (wide) Expanded(child: art) else art
            else if (wide)
              const Spacer(),
            const Row(
              children: [
                Icon(Icons.location_on_outlined, color: _lime, size: 18),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _venue,
                    style: TextStyle(
                      color: Color(0xffe0ece3),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TreealLogo extends StatelessWidget {
  const _TreealLogo();

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/logo_treeal_white.png',
    width: 96,
    semanticLabel: 'Treeal',
  );
}

String _operationError(PlatformException error) {
  final details = error.details;
  final readerCode = details is Map ? details['errorCode'] : null;
  final nativeError = details is Map ? details['nativeError'] : null;
  final message = switch (error.code) {
    'NOT_CONFIGURED' => 'O leitor de palma ainda não foi configurado.',
    'CANCELLED' => 'Leitura interrompida. Tente novamente.',
    'OPERATION_TIMEOUT' =>
      'Tempo de leitura esgotado. Aproxime a palma e tente novamente.',
    'QUALITY_FAILED' => 'Reposicione a palma sobre o leitor e tente novamente.',
    'API_ERROR' => _palmApiError(details),
    'TENCENT_ERROR' || 'INITIALIZATION_FAILED'
        when readerCode == 10 || readerCode == -10 =>
      'A biblioteca nativa do leitor PALM não conseguiu iniciar.',
    'DEVICE_NOT_READY'
        when readerCode == 40 || readerCode == 41 || readerCode == 107 =>
      'O módulo PALM está com a ativação pendente ou ainda não foi ativado.',
    'DEVICE_NOT_READY' || 'INITIALIZATION_FAILED' || 'CONNECTION_FAILED' => 'O leitor não respondeu. Confira se o POS está em Module USB Host com a depuração USB desligada.',
    'LICENSE_ERROR' =>
      'O módulo PALM retornou uma falha de licença ou ativação.',
    'DEVICE_BUSY' || 'OPERATION_IN_PROGRESS' =>
      'O leitor está ocupado. Feche outros apps PALM e tente novamente.',
    'INVALID_RESPONSE' =>
      'O SDK PALM respondeu sem os dados necessários para concluir a operação.',
    'ANDROID_BRIDGE_ERROR' =>
      'O app encontrou uma falha ao chamar o SDK PALM no Android.',
    'write_failed' =>
      'Não foi possível salvar o cadastro no terminal. Tente novamente.',
    _ => 'Não foi possível concluir a operação com o leitor de palma.',
  };
  final diagnostic = [
    error.code,
    if (readerCode is int && readerCode != 0) readerCode,
    if (nativeError is String && nativeError.isNotEmpty) nativeError,
  ].join(' · ');
  return '$message\nCódigo: $diagnostic';
}

String _palmApiError(Object? details) {
  final status = details is Map ? details['httpStatusCode'] : null;
  return switch (status) {
    400 || 422 => 'O serviço PALM rejeitou a solicitação (HTTP $status).',
    401 => 'O serviço PALM recusou a autenticação do terminal (HTTP 401).',
    403 => 'A configuração PALM do terminal não tem permissão para esta operação (HTTP 403).',
    408 || 504 =>
      'O serviço PALM demorou a responder (HTTP $status). Tente novamente.',
    429 => 'O serviço PALM atingiu o limite de solicitações (HTTP 429). Aguarde e tente novamente.',
    int code when code >= 500 && code <= 599 =>
      'O serviço PALM está indisponível (HTTP $code). Tente novamente em instantes.',
    int code when code >= 100 && code <= 599 =>
      'O serviço PALM respondeu com erro (HTTP $code).',
    _ => 'O SDK PALM não recebeu uma resposta HTTP. Verifique a internet do POS e tente novamente.',
  };
}
