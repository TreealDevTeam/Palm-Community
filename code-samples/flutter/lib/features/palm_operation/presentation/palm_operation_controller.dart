import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:palm_treeal_sdk/core/error/error_reporter.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';

class PalmOperationState {
  const PalmOperationState({
    this.phase = PalmPhase.initializing,
    this.running = false,
    this.failure,
    this.result,
  });

  final PalmPhase phase;
  final bool running;
  final PalmFailure? failure;
  final PalmResult? result;
}

class PalmOperationController extends ChangeNotifier {
  PalmOperationController({
    required this.sdk,
    required this.operation,
    this.input,
    this.reporter = reportError,
  });

  final PalmSdk sdk;
  final PalmOperation operation;
  final RegistrationInput? input;
  final ErrorReporter reporter;
  PalmOperationState _state = const PalmOperationState();
  bool _disposed = false;
  bool _leaving = false;

  PalmOperationState get state => _state;

  void _emit(PalmOperationState value) {
    if (_disposed || _leaving) return;
    _state = value;
    notifyListeners();
  }

  Future<void> run() async {
    if (_disposed || _leaving || _state.running || _state.result != null) {
      return;
    }
    _emit(const PalmOperationState(running: true));
    try {
      final result = await sdk.execute(
        operation,
        input: input,
        onPhase: (phase) =>
            _emit(PalmOperationState(phase: phase, running: true)),
      );
      _emit(PalmOperationState(phase: _state.phase, result: result));
    } catch (error, stack) {
      if (_disposed || _leaving) return;
      final failure = error is PalmFailure
          ? error
          : PalmFailure(operation: operation, code: 'UNAVAILABLE');
      _emit(PalmOperationState(phase: _state.phase, failure: failure));
      reporter(failure, error is PalmFailure ? null : stack);
    }
  }

  Future<void> cancel() async {
    if (_disposed || _leaving) return;
    _leaving = true;
    if (_state.running) await sdk.cancel();
    if (_disposed) return;
    _state = PalmOperationState(phase: _state.phase);
    notifyListeners();
  }

  @override
  void dispose() {
    final cancelPending = !_leaving && _state.running;
    _disposed = true;
    _leaving = true;
    if (cancelPending) unawaited(sdk.cancel());
    super.dispose();
  }
}
