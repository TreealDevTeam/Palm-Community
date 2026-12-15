import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';

import '../../support/fake_palm_sdk.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk_diagnostics.dart';
import 'package:palm_treeal_sdk/features/settings/presentation/settings_page.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('settings displays QR text and cancels only pending reads', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Read QR code'));
    await tester.tap(find.text('Read QR code'));
    await tester.pumpAndSettle();
    expect(sdk.method, 'readQrCode');
    sdk.pending!.complete({'scanCode': 'QR-123'});
    await tester.pumpAndSettle();
    expect(find.text('QR-123'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(sdk.cancellations, 0);
    await tester.tap(find.text('Read QR code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(sdk.cancellations, 1);
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('QR instruction decodes and displays the exported photo', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    await tester.tap(find.text('New record'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('QR Code'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    sdk.phase!('qr');
    await tester.pump();

    final photo = find.byType(Image);
    expect(photo, findsOneWidget);
    final image = tester.widget<Image>(photo);
    await tester.runAsync(
      () => precacheImage(image.image, tester.element(photo)),
    );
    await tester.pump();
    final rendered = tester.widget<RawImage>(
      find.descendant(of: photo, matching: find.byType(RawImage)),
    );
    expect(rendered.image, isNotNull);
    expect(rendered.image!.width, 752);
    expect(rendered.image!.height, 745);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Welcome to Palm Terminal'), findsOneWidget);
  });

  testWidgets('QR enrollment not enrolled error finishes after five seconds', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    await tester.tap(find.text('New record'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('QR Code'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    sdk.fail('NOT_ENROLLED');
    await tester.pump();

    expect(find.text('Palm not registered'), findsOneWidget);
    expect(find.text('Finish (5s)'), findsOneWidget);
    expect(
      find.text('Check the terminal connection before trying again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Welcome to Palm Terminal'), findsOneWidget);
  });

  testWidgets('settings opens system information and returns', (tester) async {
    await pumpApp(
      tester,
      overrides: [
        palmSdkDiagnosticsProvider.overrideWith(
          (ref) async => const PalmSdkDiagnostics(
            treeal: PalmLibraryStatus.missing,
            tencent: PalmLibraryStatus.missing,
            applicationVersion: '1.0.0+1',
          ),
        ),
      ],
    );
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.tap(find.text('System information'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SystemInformationPage), findsOneWidget);
    expect(find.text('1.0.0+1'), findsOneWidget);
    expect(find.text('Not included in the application'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('enrollment failure offers retry and cancellation', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    await tester.tap(find.text('New record'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Device'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 7));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField).at(0), 'Ana Maria');
    await tester.enterText(find.byType(TextField).at(1), 'ana@example.com');
    await tester.enterText(find.byType(TextField).at(2), '43996532604');
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    sdk.fail('QUALITY_FAILED');
    await tester.pump();
    expect(
      find.text(
        'We could not capture your palm. Adjust its position and try again.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await tester.pump();
    sdk.fail('API_ERROR');
    await tester.pump();
    expect(
      find.text(
        'We could not complete the request. Check the connection and try again.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Welcome to Palm Terminal'), findsOneWidget);
  });
}
