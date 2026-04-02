class Validators {
  static String? requiredText(String? value, {String message = 'Zorunlu alan'}) {
    if (value == null) return message;
    if (value.trim().isEmpty) return message;
    return null;
  }

  static String? email(String? value, {String message = 'Geçerli bir e-posta girin'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Zorunlu alan';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v)) return message;
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    final v = value ?? '';
    if (v.trim().isEmpty) return 'Zorunlu alan';
    if (v.length < minLength) return 'Şifre en az $minLength karakter olmalı';
    return null;
  }

  static String? positiveAmount(String? value, {String message = 'Tutar pozitif olmalı'}) {
    if (value == null || value.trim().isEmpty) return 'Zorunlu alan';
    final normalized = value.replaceAll('.', '').replaceAll(',', '.').trim();
    final v = double.tryParse(normalized);
    if (v == null) return 'Geçersiz sayı';
    if (v <= 0) return message;
    return null;
  }
}
