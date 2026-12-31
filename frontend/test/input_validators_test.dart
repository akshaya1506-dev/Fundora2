import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/utils/input_validators.dart';

void main() {
  test('InputValidators validates names, emails, +91 numbers, passwords, and amounts', () {
    expect(InputValidators.validateName('A'), isNotNull);
    expect(InputValidators.validateName('Asha Rao'), isNull);

    expect(InputValidators.validateEmail('invalid'), isNotNull);
    expect(InputValidators.validateEmail('asha@fundora.app'), isNull);

    expect(InputValidators.validateIndianMobile('5123456789'), isNotNull);
    expect(InputValidators.validateIndianMobile('9876543210'), isNull);
    expect(InputValidators.validateIndianMobile('+919876543210'), isNull);

    expect(InputValidators.validateStrongPassword('12345'), isNotNull);
    expect(InputValidators.validateStrongPassword('abcdef'), isNotNull);
    expect(InputValidators.validateStrongPassword('123456'), isNotNull);
    expect(InputValidators.validateStrongPassword('Fundora123'), isNull);

    expect(InputValidators.validatePositiveAmount('0'), isNotNull);
    expect(InputValidators.validatePositiveAmount('-100'), isNotNull);
    expect(InputValidators.validatePositiveAmount('2500'), isNull);
  });
}
