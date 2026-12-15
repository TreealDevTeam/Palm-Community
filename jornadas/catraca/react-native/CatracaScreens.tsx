import React, { useEffect, useRef } from 'react';
import {
  AccessibilityInfo,
  Animated,
  Easing,
  Image,
  type ImageSourcePropType,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
  type ViewStyle,
  useWindowDimensions,
} from 'react-native';
import { ScanArtwork } from './ScanScreen';

type Translate = (pt: string, en: string) => string;
export type Screen =
  | 'accessError'
  | 'granted'
  | 'denied'
  | 'options'
  | 'form'
  | 'qr'
  | 'loading'
  | 'success'
  | 'done'
  | 'settings'
  | 'general'
  | 'system'
  | 'notEnrolled'
  | 'error';
type Detail = readonly [label: string, value: string | undefined];
type Field = {
  label: string;
  placeholder: string;
  value: string;
  change: (value: string) => void;
  keyboard?: 'email-address' | 'phone-pad';
};
type Props = {
  screen: Screen;
  t: Translate;
  phase: string;
  failure: string;
  seconds: number;
  leaving: boolean;
  canSubmit: boolean;
  fields: Field[];
  identity?: { userId: string; userName?: string; document?: string } | null;
  details: Detail[];
  loadingModule: boolean;
  moduleAvailable: boolean;
  retryReader: boolean;
  onHome: () => void;
  onCancel: () => void;
  onOptions: () => void;
  onForm: () => void;
  onQr: () => void;
  onSubmit: () => void;
  onSettings: () => void;
  onGeneral: () => void;
  onSystem: () => void;
  onLocale: (locale: 'pt' | 'en') => void;
};

const colors = {
  dark: '#0E2010',
  green: '#203224',
  ink: '#524E69',
  white: '#FFFFFF',
  paper: '#F5F5F5',
  card: '#EFEEF2',
  yellow: '#E7DA10',
  red: '#DE0000',
};
const icons = {
  back: require('./assets/catraca/01191.png'),
  device: require('./assets/catraca/162ff.png'),
  qr: require('./assets/catraca/c339b.png'),
  settings: require('./assets/catraca/4a1ee.png'),
  chevron: require('./assets/catraca/8f0f1.png'),
  info: require('./assets/catraca/39086.png'),
  updated: require('./assets/catraca/9e8ff.png'),
  error: require('./assets/catraca/42909.png'),
  warning: require('./assets/catraca/0bcd5.png'),
  connected: require('./assets/catraca/04528.png'),
  qrGuide: require('./assets/catraca/qr-guide.gif'),
};
const neutralRings = [
  require('./assets/catraca/10ac5.png'),
  require('./assets/catraca/ac55d.png'),
  require('./assets/catraca/09cd8.png'),
];
const greenRings = [
  require('./assets/catraca/40748.png'),
  require('./assets/catraca/74882.png'),
  require('./assets/catraca/59119.png'),
];
const art = {
  granted: {
    rings: greenRings,
    icon: require('./assets/catraca/fc649.png'),
    bounds: [66.9, 73.98, 185.74, 173.84],
  },
  denied: {
    rings: [
      greenRings[0],
      require('./assets/catraca/cb5eb.png'),
      greenRings[2],
    ],
    icon: require('./assets/catraca/7ae41.png'),
    bounds: [66.9, 73.95, 185.74, 173.87],
  },
  options: {
    rings: neutralRings,
    icon: require('./assets/catraca/c0c58.png'),
    bounds: [77.79, 64.77, 157.89, 190.46],
  },
  loading: {
    rings: neutralRings,
    icon: require('./assets/catraca/f91eb.png'),
    bounds: [77.79, 64.77, 157.89, 190.46],
  },
  success: {
    rings: greenRings,
    icon: require('./assets/catraca/a6ba7.png'),
    bounds: [77.15, 64.77, 165.54, 190.46],
  },
  form: {
    rings: [
      require('./assets/catraca/64b54.png'),
      require('./assets/catraca/300f3.png'),
      require('./assets/catraca/65409.png'),
    ],
    icon: require('./assets/catraca/c7ab3.png'),
    bounds: [77.15, 64.77, 165.54, 190.46],
  },
};

const easeOut = Easing.bezier(0, 0, 0.58, 1);
function Motion({
  from = 0,
  fadeTo,
  delay = 0,
  duration = 400,
  easing = easeOut,
  loop,
  style,
  children,
}: React.PropsWithChildren<{
  from?: number;
  fadeTo?: number;
  delay?: number;
  duration?: number;
  easing?: (value: number) => number;
  loop?: number;
  style?: ViewStyle;
}>) {
  const progress = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    let active = true;
    let animation: Animated.CompositeAnimation | undefined;
    AccessibilityInfo.isReduceMotionEnabled()
      .then(reduce => {
        if (!active || reduce) return;
        progress.setValue(0);
        const timing = Animated.timing(progress, {
          toValue: 1,
          delay,
          duration,
          easing,
          useNativeDriver: true,
          isInteraction: false,
        });
        animation = loop
          ? Animated.loop(
              Animated.sequence([
                timing,
                Animated.delay(loop - delay - duration),
              ]),
            )
          : timing;
        animation.start();
      })
      .catch(() => {});
    return () => {
      active = false;
      animation?.stop();
    };
  }, [delay, duration, easing, loop, progress]);
  return (
    <Animated.View
      style={[
        style,
        {
          transform: [
            {
              translateY: progress.interpolate({
                inputRange: [0, 1],
                outputRange: [from, 0],
              }),
            },
          ],
        },
        fadeTo === undefined
          ? undefined
          : {
              opacity: progress.interpolate({
                inputRange: [0, 1],
                outputRange: [0, fadeTo],
              }),
            },
      ]}
    >
      {children}
    </Animated.View>
  );
}

const easeActions = Easing.bezier(0.22, 1, 0.36, 1);
const easeSuccess = Easing.bezier(0.5, 0, 0.5, 1);
type Font = 'display' | 'semibold' | 'regular';
const fonts = {
  display: 'ClashDisplay-Semibold',
  semibold: 'ClashGrotesk-600',
  regular: 'ClashGrotesk-400',
};

function Art({ kind, s }: { kind: keyof typeof art; s: number }) {
  const {
    rings,
    icon,
    bounds: [x, y, w, h],
  } = art[kind];
  const layers = [
    [rings[0], 14.8, 14.8, 290.87, 290.87],
    [rings[1], 29.31, 29.06, 260.86, 261.22],
    [rings[2], 0, 0, 320, 320],
    [icon, x, y, w, h],
  ] as const;
  return (
    <View pointerEvents="none" style={{ width: 320 * s, height: 320 * s }}>
      {layers.map(([source, left, top, width, height], index) => (
        <Image
          key={index}
          source={source}
          resizeMode="stretch"
          style={[
            styles.absolute,
            {
              left: left * s,
              top: top * s,
              width: width * s,
              height: height * s,
            },
          ]}
        />
      ))}
    </View>
  );
}

export default function CatracaScreens(props: Props) {
  const { screen, t, phase, leaving, failure } = props;
  const { width, height } = useWindowDimensions();
  // Keep the form readable when the Android keyboard reduces the viewport.
  const s = Math.min(width / 720, screen === 'form' ? 1 : height / 1200, 1);
  const panel = 640 * s;
  const isDark = [
    'accessError',
    'granted',
    'denied',
    'options',
    'qr',
    'loading',
  ].includes(screen);
  const isSettings = ['settings', 'general', 'system'].includes(screen);
  const backgroundColor = isDark
    ? colors.dark
    : isSettings
    ? colors.white
    : colors.paper;
  const foreground = isDark ? colors.white : colors.green;
  const palmTitle = t('Cadastro da palma', 'Palm registration');
  const cancel = t('Cancelar', 'Cancel');
  const text = (
    label: string,
    size = 24,
    font: Font = 'regular',
    color = foreground,
    centered = true,
  ) => (
    <Text
      accessibilityRole={font === 'display' ? 'header' : undefined}
      style={[
        styles.text,
        {
          fontFamily: fonts[font],
          color,
          fontSize: size * s,
          lineHeight: size * 1.2 * s,
          textAlign: centered ? 'center' : 'left',
        },
      ]}
    >
      {label}
    </Text>
  );
  const image = (source: ImageSourcePropType, w: number, h = w) => (
    <Image
      source={source}
      resizeMode="stretch"
      style={{ width: w * s, height: h * s }}
    />
  );
  const button = (
    label: string,
    onPress: () => void,
    outline = false,
    disabled = leaving,
  ) => (
    <TouchableOpacity
      accessibilityRole="button"
      onPress={onPress}
      disabled={disabled}
      style={[
        styles.button,
        { minHeight: 72 * s, borderRadius: 12 * s, paddingHorizontal: 16 * s },
        outline ? styles.outline : styles.primary,
        disabled && styles.disabled,
      ]}
    >
      {text(label, 24, 'semibold', outline ? colors.white : colors.green)}
    </TouchableOpacity>
  );
  const section = (edge: 'top' | 'bottom', offset: number) => ({
    ...styles.absolute,
    width: panel,
    [edge]: offset * s,
  });
  const centerArt = (offset: number): ViewStyle => ({
    ...styles.absolute,
    top: '50%',
    marginTop: (offset - 160) * s,
  });
  const title = (heading: string, description?: string) => (
    <View style={{ gap: 6 * s }}>
      {text(heading, 48, 'display')}
      {description && text(description)}
    </View>
  );
  const back = (onPress: () => void) => (
    <TouchableOpacity
      accessibilityRole="button"
      accessibilityLabel={t('Voltar', 'Back')}
      onPress={onPress}
      hitSlop={8}
      style={{ width: 50 * s, alignItems: 'center' }}
    >
      {image(icons.back, 40, 29)}
    </TouchableOpacity>
  );
  const card = (children: React.ReactNode, gap = 24) => (
    <View
      style={{
        backgroundColor: colors.card,
        borderRadius: 16 * s,
        padding: 32 * s,
        gap: gap * s,
      }}
    >
      {children}
    </View>
  );
  const details = (rows: Detail[], gap: number) => (
    <View style={{ gap: gap * s }}>
      {rows.map(([label, value]) => (
        <View key={label} style={{ gap: 4 * s }}>
          {text(label, 24, 'semibold', colors.ink, false)}
          {text(value || '—', 28, 'regular', colors.ink, false)}
        </View>
      ))}
    </View>
  );
  const alert = (label: string, kind: 'info' | 'updated' | 'warning') => {
    const palette = {
      info: ['#F4F9FF', '#C9E2FE', '#2472BA'],
      updated: ['#F5FBF7', '#CAE7D5', '#2C7D56'],
      warning: ['#FFF8F6', '#FFCABF', colors.red],
    }[kind];
    return (
      <View
        style={[
          styles.alert,
          {
            backgroundColor: palette[0],
            borderColor: palette[1],
            borderRadius: 6 * s,
            paddingHorizontal: 16 * s,
            paddingVertical: 12 * s,
            gap: 12 * s,
          },
        ]}
      >
        {image(icons[kind], 32)}
        <View style={styles.fill}>
          {text(label, 24, 'regular', palette[2], false)}
        </View>
      </View>
    );
  };
  const headerMotion = { from: -259 * s, delay: 300 };
  const scanTitle = t('Posicione sua mão', 'Position your hand');
  const scanInstructions = t(
    'Centralize sua palma de acordo com o leitor biométrico no topo do dispositivo (círculo verde).',
    'Center your palm over the biometric reader at the top of the device (green circle).',
  );

  let content: React.ReactNode;
  switch (screen) {
    case 'granted':
    case 'denied':
    case 'loading':
    case 'accessError': {
      const denied = screen === 'denied';
      const granted = screen === 'granted';
      const loading = screen === 'loading';
      const readerError = screen === 'accessError';
      content = (
        <>
          <View
            accessibilityLabel={
              granted ? t('Acesso liberado', 'Access granted') : undefined
            }
            style={[styles.middle, { width: panel, gap: 56 * s }]}
          >
            <View style={loading ? styles.faded : undefined}>
              <Art kind={readerError ? 'denied' : screen} s={s} />
            </View>
            {granted
              ? title(
                  t('Entre...', 'Come in…'),
                  t(
                    'O acesso foi liberado com sucesso!',
                    'Access granted successfully!',
                  ),
                )
              : loading
              ? title(
                  t('Cadastrando...', 'Registering…'),
                  t(
                    'Por favor, aguarde alguns segundos enquanto\nefetuamos o registro.',
                    'Please wait a few seconds while we register your palm.',
                  ),
                )
              : title(
                  t('Acesso não permitido!', 'Access denied!'),
                  denied
                    ? t(
                        'Confira se sua biometria está ativa ou se precisa efetuar um novo cadastro biométrico.',
                        'Check whether your biometrics are active or you need to register again.',
                      )
                    : failure,
                )}
          </View>
          {denied && (
            <Motion from={193 * s} style={section('bottom', 70)}>
              {button(t('Fechar', 'Close'), props.onHome, true)}
            </Motion>
          )}
          {readerError && (
            <View style={[section('bottom', 70), { gap: 18 * s }]}>
              {props.retryReader &&
                button(t('Tentar novamente', 'Try again'), props.onHome, true)}
              {button(
                t('Novo registro', 'New registration'),
                props.onOptions,
                true,
              )}
              {button(t('Configurações', 'Settings'), props.onSettings, true)}
            </View>
          )}
        </>
      );
      break;
    }
    case 'options':
      content = (
        <>
          <Motion from={-201 * s} style={section('top', 78)}>
            {title(
              t('Novo registro', 'New registration'),
              t(
                'Aqui você associa uma biometria aos dados\nde um novo usuário',
                'Link biometrics to a new user’s details.',
              ),
            )}
          </Motion>
          <Motion fadeTo={0.3} duration={1201} style={centerArt(-97)}>
            <Art kind="options" s={s} />
          </Motion>
          <Motion
            from={193 * s}
            style={{
              ...section('bottom', 69),
              alignItems: 'center',
              gap: 32 * s,
            }}
          >
            {text(
              t(
                'Escolha uma das vias de cadastro abaixo:',
                'Choose a registration method below:',
              ),
            )}
            <View style={[styles.row, { gap: 24 * s }]}>
              {(
                [
                  [t('Dispositivo', 'Device'), icons.device, props.onForm],
                  ['Qr Code', icons.qr, props.onQr],
                ] as const
              ).map(([label, icon, action]) => (
                <TouchableOpacity
                  key={label}
                  accessibilityRole="button"
                  onPress={action}
                  style={[
                    styles.button,
                    {
                      width: 240 * s,
                      height: 160 * s,
                      borderRadius: 12 * s,
                      backgroundColor: colors.white,
                      gap: 12 * s,
                    },
                  ]}
                >
                  {image(icon, 40)}
                  {text(label, 24, 'semibold', colors.green)}
                </TouchableOpacity>
              ))}
            </View>
            <View style={{ width: 504 * s }}>
              {button(cancel, props.onHome, true)}
            </View>
          </Motion>
        </>
      );
      break;
    case 'qr':
      content =
        phase === 'qr' ? (
          <>
            <View style={section('top', 106)}>
              {text(palmTitle, 48, 'display')}
            </View>
            <View style={[section('top', 220), { alignItems: 'center' }]}>
              {image(icons.connected, 112)}
            </View>
            <View style={section('top', 363)}>
              {text(t('Palma conectada', 'Palm connected'), 40, 'display')}
            </View>
            <View style={section('top', 438)}>
              {text(
                t(
                  'Escaneie o QR Code para concluir o cadastro.',
                  'Scan the QR code to complete registration.',
                ),
                24,
                'regular',
                '#D9D9D9',
              )}
            </View>
            <View
              style={[
                styles.absolute,
                {
                  top: 516 * s,
                  width: 486 * s,
                  height: 472 * s,
                  borderWidth: StyleSheet.hairlineWidth,
                  borderColor: '#595E5A',
                  borderRadius: 32 * s,
                  borderTopRightRadius: 220 * s,
                  overflow: 'hidden',
                },
              ]}
            >
              <Image
                source={icons.qrGuide}
                resizeMode="stretch"
                style={[
                  styles.absolute,
                  { left: 16 * s, width: 476 * s, height: 472 * s },
                ]}
              />
            </View>
            <View style={section('top', 1028)}>
              {text(
                t(
                  'Mantenha o código dentro da área de leitura.',
                  'Keep the code inside the scanning area.',
                ),
                24,
                'regular',
                '#D9D9D9',
              )}
            </View>
            <Motion from={193 * s} loop={2000} style={section('bottom', 70)}>
              {button(cancel, props.onCancel, true)}
            </Motion>
          </>
        ) : (
          <>
            <Motion from={-201 * s} style={section('top', 78)}>
              {title(scanTitle, scanInstructions)}
            </Motion>
            <View style={centerArt(4)}>
              <ScanArtwork scale={s} />
            </View>
            <Motion from={193 * s} style={section('bottom', 70)}>
              {button(cancel, props.onCancel, true)}
            </Motion>
          </>
        );
      break;
    case 'form':
      content = (
        <>
          <Motion
            {...headerMotion}
            style={{ ...section('top', 78), ...styles.formHeader }}
          >
            {back(props.onOptions)}
            {text(t('Identificação', 'Identification'), 48, 'display')}
            <View style={{ width: 50 * s }}>
              {text(`${props.seconds}s`, 24, 'display', colors.red)}
            </View>
          </Motion>
          <View style={centerArt(-289)}>
            <Art kind="form" s={s} />
          </View>
          <Motion
            from={421 * s}
            delay={300}
            easing={easeActions}
            style={{ ...section('bottom', 71), gap: 56 * s }}
          >
            {card(
              <>
                {text(
                  t(
                    'Por favor, forneça as informações abaixo para vincular a biometria a um usuário.',
                    'Enter the information below to link the biometrics to a user.',
                  ),
                  24,
                  'regular',
                  colors.ink,
                  false,
                )}
                {props.fields.map(field => (
                  <View key={field.label} style={{ gap: 6 * s }}>
                    {text(field.label, 24, 'semibold', colors.ink, false)}
                    <TextInput
                      accessibilityLabel={field.label}
                      placeholder={field.placeholder}
                      placeholderTextColor="#B6B3C6"
                      value={field.value}
                      onChangeText={field.change}
                      keyboardType={field.keyboard}
                      autoCapitalize={field.keyboard ? 'none' : 'words'}
                      style={[
                        styles.input,
                        {
                          height: 72 * s,
                          borderRadius: 6 * s,
                          paddingHorizontal: 12 * s,
                          fontSize: 24 * s,
                        },
                      ]}
                    />
                  </View>
                ))}
              </>,
            )}
            {button(
              t('Confirmar', 'Confirm'),
              props.onSubmit,
              false,
              !props.canSubmit,
            )}
          </Motion>
        </>
      );
      break;
    case 'success':
    case 'done': {
      const registered = screen === 'done';
      content = (
        <>
          <Motion {...headerMotion} style={section('top', 78)}>
            {title(
              registered
                ? t(
                    'Biometria registrada\ncom sucesso!',
                    'Biometrics registered\nsuccessfully!',
                  )
                : t('Biometria já registrada', 'Biometrics already registered'),
            )}
          </Motion>
          <Motion
            fadeTo={1}
            delay={300}
            duration={401}
            easing={easeSuccess}
            style={centerArt(-181)}
          >
            <Art kind="success" s={s} />
          </Motion>
          <Motion
            from={421 * s}
            delay={300}
            easing={easeActions}
            style={{ ...section('bottom', 71), gap: 56 * s }}
          >
            {card(
              <>
                {text(
                  registered
                    ? t('Novo cadastro', 'New registration')
                    : t('Cadastro existente', 'Existing registration'),
                  30,
                  'display',
                  colors.ink,
                  false,
                )}
                {details(
                  [
                    [t('Nome', 'Name'), props.identity?.userName],
                    [t('Documento', 'Document'), props.identity?.document],
                    ['ID', props.identity?.userId],
                  ],
                  16,
                )}
              </>,
            )}
            {button(t('Escanear', 'Scan'), props.onHome)}
          </Motion>
        </>
      );
      break;
    }
    case 'settings':
    case 'general':
    case 'system': {
      const settings = screen === 'settings';
      const general = screen === 'general';
      const menuRow = (
        label: string,
        description: string,
        onPress: () => void,
      ) => (
        <TouchableOpacity
          accessibilityRole="button"
          onPress={onPress}
          style={[
            styles.menu,
            { padding: 24 * s, gap: 24 * s, borderRadius: 22 * s },
          ]}
        >
          {image(icons.settings, 40)}
          <View style={[styles.fill, { gap: 8 * s }]}>
            {text(label, 24, 'semibold', colors.ink, false)}
            {text(description, 20, 'regular', colors.ink, false)}
          </View>
          {image(icons.chevron, 28)}
        </TouchableOpacity>
      );
      content = (
        <View style={{ width: panel, marginTop: 78 * s, gap: 36 * s }}>
          <Motion
            {...headerMotion}
            loop={general ? undefined : 2000}
            style={{ ...styles.row, gap: 24 * s }}
          >
            {back(settings ? props.onHome : props.onSettings)}
            <View style={styles.fill}>
              {text(
                settings
                  ? t('Configurações', 'Settings')
                  : general
                  ? t('Configurações gerais', 'General settings')
                  : t('Informações do sistema', 'System information'),
                36,
                'display',
                colors.green,
                false,
              )}
            </View>
          </Motion>
          {settings ? (
            <>
              {text(
                t(
                  'Gerencie o terminal e consulte as informações do sistema.',
                  'Manage the terminal and view system information.',
                ),
                24,
                'regular',
                colors.ink,
                false,
              )}
              <View style={{ gap: 20 * s }}>
                {menuRow(
                  t('Configurações gerais', 'General settings'),
                  t(
                    'Idioma, conexão e preferências',
                    'Language, connection and preferences',
                  ),
                  props.onGeneral,
                )}
                {menuRow(
                  t('Informações do sistema', 'System information'),
                  t(
                    'Versões, série e dados do dispositivo',
                    'Versions, serial number and device details',
                  ),
                  props.onSystem,
                )}
              </View>
              {alert(
                t(
                  'Toque em uma opção para acessar os detalhes de configuração.',
                  'Select an option to view its settings.',
                ),
                'info',
              )}
            </>
          ) : general ? (
            card(
              <>
                {text(
                  t('Idioma', 'Language'),
                  24,
                  'semibold',
                  colors.ink,
                  false,
                )}
                {button('Português', () => props.onLocale('pt'))}
                {button('English', () => props.onLocale('en'))}
              </>,
            )
          ) : (
            <>
              {text(
                t(
                  'Dados do dispositivo e versões instaladas.',
                  'Device details and installed versions.',
                ),
                24,
                'regular',
                colors.ink,
                false,
              )}
              {card(details(props.details, 24))}
              {props.loadingModule
                ? alert(
                    t('Consultando o sistema…', 'Checking the system…'),
                    'info',
                  )
                : props.moduleAvailable
                ? alert(
                    t('Sistema atualizado!', 'System up to date!'),
                    'updated',
                  )
                : alert(
                    t(
                      'Dados do módulo indisponíveis.',
                      'Module information is unavailable.',
                    ),
                    'info',
                  )}
            </>
          )}
        </View>
      );
      break;
    }
    case 'notEnrolled':
    case 'error': {
      const notEnrolled = screen === 'notEnrolled';
      content = (
        <>
          <Motion {...headerMotion} loop={2000} style={section('top', 78)}>
            {title(palmTitle)}
          </Motion>
          <View style={[styles.middle, { width: 608 * s, gap: 32 * s }]}>
            {image(icons.error, 150)}
            {text(
              notEnrolled
                ? t('Palma não cadastrada', 'Palm not registered')
                : t('Não foi possível concluir', 'Could not complete'),
              36,
              'display',
              colors.ink,
            )}
            {text(
              notEnrolled
                ? t(
                    'Não foi possível concluir o cadastro. Entre em contato com o administrador para liberar o acesso e tente novamente.',
                    'Registration could not be completed. Contact your administrator to enable access and try again.',
                  )
                : failure,
              24,
              'regular',
              colors.ink,
              false,
            )}
            {alert(
              t(
                'Verifique a conexão do terminal antes de realizar uma nova tentativa.',
                'Check the terminal connection before trying again.',
              ),
              'warning',
            )}
          </View>
          <View style={section('bottom', 78)}>
            {button(
              t(`Concluir (${props.seconds}s)`, `Finish (${props.seconds}s)`),
              props.onHome,
            )}
          </View>
        </>
      );
      break;
    }
  }

  if (screen === 'form') {
    return (
      <ScrollView
        style={{ backgroundColor }}
        keyboardShouldPersistTaps="handled"
      >
        <View
          style={[styles.canvas, { minHeight: Math.max(height, 1440 * s) }]}
        >
          {content}
        </View>
      </ScrollView>
    );
  }
  return (
    <View
      style={[
        styles.canvas,
        styles.fill,
        isSettings && styles.top,
        { backgroundColor },
      ]}
    >
      {content}
    </View>
  );
}

const styles = StyleSheet.create({
  absolute: { position: 'absolute' },
  canvas: {
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
  text: { includeFontPadding: false },
  fill: { flex: 1 },
  top: { justifyContent: 'flex-start' },
  middle: { alignItems: 'center' },
  faded: { opacity: 0.3 },
  row: { flexDirection: 'row', alignItems: 'center' },
  formHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  button: { alignItems: 'center', justifyContent: 'center' },
  outline: { borderWidth: StyleSheet.hairlineWidth, borderColor: colors.white },
  primary: { backgroundColor: colors.yellow },
  disabled: { opacity: 0.5 },
  input: {
    fontFamily: fonts.regular,
    color: colors.ink,
    backgroundColor: colors.white,
    borderColor: '#DFE2E0',
    borderWidth: StyleSheet.hairlineWidth,
  },
  menu: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: colors.card,
  },
  alert: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    borderWidth: StyleSheet.hairlineWidth,
    elevation: 3,
  },
});
