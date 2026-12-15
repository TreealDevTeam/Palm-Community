import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';

import '../../support/fake_palm_sdk.dart';

import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_qr_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_form_page.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_options_page.dart';
import 'package:palm_treeal_sdk/features/scan/presentation/scan_page.dart';
import 'package:palm_treeal_sdk/features/success/presentation/success_page.dart';

import '../../support/pump_app.dart';

Future<void> settle(WidgetTester tester, Duration duration) async {
  await tester.pump();
  await tester.pump(duration);
}

Future<void> fillForm(WidgetTester tester) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'Ana Maria');
  await tester.enterText(fields.at(1), 'ana@empresa.com');
  await tester.enterText(fields.at(2), '43996532604');
  await tester.pump();
}

String textOf(WidgetTester tester, int index) =>
    tester.widget<TextField>(find.byType(TextField).at(index)).controller!.text;

void main() {
  testWidgets('percorre o cadastro completo pelo dispositivo', (tester) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);

    await tester.tap(find.text('New record'));
    await settle(tester, const Duration(seconds: 1));
    expect(find.byType(RegistrationOptionsPage), findsOneWidget);
    expect(
      find.text('Choose one of the registration methods below:'),
      findsOneWidget,
    );

    await tester.tap(find.text('Device'));
    await settle(tester, const Duration(seconds: 1));
    expect(find.byType(RegistrationFormPage), findsOneWidget);
    expect(sdk.method, 'readPalm');
    expect(sdk.cancellations, 1);

    await settle(tester, const Duration(seconds: 1));
    await fillForm(tester);
    await tester.tap(find.text('Confirm'));
    await settle(tester, const Duration(seconds: 1));
    expect(find.byType(ScanPage), findsOneWidget);
    expect(sdk.method, 'enrollByTerminal');
    expect(sdk.input?.name, 'Ana Maria');
    await settle(tester, const Duration(seconds: 7));
    expect(find.byType(SuccessPage), findsNothing);
    sdk.complete();
    await settle(tester, const Duration(seconds: 1));
    expect(find.byType(SuccessPage), findsOneWidget);
    expect(find.text('New registration'), findsOneWidget);

    await settle(tester, const Duration(seconds: 1));
    await tester.tap(find.textContaining('Finish'));
    await settle(tester, const Duration(seconds: 1));
    expect(find.text('Position your hand'), findsOneWidget);
  });

  testWidgets('QR Code captures the palm and waits for the phone', (
    tester,
  ) async {
    final sdk = FakePalmSdk();
    await pumpApp(tester, overrides: [palmSdkProvider.overrideWithValue(sdk)]);
    await tester.tap(find.text('New record'));
    await settle(tester, const Duration(seconds: 1));

    await tester.tap(find.text('QR Code'));
    await settle(tester, const Duration(seconds: 1));

    expect(find.byType(ScanPage), findsOneWidget);
    await settle(tester, const Duration(seconds: 7));
    expect(find.byType(RegistrationQrPage), findsNothing);
    expect(sdk.method, 'enrollByQrCode');
    sdk.phase!('qr');
    await settle(tester, const Duration(seconds: 1));
    expect(find.byType(RegistrationQrPage), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester, const Duration(seconds: 1));
    expect(find.text('Position your hand'), findsOneWidget);
  });

  testWidgets('cancela o cadastro e volta à tela inicial', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('New record'));
    await settle(tester, const Duration(seconds: 1));

    await tester.tap(find.text('Cancel'));
    await settle(tester, const Duration(seconds: 1));

    expect(find.byType(RegistrationOptionsPage), findsNothing);
    expect(find.text('Position your hand'), findsOneWidget);
  });

  group('formulário', () {
    Future<void> pumpForm(
      WidgetTester tester, {
      VoidCallback? onBack,
      ValueChanged<RegistrationInput>? onConfirm,
      VoidCallback? onTimeout,
    }) async {
      setTestView(tester);
      await pumpLocalized(
        tester,
        RegistrationFormPage(
          onBack: onBack,
          onConfirm: onConfirm,
          onTimeout: onTimeout,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
    }

    bool confirmEnabled(WidgetTester tester) =>
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed !=
        null;

    testWidgets('mostra os campos, os placeholders e a contagem', (
      tester,
    ) async {
      await pumpForm(tester);

      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('+55 (DDD) 0000-0000'), findsOneWidget);
      expect(find.text('39s'), findsOneWidget);
    });

    testWidgets('volta ao tocar na seta', (tester) async {
      var back = 0;
      await pumpForm(tester, onBack: () => back++);

      await tester.tap(find.byType(IconButton));

      expect(back, 1);
    });

    testWidgets('expira quando a contagem chega a zero', (tester) async {
      var timeouts = 0;
      await pumpForm(tester, onTimeout: () => timeouts++);

      await tester.pump(const Duration(seconds: 40));

      expect(timeouts, 1);
    });

    testWidgets('o nome aceita só letras, acentos e espaços', (tester) async {
      await pumpForm(tester);

      await tester.enterText(
        find.byType(TextField).at(0),
        'João-da Silva, Jr.! 9',
      );

      expect(textOf(tester, 0), 'Joãoda Silva Jr ');
    });

    testWidgets('o email é limpo e fica em minúsculas', (tester) async {
      await pumpForm(tester);

      await tester.enterText(
        find.byType(TextField).at(1),
        ' Ana <b>@Empresa.COM',
      );

      expect(textOf(tester, 1), 'anab@empresa.com');
    });

    testWidgets('o telefone aceita só números e já sai formatado', (
      tester,
    ) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(2), '(43) 99653-2604x');

      expect(textOf(tester, 2), '+55 43 996532604');
    });

    testWidgets('só habilita o botão com todos os dados válidos', (
      tester,
    ) async {
      await pumpForm(tester);
      final fields = find.byType(TextField);
      expect(confirmEnabled(tester), isFalse);

      await tester.enterText(fields.at(0), 'Ana Maria');
      await tester.enterText(fields.at(1), 'ana@empresa');
      await tester.enterText(fields.at(2), '43996532604');
      await tester.pump();
      expect(confirmEnabled(tester), isFalse);

      await tester.enterText(fields.at(1), 'ana@empresa.com');
      await tester.pump();
      expect(confirmEnabled(tester), isTrue);
    });

    testWidgets('confirma com os dados sanitizados', (tester) async {
      RegistrationInput? received;
      await pumpForm(tester, onConfirm: (input) => received = input);

      await fillForm(tester);
      await tester.tap(find.text('Confirm'));

      expect(received?.name, 'Ana Maria');
      expect(received?.email, 'ana@empresa.com');
      expect(received?.phone, '+55 43 996532604');
    });
  });
}
