import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treeal_palm_estacionamento/main.dart';
import 'package:treeal_palm_estacionamento/vehicle_plate_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('repositório local envia a placa e o ID para o Android', () async {
    const channel = MethodChannel('com.treeal.parking/vehicle_plates');
    const repository = PosVehiclePlateRepository();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'find' ? 'ABC1D23' : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await repository.save('motorista-1', 'ABC1D23');
    expect(await repository.findByUserId('motorista-1'), 'ABC1D23');
    expect(calls.map((call) => call.method), ['save', 'find']);
    expect(calls[0].arguments, {'userId': 'motorista-1', 'plate': 'ABC1D23'});
    expect(calls[1].arguments, {'userId': 'motorista-1'});
  });

  test('normaliza placas válidas e rejeita placas inválidas', () {
    expect(normalizePlate(' abc-1234 '), 'ABC1234');
    expect(normalizePlate('abc1d23'), 'ABC1D23');
    expect(normalizePlate('ABC-1D23'), isNull);
  });

  testWidgets('identifica, cadastra e recupera o cadastro pelo ID PALM', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const palm = MethodChannel('id.treeal.palm/sdk');
    const parking = MethodChannel('com.treeal.parking/vehicle_plates');
    final messenger = tester.binding.defaultBinaryMessenger;
    final profiles = <String, Map<String, Object?>>{
      'known': {'name': 'Marina Costa', 'plate': 'PAL4M26'},
    };
    final pendingRead = Completer<Map<String, Object?>>();
    var reads = -1;
    messenger.setMockMethodCallHandler(palm, (call) async {
      if (call.method == 'cancel') {
        pendingRead.completeError(PlatformException(code: 'CANCELLED'));
        return null;
      }
      if (call.method == 'enrollByTerminal') {
        expect(call.arguments['name'], 'Ana Lima');
        return {'status': 'enrolled', 'userId': 'new', 'userName': 'Ana Lima'};
      }
      expect(call.method, 'readPalm');
      return switch (reads++) {
        -1 => await pendingRead.future,
        0 => throw PlatformException(code: 'OPERATION_TIMEOUT'),
        1 => throw PlatformException(
          code: 'API_ERROR',
          details: {'httpStatusCode': 403},
        ),
        2 => {
          'status': 'identified',
          'userId': 'known',
          'userName': 'Marina Costa',
        },
        3 => throw PlatformException(code: 'NOT_ENROLLED'),
        5 => {
          'status': 'identified',
          'userId': 'other',
          'userName': 'Rui Santos',
        },
        6 => throw PlatformException(
          code: 'DEVICE_NOT_READY',
          details: {'errorCode': 107},
        ),
        _ => {'status': 'identified', 'userId': 'new', 'userName': 'Ana Lima'},
      };
    });
    messenger.setMockMethodCallHandler(parking, (call) async {
      final arguments = Map<String, Object?>.from(call.arguments as Map);
      final userId = arguments['userId'] as String;
      if (call.method == 'findProfile') return profiles[userId];
      expect(call.method, 'saveProfile');
      expect(userId, 'new');
      profiles[userId] = {
        'name': arguments['name'],
        'plate': arguments['plate'],
      };
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(palm, null);
      messenger.setMockMethodCallHandler(parking, null);
    });
    await tester.pumpWidget(const ParkingApp());

    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> scan() => tap('Ler palma');

    final start = find.text('Ler palma');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    expect(find.text('Posicione sua mão'), findsOneWidget);
    expect(find.text('Leitor ativo · aguardando sua mão'), findsOneWidget);
    await tap('Cancelar');
    expect(find.text('Ler palma'), findsOneWidget);

    await scan();
    expect(find.textContaining('Tempo de leitura esgotado'), findsOneWidget);
    expect(find.text('Cadastre seu acesso'), findsNothing);
    await scan();
    expect(find.textContaining('HTTP 403'), findsOneWidget);
    await scan();
    expect(find.text('Palma identificada'), findsOneWidget);
    expect(find.text('Marina Costa'), findsOneWidget);
    expect(find.text('PAL4M26'), findsOneWidget);
    expect(find.textContaining('Leitura da palma · '), findsOneWidget);
    expect(find.textContaining('Cadastro · '), findsNothing);
    await tap('Confirmar acesso');
    expect(find.text('Acesso liberado'), findsOneWidget);
    expect(find.textContaining('Confirmação de acesso · '), findsOneWidget);
    await tap('Nova identificação');
    expect(find.textContaining(' ms'), findsNothing);

    await scan();
    expect(find.text('Cadastre seu acesso'), findsOneWidget);
    await tap('Cadastrar e continuar');
    expect(find.text('Informe seu nome.'), findsOneWidget);
    expect(find.text('Informe a placa do veículo.'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ' Ana Lima ');
    await tester.enterText(fields.at(1), 'Demo 042');
    await tap('Cadastrar e continuar');
    expect(find.text('Ana Lima'), findsOneWidget);
    expect(find.text('Demo 042'), findsOneWidget);
    expect(find.textContaining('Cadastro · '), findsOneWidget);
    await tap('Confirmar acesso');
    expect(find.text('Acesso liberado'), findsOneWidget);
    expect(find.text('Ana Lima'), findsOneWidget);
    await tap('Nova identificação');
    await scan();
    expect(find.text('Ana Lima'), findsOneWidget);
    expect(find.text('Demo 042'), findsOneWidget);
    await tap('Voltar ao início');
    await scan();
    expect(find.text('Palma identificada'), findsOneWidget);
    expect(find.text('Rui Santos'), findsOneWidget);
    expect(find.text('Não vinculada'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    await tap('Voltar ao início');
    await scan();
    expect(find.textContaining('ativação pendente'), findsOneWidget);
    expect(find.textContaining('DEVICE_NOT_READY · 107'), findsOneWidget);
  });
}
