import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/features/gov/presentation/gov_service_menu.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('Long name on narrow screen, reduced motion = $reduced', (
      tester,
    ) async {
      const name = 'Maria Aparecida de Souza Oliveira dos Santos';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: SizedBox(
                width: 288,
                child: SingleChildScrollView(
                  child: GovServiceMenu(
                    name: name,
                    onAppointment: () {},
                    onMedications: () {},
                    onExams: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final label = find.text(name);
      final opacity = find.ancestor(of: label, matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(opacity.first).opacity, reduced ? 1 : 0);
      await tester.pumpAndSettle();
      expect(tester.widget<Opacity>(opacity.first).opacity, 1);
      expect(tester.getSize(label).height, greaterThan(40));
      expect(find.text('Serviços do SUS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
