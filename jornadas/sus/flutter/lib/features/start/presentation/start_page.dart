import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/widgets/gov_scaffold.dart';

class StartPage extends StatelessWidget {
  const StartPage({
    this.onScanPalm,
    this.onNewRecord,
    this.onSettings,
    super.key,
  });

  final VoidCallback? onScanPalm;
  final VoidCallback? onNewRecord;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) => GovScaffold(
    action: IconButton(
      onPressed: onSettings,
      color: AppColors.primary,
      icon: const Icon(Icons.settings_outlined),
      tooltip: 'Configurações',
    ),
    body: LayoutBuilder(
      builder: (context, viewport) {
        const insets = EdgeInsets.fromLTRB(16, 16, 16, 14);
        final layoutHeight = (viewport.maxHeight - insets.vertical)
            .clamp(0.0, double.infinity).toDouble();
        return SingleChildScrollView(
          padding: insets,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: layoutHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _WelcomePanel(
                  artworkHeight: (layoutHeight * .37).clamp(124.0, 310.0).toDouble(),
                ),
                const SizedBox(height: 16),
                _PalmActions(onScanPalm: onScanPalm, onNewRecord: onNewRecord),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({required this.artworkHeight});

  final double artworkHeight;

  @override
  Widget build(BuildContext context) => GovBluePanel(
    padding: const EdgeInsets.all(22),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final layoutWide = constraints.maxWidth >= 480;
        const heading = _WelcomeHeading();
        final artwork = _MascotArtwork(height: artworkHeight);
        return layoutWide
            ? Row(
                children: [
                  const Expanded(flex: 3, child: heading),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: artwork),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading,
                  const SizedBox(height: 12),
                  artwork,
                ],
              );
      },
    ),
  );
}

class _WelcomeHeading extends StatelessWidget {
  const _WelcomeHeading();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          Container(
            width: 18,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.tertiary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          const Flexible(
            child: Text(
              'Ministério da Saúde',
              style: TextStyle(
                color: Color(0xFFE1EEFF),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        'Atendimento pelo SUS',
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
          height: 1.08,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'Sistema Único de Saúde',
        style: TextStyle(color: Color(0xFFD4E5FF), fontSize: 16),
      ),
    ],
  );
}

class _MascotArtwork extends StatelessWidget {
  const _MascotArtwork({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x55BBD9FF)),
              gradient: const RadialGradient(
                colors: [Color(0x8875B5FF), Color(0x101D68D5)],
              ),
            ),
            child: Center(
              child: FractionallySizedBox(
                widthFactor: .78,
                heightFactor: .78,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x55BBD9FF)),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          top: 4,
          bottom: 4,
          child: Image.asset(
            'assets/images/ze_gotinha_oficial.png',
            fit: BoxFit.contain,
            semanticLabel: 'Zé Gotinha',
          ),
        ),
      ],
    ),
  );
}

class _PalmActions extends StatelessWidget {
  const _PalmActions({required this.onScanPalm, required this.onNewRecord});

  final VoidCallback? onScanPalm;
  final VoidCallback? onNewRecord;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: onScanPalm,
          icon: const Icon(Icons.pan_tool_outlined),
          label: const Text('Escanear a palma da mão', textAlign: TextAlign.center),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            minimumSize: const Size(0, 56),
            padding: padding,
            shape: shape,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onNewRecord,
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: const Text('Cadastrar a palma da mão', textAlign: TextAlign.center),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.border),
            minimumSize: const Size(0, 54),
            padding: padding,
            shape: shape,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Terminal de demonstração',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.textDark),
        ),
      ],
    );
  }
}
