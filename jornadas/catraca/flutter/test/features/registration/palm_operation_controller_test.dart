import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';
import 'package:palm_treeal_sdk/features/palm_operation/presentation/palm_operation_controller.dart';

import '../../support/fake_palm_sdk.dart';

void main() {
  late FakePalmSdk sdk;
  late PalmOperationController controller;

  setUp(() {
    sdk = FakePalmSdk();
    controller = PalmOperationController(
      sdk: sdk,
      operation: PalmOperation.enrollByQrCode,
      reporter: (_, _) {},
    );
  });
  tearDown(() => controller.dispose());

  test('tracks QR phases and delivers the result once', () async {
    final running = controller.run();
    expect(controller.state.running, isTrue);
    expect(controller.state.phase, PalmPhase.palm);
    final pending = sdk.pending;
    await controller.run();
    expect(identical(pending, sdk.pending), isTrue);
    sdk.phase!('qr');
    expect(controller.state.phase, PalmPhase.qr);
    sdk.complete();
    await running;
    expect(controller.state.running, isFalse);
    expect(controller.state.result!.identification.id, 'real-user-123');
    await controller.run();
    expect(identical(pending, sdk.pending), isTrue);
  });

  test('failure allows a retry without retaining the old error', () async {
    final first = controller.run();
    sdk.fail('QUALITY_FAILED');
    await first;
    expect(controller.state.failure!.kind, PalmFailureKind.quality);
    final second = controller.run();
    expect(controller.state.failure, isNull);
    sdk.complete();
    await second;
    expect(controller.state.result!.outcome, PalmOutcome.enrolled);
  });

  test('cancellation ignores late events and does not restart', () async {
    final running = controller.run();
    final phase = sdk.phase!;
    await controller.cancel();
    await running;
    phase('qr');
    expect(controller.state.result, isNull);
    expect(controller.state.failure, isNull);
    expect(controller.state.running, isFalse);
    expect(sdk.cancellations, 1);
    final pending = sdk.pending;
    await controller.run();
    expect(identical(pending, sdk.pending), isTrue);
  });

  test(
    'disposing a pending operation cancels and ignores its completion',
    () async {
      final localSdk = FakePalmSdk();
      final local = PalmOperationController(
        sdk: localSdk,
        operation: PalmOperation.enrollByQrCode,
      );
      var updates = 0;
      local.addListener(() => updates++);
      final running = local.run();
      final beforeDispose = updates;
      local.dispose();
      await running;
      localSdk.phase!('qr');
      expect(localSdk.cancellations, 1);
      expect(updates, beforeDispose);
    },
  );

  test(
    'disposing a completed operation does not cancel another session',
    () async {
      final localSdk = FakePalmSdk();
      final local = PalmOperationController(
        sdk: localSdk,
        operation: PalmOperation.enrollByQrCode,
      );
      final running = local.run();
      localSdk.complete();
      await running;
      local.dispose();
      expect(localSdk.cancellations, 0);
    },
  );
}
