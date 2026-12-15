import React, { useEffect, useRef, useState } from 'react';
import ScanScreen from './ScanScreen';
import CatracaScreens, { type Screen } from './CatracaScreens';
import {
  NativeEventEmitter,
  NativeModules,
  SafeAreaView,
  StatusBar,
  StyleSheet,
} from 'react-native';

type Identity = { userId: string; userName?: string };
type ModuleInfo = {
  serialNumber?: string;
  moduleAppVersion?: string;
  deviceRomVersion?: string;
  sdkVersion?: string;
};
type Operation = 'readPalm' | 'enrollByTerminal' | 'enrollByQrCode';

export default function App() {
  const palm = NativeModules.PalmSdk;
  const [screen, setScreen] = useState<Screen | 'start'>('start');
  const [locale, setLocale] = useState<'pt' | 'en'>('pt');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [identity, setIdentity] = useState<Identity | null>(null);
  const [phase, setPhase] = useState('palm');
  const [seconds, setSeconds] = useState(40);
  const [failure, setFailure] = useState('');
  const [moduleInfo, setModuleInfo] = useState<ModuleInfo | null>(null);
  const [loadingModule, setLoadingModule] = useState(false);
  const [leaving, setLeaving] = useState(false);
  const operation = useRef(0);
  const closing = useRef(false);
  const pt = locale === 'pt';

  useEffect(() => {
    if (!palm) return;
    const emitter = new NativeEventEmitter(palm);
    const sub = emitter.addListener('PalmPhase', event => {
      const phaseName = (event as { phase?: string } | undefined)?.phase;
      if (!closing.current && (phaseName === 'palm' || phaseName === 'qr'))
        setPhase(phaseName);
    });
    return () => sub.remove();
  }, [palm]);
  useEffect(() => {
    if (screen !== 'form' && screen !== 'notEnrolled' && screen !== 'error')
      return;
    let remaining = screen === 'form' ? 40 : 5;
    setSeconds(remaining);
    const timer = setInterval(() => {
      remaining -= 1;
      setSeconds(remaining);
      if (remaining <= 0) {
        clearInterval(timer);
        setScreen('start');
      }
    }, 1000);
    return () => clearInterval(timer);
  }, [screen]);

  const t = (ptText: string, enText: string) => (pt ? ptText : enText);
  const run = async (
    op: Operation,
    input?: { name: string; email: string; phone: string },
  ) => {
    const token = ++operation.current;
    setPhase(op === 'enrollByTerminal' ? 'preparing' : 'palm');
    setFailure('');
    try {
      if (!palm) throw { code: 'READER_UNAVAILABLE' };
      const result = await palm.execute(op, input || {});
      if (token !== operation.current) return;
      const validStatus =
        op === 'readPalm'
          ? result?.status === 'identified'
          : result?.status === 'enrolled' ||
            result?.status === 'alreadyEnrolled';
      if (
        !validStatus ||
        typeof result.userId !== 'string' ||
        !result.userId.trim() ||
        (result.userName !== undefined && typeof result.userName !== 'string')
      ) {
        throw { code: 'INVALID_RESULT' };
      }
      setIdentity(result);
      setScreen(
        op === 'readPalm'
          ? 'granted'
          : result.status === 'alreadyEnrolled'
          ? 'success'
          : 'done',
      );
    } catch (error) {
      if (token !== operation.current) return;
      const code =
        (error as { code?: string } | null)?.code ?? 'DEVICE_NOT_READY';
      setFailure(code);
      if (op === 'readPalm') {
        setScreen(code === 'NOT_ENROLLED' ? 'denied' : 'accessError');
      } else {
        setScreen(code === 'NOT_ENROLLED' ? 'notEnrolled' : 'error');
      }
    }
  };

  useEffect(() => {
    if (screen === 'start') run('readPalm');
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [screen]);

  useEffect(() => {
    if (screen !== 'granted') return;
    const timeout = setTimeout(() => setScreen('start'), 5000);
    return () => clearTimeout(timeout);
  }, [screen]);

  const leaveReader = async (destination: Screen | 'start') => {
    if (closing.current) return;
    closing.current = true;
    ++operation.current;
    setLeaving(true);
    try {
      await palm?.cancel();
      setIdentity(null);
      setScreen(destination);
    } catch {
      setFailure('DEVICE_NOT_READY');
      setScreen('accessError');
    } finally {
      setLeaving(false);
      closing.current = false;
    }
  };

  useEffect(() => {
    if (screen !== 'system' || !palm) return;
    let current = true;
    setModuleInfo(null);
    setLoadingModule(true);
    const loadModule = async () => {
      try {
        const info = await palm.execute('getModuleInfo', {});
        if (current) setModuleInfo(info);
      } catch {
        if (current) setModuleInfo(null);
      } finally {
        if (current) setLoadingModule(false);
      }
    };
    loadModule();
    return () => {
      current = false;
    };
  }, [palm, screen]);

  const startOperation = (
    op: Operation,
    input?: { name: string; email: string; phone: string },
  ) => {
    setScreen(op === 'enrollByQrCode' ? 'qr' : 'loading');
    run(op, input);
  };

  const readerMessage = () => {
    if (failure === 'NOT_CONFIGURED')
      return t(
        'Credenciais do leitor não configuradas.',
        'Reader credentials are missing.',
      );
    if (failure === 'READER_UNAVAILABLE')
      return t(
        'Leitor disponível apenas no Android POS.',
        'The reader is available on Android POS.',
      );
    if (failure.includes('TIMEOUT'))
      return t('O tempo da leitura terminou.', 'The scan timed out.');
    if (failure.includes('QUALITY'))
      return t(
        'A leitura da palma não teve qualidade suficiente.',
        'The palm scan quality was too low.',
      );
    if (failure === 'INVALID_RESULT')
      return t(
        'O leitor devolveu um resultado inválido.',
        'The reader returned an invalid result.',
      );
    return t(
      'Verifique a conexão com o leitor.',
      'Check the reader connection.',
    );
  };

  const home = () => {
    setIdentity(null);
    setScreen('start');
  };
  const fields = [
    {
      label: t('Nome', 'Name'),
      placeholder: t('Informe o nome completo', 'Enter your full name'),
      value: name,
      change: (value: string) =>
        setName(value.replace(/[^\p{L} ]/gu, '').slice(0, 80)),
    },
    {
      label: 'Email',
      placeholder: t('Insira o email', 'Enter your email'),
      value: email,
      change: setEmail,
      keyboard: 'email-address' as const,
    },
    {
      label: t('Telefone', 'Phone'),
      placeholder: '+55 (DDD) 0000-0000',
      value: phone,
      change: (value: string) =>
        setPhone(value.replace(/\D/g, '').slice(0, 11)),
      keyboard: 'phone-pad' as const,
    },
  ];
  const backgroundColor = [
    'start',
    'accessError',
    'granted',
    'denied',
    'options',
    'qr',
    'loading',
  ].includes(screen)
    ? '#0E2010'
    : ['settings', 'general', 'system'].includes(screen)
    ? '#FFFFFF'
    : '#F5F5F5';

  return (
    <SafeAreaView style={[styles.safe, { backgroundColor }]}>
      <StatusBar hidden />
      {screen === 'start' ? (
        <ScanScreen
          portuguese={pt}
          leaving={leaving}
          onSettings={() => leaveReader('settings')}
          onRegister={() => leaveReader('options')}
        />
      ) : (
        <CatracaScreens
          key={screen}
          screen={screen === 'loading' && phase === 'palm' ? 'qr' : screen}
          t={t}
          phase={phase}
          failure={readerMessage()}
          leaving={leaving}
          seconds={seconds}
          identity={identity}
          fields={fields}
          canSubmit={
            !!name.trim() &&
            /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) &&
            phone.length >= 10
          }
          loadingModule={loadingModule}
          moduleAvailable={moduleInfo !== null}
          retryReader={
            failure !== 'NOT_CONFIGURED' && failure !== 'READER_UNAVAILABLE'
          }
          details={[
            [
              t('Nº de série do módulo', 'Module serial number'),
              moduleInfo?.serialNumber,
            ],
            [
              t('Versão do aplicativo', 'Application version'),
              moduleInfo?.moduleAppVersion,
            ],
            [
              t('Versão da ROM do módulo', 'Module ROM version'),
              moduleInfo?.deviceRomVersion,
            ],
            [
              t('Versão do SDK Palm', 'Palm SDK version'),
              moduleInfo?.sdkVersion,
            ],
            [t('Versão de demonstração', 'Demo version'), '1.0'],
          ]}
          onHome={home}
          onCancel={() => leaveReader('start')}
          onOptions={() => setScreen('options')}
          onForm={() => {
            setName('');
            setEmail('');
            setPhone('');
            setScreen('form');
          }}
          onQr={() => startOperation('enrollByQrCode')}
          onSubmit={() =>
            startOperation('enrollByTerminal', {
              name: name.trim(),
              email: email.trim(),
              phone,
            })
          }
          onSettings={() =>
            screen === 'system'
              ? leaveReader('settings')
              : setScreen('settings')
          }
          onGeneral={() => setScreen('general')}
          onSystem={() => setScreen('system')}
          onLocale={setLocale}
        />
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({ safe: { flex: 1 } });
