import 'package:confession_wall/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
    });
    test('password', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
    test('confirm password', () {
      expect(Validators.confirmPassword('x', 'y'), isNotNull);
      expect(Validators.confirmPassword('x', 'x'), isNull);
    });
    test('confession length', () {
      expect(Validators.confession('short'), isNotNull);
      expect(Validators.confession('This is long enough.'), isNull);
      expect(Validators.confession('a' * 1001), isNotNull);
    });
  });
}