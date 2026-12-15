import 'package:palm_treeal_sdk/features/settings/presentation/settings_page.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_error_page.dart';
import 'package:palm_treeal_sdk/features/palm_operation/presentation/palm_operation_page.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:palm_treeal_sdk/app/router/routes.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_form_page.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_options_page.dart';
import 'package:palm_treeal_sdk/features/access/presentation/access_result_page.dart';
import 'package:palm_treeal_sdk/features/success/presentation/success_page.dart';

final appRouterProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: Routes.start,
    routes: [
      GoRoute(
        path: Routes.settings,
        builder: (context, _) => SettingsPage(
          onBack: () => context.go(Routes.start),
          onSystem: () => context.push(Routes.systemInformation),
        ),
      ),
      GoRoute(
        path: Routes.systemInformation,
        builder: (context, _) => SystemInformationPage(onBack: context.pop),
      ),
      GoRoute(
        path: Routes.registerQrScan,
        builder: (context, _) => PalmOperationPage(
          operation: PalmOperation.enrollByQrCode,
          onCompleted: (result) => context.pushReplacement(
            result.outcome == PalmOutcome.alreadyEnrolled
                ? Routes.success
                : Routes.registerDone,
            extra: result,
          ),
          onCancel: () => context.go(Routes.start),
        ),
      ),
      GoRoute(
        path: Routes.registerQr,
        redirect: (_, _) => Routes.registerQrScan,
      ),
      GoRoute(
        path: Routes.registerError,
        builder: (context, _) =>
            RegistrationErrorPage(onFinish: () => context.go(Routes.start)),
      ),
      GoRoute(
        path: Routes.start,
        builder: (context, _) => PalmOperationPage(
          operation: PalmOperation.identify,
          onCompleted: (result) =>
              context.go(Routes.accessGranted, extra: result),
          onNotEnrolled: () => context.go(Routes.accessDenied),
          onCancel: () => context.go(Routes.start),
          onSettings: () => context.go(Routes.settings),
          onNewRecord: () => context.go(Routes.register),
        ),
      ),
      GoRoute(path: Routes.scan, redirect: (_, _) => Routes.start),
      GoRoute(
        path: Routes.accessGranted,
        redirect: (_, state) =>
            state.extra is PalmResult &&
                (state.extra as PalmResult).outcome == PalmOutcome.identified
            ? null
            : Routes.start,
        builder: (context, _) => AccessResultPage(
          granted: true,
          onFinish: () => context.go(Routes.start),
        ),
      ),
      GoRoute(
        path: Routes.accessDenied,
        builder: (context, _) => AccessResultPage(
          granted: false,
          onFinish: () => context.go(Routes.start),
        ),
      ),
      GoRoute(
        path: Routes.success,
        redirect: (_, state) => state.extra is PalmResult ? null : Routes.start,
        builder: (context, state) => SuccessPage(
          identification: (state.extra as PalmResult).identification,
          onFinish: () => context.go(Routes.start),
        ),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, _) => RegistrationOptionsPage(
          onDevice: () => context.push(Routes.registerForm),
          onQrCode: () => context.push(Routes.registerQrScan),
          onCancel: () => context.go(Routes.start),
        ),
      ),
      GoRoute(
        path: Routes.registerScan,
        redirect: (_, _) => Routes.registerForm,
      ),
      GoRoute(
        path: Routes.registerForm,
        builder: (context, _) => RegistrationFormPage(
          onBack: context.pop,
          onConfirm: (input) =>
              context.pushReplacement(Routes.registerLoading, extra: input),
          onTimeout: () => context.go(Routes.start),
        ),
      ),
      GoRoute(
        path: Routes.registerLoading,
        builder: (context, state) => PalmOperationPage(
          operation: PalmOperation.enrollByTerminal,
          input: state.extra is RegistrationInput
              ? state.extra as RegistrationInput
              : null,
          onCompleted: (result) => context.pushReplacement(
            result.outcome == PalmOutcome.alreadyEnrolled
                ? Routes.success
                : Routes.registerDone,
            extra: result,
          ),
          onCancel: () => context.go(Routes.start),
        ),
      ),
      GoRoute(
        path: Routes.registerDone,
        redirect: (_, state) => state.extra is PalmResult ? null : Routes.start,
        builder: (context, state) => SuccessPage(
          identification: (state.extra as PalmResult).identification,
          kind: SuccessKind.registration,
          onFinish: () => context.go(Routes.start),
        ),
      ),
    ],
  ),
);
