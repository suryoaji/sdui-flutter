import 'package:flutter_test/flutter_test.dart';
import 'package:sdui_flutter/sdui/components/sdui_form.dart';
import 'package:sdui_flutter/sdui/sdui_strings.dart';

void main() {
  const en = SduiStrings.english;
  const id = SduiStrings.indonesian;

  final phone = <String, dynamic>{
    'name': 'phone',
    'type': 'tel',
    'required': true,
    'pattern': r'^08[0-9]{8,11}$',
    'error': {'en': 'Use a number that starts with 08', 'id': 'Gunakan nomor yang diawali 08'},
  };

  test('required fields', () {
    expect(sduiFieldError({'name': 'a', 'required': true}, '  ', en), 'Required');
    expect(sduiFieldError({'name': 'a', 'required': true}, null, id), 'Wajib diisi');
    expect(sduiFieldError({'name': 'a'}, '', en), isNull);
  });

  test('pattern uses the message from the payload, in the app language', () {
    expect(sduiFieldError(phone, '0712345678', en), 'Use a number that starts with 08');
    expect(sduiFieldError(phone, '0712345678', id), 'Gunakan nomor yang diawali 08');
    expect(sduiFieldError(phone, '081234567890', en), isNull);
  });

  test('length, number range and email', () {
    expect(sduiFieldError({'name': 'n', 'minLength': 3}, 'ab', en), 'At least 3 characters');
    expect(sduiFieldError({'name': 'n', 'maxLength': 2}, 'abc', id), 'Maksimal 2 karakter');
    expect(sduiFieldError({'name': 'i', 'type': 'number', 'min': 500000}, '1000', en), 'Minimum 500000');
    expect(sduiFieldError({'name': 'i', 'type': 'number', 'max': 10}, '11', en), 'Maximum 10');
    expect(sduiFieldError({'name': 'e', 'type': 'email'}, 'prita@', en), 'Enter a valid email');
    expect(sduiFieldError({'name': 'e', 'type': 'email'}, 'prita@mail.id', en), isNull);
  });

  test('a required checkbox has to be ticked', () {
    final terms = {'name': 'terms', 'type': 'checkbox', 'required': true};
    expect(sduiFieldError(terms, false, en), 'Required');
    expect(sduiFieldError(terms, true, en), isNull);
  });

  test('a bad pattern from the server is ignored', () {
    expect(sduiFieldError({'name': 'x', 'pattern': '(['}, 'anything', en), isNull);
  });

  test('showIf hides a field until its condition holds', () {
    final other = {
      'name': 'businessOther',
      'showIf': {'field': 'business', 'equals': 'Other'},
    };
    expect(sduiFieldShown(other, {'business': 'Warung'}), isFalse);
    expect(sduiFieldShown(other, {'business': 'Other'}), isTrue);
    final team = {
      'name': 'team',
      'showIf': {
        'field': 'plan',
        'in': ['Pro', 'Team'],
      },
    };
    expect(sduiFieldShown(team, {'plan': 'Team'}), isTrue);
    expect(sduiFieldShown({'name': 'plain'}, const {}), isTrue);
  });
}
