import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';
import 'package:palm_treeal_sdk/features/access/presentation/access_scan_page.dart';

import '../../support/fake_palm_sdk.dart';
import '../../support/pump_app.dart';

void main() {
  testWidgets('home starts reading without a scan button', (tester) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    expect(find.byType(AccessScanPage), findsOneWidget);
    expect(find.text('Position your hand'), findsOneWidget);
    expect(find.text('New record'), findsOneWidget);
    expect(find.text('Scan palm'), findsNothing);
    expect(sdk.method, 'readPalm');
  });
}
