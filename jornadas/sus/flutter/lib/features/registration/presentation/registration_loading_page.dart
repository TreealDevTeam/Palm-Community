import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/title_block.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/widgets/registration_badge.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class RegistrationLoadingPage extends StatelessWidget {
  const RegistrationLoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 56,
            children: [
              const Opacity(opacity: 0.3, child: RegistrationBadge()),
              TitleBlock(
                title: l10n.loadingTitle,
                subtitle: l10n.loadingSubtitle,
                titleStyle: AppTextStyles.headline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
