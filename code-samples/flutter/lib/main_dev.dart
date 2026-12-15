import 'package:palm_treeal_sdk/bootstrap.dart';
import 'package:palm_treeal_sdk/core/config/app_config.dart';

Future<void> main() =>
    bootstrap(const AppConfig(flavor: AppFlavor.dev, enableLogs: true));
