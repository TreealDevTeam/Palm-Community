import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('id.treeal.palm/sdk');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late PalmSdk sdk;
  setUp(() {
    sdk = PalmSdk(apiKey: 'test-key', apiSecret: 'test-secret');
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('standalone QR returns text without creating an identity', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'readQrCode');
      return {'scanCode': 'QR-123'};
    });
    expect(await sdk.readQrCode(), 'QR-123');
    expect(sdk.lastIdentification, isNull);
  });

  test('standalone QR rejects a malformed result', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => {});
    await expectLater(sdk.readQrCode(), throwsFormatException);
  });

  test('missing credentials never invoke native SDK', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      calls++;
      return null;
    });
    await expectLater(
      PalmSdk(apiKey: '', apiSecret: '').run('readPalm'),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'NOT_CONFIGURED',
        ),
      ),
    );
    expect(calls, 0);
  });

  test('terminal enrollment forwards input and preserves real identity without inventing a document', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'enrollByTerminal');
      expect(call.arguments['name'], 'Ana Maria');
      expect(call.arguments['phone'], '+5543996532604');
      expect(call.arguments['apiKey'], 'test-key');
      return {
        'status': 'enrolled',
        'userId': 'server-id',
        'userName': 'Ana Maria',
      };
    });
    await sdk.run(
      'enrollByTerminal',
      input: const RegistrationInput(
        name: 'Ana Maria',
        email: 'ana@example.com',
        phone: '+55 43 996532604',
      ),
    );
    expect(sdk.lastIdentification?.id, 'server-id');
    expect(sdk.lastIdentification?.document, '');
  });

  test(
    'QR phase events stay in the same operation and ignore stale events',
    () async {
      final phases = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        Future<void> phase(String id, String phase) async {
          final completed = Completer<void>();
          messenger.handlePlatformMessage(
            channel.name,
            const StandardMethodCodec().encodeMethodCall(
              MethodCall('phase', {'operationId': id, 'phase': phase}),
            ),
            (_) => completed.complete(),
          );
          await completed.future;
        }

        await phase('old-operation', 'qr');
        await phase(call.arguments['operationId'] as String, 'palm');
        await phase(call.arguments['operationId'] as String, 'qr');
        return {'status': 'enrolled', 'userId': 'qr-user'};
      });
      await sdk.run('enrollByQrCode', onPhase: phases.add);
      expect(phases, ['palm', 'qr']);
      expect(sdk.lastIdentification?.name, '');
    },
  );

  test(
    'blocks overlapping operations and releases the session after cancellation',
    () async {
      final pending = Completer<Object?>();
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'cancel') {
          pending.completeError(PlatformException(code: 'CANCELLED'));
          return null;
        }
        return pending.future;
      });
      final reading = sdk.run('readPalm');
      final assertion = expectLater(
        reading,
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'CANCELLED'),
        ),
      );
      await expectLater(
        sdk.run('enrollByQrCode'),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'OPERATION_IN_PROGRESS',
          ),
        ),
      );
      await sdk.cancel();
      await assertion;
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {'userId': 'new-user'},
      );
      await sdk.run('readPalm');
      expect(sdk.lastIdentification?.id, 'new-user');
    },
  );

  test(
    'failed read clears the previous identity and keeps numeric error details',
    () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {'userId': 'first-user'},
      );
      await sdk.run('readPalm');
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(
          code: 'API_ERROR',
          details: {'errorCode': 900000, 'httpStatusCode': 401},
        );
      });
      await expectLater(
        sdk.run('readPalm'),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.details['httpStatusCode'],
            'HTTP status',
            401,
          ),
        ),
      );
      expect(sdk.lastIdentification, isNull);
    },
  );
}
