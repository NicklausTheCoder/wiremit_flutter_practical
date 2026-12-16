import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/validation/validators.dart';

void main() {
  group('Validators.otp', () {
    test('accepts six digits', () {
      expect(Validators.otp('123456'), isNull);
    });

    test('accepts 000000 as a format; the mock wallet rejects it later', () {
      expect(Validators.otp('000000'), isNull);
    });

    test('rejects empty input', () {
      expect(Validators.otp(''), isNotNull);
      expect(Validators.otp(null), isNotNull);
    });

    test('rejects wrong length and non-digits', () {
      expect(Validators.otp('12345'), isNotNull);
      expect(Validators.otp('1234567'), isNotNull);
      expect(Validators.otp('12a456'), isNotNull);
    });
  });

  group('Validators.upload', () {
    const oneMb = 1024 * 1024;

    test('accepts JPG, PNG and PDF in any case', () {
      expect(Validators.upload(fileName: 'id.jpg', sizeBytes: oneMb), isNull);
      expect(Validators.upload(fileName: 'id.JPEG', sizeBytes: oneMb), isNull);
      expect(Validators.upload(fileName: 'id.png', sizeBytes: oneMb), isNull);
      expect(Validators.upload(fileName: 'id.pdf', sizeBytes: oneMb), isNull);
    });

    test('rejects other types and files with no extension', () {
      expect(
        Validators.upload(fileName: 'id.heic', sizeBytes: oneMb),
        isNotNull,
      );
      expect(
        Validators.upload(fileName: 'passport', sizeBytes: oneMb),
        isNotNull,
      );
    });

    test('accepts exactly 5 MB and rejects anything over', () {
      expect(
        Validators.upload(fileName: 'id.jpg', sizeBytes: 5 * oneMb),
        isNull,
      );
      expect(
        Validators.upload(fileName: 'id.jpg', sizeBytes: 5 * oneMb + 1),
        isNotNull,
      );
    });

    test('rejects empty files', () {
      expect(Validators.upload(fileName: 'id.jpg', sizeBytes: 0), isNotNull);
    });
  });
}
