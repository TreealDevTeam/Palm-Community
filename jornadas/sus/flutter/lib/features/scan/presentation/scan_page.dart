import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/outlined_action_button.dart';
import 'package:palm_treeal_sdk/app/widgets/slide_in.dart';
import 'package:palm_treeal_sdk/app/widgets/title_block.dart';
import 'package:palm_treeal_sdk/features/scan/presentation/widgets/scan_alignment_frame.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class ScanPage extends StatelessWidget {
  const new({this.onCancel, super.key});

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
                title: l10n.scanTitle,
                subtitle: l10n.scanSubtitle,
                titleStyle: AppTextStyles.headline,
              ),
            ),
          ),
          const Align(
            child: Padding(
              padding: EdgeInsets.only(top: 8),
              child: ScanAlignmentFrame(),
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 70,
            child: SlideIn(
              fromY: 193,
              child: OutlinedActionButton(
                label: l10n.commonCancel,
                onPressed: onCancel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
