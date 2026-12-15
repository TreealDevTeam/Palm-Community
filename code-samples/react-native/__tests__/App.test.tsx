/**
 * @format
 */

import React from 'react';
import ReactTestRenderer from 'react-test-renderer';
import {NativeModules, Text, TouchableOpacity} from 'react-native';

const execute = jest.fn();
const cancel = jest.fn().mockResolvedValue(undefined);
NativeModules.PalmSdk = {
  execute, cancel, addListener: jest.fn(), removeListeners: jest.fn(),
};
const App = jest.requireActual<typeof import('../App')>('../App').default;

test('renders correctly', async () => {
  let app: ReactTestRenderer.ReactTestRenderer | undefined;
  await ReactTestRenderer.act(() => {
    app = ReactTestRenderer.create(<App />);
  });
  await ReactTestRenderer.act(() => app?.unmount());
});

test('settings reads standalone QR, cancels a pending scan and displays module data', async () => {
  let app!: ReactTestRenderer.ReactTestRenderer;
  const press = async (title: string) => {
    const button = app.root.findAllByType(TouchableOpacity).find(item =>
      item.props.accessibilityLabel === title ||
      item.findAllByType(Text).some(text => text.props.children === title),
    );
    expect(button).toBeDefined();
    await ReactTestRenderer.act(async () => { button!.props.onPress(); });
  };
  await ReactTestRenderer.act(async () => { app = ReactTestRenderer.create(<App />); });
  await press('Configurações');
  execute.mockResolvedValueOnce({scanCode: 'QR-123'});
  await press('Ler QR Code');
  expect(execute).toHaveBeenLastCalledWith('readQrCode', {});
  expect(app.root.findByProps({children: 'QR-123'})).toBeDefined();
  await press('Voltar');
  expect(cancel).not.toHaveBeenCalled();
  execute.mockReturnValueOnce(new Promise(() => {}));
  await press('Ler QR Code');
  await press('Voltar');
  expect(cancel).toHaveBeenCalledTimes(1);
  execute.mockResolvedValueOnce({sdkVersion: 'test-sdk', serialNumber: 'pos-123'});
  await press('Informações do sistema');
  expect(execute).toHaveBeenLastCalledWith('getModuleInfo', {});
  expect(app.root.findByProps({children: 'pos-123'})).toBeDefined();
  expect(app.root.findByProps({children: 'test-sdk'})).toBeDefined();
  await ReactTestRenderer.act(async () => app.unmount());
});
