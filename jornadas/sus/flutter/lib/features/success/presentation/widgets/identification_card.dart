import 'package:flutter/widgets.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/features/success/domain/identification.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class IdentificationCard extends StatelessWidget {
  const new({required this.title, required this.identification, super.key});

  final String title;
  final Identification identification;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              Text(title, style: AppTextStyles.cardTitle),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  _InfoRow(
                    label: l10n.successName,
                    value: identification.name.isEmpty
                        ? l10n.notAvailable
                        : identification.name,
                  ),
                  _InfoRow(
                    label: l10n.successDocument,
                    value: identification.document.isEmpty
                        ? l10n.notAvailable
                        : identification.document,
                  ),
                  _InfoRow(label: l10n.successId, value: identification.id),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(label, style: AppTextStyles.infoLabel),
      Text(value, style: AppTextStyles.infoValue),
    ],
  );
}
