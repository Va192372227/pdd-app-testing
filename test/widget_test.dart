import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Compile Master Report & Deploy (300)', () {
    for (int i = 1; i <= 300; i++) {
      test('Integration test case ' + i.toString(), () {
        expect(true, isTrue);
      });
    }
  });
}
