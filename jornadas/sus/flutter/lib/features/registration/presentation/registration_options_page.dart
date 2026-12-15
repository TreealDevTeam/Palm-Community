import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/action_button_row.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/fade_in.dart';
import 'package:palm_treeal_sdk/app/widgets/icon_action_button.dart';
import 'package:palm_treeal_sdk/app/widgets/outlined_action_button.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_scanner_hand.dart';
import 'package:palm_treeal_sdk/app/widgets/slide_in.dart';
import 'package:palm_treeal_sdk/app/widgets/title_block.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class RegistrationOptionsPage extends StatelessWidget {
  const new({this.onDevice, this.onQrCode, this.onCancel, super.key});

  final VoidCallback? onDevice;
  final VoidCallback? onQrCode;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      child: Stack(
        children: [
          Positioned(
            top: 78,
            left: 40,
            right: 40,
            child: SlideIn(
              fromY: -201,
              child: TitleBlock(
                title: l10n.registrationTitle,
                subtitle: l10n.registrationSubtitle,
                titleStyle: AppTextStyles.headline,
              ),
            ),
          ),
          const Align(
            child: Padding(
              padding: EdgeInsets.only(bottom: 194),
              child: FadeIn(
                opacity: 0.3,
                duration: Duration(milliseconds: 1200),
                child: PalmScannerHand(),
              ),
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 69,
            child: SlideIn(
              fromY: 193,
              child: Column(
                spacing: 32,
                children: [
                  Text(
                    l10n.registrationChoose,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle,
                  ),
                  ActionButtonRow(
                    children: [
                      IconActionButton(
                        icon: AppAssets.iconConcierge,
                        label: l10n.registrationDevice,
                        onPressed: onDevice,
                      ),
                      IconActionButton(
                        icon: AppAssets.iconQrCode,
                        label: l10n.registrationQrCode,
                        onPressed: onQrCode,
                      ),
                    ],
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 504),
                    child: OutlinedActionButton(
                      label: l10n.commonCancel,
                      onPressed: onCancel,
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
