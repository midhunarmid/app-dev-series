import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/hello/hello_repository.dart';

void main() {
  test('validation matches the rules', () {
    expect(HelloRepository.validate('  '), 'Say something first.');
    expect(HelloRepository.validate('a' * 100), isNull);
    expect(HelloRepository.validate('a' * 101), isNotNull);
  });

  test('a hello shows up in latest()', () async {
    final repo = HelloRepository();
    await repo.sayHello('  hi  ');
    expect(await repo.latest().first, ['hi']);
  });
}
