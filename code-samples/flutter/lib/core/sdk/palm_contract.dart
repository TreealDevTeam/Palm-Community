import 'package:palm_treeal_sdk/features/success/domain/identification.dart';

enum PalmOperation {
  identify('readPalm'),
  enrollByTerminal('enrollByTerminal'),
  enrollByQrCode('enrollByQrCode');

  const PalmOperation(this.channelMethod);
  final String channelMethod;

  bool get isEnrollment => this != identify;
}

enum PalmPhase { initializing, palm, qr }

enum PalmOutcome { identified, enrolled, alreadyEnrolled }

enum PalmFailureKind {
  notConfigured,
  notEnrolled,
  timeout,
  cancelled,
  quality,
  api,
  busy,
  invalidInput,
  invalidResponse,
  unavailable,
}

class PalmResult {
  const PalmResult({required this.outcome, required this.identification});

  final PalmOutcome outcome;
  final Identification identification;

  factory PalmResult.decode(
    PalmOperation operation,
    Map<String, dynamic> data,
  ) {
    final outcome = switch (data['status']) {
      'identified' when operation == PalmOperation.identify =>
        PalmOutcome.identified,
      'enrolled' when operation.isEnrollment => PalmOutcome.enrolled,
      'alreadyEnrolled' when operation.isEnrollment =>
        PalmOutcome.alreadyEnrolled,
      _ => throw const FormatException('Invalid palm operation status'),
    };
    final id = data['userId'];
    final name = data['userName'];
    if (id is! String ||
        id.trim().isEmpty ||
        (name != null && name is! String)) {
      throw const FormatException('Invalid palm identity');
    }
    return PalmResult(
      outcome: outcome,
      identification: Identification(
        id: id,
        name: name as String? ?? '',
        document: '',
      ),
    );
  }
}

class PalmFailure implements Exception {
  const PalmFailure({
    required this.operation,
    required this.code,
    this.errorCode,
    this.vendorCode,
    this.httpStatusCode,
  });

  final PalmOperation operation;
  final String code;
  final int? errorCode;
  final int? vendorCode;
  final int? httpStatusCode;

  PalmFailureKind get kind => switch (code) {
    'NOT_CONFIGURED' => PalmFailureKind.notConfigured,
    'NOT_ENROLLED' => PalmFailureKind.notEnrolled,
    'OPERATION_TIMEOUT' => PalmFailureKind.timeout,
    'CANCELLED' => PalmFailureKind.cancelled,
    'QUALITY_FAILED' => PalmFailureKind.quality,
    'API_ERROR' => PalmFailureKind.api,
    'OPERATION_IN_PROGRESS' || 'DEVICE_BUSY' => PalmFailureKind.busy,
    'INVALID_INPUT' => PalmFailureKind.invalidInput,
    'INVALID_RESPONSE' => PalmFailureKind.invalidResponse,
    _ => PalmFailureKind.unavailable,
  };

  @override
  String toString() =>
      'PalmFailure(operation: ${operation.name}, code: $code, '
      'errorCode: $errorCode, vendorCode: $vendorCode, '
      'httpStatusCode: $httpStatusCode)';
}
