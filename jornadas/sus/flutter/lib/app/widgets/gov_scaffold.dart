import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';

class GovScaffold extends StatelessWidget {
  const GovScaffold({required this.body, this.leading, this.action, super.key});

  final Widget body;
  final Widget? leading;
  final Widget? action;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: AppColors.whiteCloud,
      body: Column(
        children: [
          Material(
            color: AppColors.white,
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: 8),
                        ],
                        Image.asset(
                          'assets/images/gov_br.png',
                          width: 76,
                          semanticLabel: 'GOV.BR',
                        ),
                        const SizedBox(width: 12),
                        Container(width: 1, height: 28, color: AppColors.border),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Governo Federal',
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (action != null) action!,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 3,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 6, child: ColoredBox(color: AppColors.primary)),
                Expanded(flex: 3, child: ColoredBox(color: AppColors.secondary)),
                Expanded(flex: 2, child: ColoredBox(color: AppColors.tertiary)),
              ],
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE5EEFC), AppColors.whiteCloud],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: SizedBox.expand(child: body),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class GovBluePanel extends StatelessWidget {
  const GovBluePanel({required this.child, required this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, Color(0xFF103B82), Color(0xFF1555B4)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _PanelArcs())),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    ),
  );
}

class _PanelArcs extends CustomPainter {
  const _PanelArcs();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x26BBD9FF)
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width * 1.05, size.height * .94);
    for (var index = 1; index <= 5; index++) {
      canvas.drawCircle(center, size.width * (.16 + index * .105), paint);
    }
  }

  @override
  bool shouldRepaint(_PanelArcs oldDelegate) => false;
}
