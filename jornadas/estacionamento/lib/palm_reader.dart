import 'package:flutter/services.dart';

typedef PalmIdentity = ({String id, String name, bool alreadyEnrolled});

class PalmReader {
  const PalmReader();

  static const _channel = MethodChannel('id.treeal.palm/sdk');
  static const _key = String.fromEnvironment('TREEAL_API_KEY');
  static const _secret = String.fromEnvironment('TREEAL_API_SECRET');

  bool get isConfigured =>
      _key.trim().isNotEmpty && _secret.trim().isNotEmpty;

  Future<Map<String, Object?>> getModuleInfo() async {
    final data = await _channel.invokeMapMethod<String, Object?>(
      'getModuleInfo',
      {'apiKey': _key, 'apiSecret': _secret},
    );
    if (data == null) throw PlatformException(code: 'INVALID_RESPONSE');
    return data;
  }

  Future<PalmIdentity?> identify() async {
    try {
      return await _readIdentity('readPalm', const {'identified'});
    } on PlatformException catch (error) {
      if (error.code == 'NOT_ENROLLED') return null;
      rethrow;
    }
  }

  Future<PalmIdentity> enroll(String name) => _readIdentity(
    'enrollByTerminal',
    const {'enrolled', 'alreadyEnrolled'},
    name: name,
  );

  Future<void> cancel() => _channel.invokeMethod<void>('cancel');

  Future<PalmIdentity> _readIdentity(
    String method,
    Set<String> statuses, {
    String? name,
  }) async {
    final data = await _channel.invokeMapMethod<String, Object?>(method, {
      'apiKey': _key,
      'apiSecret': _secret,
      'name': ?name,
    });
    final id = data?['userId'];
    final userName = data?['userName'];
    if (!statuses.contains(data?['status']) ||
        id is! String ||
        id.trim().isEmpty ||
        (userName != null && userName is! String)) {
      throw PlatformException(code: 'INVALID_RESPONSE');
    }
    return (
      id: id,
      name: (userName as String? ?? '').trim(),
      alreadyEnrolled: data?['status'] == 'alreadyEnrolled',
    );
  }
}
