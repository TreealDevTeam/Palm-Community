import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';
import 'package:palm_treeal_sdk/features/success/domain/identification.dart';

final identificationProvider = Provider.autoDispose<Identification>(
  (ref) =>
      ref.watch(palmSdkProvider).lastIdentification ??
      const Identification(name: '', document: '', id: ''),
);
