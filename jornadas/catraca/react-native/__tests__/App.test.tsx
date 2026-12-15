import React from 'react';
import {
  DeviceEventEmitter,
  NativeModules,
  Text,
  TextInput,
  TouchableOpacity,
} from 'react-native';
import ReactTestRenderer, { act } from 'react-test-renderer';
import App from '../App';

let app: ReactTestRenderer.ReactTestRenderer;

async function render() {
  await act(async () => {
    app = ReactTestRenderer.create(<App />);
  });
}

function mockReader(execute: jest.Mock) {
  NativeModules.PalmSdk = {
    execute,
    cancel: jest.fn().mockResolvedValue(undefined),
    addListener: jest.fn(),
    removeListeners: jest.fn(),
  };
}

async function press(label: string) {
  const button = app.root
    .findAllByType(TouchableOpacity)
    .find(
      node =>
        node.props.accessibilityLabel === label ||
        node.findAllByType(Text).some(text => text.props.children === label),
    );
  expect(button).toBeDefined();
  expect(button?.props.disabled).not.toBe(true);
  await act(async () => button?.props.onPress());
}

afterEach(async () => {
  await act(async () => app?.unmount());
  delete NativeModules.PalmSdk;
  jest.useRealTimers();
});

test('starts reading automatically and resumes five seconds after granting access', async () => {
  jest.useFakeTimers({
    doNotFake: ['nextTick', 'queueMicrotask', 'setImmediate'],
  });
  const execute = jest
    .fn()
    .mockResolvedValueOnce({ status: 'identified', userId: 'person-1' })
    .mockImplementation(() => new Promise(() => {}));
  mockReader(execute);
  await render();
  expect(execute).toHaveBeenCalledWith('readPalm', {});
  expect(JSON.stringify(app.toJSON())).toContain('Acesso liberado');

  await act(async () => jest.advanceTimersByTime(4999));
  expect(execute).toHaveBeenCalledTimes(1);
  await act(async () => jest.advanceTimersByTime(1));
  expect(execute).toHaveBeenCalledTimes(2);
});

test('shows denied access for an unregistered palm', async () => {
  mockReader(jest.fn().mockRejectedValue({ code: 'NOT_ENROLLED' }));
  await render();
  expect(JSON.stringify(app.toJSON())).toContain('Acesso não permitido');
});

test('rejects an identification without a user ID', async () => {
  mockReader(
    jest.fn().mockResolvedValue({ status: 'identified', userId: ' ' }),
  );
  await render();
  expect(JSON.stringify(app.toJSON())).toContain(
    'O leitor devolveu um resultado inválido.',
  );
});

test('submits the identification form and shows the SDK registration result', async () => {
  const execute = jest.fn((operation: string) =>
    operation === 'readPalm'
      ? new Promise(() => {})
      : Promise.resolve({
          status: 'enrolled',
          userId: 'person-2',
          userName: 'Ana Silva',
        }),
  );
  mockReader(execute);
  await render();

  await press('Novo registro');
  await press('Dispositivo');
  const inputs = app.root.findAllByType(TextInput);
  await act(async () => {
    inputs[0].props.onChangeText('Ana Silva');
    inputs[1].props.onChangeText('ana@example.com');
    inputs[2].props.onChangeText('(11) 99999-0000');
  });
  await press('Confirmar');
  expect(execute).toHaveBeenCalledWith('enrollByTerminal', {
    name: 'Ana Silva',
    email: 'ana@example.com',
    phone: '11999990000',
  });
  const result = JSON.stringify(app.toJSON());
  expect(result).toContain('Biometria registrada');
  expect(result).toContain('person-2');
});

test('shows QR instructions after the SDK reports that the palm is connected', async () => {
  const execute = jest.fn(() => new Promise(() => {}));
  mockReader(execute);
  await render();

  await press('Novo registro');
  await press('Qr Code');
  expect(execute).toHaveBeenCalledWith('enrollByQrCode', {});
  expect(JSON.stringify(app.toJSON())).toContain('Posicione sua mão');
  await act(async () => DeviceEventEmitter.emit('PalmPhase', { phase: 'qr' }));
  expect(JSON.stringify(app.toJSON())).toContain('Palma conectada');
  await press('Cancelar');
  expect(execute.mock.calls).toHaveLength(3);
});

test('opens system information from settings and displays live module values', async () => {
  mockReader(
    jest.fn((operation: string) =>
      operation === 'readPalm'
        ? new Promise(() => {})
        : Promise.resolve({ serialNumber: 'SERIAL-42', sdkVersion: '1.1.0' }),
    ),
  );
  await render();
  await press('Configurações');
  await press('Informações do sistema');
  const result = JSON.stringify(app.toJSON());
  expect(result).toContain('SERIAL-42');
  expect(result).toContain('1.1.0');
});
