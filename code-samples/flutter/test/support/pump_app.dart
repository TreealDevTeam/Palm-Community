import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/app/app.dart';
import 'package:palm_treeal_sdk/core/config/app_config.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

const testConfig = AppConfig(flavor: AppFlavor.dev, enableLogs: false);

void setTestView(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(720, 1440)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  setTestView(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(testConfig),
        ...overrides,
      ],
      child: const App(),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
}

Future<void> pumpLocalized(WidgetTester tester, Widget home) =>
    tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
