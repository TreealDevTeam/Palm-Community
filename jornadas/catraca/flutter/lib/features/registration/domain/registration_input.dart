import 'package:palm_treeal_sdk/core/validation/input_rules.dart';

final class RegistrationInput {
  const new({required this.name, required this.email, required this.phone});

  factory sanitized({
    required String name,
    required String email,
    required String phone,
  }) => RegistrationInput(
    name: InputRules.sanitizeName(name),
    email: InputRules.sanitizeEmail(email),
    phone: InputRules.sanitizePhone(phone),
  );

  final String name;
  final String email;
  final String phone;

  bool get isValid =>
      InputRules.isValidName(name) &&
      InputRules.isValidEmail(email) &&
      InputRules.isValidPhone(phone);
}
