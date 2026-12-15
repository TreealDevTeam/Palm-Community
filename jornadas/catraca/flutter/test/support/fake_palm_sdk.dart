import 'dart:async';

import 'package:flutter/services.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';
import 'package:palm_treeal_sdk/features/success/domain/identification.dart';

class FakePalmSdk extends PalmSdk {
  Completer<Map<String, dynamic>>? pending;
  void Function(String)? phase;
  String? method;
  RegistrationInput? input;
  int cancellations = 0;

  @override
  Future<Map<String, dynamic>> run(
    String method, {
    RegistrationInput? input,
    void Function(String)? onPhase,
  }) {
    this.method = method;
    this.input = input;
    phase = onPhase;
    pending = Completer<Map<String, dynamic>>();
    onPhase?.call('palm');
    return pending!.future;
  }

  void complete({String status = 'enrolled'}) {
    lastIdentification = const Identification(
      name: 'Ana Maria',
      document: '',
      id: 'real-user-123',
    );
    pending!.complete({
      'status': status,
      'userId': 'real-user-123',
      'userName': 'Ana Maria',
    });
  }

  void fail(String code) =>
      pending!.completeError(PlatformException(code: code));

  @override
  Future<void> cancel() async {
    cancellations++;
    if (pending != null && !pending!.isCompleted) fail('CANCELLED');
  }
}
