import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/features/success/domain/identification.dart';
import 'package:palm_treeal_sdk/features/success/presentation/success_page.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

import '../../support/pump_app.dart';

void main() {
  Future<void> pumpSuccess(
    WidgetTester tester, {
    VoidCallback? onFinish,
  }) async {
    setTestView(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SuccessPage(
            identification: const Identification(
              name: 'Ana',
              document: '123',
              id: 'ID-1',
            ),
            onFinish: onFinish,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('mostra a identificação e a contagem regressiva', (tester) async {
    await pumpSuccess(tester);

    expect(find.text('Biometrics successfully validated!'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('ID-1'), findsOneWidget);
    expect(find.text('Finish (4s)'), findsOneWidget);
  });

  testWidgets('finaliza ao tocar no botão', (tester) async {
    var finished = 0;
    await pumpSuccess(tester, onFinish: () => finished++);

    await tester.tap(find.textContaining('Finish'));

    expect(finished, 1);
  });

  testWidgets('finaliza sozinho quando a contagem chega a zero', (
    tester,
  ) async {
    var finished = 0;
    await pumpSuccess(tester, onFinish: () => finished++);

    await tester.pump(const Duration(seconds: 5));

    expect(finished, 1);
  });
}
