import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/countdown.dart';
import 'package:palm_treeal_sdk/app/widgets/primary_action_button.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class RegistrationErrorPage extends StatelessWidget {
  const RegistrationErrorPage({required this.onFinish, super.key});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppPage(
      dark: false,
      child: Stack(
        children: [
          Positioned(
            top: 78,
            left: 40,
            right: 40,
            child: Text(
              l.palmRegistrationTitle,
              style: AppTextStyles.headline.copyWith(color: AppColors.primary),
              textAlign: TextAlign.center,
            ),
          ),
          Positioned.fill(
            top: 160,
            bottom: 180,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 56),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      AppAssets.palmRegistrationFailed,
                      width: 140,
                      height: 140,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(height: 44),
                    Text(
                      l.palmRegistrationFailed,
                      style: AppTextStyles.heading.copyWith(
                        color: AppColors.textDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    Text(
                      l.palmRegistrationFailedBody,
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9F7),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFFC7BE)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_rounded,
                            color: AppColors.danger,
                            size: 28,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              l.palmRegistrationFailedHint,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 78,
            child: Countdown(
              seconds: 5,
              onElapsed: onFinish,
              builder: (context, seconds) => PrimaryActionButton(
                label: l.finishRegistration(seconds),
                onPressed: onFinish,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
