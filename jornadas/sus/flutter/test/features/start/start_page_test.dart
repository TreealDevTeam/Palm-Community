import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/features/start/presentation/widgets/start_actions.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('mostra boas-vindas e as duas ações', (tester) async {
    await pumpApp(tester);

    expect(find.text('Welcome to Palm Terminal'), findsOneWidget);
    expect(find.text('Scan palm'), findsOneWidget);
    expect(find.text('New record'), findsOneWidget);
    expect(find.byType(StartActions), findsOneWidget);
  });
}
