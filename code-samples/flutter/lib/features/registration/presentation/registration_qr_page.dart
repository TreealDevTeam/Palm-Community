import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/outlined_action_button.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class RegistrationQrPage extends StatelessWidget {
  const RegistrationQrPage({required this.onCancel, super.key});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final instructionStyle = AppTextStyles.subtitle.copyWith(
      color: const Color(0xFFCCCCCC),
    );
    return AppPage(
      child: Stack(
        children: [
          Positioned(
            top: 102,
            left: 40,
            right: 40,
            child: Text(
              l.palmRegistrationTitle,
              style: AppTextStyles.headline,
              textAlign: TextAlign.center,
            ),
          ),
          Positioned(
            top: 223,
            bottom: 190,
            left: 40,
            right: 40,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SvgPicture.asset(
                    AppAssets.palmConnected,
                    width: 106,
                    height: 106,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: 36),
                  Text(
                    l.palmConnected,
                    style: AppTextStyles.headline.copyWith(fontSize: 40),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l.qrScanIntro,
                    style: instructionStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: 486,
                    height: 482,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 16,
                          top: 10,
                          right: 0,
                          bottom: 0,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(220),
                              bottomLeft: Radius.circular(32),
                              bottomRight: Radius.circular(32),
                            ),
                            child: Image.asset(
                              AppAssets.qrRegistrationInstruction,
                              fit: BoxFit.fill,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: SvgPicture.asset(
                            AppAssets.qrRegistrationFrame,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 44),
                  Text(
                    l.qrScanHint,
                    style: instructionStyle,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 70,
            child: OutlinedActionButton(
              label: l.commonCancel,
              onPressed: onCancel,
            ),
          ),
        ],
      ),
    );
  }
}
