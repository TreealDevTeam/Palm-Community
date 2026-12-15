import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/outlined_action_button.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

/// Visual demonstration only: this page never activates a physical turnstile.
class AccessResultPage extends StatefulWidget {
  const AccessResultPage({
    required this.granted,
    required this.onFinish,
    super.key,
  });

  final bool granted;
  final VoidCallback onFinish;

  @override
  State<AccessResultPage> createState() => _AccessResultPageState();
}

class _AccessResultPageState extends State<AccessResultPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.granted) {
      _timer = Timer(const Duration(seconds: 5), () {
        if (mounted) widget.onFinish();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppPage(
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TurnstileIllustration(granted: widget.granted),
                  const SizedBox(height: 52),
                  Text(
                    widget.granted ? l.accessGrantedTitle : l.accessDeniedTitle,
                    style: AppTextStyles.headline,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.granted ? l.accessGrantedBody : l.accessDeniedBody,
                    style: AppTextStyles.body,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          if (!widget.granted)
            Positioned(
              left: 40,
              right: 40,
              bottom: 70,
              child: OutlinedActionButton(
                label: l.accessClose,
                onPressed: widget.onFinish,
              ),
            ),
        ],
      ),
    );
  }
}

/// The provided exports contain complete screens. Crop only their illustration;
/// text and buttons remain real, localized widgets. Replace with isolated artwork
/// when the designer supplies it (see docs/CATRACA.md).
class _TurnstileIllustration extends StatelessWidget {
  const _TurnstileIllustration({required this.granted});
  final bool granted;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 324,
      height: 324,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -198,
            top: granted ? -484 : -470,
            width: 720,
            height: 1440,
            child: Image.asset(
              granted
                  ? 'assets/images/turnstile_granted_reference.png'
                  : 'assets/images/turnstile_denied_reference.png',
              fit: BoxFit.fill,
            ),
          ),
        ],
      ),
    ),
  );
}
