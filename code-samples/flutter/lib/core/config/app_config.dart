import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppFlavor { dev, stg, prod }

class AppConfig {
  const new({required this.flavor, required this.enableLogs});

  final AppFlavor flavor;
  final bool enableLogs;
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError(
    'appConfigProvider precisa de override no ProviderScope',
  ),
);
