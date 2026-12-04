import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/hello/hello_repository.dart';

void main() {
  test('validation matches the rules', () {
    expect(HelloRepository.validate('  '), 'Say something first.');
    expect(HelloRepository.validate('a' * 100), isNull);
    expect(HelloRepository.validate('a' * 101), isNotNull);
  });

  test('a hello is written and shows up in latest()', () async {
    final db = FakeFirebaseFirestore();
    final repo = HelloRepository(db);
    await repo.sayHello('  hi from the emulator  ');
    expect(await repo.latest().first, ['hi from the emulator']);
  });
}