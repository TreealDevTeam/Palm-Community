import React, { useEffect, useRef } from 'react';
import {
  AccessibilityInfo,
  Animated,
  Easing,
  Image,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
  useWindowDimensions,
} from 'react-native';

type ScanScreenProps = {
  portuguese: boolean;
  leaving: boolean;
  onSettings: () => void;
  onRegister: () => void;
};

const artwork = [
  {
    id: 'hand',
    source: require('./assets/catraca/hand.png'),
    x: 93.56,
    y: 71.1,
    width: 157.403,
    height: 190.476,
    mirror: true,
  },
  {
    id: 'middle-ring',
    source: require('./assets/catraca/middle-ring.png'),
    x: 14.45,
    y: 15.1,
    width: 290.536,
    height: 290.87,
    opacity: 0.3,
  },
  {
    id: 'inner-ring',
    source: require('./assets/catraca/inner-ring.png'),
    x: 28.93,
    y: 29.49,
    width: 260.579,
    height: 261.316,
    opacity: 0.3,
  },
  {
    id: 'outer-ring',
    source: require('./assets/catraca/outer-ring.png'),
    x: -0.32,
    y: 0.32,
    width: 319.633,
    height: 320,
    opacity: 0.3,
  },
  {
    id: 'vertical-line',
    source: require('./assets/catraca/vertical-line.png'),
    x: -19,
    y: 159.5,
    width: 320,
    height: 1,
    rotation: '90deg',
  },
  {
    id: 'horizontal-line',
    source: require('./assets/catraca/horizontal-line.png'),
    x: 0,
    y: 140.96,
    width: 318.998,
    height: 1,
    rotation: '180deg',
  },
];

export default function ScanScreen({
  portuguese,
  leaving,
  onSettings,
  onRegister,
}: ScanScreenProps) {
  const { width, height } = useWindowDimensions();
  const scale = Math.min(width / 720, height / 1000, 1);
  const entrance = useRef(new Animated.Value(1)).current;
  const headerEntrance = useRef(new Animated.Value(1)).current;

  useEffect(() => {
    let active = true;
    let animation: Animated.CompositeAnimation | undefined;
    AccessibilityInfo.isReduceMotionEnabled()
      .then(reduceMotion => {
        if (!active || reduceMotion) return;
        entrance.setValue(0);
        headerEntrance.setValue(0);
        // The remaining 2 seconds of the Figma timeline hold the final pose.
        const timing = {
          toValue: 1,
          duration: 400,
          useNativeDriver: true,
          isInteraction: false,
        };
        animation = Animated.parallel([
          Animated.timing(entrance, { ...timing, easing: Easing.linear }),
          Animated.timing(headerEntrance, {
            ...timing,
            easing: Easing.bezier(0, 0, 0.58, 1),
          }),
        ]);
        animation.start();
      })
      .catch(() => {});
    return () => {
      active = false;
      animation?.stop();
    };
  }, [entrance, headerEntrance]);

  const translate = (progress: Animated.Value, start: number, end: number) => ({
    transform: [
      {
        translateY: progress.interpolate({
          inputRange: [0, 1],
          outputRange: [start * scale, end * scale],
        }),
      },
    ],
  });
  const bodyText = { fontSize: 24 * scale, lineHeight: 28.8 * scale };

  return (
    <View style={styles.screen}>
      <Animated.View
        style={[
          styles.section,
          { top: 78 * scale, width: 640 * scale },
          translate(headerEntrance, -201, 0),
        ]}
      >
        <Animated.View
          style={[
            styles.brand,
            { height: 48 * scale },
            translate(headerEntrance, -120, 0),
          ]}
        >
          <Image
            accessibilityLabel="Treeal"
            source={require('./assets/catraca/logo.png')}
            resizeMode="stretch"
            style={{ width: 172 * scale, height: 32 * scale }}
          />
          <TouchableOpacity
            accessibilityRole="button"
            accessibilityLabel={portuguese ? 'Configurações' : 'Settings'}
            disabled={leaving}
            hitSlop={8}
            onPress={onSettings}
            style={styles.settings}
          >
            <Image
              source={require('./assets/catraca/settings.png')}
              style={{ width: 48 * scale, height: 48 * scale }}
            />
          </TouchableOpacity>
        </Animated.View>
        <Text
          accessibilityRole="header"
          style={[
            styles.title,
            {
              marginTop: 64 * scale,
              fontSize: 48 * scale,
              lineHeight: 57.6 * scale,
            },
          ]}
        >
          {portuguese ? 'Posicione sua mão' : 'Position your hand'}
        </Text>
        <Text style={[styles.body, bodyText, { marginTop: 6 * scale }]}>
          {portuguese
            ? 'Centralize sua palma de acordo com o leitor biométrico no topo do dispositivo (círculo verde).'
            : 'Center your palm over the biometric reader at the top of the device (green circle).'}
        </Text>
      </Animated.View>
      <View
        style={[
          styles.artwork,
          {
            transform: [
              { translateX: 0.5 * scale },
              { translateY: -116 * scale },
            ],
          },
        ]}
      >
        <ScanArtwork scale={scale} />
      </View>
      <Animated.View
        style={[
          styles.section,
          { bottom: 53 * scale, width: 640 * scale },
          translate(entrance, 366, -16),
        ]}
      >
        <Text style={[styles.body, bodyText]}>
          {portuguese
            ? 'Ou para nova cadastro, clique no abaixo:'
            : 'To register, tap below.'}
        </Text>
        <TouchableOpacity
          accessibilityRole="button"
          disabled={leaving}
          onPress={onRegister}
          style={[
            styles.register,
            {
              marginTop: 56 * scale,
              minHeight: 70 * scale,
              borderRadius: 12 * scale,
              gap: 12 * scale,
            },
          ]}
        >
          <Image
            source={require('./assets/catraca/new-record.png')}
            style={{ width: 40 * scale, height: 40 * scale }}
          />
          <Text style={[styles.registerLabel, bodyText]}>
            {portuguese ? 'Novo registro' : 'New registration'}
          </Text>
        </TouchableOpacity>
      </Animated.View>
    </View>
  );
}

export function ScanArtwork({ scale }: { scale: number }) {
  return (
    <View
      pointerEvents="none"
      style={{ width: 319 * scale, height: 320 * scale }}
    >
      {artwork.map(
        ({
          id,
          source,
          x,
          y,
          width: layerWidth,
          height: layerHeight,
          mirror,
          rotation,
          opacity,
        }) => (
          <Image
            key={id}
            source={source}
            resizeMode="stretch"
            style={[
              styles.artworkLayer,
              {
                left: x * scale,
                top: y * scale,
                width: layerWidth * scale,
                height: layerHeight * scale,
                opacity,
                transform: [
                  { scaleX: mirror ? -1 : 1 },
                  { rotate: rotation ?? '0deg' },
                ],
              },
            ]}
          />
        ),
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, alignItems: 'center', overflow: 'hidden' },
  section: { position: 'absolute' },
  brand: { alignItems: 'center', justifyContent: 'center' },
  settings: { position: 'absolute', right: 0 },
  artwork: { position: 'absolute', top: '50%' },
  artworkLayer: { position: 'absolute' },
  title: {
    color: '#FFFFFF',
    fontFamily: 'ClashDisplay-Semibold',
    textAlign: 'center',
    includeFontPadding: false,
  },
  body: {
    color: '#FFFFFF',
    fontFamily: 'ClashGrotesk-400',
    textAlign: 'center',
    includeFontPadding: false,
  },
  register: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: '#FFFFFF',
  },
  registerLabel: {
    color: '#203224',
    fontFamily: 'ClashGrotesk-600',
    includeFontPadding: false,
  },
});
