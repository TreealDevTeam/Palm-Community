import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('id.treeal.palm/sdk');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late PalmSdk sdk;

  setUp(() {
    sdk = PalmSdk(apiKey: 'test-key', apiSecret: 'test-secret');
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('QR enrollment accepts an identity without a name', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'enrollByQrCode');
      return {'status': 'enrolled', 'userId': 'qr-user'};
    });
    final result = await sdk.execute(PalmOperation.enrollByQrCode);
    expect(result.outcome, PalmOutcome.enrolled);
    expect(result.identification.name, '');
    expect(result.identification.id, 'qr-user');
  });

  test(
    'native failure preserves codes without exposing message or extra data',
    () async {
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(
          code: 'API_ERROR',
          message: 'private vendor message',
          details: {
            'errorCode': 900000,
            'vendorCode': 306,
            'httpStatusCode': 401,
            'secret': 'private value',
          },
        );
      });
      try {
        await sdk.execute(PalmOperation.enrollByQrCode);
        fail('Expected failure');
      } on PalmFailure catch (error) {
        expect(error.operation, PalmOperation.enrollByQrCode);
        expect(error.kind, PalmFailureKind.api);
        expect(error.errorCode, 900000);
        expect(error.vendorCode, 306);
        expect(error.httpStatusCode, 401);
        expect(error.toString(), isNot(contains('private')));
      }
    },
  );

  test(
    'incompatible outcome clears identity and permits a new operation',
    () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {'status': 'enrolled', 'userId': 'wrong-result'},
      );
      await expectLater(
        sdk.execute(PalmOperation.identify),
        throwsA(
          isA<PalmFailure>().having(
            (e) => e.kind,
            'kind',
            PalmFailureKind.invalidResponse,
          ),
        ),
      );
      expect(sdk.lastIdentification, isNull);
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {'status': 'identified', 'userId': 'right-result'},
      );
      final result = await sdk.execute(PalmOperation.identify);
      expect(result.identification.id, 'right-result');
    },
  );

  test('terminal enrollment without input never invokes the SDK', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      calls++;
      return null;
    });
    await expectLater(
      sdk.execute(PalmOperation.enrollByTerminal),
      throwsA(
        isA<PalmFailure>().having(
          (e) => e.kind,
          'kind',
          PalmFailureKind.invalidInput,
        ),
      ),
    );
    expect(calls, 0);
  });

  test(
    'cancelling a typed operation propagates cancellation and unlocks it',
    () async {
      final pending = Completer<Object?>();
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'cancel') {
          pending.completeError(PlatformException(code: 'CANCELLED'));
          return null;
        }
        return pending.future;
      });
      final reading = sdk.execute(PalmOperation.identify);
      final assertion = expectLater(
        reading,
        throwsA(
          isA<PalmFailure>().having(
            (e) => e.kind,
            'kind',
            PalmFailureKind.cancelled,
          ),
        ),
      );
      await expectLater(
        sdk.execute(PalmOperation.enrollByQrCode),
        throwsA(
          isA<PalmFailure>().having(
            (e) => e.kind,
            'kind',
            PalmFailureKind.busy,
          ),
        ),
      );
      await sdk.cancel();
      await assertion;
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {'status': 'identified', 'userId': 'retry'},
      );
      expect(
        (await sdk.execute(PalmOperation.identify)).identification.id,
        'retry',
      );
    },
  );
}
