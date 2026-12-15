import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/primary_action_button.dart';
import 'package:palm_treeal_sdk/features/scan/presentation/widgets/scan_alignment_frame.dart';
import 'package:palm_treeal_sdk/features/start/presentation/widgets/start_header.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

/// Home of the demonstration. Operation ownership remains in PalmOperationPage.
class AccessScanPage extends StatelessWidget {
  const AccessScanPage({
    required this.onNewRecord,
    required this.onSettings,
    this.failureMessage,
    this.onRetry,
    super.key,
  });

  final VoidCallback onNewRecord;
  final VoidCallback onSettings;
  final String? failureMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppPage(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 72, 40, 70),
        child: Column(
          children: [
            StartHeader(onSettings: onSettings),
            const SizedBox(height: 70),
            Text(
              l.scanTitle,
              style: AppTextStyles.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l.scanSubtitle,
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            Expanded(
              child: Center(
                child: failureMessage == null
                    ? const ScanAlignmentFrame()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            failureMessage!,
                            style: AppTextStyles.body,
                            textAlign: TextAlign.center,
                          ),
                          if (onRetry != null) ...[
                            const SizedBox(height: 24),
                            PrimaryActionButton(
                              label: l.sdkRetry,
                              onPressed: onRetry,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
            Text(
              l.accessRegistrationHint,
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 56),
            SizedBox(
              width: double.infinity,
              height: 70,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onNewRecord,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      AppAssets.iconNewRecord,
                      width: 32,
                      height: 32,
                    ),
                    const SizedBox(width: 16),
                    Text(l.startNewRecord, style: AppTextStyles.button),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
