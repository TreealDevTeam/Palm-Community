import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';

import '../../support/fake_palm_sdk.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/features/scan/presentation/scan_page.dart';
import 'package:palm_treeal_sdk/features/success/presentation/success_page.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('abre o scan pela tela inicial e cancela de volta', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);

    await tester.tap(find.text('Scan palm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ScanPage), findsOneWidget);
    expect(find.text('Position your hand'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ScanPage), findsNothing);
    expect(find.text('Welcome to Palm Terminal'), findsOneWidget);
    expect(sdk.cancellations, 1);
  });

  testWidgets('segue para o sucesso quando o scan termina', (tester) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);

    await tester.tap(find.text('Scan palm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(find.byType(SuccessPage), findsNothing);
    sdk.complete(status: 'identified');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ScanPage), findsNothing);
    expect(find.byType(SuccessPage), findsOneWidget);
    expect(find.text('real-user-123'), findsOneWidget);
  });
}
