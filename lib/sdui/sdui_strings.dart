import 'package:flutter/widgets.dart';

/// The renderer's own copy (validation messages, toasts), in English and
/// Indonesian, picked from the app locale. Content comes from the payload.
class SduiStrings {
  const SduiStrings._(this.languageCode);

  final String languageCode;

  bool get _id => languageCode == 'id';

  static SduiStrings of(BuildContext context) =>
      SduiStrings._(Localizations.maybeLocaleOf(context)?.languageCode ?? 'en');

  static const english = SduiStrings._('en');
  static const indonesian = SduiStrings._('id');

  String get required => _id ? 'Wajib diisi' : 'Required';
  String minLength(int n) => _id ? 'Minimal $n karakter' : 'At least $n characters';
  String maxLength(int n) => _id ? 'Maksimal $n karakter' : 'At most $n characters';
  String min(num n) => _id ? 'Minimal $n' : 'Minimum $n';
  String max(num n) => _id ? 'Maksimal $n' : 'Maximum $n';
  String get email => _id ? 'Masukkan email yang valid' : 'Enter a valid email';
  String get pattern => _id ? 'Periksa formatnya' : 'Check the format';
  String get choose => _id ? 'Pilih…' : 'Choose…';
  String get ended => _id ? 'Berakhir' : 'Ended';
  String action(String type, String to) => '${_id ? 'Aksi' : 'Action'}: $type → $to';
  String submitted(String to, int n) => 'submit → $to · $n ${_id ? 'field valid' : 'fields valid'}';
  String fixErrors(int n) => _id ? '$n field perlu diperbaiki' : '$n ${n == 1 ? 'field needs' : 'fields need'} fixing';

  /// A message from the server can be one string or one per language:
  /// `{ "en": "…", "id": "…" }`.
  String? localized(Object? text) {
    if (text is String) return text;
    if (text is Map) return (text[languageCode] ?? text['en'])?.toString();
    return null;
  }
}
