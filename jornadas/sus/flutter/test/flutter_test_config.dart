import 'dart:async';

import 'package:palm_treeal_sdk/core/error/error_reporter.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  errorReporter = (error, stack) {};
  await testMain();
}
