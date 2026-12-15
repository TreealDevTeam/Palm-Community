import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk_diagnostics.dart';
import 'package:palm_treeal_sdk/core/sdk/palm_sdk.dart';

final appLocaleProvider = NotifierProvider<AppLocale, Locale?>(AppLocale.new);

class AppLocale extends Notifier<Locale?> {
  @override
  Locale? build() => null;
  void select(Locale locale) => state = locale;
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({required this.onBack, required this.onSystem, super.key});
  final VoidCallback onBack;
  final VoidCallback onSystem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SettingsLayout(
      title: l.startSettings,
      intro: l.settingsIntro,
      onBack: onBack,
      children: [
        _option(
          l.generalSettings,
          l.generalSettingsSubtitle,
          () => showDialog<void>(
            context: context,
            builder: (dialogContext) => SimpleDialog(
              title: Text(l.language),
              children: [
                for (final entry in {
                  'pt': 'Português',
                  'en': 'English',
                }.entries)
                  SimpleDialogOption(
                    onPressed: () {
                      ref
                          .read(appLocaleProvider.notifier)
                          .select(Locale(entry.key));
                      Navigator.pop(dialogContext);
                    },
                    child: Text(entry.value),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _option(l.systemInformation, l.systemInformationSubtitle, onSystem),
        const SizedBox(height: 20),
        _option(l.readQrTitle, l.readQrSubtitle, () {
          final sdk = ref.read(palmSdkProvider);
          showDialog<void>(
            context: context,
            builder: (_) => _QrDialog(sdk: sdk),
          );
        }),
        const SizedBox(height: 36),
        SettingsNotice(text: l.settingsHint, color: const Color(0xFF287CC5)),
      ],
    );
  }

  Widget _option(String title, String subtitle, VoidCallback onTap) => Material(
    color: AppColors.surfaceMuted,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Row(
          children: [
            const Icon(Icons.settings, color: AppColors.primary, size: 36),
            const SizedBox(width: 26),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.infoLabel),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: AppTextStyles.body.copyWith(fontSize: 21),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.primary, size: 32),
          ],
        ),
      ),
    ),
  );
}

class _QrDialog extends StatefulWidget {
  const _QrDialog({required this.sdk});
  final PalmSdk sdk;

  @override
  State<_QrDialog> createState() => _QrDialogState();
}

class _QrDialogState extends State<_QrDialog> {
  bool pending = true;
  late final Future<String> result;

  @override
  void initState() {
    super.initState();
    result = widget.sdk.readQrCode().whenComplete(() {
      pending = false;
    });
  }

  @override
  void dispose() {
    if (pending) unawaited(widget.sdk.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.readQrTitle),
      scrollable: true,
      content: FutureBuilder<String>(
        future: result,
        builder: (context, snapshot) {
          final error = snapshot.error;
          if (error is PlatformException && error.code == 'NOT_CONFIGURED') {
            return Text(l.sdkNotConfigured);
          }
          if (snapshot.hasError) return Text(l.sdkUnavailable);
          return Text(snapshot.data ?? l.readQrPrompt);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.commonBack),
        ),
      ],
    );
  }
}

class SystemInformationPage extends ConsumerWidget {
  const SystemInformationPage({required this.onBack, super.key});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final diagnostics = ref.watch(palmSdkDiagnosticsProvider);
    final module = ref.watch(palmModuleInfoProvider).asData?.value;
    final data = diagnostics.asData?.value;
    String libraryLabel(PalmLibraryStatus? status) => switch (status) {
      PalmLibraryStatus.present => l.sdkLibraryPresent,
      PalmLibraryStatus.missing => l.sdkLibraryMissing,
      PalmLibraryStatus.incompatible => l.sdkLibraryIncompatible,
      null => diagnostics.hasError ? l.notAvailable : l.sdkChecking,
    };
    return SettingsLayout(
      title: l.systemInformation,
      intro: l.systemIntro,
      onBack: onBack,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final entry in {
                l.moduleSerial:
                    module?['serialNumber'] as String? ?? l.notAvailable,
                l.applicationVersion:
                    data?.applicationVersion ?? l.notAvailable,
                l.moduleRomVersion:
                    module?['deviceRomVersion'] as String? ?? l.notAvailable,
                l.palmSdkVersion:
                    module?['sdkVersion'] as String? ?? l.notAvailable,
                l.moduleApplicationVersion:
                    module?['moduleAppVersion'] as String? ?? l.notAvailable,
                l.demoVersion: l.notAvailable,
                l.sdkTreealLibrary: libraryLabel(data?.treeal),
                l.sdkTencentLibrary: libraryLabel(data?.tencent),
              }.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.key, style: AppTextStyles.infoLabel),
                      const SizedBox(height: 6),
                      Text(entry.value, style: AppTextStyles.infoValue),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        SettingsNotice(
          text: l.sdkDiagnosticsHint,
          color: const Color(0xFF519C7A),
        ),
      ],
    );
  }
}

class SettingsLayout extends StatelessWidget {
  const SettingsLayout({
    required this.title,
    required this.intro,
    required this.onBack,
    required this.children,
    super.key,
  });
  final String title;
  final String intro;
  final VoidCallback onBack;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => AppPage(
    dark: false,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(40, 70, 40, 40),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              tooltip: AppLocalizations.of(context).commonBack,
              icon: const Icon(
                Icons.arrow_back,
                size: 44,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.heading.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(intro, style: AppTextStyles.body),
        const SizedBox(height: 36),
        ...children,
      ],
    ),
  );
}

class SettingsNotice extends StatelessWidget {
  const SettingsNotice({required this.text, required this.color, super.key});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Color.alphaBlend(color.withValues(alpha: 0.05), Colors.white),
      border: Border.all(color: color.withValues(alpha: 0.2)),
      borderRadius: BorderRadius.circular(6),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info, color: color, size: 28),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(color: color, fontSize: 23),
          ),
        ),
      ],
    ),
  );
}
