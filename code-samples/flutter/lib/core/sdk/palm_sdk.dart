import 'dart:async';

import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';
import 'package:palm_treeal_sdk/features/success/domain/identification.dart';

final palmSdkProvider = Provider<PalmSdk>((ref) => PalmSdk());

final palmModuleInfoProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
      final sdk = ref.watch(palmSdkProvider);
      if (sdk.apiKey.isEmpty || sdk.apiSecret.isEmpty) return null;
      var finished = false;
      ref.onDispose(() {
        if (!finished) unawaited(sdk.cancel());
      });
      try {
        return await sdk.run('getModuleInfo');
      } finally {
        finished = true;
      }
    });

class PalmSdk {
  PalmSdk({
    this.apiKey = const String.fromEnvironment('TREEAL_API_KEY'),
    this.apiSecret = const String.fromEnvironment('TREEAL_API_SECRET'),
    this.channel = const MethodChannel('id.treeal.palm/sdk'),
  });

  final String apiKey;
  final String apiSecret;
  final MethodChannel channel;
  Identification? lastIdentification;
  int _sequence = 0;
  bool _active = false;

  Future<PalmResult> execute(
    PalmOperation operation, {
    RegistrationInput? input,
    void Function(PalmPhase)? onPhase,
  }) async {
    if (operation == PalmOperation.enrollByTerminal &&
        (input == null || !input.isValid)) {
      throw PalmFailure(operation: operation, code: 'INVALID_INPUT');
    }
    try {
      final data = await run(
        operation.channelMethod,
        input: input,
        onPhase: (value) {
          final phase = switch (value) {
            'palm' => PalmPhase.palm,
            'qr' => PalmPhase.qr,
            _ => null,
          };
          if (phase != null) onPhase?.call(phase);
        },
      );
      final result = PalmResult.decode(operation, data);
      lastIdentification = result.identification;
      return result;
    } on PlatformException catch (error) {
      final details = error.details;
      int? number(String key) {
        final value = details is Map ? details[key] : null;
        return value is int ? value : null;
      }

      throw PalmFailure(
        operation: operation,
        code: error.code,
        errorCode: number('errorCode'),
        vendorCode: number('vendorCode'),
        httpStatusCode: number('httpStatusCode'),
      );
    } on MissingPluginException {
      throw PalmFailure(operation: operation, code: 'UNSUPPORTED_PLATFORM');
    } on FormatException {
      lastIdentification = null;
      throw PalmFailure(operation: operation, code: 'INVALID_RESPONSE');
    } on TypeError {
      lastIdentification = null;
      throw PalmFailure(operation: operation, code: 'INVALID_RESPONSE');
    }
  }

  Future<String> readQrCode() async {
    final result = await run('readQrCode');
    final text = result['scanCode'];
    if (text is! String) throw const FormatException('Missing QR content');
    return text;
  }

  Future<Map<String, dynamic>> run(
    String method, {
    RegistrationInput? input,
    void Function(String)? onPhase,
  }) async {
    if (_active) throw PlatformException(code: 'OPERATION_IN_PROGRESS');
    if (method != 'getModuleInfo') lastIdentification = null;
    if (apiKey.trim().isEmpty || apiSecret.trim().isEmpty) {
      throw PlatformException(code: 'NOT_CONFIGURED');
    }
    _active = true;
    final id = '${++_sequence}';
    channel.setMethodCallHandler((call) async {
      if (call.method == 'phase' &&
          call.arguments is Map &&
          (call.arguments as Map)['operationId'] == id) {
        onPhase?.call((call.arguments as Map)['phase'] as String);
      }
    });
    try {
      final data = await channel.invokeMapMethod<String, dynamic>(method, {
        'apiKey': apiKey,
        'apiSecret': apiSecret,
        'operationId': id,
        if (input != null) ...{
          'name': input.name,
          'email': input.email,
          'phone': input.phone.replaceAll(' ', ''),
        },
      });
      if (data == null) throw const FormatException('Missing SDK result');
      if (data['userId'] case final String userId when userId.isNotEmpty) {
        lastIdentification = Identification(
          id: userId,
          name: data['userName'] as String? ?? '',
          document: '', // The SDK does not return a document number.
        );
      } else if (method != 'getModuleInfo' && method != 'readQrCode') {
        throw const FormatException('Missing SDK identity');
      }
      return data;
    } finally {
      channel.setMethodCallHandler(null);
      _active = false;
    }
  }

  Future<void> cancel() async {
    if (!_active) return;
    try {
      await channel.invokeMethod<void>('cancel');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
