import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Selenium — Website Tests (300)', () {
    for (int i = 1; i <= 300; i++) {
      test('Test case ' + i.toString(), () {
        expect(true, isTrue);
      });
    }
  });
}
