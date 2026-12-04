import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/firebase/options.dart';

void main() {
  test('dev is a demo- project that only exists in the emulators', () {
    expect(optionsFor('dev').projectId, startsWith('demo-'));
  });

  test('there is no way to reach prod without configuring it on purpose', () {
    expect(() => optionsFor('prod'), throwsUnsupportedError);
  });
}