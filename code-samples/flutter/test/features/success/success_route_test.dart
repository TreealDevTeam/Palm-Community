import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:palm_treeal_sdk/app/router/routes.dart';
import 'package:palm_treeal_sdk/features/success/presentation/success_page.dart';

import '../../support/pump_app.dart';

void main() {
  for (final route in [Routes.success, Routes.registerDone]) {
    testWidgets('success route $route rejects a missing result', (
      tester,
    ) async {
      await pumpApp(tester);
      final context = tester.element(find.text('Welcome to Palm Terminal'));
      GoRouter.of(context).go(route);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SuccessPage), findsNothing);
      expect(find.text('Welcome to Palm Terminal'), findsOneWidget);
    });
  }
}
