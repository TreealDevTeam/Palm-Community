import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/countdown.dart';
import 'package:palm_treeal_sdk/app/widgets/fade_in.dart';
import 'package:palm_treeal_sdk/app/widgets/primary_action_button.dart';
import 'package:palm_treeal_sdk/app/widgets/slide_in.dart';
import 'package:palm_treeal_sdk/app/widgets/user_badge.dart';
import 'package:palm_treeal_sdk/features/success/domain/identification.dart';
import 'package:palm_treeal_sdk/features/success/presentation/widgets/identification_card.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

enum SuccessKind { identification, registration }

class SuccessPage extends StatelessWidget {
  const new({
    required this.identification,
    this.kind = SuccessKind.identification,
    this.onFinish,
    super.key,
  });

  static const _entranceDelay = Duration(milliseconds: 300);
  static const _finishSeconds = 5;

  final Identification identification;
  final SuccessKind kind;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, cardTitle) = switch (kind) {
      SuccessKind.identification => (
        l10n.successTitle,
        l10n.successIdentification,
      ),
      SuccessKind.registration => (
        l10n.registeredTitle,
        l10n.registeredCardTitle,
      ),
    };
    return AppPage(
      dark: false,
      child: Stack(
        children: [
          Positioned(
            top: 78,
            left: 40,
            right: 40,
            child: SlideIn(
              fromY: -259,
              delay: _entranceDelay,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const Align(
            child: Padding(
              padding: EdgeInsets.only(bottom: 362),
              child: FadeIn(
                delay: _entranceDelay,
                curve: Cubic(0.5, 0, 0.5, 1),
                child: UserBadge(),
              ),
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 71,
            child: SlideIn(
              fromY: 421,
              delay: _entranceDelay,
              curve: const Cubic(0.22, 1, 0.36, 1),
              child: Column(
                spacing: 56,
                children: [
                  IdentificationCard(
                    title: cardTitle,
                    identification: identification,
                  ),
                  Countdown(
                    seconds: _finishSeconds,
                    onElapsed: onFinish,
                    builder: (_, secondsLeft) => PrimaryActionButton(
                      label: l10n.successFinish(secondsLeft),
                      onPressed: onFinish,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
