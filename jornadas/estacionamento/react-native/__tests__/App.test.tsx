/**
 * @format
 */

import React from 'react';
import {AccessibilityInfo, NativeModules, Text, TextInput, TouchableOpacity} from 'react-native';
import ReactTestRenderer from 'react-test-renderer';
import App from '../App';

jest.setTimeout(30000);

test('cadastra a placa e a recupera ao reconhecer a mesma palma', async () => {
  const motion = jest.spyOn(AccessibilityInfo, 'isReduceMotionEnabled')
    .mockResolvedValue(true);
  const plates = new Map<string, string>();
  const execute = jest.fn()
    .mockRejectedValueOnce({code: 'NOT_ENROLLED'})
    .mockResolvedValueOnce({status: 'enrolled', userId: 'palm-1', userName: 'Ana Lima'})
    .mockResolvedValueOnce({status: 'identified', userId: 'palm-1', userName: 'Ana Lima'});
  NativeModules.PalmSdk = {
    addListener: jest.fn(),
    removeListeners: jest.fn(),
    execute,
    getVehiclePlate: jest.fn(async (id: string) => plates.get(id)),
    saveVehiclePlate: jest.fn(async (id: string, plate: string) => {
      plates.set(id, plate);
    }),
  };
  let app: ReactTestRenderer.ReactTestRenderer | undefined;
  try {
    await ReactTestRenderer.act(async () => {
      app = ReactTestRenderer.create(<App />);
    });
    const view = app!;
    const button = (label: string) => view.root.findAllByType(TouchableOpacity)
      .find(node => node.findAllByType(Text).some(text => String(text.props.children).startsWith(label)))!;
    const press = (label: string) => ReactTestRenderer.act(async () => {
      button(label).props.onPress();
    });

    await press('Escanear palma');
    const fields = view.root.findAllByType(TextInput);
    await ReactTestRenderer.act(async () => {
      fields.find(field => field.props.accessibilityLabel === 'Nome')!.props.onChangeText('Ana Lima');
      fields.find(field => field.props.accessibilityLabel === 'Placa do veículo')!.props.onChangeText('abc1234');
    });
    await press('Confirmar');
    expect(plates.get('palm-1')).toBe('ABC-1234');
    await press('Confirmar acesso');
    expect(view.root.findAllByType(Text).some(text => text.props.children === 'Acesso liberado')).toBe(true);
    await press('Finalizar');

    await press('Escanear palma');
    expect(view.root.findAllByType(TextInput)).toHaveLength(0);
    expect(view.root.findAllByType(Text).some(text => text.props.children === 'ABC-1234')).toBe(true);
    expect(NativeModules.PalmSdk.saveVehiclePlate).toHaveBeenCalledTimes(1);
  } finally {
    await ReactTestRenderer.act(async () => app?.unmount());
    delete NativeModules.PalmSdk;
    motion.mockRestore();
  }
});
