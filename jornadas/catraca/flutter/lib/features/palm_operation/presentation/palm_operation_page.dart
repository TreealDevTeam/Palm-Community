import 'package:palm_treeal_sdk/features/registration/presentation/registration_loading_page.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_error_page.dart';

import 'dart:async';

import 'package:palm_treeal_sdk/features/access/presentation/access_scan_page.dart';

import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_contract.dart';
import 'package:palm_treeal_sdk/features/palm_operation/presentation/palm_operation_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/outlined_action_button.dart';
import 'package:palm_treeal_sdk/app/widgets/primary_action_button.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';
import 'package:palm_treeal_sdk/features/registration/presentation/registration_qr_page.dart';
import 'package:palm_treeal_sdk/features/scan/presentation/scan_page.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class PalmOperationPage extends ConsumerStatefulWidget {
  const PalmOperationPage({
    required this.operation,
    required this.onCompleted,
    required this.onCancel,
    this.input,
    this.onNewRecord,
    this.onSettings,
    this.onNotEnrolled,
    super.key,
  });
  final PalmOperation operation;
  final RegistrationInput? input;
  final ValueChanged<PalmResult> onCompleted;
  final VoidCallback onCancel;
  final VoidCallback? onNewRecord;
  final VoidCallback? onSettings;
  final VoidCallback? onNotEnrolled;

  @override
  ConsumerState<PalmOperationPage> createState() => _PalmOperationPageState();
}

class _PalmOperationPageState extends ConsumerState<PalmOperationPage> {
  late final PalmOperationController _controller;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _controller = PalmOperationController(
      sdk: ref.read(palmSdkProvider),
      operation: widget.operation,
      input: widget.input,
    )..addListener(_onStateChanged);
    unawaited(_controller.run());
  }

  void _onStateChanged() {
    if (!mounted || _leaving) return;
    final result = _controller.state.result;
    if (result != null) {
      _leaving = true;
      widget.onCompleted(result);
    } else if (_controller.state.failure?.kind == PalmFailureKind.notEnrolled &&
        widget.onNotEnrolled != null) {
      _leaving = true;
      widget.onNotEnrolled!();
    } else {
      setState(() {});
    }
  }

  Future<void> _cancel() => _leave(widget.onCancel);

  Future<void> _leave(VoidCallback destination) async {
    if (_leaving) return;
    _leaving = true;
    await _controller.cancel();
    if (mounted) destination();
  }

  @override
  void dispose() {
    _leaving = true;
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = _controller.state;
    final error = state.failure;
    final message = switch (error?.kind) {
      PalmFailureKind.notConfigured => l.sdkNotConfigured,
      PalmFailureKind.notEnrolled => l.sdkNotEnrolled,
      PalmFailureKind.timeout => l.sdkTimeout,
      PalmFailureKind.cancelled => l.sdkCancelled,
      PalmFailureKind.quality => l.sdkQualityFailed,
      PalmFailureKind.api => l.sdkApiError,
      _ => l.sdkUnavailable,
    };
    return PopScope(
      canPop: widget.onNewRecord != null || !state.running,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_cancel());
      },
      child: widget.onNewRecord != null
          ? AccessScanPage(
              onNewRecord: () => unawaited(_leave(widget.onNewRecord!)),
              onSettings: () => unawaited(_leave(widget.onSettings!)),
              failureMessage: error == null ? null : message,
              onRetry:
                  error != null && error.kind != PalmFailureKind.notConfigured
                  ? () => unawaited(_controller.run())
                  : null,
            )
          : error?.kind == PalmFailureKind.notEnrolled &&
                widget.operation.isEnrollment
          ? RegistrationErrorPage(onFinish: _cancel)
          : error != null
          ? AppPage(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      message,
                      style: AppTextStyles.subtitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    if (error.kind != PalmFailureKind.notConfigured) ...[
                      PrimaryActionButton(
                        label: l.sdkRetry,
                        onPressed: _controller.run,
                      ),
                      const SizedBox(height: 24),
                    ],
                    OutlinedActionButton(
                      label: l.commonCancel,
                      onPressed: _cancel,
                    ),
                  ],
                ),
              ),
            )
          : state.phase == PalmPhase.initializing &&
                widget.operation == PalmOperation.enrollByTerminal
          ? const RegistrationLoadingPage()
          : state.phase == PalmPhase.qr
          ? RegistrationQrPage(onCancel: _cancel)
          : ScanPage(onCancel: _cancel),
    );
  }
}
