import 'package:flutter/widgets.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/widgets/action_button_row.dart';
import 'package:palm_treeal_sdk/app/widgets/icon_action_button.dart';
import 'package:palm_treeal_sdk/app/widgets/title_block.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class StartActions extends StatelessWidget {
  const new({this.onScanPalm, this.onNewRecord, super.key});

  final VoidCallback? onScanPalm;
  final VoidCallback? onNewRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 56,
      children: [
        TitleBlock(title: l10n.startWelcome, subtitle: l10n.startSubtitle),
        ActionButtonRow(
          children: [
            IconActionButton(
              icon: AppAssets.iconScanPalm,
              label: l10n.startScanPalm,
              onPressed: onScanPalm,
            ),
            IconActionButton(
              icon: AppAssets.iconNewRecord,
              label: l10n.startNewRecord,
              onPressed: onNewRecord,
            ),
          ],
        ),
      ],
    );
  }
}
