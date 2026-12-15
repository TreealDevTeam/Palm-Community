import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PalmLibraryStatus { present, missing, incompatible }

final class PalmSdkDiagnostics {
  const PalmSdkDiagnostics({
    required this.treeal,
    required this.tencent,
    required this.applicationVersion,
  });

  final PalmLibraryStatus treeal;
  final PalmLibraryStatus tencent;
  final String applicationVersion;

  static const channel = MethodChannel('id.treeal.palm/diagnostics');

  static Future<PalmSdkDiagnostics> read() async {
    final data = await channel.invokeMapMethod<String, dynamic>('getStatus');
    if (data == null) throw const FormatException('Missing SDK diagnostics');
    return PalmSdkDiagnostics(
      treeal: PalmLibraryStatus.values.byName(data['treeal'] as String),
      tencent: PalmLibraryStatus.values.byName(data['tencent'] as String),
      applicationVersion: data['applicationVersion'] as String,
    );
  }
}

final palmSdkDiagnosticsProvider =
    FutureProvider.autoDispose<PalmSdkDiagnostics>(
      (ref) => PalmSdkDiagnostics.read(),
    );
