import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/formatters/sanitizing_formatter.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/countdown.dart';
import 'package:palm_treeal_sdk/app/widgets/labeled_text_field.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_rings.dart';
import 'package:palm_treeal_sdk/app/widgets/primary_action_button.dart';
import 'package:palm_treeal_sdk/app/widgets/slide_in.dart';
import 'package:palm_treeal_sdk/app/widgets/user_badge.dart';
import 'package:palm_treeal_sdk/core/validation/input_rules.dart';
import 'package:palm_treeal_sdk/features/registration/domain/registration_input.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class RegistrationFormPage extends StatefulWidget {
  const new({this.onBack, this.onConfirm, this.onTimeout, super.key});

  final VoidCallback? onBack;
  final ValueChanged<RegistrationInput>? onConfirm;
  final VoidCallback? onTimeout;

  @override
  State<RegistrationFormPage> createState() => _RegistrationFormPageState();
}

class _RegistrationFormPageState extends State<RegistrationFormPage> {
  static const _entranceDelay = Duration(milliseconds: 300);
  static const _timeoutSeconds = 40;
  static const _headerSlot = 50.0;

  static const _nameFormatter = SanitizingFormatter(InputRules.filterName);
  static const _emailFormatter = SanitizingFormatter(InputRules.filterEmail);
  static const _phoneFormatter = SanitizingFormatter(InputRules.formatPhone);

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  late final Listenable _fields = Listenable.merge([_name, _email, _phone]);

  RegistrationInput get _input => RegistrationInput.sanitized(
    name: _name.text,
    email: _email.text,
    phone: _phone.text,
  );

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _confirm() {
    final input = _input;
    if (input.isValid) widget.onConfirm?.call(input);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      dark: false,
      child: Stack(
        children: [
          Positioned(
            top: 78,
            left: 40,
            right: 40,
            child: SlideIn(
              fromY: -259,
              delay: _entranceDelay,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: _headerSlot,
                    child: IconButton(
                      onPressed: widget.onBack,
                      tooltip: l10n.commonBack,
                      padding: EdgeInsets.zero,
                      icon: SvgPicture.asset(AppAssets.iconArrowBack),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.formTitle,
                        style: AppTextStyles.headline.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: _headerSlot,
                    child: Countdown(
                      seconds: _timeoutSeconds,
                      onElapsed: widget.onTimeout,
                      builder: (_, secondsLeft) => Text(
                        l10n.formCountdown(secondsLeft),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.countdown,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Align(
            child: Padding(
              padding: EdgeInsets.only(bottom: 578),
              child: UserBadge(tone: RingsTone.muted),
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 71,
            child: SlideIn(
              fromY: 421,
              delay: _entranceDelay,
              curve: const Cubic(0.22, 1, 0.36, 1),
              child: Column(
                spacing: 56,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        spacing: 24,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              l10n.formIntro,
                              style: AppTextStyles.body,
                            ),
                          ),
                          LabeledTextField(
                            label: l10n.formName,
                            hint: l10n.formNameHint,
                            controller: _name,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
                            inputFormatters: const [_nameFormatter],
                          ),
                          LabeledTextField(
                            label: l10n.formEmail,
                            hint: l10n.formEmailHint,
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            inputFormatters: const [_emailFormatter],
                          ),
                          LabeledTextField(
                            label: l10n.formPhone,
                            hint: l10n.formPhoneHint,
                            controller: _phone,
                            keyboardType: TextInputType.number,
                            inputFormatters: const [_phoneFormatter],
                          ),
                        ],
                      ),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: _fields,
                    builder: (_, _) => PrimaryActionButton(
                      label: l10n.formConfirm,
                      onPressed: _input.isValid ? _confirm : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
