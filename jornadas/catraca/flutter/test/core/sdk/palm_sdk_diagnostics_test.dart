import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk_diagnostics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(PalmSdkDiagnostics.channel, null);
  });

  test(
    'reads the native diagnostic contract without initializing the reader',
    () async {
      messenger.setMockMethodCallHandler(PalmSdkDiagnostics.channel, (
        call,
      ) async {
        expect(call.method, 'getStatus');
        expect(call.arguments, isNull);
        return {
          'treeal': 'missing',
          'tencent': 'incompatible',
          'applicationVersion': '2.0.0+12',
        };
      });
      final result = await PalmSdkDiagnostics.read();
      expect(result.treeal, PalmLibraryStatus.missing);
      expect(result.tencent, PalmLibraryStatus.incompatible);
      expect(result.applicationVersion, '2.0.0+12');
    },
  );

  test('does not report missing native support as a working SDK', () async {
    await expectLater(
      PalmSdkDiagnostics.read(),
      throwsA(isA<MissingPluginException>()),
    );
  });

  test('rejects an incomplete native response', () async {
    messenger.setMockMethodCallHandler(
      PalmSdkDiagnostics.channel,
      (_) async => null,
    );
    await expectLater(PalmSdkDiagnostics.read(), throwsFormatException);
  });
}
