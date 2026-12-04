import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/telemetry/error_reporter.dart';

class FakeReporter implements ErrorReporter {
  final recorded = <Object>[];
  final logs = <String>[];
  @override
  void record(Object error, StackTrace stack) => recorded.add(error);
  @override
  void log(String message) => logs.add(message);
}

void main() {
  late FakeReporter reporter;
  setUp(() => reporter = FakeReporter());

  test('success passes the value through', () async {
    final result = await safeCall(reporter, () async => 42);
    expect((result as Ok<int>).value, 42);
    expect(reporter.recorded, isEmpty);
  });

  test('offline is expected: no report', () async {
    expect(await safeCall<int>(reporter, () => throw const SocketException('no route')),
        isA<Offline<int>>());
    expect(await safeCall<int>(reporter,
        () => throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable')), isA<Offline<int>>());
    expect(reporter.recorded, isEmpty);
  });

  test('anything else is unexpected: reported once', () async {
    final result = await safeCall<int>(reporter, () => throw const FormatException('bad data'));
    expect(result, isA<Failed<int>>());
    expect(reporter.recorded.single, isA<FormatException>());
  });
}
