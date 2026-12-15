import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:palm_treeal_sdk/app/router/routes.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';
import 'package:palm_treeal_sdk/features/access/presentation/access_result_page.dart';
import 'package:palm_treeal_sdk/features/access/presentation/access_scan_page.dart';

import '../../support/fake_palm_sdk.dart';
import '../../support/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

class DelayedCancellationSdk extends FakePalmSdk {
  final cancellationAllowed = Completer<void>();

  @override
  Future<void> cancel() async {
    await cancellationAllowed.future;
    await super.cancel();
  }
}

Future<void> verifyIllustration(WidgetTester tester) async {
  final imageFinder = find.byType(Image);
  expect(imageFinder, findsOneWidget);
  final image = tester.widget<Image>(imageFinder);
  await tester.runAsync(
    () => precacheImage(image.image, tester.element(imageFinder)),
  );
  await tester.pump();
  final raw = tester.widget<RawImage>(
    find.descendant(of: imageFinder, matching: find.byType(RawImage)),
  );
  expect(raw.image, isNotNull);
  expect(raw.image!.width / raw.image!.height, 0.5);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('new registration waits until the reader has been cancelled', (
    tester,
  ) async {
    final sdk = DelayedCancellationSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    await tester.tap(find.text('New record'));
    await settle(tester);
    expect(find.byType(AccessScanPage), findsOneWidget);
    expect(find.text('Device'), findsNothing);
    sdk.cancellationAllowed.complete();
    await settle(tester);
    expect(sdk.cancellations, 1);
    expect(find.byType(AccessScanPage), findsNothing);
    expect(find.text('Device'), findsOneWidget);
  });

  testWidgets('identification grants access then starts a fresh reading', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    sdk.complete(status: 'identified');
    await settle(tester);
    expect(find.text('Come in...'), findsOneWidget);
    expect(find.byType(AccessResultPage), findsOneWidget);
    await verifyIllustration(tester);
    final completed = sdk.pending;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.byType(AccessScanPage), findsOneWidget);
    expect(sdk.pending, isNot(same(completed)));
    expect(sdk.method, 'readPalm');
  });

  testWidgets('unknown palm is denied and closing restarts the reader', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    sdk.fail('NOT_ENROLLED');
    await settle(tester);
    expect(find.text('Access not permitted!'), findsOneWidget);
    await verifyIllustration(tester);
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(find.byType(AccessScanPage), findsOneWidget);
    expect(sdk.pending!.isCompleted, isFalse);
  });

  testWidgets('timeout stays a technical error and retry starts again', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    sdk.fail('OPERATION_TIMEOUT');
    await settle(tester);
    expect(find.byType(AccessResultPage), findsNothing);
    expect(
      find.text('The reading timed out. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('New record'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(sdk.pending!.isCompleted, isFalse);
  });

  testWidgets('direct access to granted route cannot fabricate success', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    GoRouter.of(tester.element(find.byType(AccessScanPage)))
        .go(Routes.accessGranted);
    await settle(tester);
    expect(find.byType(AccessResultPage), findsNothing);
    expect(find.byType(AccessScanPage), findsOneWidget);
  });

  testWidgets('settings cancels the reader and back starts it again', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    expect(sdk.cancellations, 1);
    expect(find.byType(AccessScanPage), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(AccessScanPage), findsOneWidget);
    expect(sdk.pending!.isCompleted, isFalse);
  });
}
