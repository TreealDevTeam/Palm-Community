import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/features/settings/presentation/settings_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:palm_treeal_sdk/app/router/app_router.dart';
import 'package:palm_treeal_sdk/app/theme/app_theme.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class App extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    locale: ref.watch(appLocaleProvider),
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    routerConfig: ref.watch(appRouterProvider),
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
  );
}
