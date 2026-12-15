import React, {useEffect, useRef, useState} from 'react';
import {
  AccessibilityInfo,
  BackHandler,
  Animated,
  Easing,
  Image,
  NativeEventEmitter,
  NativeModules,
  SafeAreaView,
  ScrollView,
  StatusBar,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
  useWindowDimensions,
} from 'react-native';

const C = {green: '#203224', dark: '#0E2010', yellow: '#E7DA10', muted: '#EFEEF2', white: '#FFFFFF', ink: '#524E69', gray: '#B6B3C6', red: '#DE0000'};
const palm = NativeModules.PalmSdk;
type Identity = {userId: string; userName?: string};
type Operation = 'readPalm' | 'enrollByTerminal' | 'enrollByQrCode';

export default function App() {
  const [screen, setScreen] = useState('start');
  const [locale, setLocale] = useState<'pt' | 'en'>('pt');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [identity, setIdentity] = useState<Identity | null>(null);
  const [phase, setPhase] = useState('palm');
  const [seconds, setSeconds] = useState(40);
  const [finishSeconds, setFinishSeconds] = useState(5);
  const {width, height} = useWindowDimensions();
  const scale = Math.min(width / 720, height / 1100, 1);
  const showQr = screen === 'qr' && phase === 'qr';
  const form = screen === 'form';
  const result = screen === 'success' || screen === 'done';
  const failure = ['enrollmentError', 'notEnrolled', 'error'].includes(screen);
  const timedScreen = result || failure;
  const kioskPage = ['start', 'options', 'scan', 'loading'].includes(screen) || screen === 'qr';
  const pt = locale === 'pt';

  useEffect(() => {
    if (!palm) return;
    const emitter = new NativeEventEmitter(palm);
    const sub = emitter.addListener('PalmPhase', event => {
      const phase = (event as {phase?: string} | undefined)?.phase;
      if (phase) setPhase(phase);
    });
    return () => sub.remove();
  }, []);
  useEffect(() => {
    if (screen !== 'form') return;
    setSeconds(40);
    const timer = setInterval(() => setSeconds(s => {
      if (s <= 1) { clearInterval(timer); setScreen('start'); return 0; }
      return s - 1;
    }), 1000);
    return () => clearInterval(timer);
  }, [screen]);

  useEffect(() => {
    if (!timedScreen) return;
    setFinishSeconds(5);
    const deadline = Date.now() + 5000;
    const timer = setInterval(() => {
      setFinishSeconds(Math.max(0, Math.ceil((deadline - Date.now()) / 1000)));
    }, 250);
    const timeout = setTimeout(() => {
      setIdentity(null);
      setScreen('start');
    }, 5000);
    return () => {
      clearInterval(timer);
      clearTimeout(timeout);
    };
  }, [timedScreen]);

  const t = (ptText: string, enText: string) => pt ? ptText : enText;
  const button = (label: string, onPress: () => void, secondary = false, disabled = false) => (
    <TouchableOpacity accessibilityRole="button" disabled={disabled} onPress={onPress} style={[styles.button, secondary && styles.secondary, disabled && styles.disabled]}>
      <Text style={[styles.buttonText, secondary && styles.secondaryText]}>{label}</Text>
    </TouchableOpacity>
  );
  const header = (title: string, back = () => setScreen('start')) => (
    <View style={styles.header}><TouchableOpacity onPress={back}><Text style={styles.back}>‹</Text></TouchableOpacity><Text style={styles.heading}>{title}</Text><View style={styles.headerSpacer} /></View>
  );
  const run = async (op: Operation, input?: {name: string; email: string; phone: string}, destination?: string) => {
    if (!palm) {
      setScreen(op === 'readPalm' ? 'error' : 'enrollmentError');
      return;
    }
    setPhase('starting');
    try {
      const result = await palm.execute(op, input || {});
      setIdentity(result);
      setScreen(result.status === 'alreadyEnrolled' || op === 'readPalm' || destination === 'success' ? 'success' : 'done');
    } catch (e: any) {
      const code = e?.code || e?.message || 'DEVICE_NOT_READY';
      if (code === 'CANCELLED') { setScreen('start'); return; }
      setScreen(op !== 'readPalm' ? 'enrollmentError' : code === 'NOT_ENROLLED' ? 'notEnrolled' : 'error');
    }
  };
  const cancel = async () => { try { await palm?.cancel(); } catch {} setScreen('start'); };
  const startOperation = (op: Operation, destination?: string, input?: {name: string; email: string; phone: string}) => {
    setScreen(op === 'readPalm' ? 'scan' : op === 'enrollByQrCode' ? 'qr' : 'loading');
    run(op, input, destination);
  };

  let content;
  if (kioskPage) {
    const start = screen === 'start';
    const options = screen === 'options';
    const loading = screen === 'loading' && phase !== 'palm';
    const title = start ? t('Bem-vindo ao Palm Terminal', 'Welcome to Palm Terminal')
      : options ? t('Novo registro', 'New registration')
      : loading ? t('Cadastrando...', 'Registering...')
      : showQr ? t('Leia o QR Code no celular', 'Scan the QR code on your phone')
      : t('Posicione sua mão', 'Position your hand');
    const description = start ? t('Para iniciar, escolha uma das opções abaixo:', 'Choose an option below to get started:')
      : options ? t('Aqui você associa uma biometria aos dados de um novo usuário', 'Link a palm scan to a new user.')
      : loading ? t('Por favor, aguarde alguns segundos enquanto efetuamos o registro.', 'Please wait while we complete registration.')
      : showQr ? t('Mantenha esta tela aberta até a conclusão.', 'Keep this screen open until registration is complete.')
      : t('Centralize sua palma de acordo com o leitor biométrico no topo do dispositivo (círculo verde).', 'Center your palm over the biometric reader at the top of the device (green circle).');
    const actions = start ? [
      {label: t('Escanear palma', 'Scan palm'), icon: require('./assets/flutter/scan_palm.png'), press: () => startOperation('readPalm')},
      {label: t('Novo registro', 'New registration'), icon: require('./assets/flutter/new_record.png'), press: () => setScreen('options')},
    ] : options ? [
      {label: t('Dispositivo', 'Device'), icon: require('./assets/flutter/concierge.png'), press: () => setScreen('form')},
      {label: 'Qr Code', icon: require('./assets/flutter/qr_code.png'), press: () => startOperation('enrollByQrCode', 'done')},
    ] : [];
    content = (
      <KioskScreen
        key={screen}
        scale={scale}
        mode={start ? 'start' : options ? 'options' : loading ? 'loading' : 'scan'}
        title={title}
        description={description}
        actions={actions}
        showQr={showQr}
        settingsLabel={t('Configurações', 'Settings')}
        openSettings={() => setScreen('settings')}
        choiceLabel={t('Escolha uma das vias de cadastro abaixo:', 'Choose a registration method below:')}
        cancelLabel={t('Cancelar', 'Cancel')}
        cancel={options ? () => setScreen('start') : cancel}
      />
    );
  }
  else if (form || result) {
    const done = screen === 'done';
    const finish = () => {setIdentity(null); setScreen('start');};
    const valid = Boolean(name.trim()) && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) && phone.length >= 10;
    const submit = () => startOperation('enrollByTerminal', 'done', {name: name.trim(), email: email.trim(), phone});
    content = (
      <View style={[light.page, {width: 640 * scale, minHeight: 1291 * scale}]}>
        <View style={light.header}>
          {form && (
            <TouchableOpacity accessibilityRole="button" accessibilityLabel={t('Voltar', 'Back')} hitSlop={8}
              onPress={() => setScreen('options')} style={light.back}>
              <Image source={require('./assets/flutter/arrow_back.png')} resizeMode="contain"
                style={{width: 40 * scale, height: 29 * scale}} />
            </TouchableOpacity>
          )}
          <Text accessibilityRole="header" style={[light.title, {fontSize: 48 * scale, lineHeight: 57.6 * scale}]}>
            {form ? t('Identificação', 'Identification')
              : done ? t('Biometria registrada com sucesso!', 'Biometrics registered successfully!')
              : t('Biometria validada com sucesso!', 'Biometrics verified successfully!')}
          </Text>
          {form && <Text style={[light.timer, {fontSize: 24 * scale}]}>{seconds}s</Text>}
        </View>
        <View style={light.artSlot}><IdentityArt scale={scale} muted={form} /></View>
        <View style={{gap: 56 * scale}}>
          <View style={[light.card, {padding: 32 * scale, gap: 22 * scale}]}>
            {form ? <>
              <Text style={[light.regular, {fontSize: 24 * scale}]}>
                {t('Por favor, forneça as informações abaixo para vincular a biometria a um usuário.', 'Enter the information below to link the palm scan to a user.')}
              </Text>
              <Field label={t('Nome', 'Name')} placeholder={t('Informe o nome completo', 'Enter full name')} value={name} onChange={v => setName(v.replace(/[^\p{L} ]/gu, '').slice(0, 80))} /><Field label={'Email'} placeholder={t('Insira o email', 'Enter email')} value={email} onChange={setEmail} keyboard="email-address" /><Field label={t('Telefone', 'Phone')} placeholder={'+55 (DDD) 0000-0000'} value={phone} onChange={v => setPhone(v.replace(/\D/g, '').slice(0, 11))} keyboard="phone-pad" />
            </> : <>
              <Text style={[light.cardTitle, {fontSize: 30 * scale}]}>
                {done ? t('Novo cadastro', 'New registration') : t('Identificação', 'Identification')}
              </Text>
              {identity?.userName ? <View>
                <Text style={[light.label, {fontSize: 24 * scale}]}>{t('Nome', 'Name')}</Text>
                <Text style={[light.regular, {fontSize: 26 * scale}]}>{identity.userName}</Text>
              </View> : null}
              <View>
                <Text style={[light.label, {fontSize: 24 * scale}]}>ID</Text>
                <Text style={[light.regular, {fontSize: 26 * scale}]}>{identity?.userId || '—'}</Text>
              </View>
            </>}
          </View>
          <TouchableOpacity accessibilityRole="button" disabled={form && !valid} onPress={form ? submit : finish}
            style={[light.confirm, {
              minHeight: Math.max(44, 72 * scale), backgroundColor: form && !valid ? C.muted : C.yellow,
              borderRadius: 12 * scale,
            }]}>
            <Text style={[kiosk.actionLabel, {fontSize: 24 * scale}]}>
              {form ? t('Confirmar', 'Confirm') : t('Finalizar', 'Finish') + ' (' + finishSeconds + 's)'}
            </Text>
          </TouchableOpacity>
        </View>
      </View>
    );
  }
  else if (screen === 'settings') content = <>
    {header(t('Configurações', 'Settings'))}
    <Text style={styles.intro}>{t('Preferências do aplicativo', 'App preferences')}</Text>
    <View style={styles.card}>
      <Text style={styles.label}>{t('Idioma', 'Language')}</Text>
      <View style={styles.row}>
        {button('Português', () => setLocale('pt'), locale !== 'pt')}
        {button('English', () => setLocale('en'), locale !== 'en')}
      </View>
    </View>
    {button(t('Informações do sistema', 'System information'), () => setScreen('system'), true)}
    {button(t('Ler QR Code', 'Read QR code'), () => setScreen('readQr'), true)}
  </>;
  else if (screen === 'system' || screen === 'readQr') {
    const qr = screen === 'readQr';
    const back = () => setScreen('settings');
    content = <>
      {header(qr ? t('Ler QR Code', 'Read QR code') : t('Informações do sistema', 'System information'), back)}
      <ReaderDetails qr={qr} pt={pt} back={back} />
      {button(t('Voltar', 'Back'), back, true)}
    </>;
  }
  else if (failure) {
    const enrollment = screen === 'enrollmentError';
    const unregistered = enrollment || screen === 'notEnrolled';
    content = (
      <FailureScreen
        scale={scale}
        title={enrollment ? t('Cadastro da palma', 'Palm registration') : t('Leitura da palma', 'Palm scan')}
        heading={unregistered ? t('Palma não cadastrada', 'Palm not registered') : t('Não foi possível concluir', 'Could not complete')}
        description={enrollment
          ? t('Não foi possível concluir o cadastro. Entre em contato com o administrador para liberar o acesso e tente novamente.', 'Registration could not be completed. Contact the administrator to enable access and try again.')
          : screen === 'notEnrolled'
            ? t('Esta palma não está cadastrada.', 'This palm is not registered.')
            : t('Não foi possível ler a palma. Tente novamente.', 'Unable to read the palm. Please try again.')}
        warning={screen === 'notEnrolled' ? undefined : t('Verifique a conexão do terminal antes de realizar uma nova tentativa.', 'Check the terminal connection before trying again.')}
        finishLabel={t('Concluir', 'Done') + ' (' + finishSeconds + 's)'}
        finish={() => setScreen('start')}
      />
    );
  }


  return (
    <SafeAreaView style={[styles.safe, kioskPage && {backgroundColor: C.dark}, (form || timedScreen) && light.surface]}>
      <StatusBar hidden />
      {kioskPage || failure ? content : (
        <ScrollView contentContainerStyle={form || result ? [light.scroll, {paddingTop: 78 * scale, paddingBottom: 71 * scale}] : styles.page} keyboardShouldPersistTaps="handled">
          {content}
        </ScrollView>
      )}
    </SafeAreaView>
  );
}

function ReaderDetails({qr, pt, back}: {qr: boolean; pt: boolean; back: () => void}) {
  const [data, setData] = useState<Record<string, string>>();
  const [error, setError] = useState<string>();
  const t = (a: string, b: string) => pt ? a : b;
  const onBack = useRef(back);
  onBack.current = back;
  useEffect(() => {
    let mounted = true;
    let pending = false;
    const sub = BackHandler.addEventListener('hardwareBackPress', () => {
      onBack.current();
      return true;
    });
    async function load() {
      if (!palm) { setError('DEVICE_NOT_READY'); return; }
      pending = true;
      try {
        const value = await palm.execute(qr ? 'readQrCode' : 'getModuleInfo', {});
        if (mounted) setData(value);
      } catch (e: any) {
        if (mounted) setError(e?.code || 'DEVICE_NOT_READY');
      } finally {
        pending = false;
      }
    }
    load();
    return () => {
      mounted = false;
      sub.remove();
      if (pending) palm.cancel().catch(() => {});
    };
  }, [qr]);
  const fields = qr ? [[t('Conteúdo', 'Content'), 'scanCode']] : [
    ['SDK Treeal', 'sdkVersion'],
    [t('Número de série', 'Serial number'), 'serialNumber'],
    [t('Aplicativo do módulo', 'Module app'), 'moduleAppVersion'],
    ['ROM', 'deviceRomVersion'],
  ];
  return <View style={styles.card}>
    {data ? fields.map(([title, key]) => <View key={key} style={styles.info}>
      <Text style={styles.label}>{title}</Text>
      <Text style={styles.intro}>{data[key] ?? '—'}</Text>
    </View>) : <Text style={styles.intro}>{error ||
      (qr ? t('Apresente o QR Code ao leitor', 'Show the QR code to the reader')
        : t('Consultando o módulo…', 'Loading module information…'))}</Text>}
  </View>;
}

function FailureScreen({scale, title, heading, description, warning, finishLabel, finish}: {
  scale: number;
  title: string;
  heading: string;
  description: string;
  warning?: string;
  finishLabel: string;
  finish: () => void;
}) {
  const entrance = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    let mounted = true;
    const cycle = Animated.loop(Animated.sequence([
      Animated.timing(entrance, {toValue: 0, duration: 0, useNativeDriver: true, isInteraction: false}),
      Animated.timing(entrance, {
        toValue: 1, delay: 300, duration: 400, easing: Easing.bezier(0, 0, 0.58, 1),
        useNativeDriver: true, isInteraction: false,
      }),
      Animated.delay(1300),
    ]));
    const update = (reduceMotion: boolean) => {
      cycle.stop();
      entrance.setValue(1);
      if (!reduceMotion) cycle.start();
    };
    entrance.setValue(1);
    AccessibilityInfo.isReduceMotionEnabled().then(value => {if (mounted) update(value);});
    const subscription = AccessibilityInfo.addEventListener('reduceMotionChanged', update);
    return () => {
      mounted = false;
      subscription.remove();
      cycle.stop();
    };
  }, [entrance]);

  return (
    <View style={[failureStyles.page, {paddingVertical: 78 * scale}]}>
      <Animated.Text accessibilityRole="header" style={[light.title, {
        width: 640 * scale, fontSize: 48 * scale, lineHeight: 57.6 * scale,
        transform: [{translateY: entrance.interpolate({inputRange: [0, 1], outputRange: [-259 * scale, 0]})}],
      }]}>{title}</Animated.Text>
      <View style={{width: 608 * scale, gap: 32 * scale, alignItems: 'center'}}>
        <Image source={require('./assets/flutter/palm_registration_failed.png')} resizeMode="contain"
          style={{width: 140 * scale, height: 140 * scale, margin: 5 * scale}} />
        <Text style={[light.title, {
          color: C.ink, fontSize: 36 * scale, lineHeight: 43.2 * scale, paddingVertical: 5.4 * scale,
        }]}>{heading}</Text>
        <Text style={[light.regular, {width: '100%', fontSize: 24 * scale, lineHeight: 28.8 * scale}]}>
          {description}
        </Text>
        {warning && (
          <View style={[failureStyles.warning, {gap: 12 * scale, paddingHorizontal: 16 * scale, paddingVertical: 12 * scale}]}>
            <View style={[failureStyles.warningIcon, {width: 26 * scale, height: 26 * scale, borderRadius: 8 * scale}]}>
              <Text style={{color: C.white, fontSize: 20 * scale, fontWeight: '700', includeFontPadding: false}}>i</Text>
            </View>
            <Text style={[light.regular, {flex: 1, color: C.red, fontSize: 24 * scale, lineHeight: 28.8 * scale}]}>
              {warning}
            </Text>
          </View>
        )}
      </View>
      <TouchableOpacity accessibilityRole="button" onPress={finish} style={[light.confirm, {
        width: 640 * scale, minHeight: Math.max(44, 72 * scale), borderRadius: 12 * scale, backgroundColor: C.yellow,
      }]}>
        <Text style={[kiosk.actionLabel, {fontSize: 24 * scale}]}>{finishLabel}</Text>
      </TouchableOpacity>
    </View>
  );
}

const failureStyles = StyleSheet.create({
  page: {flex: 1, alignItems: 'center', justifyContent: 'space-between', overflow: 'hidden'},
  warning: {
    width: '100%', flexDirection: 'row', alignItems: 'flex-start', borderRadius: 6,
    backgroundColor: '#FFF8F6', borderWidth: StyleSheet.hairlineWidth, borderColor: '#FFCABF',
    boxShadow: '0px 1px 6px rgba(25, 27, 35, 0.15)',
  },
  warningIcon: {backgroundColor: C.red, alignItems: 'center', justifyContent: 'center'},
});

type KioskAction = {label: string; icon: number; press: () => void};

function KioskScreen({
  scale, mode, title, description, actions, showQr, settingsLabel, openSettings, choiceLabel, cancelLabel, cancel,
}: {
  scale: number;
  mode: 'start' | 'options' | 'scan' | 'loading';
  title: string;
  description: string;
  actions: KioskAction[];
  showQr: boolean;
  settingsLabel: string;
  openSettings: () => void;
  choiceLabel: string;
  cancelLabel: string;
  cancel: () => void;
}) {
  const start = mode === 'start';
  const options = mode === 'options';
  const scan = mode === 'scan';
  const loading = mode === 'loading';
  const header = useRef(new Animated.Value(1)).current;
  const footer = useRef(new Animated.Value(1)).current;
  const art = useRef(new Animated.Value(1)).current;
  const [reduceMotion, setReduceMotion] = useState(true);

  useEffect(() => {
    let active = true;
    AccessibilityInfo.isReduceMotionEnabled().then(value => {
      if (active) setReduceMotion(value);
    });
    const subscription = AccessibilityInfo.addEventListener('reduceMotionChanged', setReduceMotion);
    return () => {
      active = false;
      subscription.remove();
    };
  }, []);

  useEffect(() => {
    if (reduceMotion || loading) {
      [header, footer, art].forEach(value => value.setValue(1));
      return;
    }
    const animate = (value: Animated.Value, duration: number, easing: (t: number) => number) => {
      value.setValue(0);
      return Animated.timing(value, {toValue: 1, duration, easing, useNativeDriver: true});
    };
    const easeOut = Easing.bezier(0, 0, 0.58, 1);
    const animation = Animated.parallel([
      animate(header, 400, easeOut),
      animate(footer, 400, start ? Easing.linear : easeOut),
      ...(scan ? [] : [animate(art, 1201, easeOut)]),
    ]);
    animation.start();
    return () => animation.stop();
  }, [art, footer, header, loading, reduceMotion, scan, start]);

  const slide = (value: Animated.Value, from: number, to = 0) => ({
    transform: [{translateY: value.interpolate({inputRange: [0, 1], outputRange: [from * scale, to * scale]})}],
  });
  const copy = (
    <View style={{alignItems: 'center', gap: 6 * scale}}>
      <Text accessibilityRole="header" style={[kiosk.heading, {
        fontSize: (start ? 36 : 48) * scale,
        lineHeight: (start ? 43.2 : 57.6) * scale,
      }]}>{title}</Text>
      <Text style={[kiosk.description, {fontSize: 24 * scale, lineHeight: 28.8 * scale}]}>{description}</Text>
    </View>
  );
  const palmArt = <PalmArt scale={scale} scan={scan} reduceMotion={reduceMotion} />;

  return (
    <View style={kiosk.page}>
      {loading ? (
        <View style={[kiosk.loading, {width: 640 * scale, gap: 56 * scale}]}>
          <View style={{opacity: 0.3}}>{palmArt}</View>
          {copy}
        </View>
      ) : <>
        <Animated.View style={[
          kiosk.header, {top: (start ? 72 : 78) * scale, width: 640 * scale},
          slide(header, start ? -120 : -201),
        ]}>
          {start ? (
            <View style={{height: 48 * scale, justifyContent: 'center', alignItems: 'center'}}>
              <Image accessibilityLabel="Treeal" source={require('./assets/flutter/logo_treeal_white.png')}
                resizeMode="contain" style={{width: 172 * scale, height: 32 * scale}} />
              <TouchableOpacity accessibilityRole="button" accessibilityLabel={settingsLabel}
                hitSlop={8} onPress={openSettings} style={kiosk.settings}>
                <Image source={require('./assets/flutter/settings.png')} resizeMode="contain"
                  style={{width: 48 * scale, height: 48 * scale}} />
              </TouchableOpacity>
            </View>
          ) : copy}
        </Animated.View>
        <Animated.View pointerEvents="none" style={[
          kiosk.art, {
            marginTop: ((start ? -132 : options ? -97 : 4) - 160) * scale,
            opacity: scan ? 1 : art.interpolate({inputRange: [0, 1], outputRange: [0, 0.3]}),
          },
        ]}>
          {showQr ? <Image source={require('./assets/images/qr_registration_instruction.png')}
            resizeMode="contain" style={{width: 320 * scale, height: 320 * scale}} /> : palmArt}
        </Animated.View>
        <Animated.View style={[
          kiosk.footer, {width: 640 * scale, bottom: (start ? 57 : 69) * scale, gap: (start ? 56 : 32) * scale},
          slide(footer, start ? 366 : 193, start ? -16 : 0),
        ]}>
          {start && copy}
          {options && <Text style={[kiosk.description, {fontSize: 24 * scale}]}>{choiceLabel}</Text>}
          {actions.length > 0 && (
            <View style={[kiosk.actions, {gap: 24 * scale}]}>
              {actions.map(action => (
                <TouchableOpacity key={action.label} accessibilityRole="button" onPress={action.press}
                  style={[kiosk.action, {width: 240 * scale, height: 160 * scale, gap: 12 * scale, borderRadius: 12 * scale}]}>
                  <Image source={action.icon} resizeMode="contain" style={{width: 40 * scale, height: 40 * scale}} />
                  <Text style={[kiosk.actionLabel, {fontSize: 24 * scale}]}>{action.label}</Text>
                </TouchableOpacity>
              ))}
            </View>
          )}
          {!start && (
            <TouchableOpacity accessibilityRole="button" onPress={cancel} style={[kiosk.cancel, {
              width: (options ? 504 : 640) * scale, height: Math.max(44, 72 * scale), borderRadius: 12 * scale,
            }]}>
              <Text style={[kiosk.actionLabel, {color: C.white, fontSize: 24 * scale}]}>{cancelLabel}</Text>
            </TouchableOpacity>
          )}
        </Animated.View>
      </>}
    </View>
  );
}

const kiosk = StyleSheet.create({
  page: {flex: 1, alignItems: 'center', justifyContent: 'center', overflow: 'hidden'},
  header: {position: 'absolute'},
  settings: {position: 'absolute', right: 0},
  art: {position: 'absolute', top: '50%'},
  footer: {position: 'absolute', alignItems: 'center'},
  loading: {alignItems: 'center'},
  actions: {flexDirection: 'row', justifyContent: 'center'},
  action: {justifyContent: 'center', alignItems: 'center', backgroundColor: C.white},
  actionLabel: {fontFamily: 'ClashGrotesk-600', color: C.green, textAlign: 'center', includeFontPadding: false},
  heading: {fontFamily: 'ClashDisplay-Semibold', color: C.white, textAlign: 'center', includeFontPadding: false},
  description: {fontFamily: 'ClashGrotesk-400', color: C.white, textAlign: 'center', includeFontPadding: false},
  cancel: {borderWidth: StyleSheet.hairlineWidth, borderColor: C.white, alignItems: 'center', justifyContent: 'center'},
});

function IdentityArt({scale, muted}: {scale: number; muted: boolean}) {
  const size = 320 * scale;
  const arcs = muted ? require('./assets/flutter/ring_arcs_muted.png') : require('./assets/flutter/ring_arcs_dark.png');
  const dashed = muted ? require('./assets/flutter/ring_dashed_muted.png') : require('./assets/flutter/ring_dashed_dark.png');
  const person = muted ? require('./assets/flutter/user_icon_muted.png') : require('./assets/flutter/user_icon.png');
  return (
    <View accessible={false} style={[light.artSlot, {flex: 0, width: size, height: size}]}>
      <Image source={arcs} style={[light.artLayer, {width: size, height: size}]} />
      <Image source={dashed} style={[light.artLayer, {width: 291 * scale, height: 291 * scale}]} />
      <View style={[light.portrait, {
        width: 261 * scale, height: 261 * scale, borderRadius: 131 * scale,
        backgroundColor: muted ? '#C6C3D0' : '#0F6C13',
      }]}>
        <Image source={person} resizeMode="contain" style={{width: 166 * scale, height: 190 * scale}} />
      </View>
    </View>
  );
}

function Field({label, placeholder, value, onChange, keyboard}: {
  label: string;
  placeholder: string;
  value: string;
  onChange: (v: string) => void;
  keyboard?: 'email-address' | 'phone-pad';
}) {
  return (
    <View style={{gap: 5}}>
      <Text style={[light.label, {fontSize: 16}]}>{label}</Text>
      <TextInput accessibilityLabel={label} placeholder={placeholder} placeholderTextColor={C.gray}
        value={value} onChangeText={onChange} keyboardType={keyboard || 'default'}
        autoCapitalize={keyboard ? 'none' : 'words'} style={light.input} />
    </View>
  );
}

const light = StyleSheet.create({
  surface: {backgroundColor: '#F5F5F5'},
  scroll: {flexGrow: 1, alignItems: 'center'},
  page: {flexGrow: 1},
  header: {alignItems: 'center', justifyContent: 'center'},
  back: {position: 'absolute', left: 0, zIndex: 1},
  timer: {position: 'absolute', right: 0, color: C.red, fontFamily: 'ClashGrotesk-600'},
  title: {color: C.green, fontFamily: 'ClashDisplay-Semibold', textAlign: 'center', includeFontPadding: false},
  card: {backgroundColor: C.muted, borderRadius: 16},
  cardTitle: {color: C.ink, fontFamily: 'ClashDisplay-Semibold'},
  regular: {color: C.ink, fontFamily: 'ClashGrotesk-400', includeFontPadding: false},
  label: {color: C.ink, fontFamily: 'ClashGrotesk-600', includeFontPadding: false},
  confirm: {alignItems: 'center', justifyContent: 'center'},
  input: {minHeight: 44, borderWidth: 1, borderColor: '#DFE2E0', borderRadius: 6,
    backgroundColor: C.white, paddingHorizontal: 12, color: C.ink, fontFamily: 'ClashGrotesk-400'},
  artSlot: {flex: 1, alignItems: 'center', justifyContent: 'center'},
  artLayer: {position: 'absolute'},
  portrait: {alignItems: 'center', justifyContent: 'center'},
});

function PalmArt({scale, scan, reduceMotion}: {scale: number; scan: boolean; reduceMotion: boolean}) {
  const size = 320 * scale;
  const motion = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    const steps = scan ? [1, 2, 3, 4] : [1, 2, 3, 2, 1, 0];
    motion.setValue(0);
    if (reduceMotion) return;
    const animation = Animated.loop(Animated.sequence(steps.map(toValue =>
      Animated.timing(motion, {
        toValue,
        duration: 1500,
        easing: Easing.inOut(Easing.ease),
        useNativeDriver: true,
        isInteraction: false,
      }),
    )));
    animation.start();
    return () => animation.stop();
  }, [motion, reduceMotion, scan]);

  const rotate = (degrees: string[]) => motion.interpolate({
    inputRange: [0, 1, 2, 3],
    outputRange: degrees,
    extrapolate: 'clamp',
  });
  const offset = motion.interpolate({
    inputRange: [0, 1, 2, 3, 4],
    outputRange: [-0.0596, 0, 0.0596, 0, -0.0596].map(value => value * size),
  });
  const lineGlow = motion.interpolate({
    inputRange: [0, 1, 2, 3, 4],
    outputRange: [1, 0, 1, 0, 1],
  });
  const ring = {position: 'absolute' as const, width: size, height: size};
  const line = {position: 'absolute' as const, backgroundColor: '#0F6C13'};
  const vertical = {width: Math.max(scale, 1), height: size, transform: [{translateX: offset}]};
  const horizontal = {height: Math.max(scale, 1), width: size, transform: [{translateY: offset}]};

  return (
    <View accessible={false} pointerEvents="none" style={{width: size, height: size, alignItems: 'center', justifyContent: 'center'}}>
      <Animated.Image
        source={require('./assets/flutter/hand_ring_glow.png')}
        style={[ring, {opacity: scan ? 0.3 : 1, transform: [{rotate: scan ? '0deg' : rotate(['0deg', '-70deg', '-100deg', '-150deg'])}]}]}
        resizeMode="contain"
      />
      <Animated.Image
        source={require('./assets/flutter/hand_ring_dashed.png')}
        resizeMode="contain"
        style={[ring, {
          width: size * 0.91, height: size * 0.91, opacity: scan ? 0.3 : 1,
          transform: [{rotate: scan ? '0deg' : rotate(['0deg', '-90deg', '-180deg', '-270deg'])}],
        }]}
      />
      <Animated.Image
        source={require('./assets/flutter/hand_rings.png')}
        style={[ring, {opacity: scan ? 0.3 : 1, transform: [{rotate: scan ? '0deg' : rotate(['0deg', '45deg', '135deg', '225deg'])}]}]}
        resizeMode="contain"
      />
      <Image
        source={scan ? require('./assets/flutter/hand_print_scan.png') : require('./assets/flutter/hand_print.png')}
        resizeMode="contain"
        style={{width: size * 0.50, height: size * 0.595, transform: [{scaleX: scan ? -1 : 1}]}}
      />
      {scan && <>
        <Animated.View style={[line, vertical]} />
        <Animated.View style={[line, horizontal]} />
        <Animated.View style={[line, vertical, {backgroundColor: '#F7F5D4', opacity: lineGlow}]} />
        <Animated.View style={[line, horizontal, {backgroundColor: '#F7F5D4', opacity: lineGlow}]} />
      </>}
    </View>
  );
}

const styles = StyleSheet.create({
  safe: {flex: 1, backgroundColor: C.white},
  page: {flexGrow: 1, paddingHorizontal: 30, paddingTop: 26, paddingBottom: 30},
  button: {backgroundColor: C.green, minHeight: 62, borderRadius: 16, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 20, marginBottom: 14},
  secondary: {backgroundColor: C.white, borderWidth: 2, borderColor: C.green},
  disabled: {opacity: 0.4},
  buttonText: {fontFamily: 'ClashGrotesk-600', fontSize: 19, fontWeight: '600', color: C.white},
  secondaryText: {color: C.green},
  header: {flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginBottom: 32},
  headerSpacer: {width: 34},
  back: {fontSize: 38, color: C.green, width: 34},
  heading: {fontFamily: 'ClashDisplay-Semibold', fontSize: 25, lineHeight: 32, color: C.green, fontWeight: '600', textAlign: 'center', flex: 1},
  intro: {fontFamily: 'ClashGrotesk-400', fontSize: 18, lineHeight: 27, color: C.ink, marginBottom: 26},
  card: {backgroundColor: C.muted, borderRadius: 18, padding: 22, marginBottom: 28},
  label: {fontSize: 15, fontWeight: '600', color: C.green, marginBottom: 8},
  row: {flexDirection: 'row', gap: 10},
  info: {marginBottom: 22},
});
