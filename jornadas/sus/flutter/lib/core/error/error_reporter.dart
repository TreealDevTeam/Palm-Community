import 'package:flutter/foundation.dart';

typedef ErrorReporter = void Function(Object error, StackTrace? stack);

void _debugPrintReporter(Object error, StackTrace? stack) {
  debugPrint('Erro não tratado: $error\n$stack');
}

ErrorReporter errorReporter = _debugPrintReporter;

void reportError(Object error, StackTrace? stack) =>
    errorReporter(error, stack);
