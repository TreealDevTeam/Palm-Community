abstract final class InputRules {
  static const nameMaxLength = 80;
  static const emailMaxLength = 254;
  static const phoneMaxDigits = 11;

  static final _invalidNameChars = RegExp('[^A-Za-zÀ-ÖØ-öø-ÿ ]');
  static final _repeatedSpaces = RegExp(' {2,}');
  static final _invalidEmailChars = RegExp('[^A-Za-z0-9._%+@-]');
  static final _nonDigits = RegExp(r'\D');
  static final _emailLocal = RegExp(r'^[a-z0-9._%+-]+$');
  static final _emailLabel = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');
  static final _emailTld = RegExp(r'^[a-z]{2,}$');
  static final _nationalPhone = RegExp(r'^[1-9]{2}(?:9\d{8}|[2-8]\d{7})$');

  static String filterName(String value) {
    final cleaned = value
        .replaceAll(_invalidNameChars, '')
        .replaceAll(_repeatedSpaces, ' ')
        .trimLeft();
    return cleaned.length > nameMaxLength
        ? cleaned.substring(0, nameMaxLength)
        : cleaned;
  }

  static String sanitizeName(String value) => filterName(value).trim();

  static bool isValidName(String value) {
    final name = sanitizeName(value);
    return name.length >= 2 && name.replaceAll(' ', '').isNotEmpty;
  }

  static String filterEmail(String value) {
    final cleaned = value.replaceAll(_invalidEmailChars, '').toLowerCase();
    final at = cleaned.indexOf('@');
    final single = at < 0
        ? cleaned
        : cleaned.substring(0, at + 1) +
              cleaned.substring(at + 1).replaceAll('@', '');
    return single.length > emailMaxLength
        ? single.substring(0, emailMaxLength)
        : single;
  }

  static String sanitizeEmail(String value) => filterEmail(value);

  static bool isValidEmail(String value) {
    final email = sanitizeEmail(value);
    final parts = email.split('@');
    if (parts.length != 2) return false;
    final [local, domain] = parts;
    if (local.isEmpty || local.length > 64) return false;
    if (!_emailLocal.hasMatch(local)) return false;
    if (local.startsWith('.') || local.endsWith('.') || local.contains('..')) {
      return false;
    }
    final labels = domain.split('.');
    if (labels.length < 2) return false;
    return labels.every(_emailLabel.hasMatch) &&
        _emailTld.hasMatch(labels.last);
  }

  static String formatPhone(String value) {
    var digits = value.replaceAll(_nonDigits, '');
    if (value.startsWith('+55')) {
      digits = digits.substring(2);
    } else if (digits.length > phoneMaxDigits && digits.startsWith('55')) {
      digits = digits.substring(2);
    }
    if (digits.length > phoneMaxDigits) {
      digits = digits.substring(0, phoneMaxDigits);
    }
    if (digits.isEmpty) return '';
    final areaCode = digits.length > 2 ? digits.substring(0, 2) : digits;
    final number = digits.length > 2 ? digits.substring(2) : '';
    return number.isEmpty ? '+55 $areaCode' : '+55 $areaCode $number';
  }

  static String sanitizePhone(String value) => formatPhone(value);

  static bool isValidPhone(String value) {
    final formatted = formatPhone(value);
    if (formatted.isEmpty) return false;
    final national = formatted.replaceAll(_nonDigits, '').substring(2);
    return _nationalPhone.hasMatch(national);
  }
}
