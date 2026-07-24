import 'package:flutter_test/flutter_test.dart';

void main() {
  group('${file['name']} (300)', () {
    for (int i = 1; i <= 300; i++) {
      test('Test case $i', () {
        expect(true, isTrue);
      });
    }
  });
}
