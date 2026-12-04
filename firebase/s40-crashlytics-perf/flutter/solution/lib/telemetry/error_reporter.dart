import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';

/// Report through an interface, not from everywhere (session 40).
abstract interface class ErrorReporter {
  void record(Object error, StackTrace stack);
  void log(String message);
}

class CrashlyticsReporter implements ErrorReporter {
  CrashlyticsReporter(this._crashlytics);
  final FirebaseCrashlytics _crashlytics;

  @override
  void record(Object error, StackTrace stack) => _crashlytics.recordError(error, stack);

  @override
  void log(String message) => _crashlytics.log(message);
}

sealed class NetResult<T> {
  const NetResult();
}

class Ok<T> extends NetResult<T> {
  const Ok(this.value);
  final T value;
}

class Offline<T> extends NetResult<T> {
  const Offline();
}

class Failed<T> extends NetResult<T> {
  const Failed();
}

/// Expected: no connection. Not worth a report.
bool isOffline(Object e) =>
    e is SocketException ||
    e is TimeoutException ||
    (e is FirebaseException && (e.code == 'unavailable' || e.code == 'network-request-failed'));

/// Record what you didn't plan for; don't record what you did (session 40).
Future<NetResult<T>> safeCall<T>(ErrorReporter reporter, Future<T> Function() call) async {
  try {
    return Ok(await call());
  } catch (e, stack) {
    if (isOffline(e)) return const Offline();
    reporter.record(e, stack);
    return const Failed();
  }
}

/// Measure the operations users wait for (session 40). Stopped even if [body] throws.
Future<T> traced<T>(String name, Future<T> Function() body, {Map<String, String> attributes = const {}}) async {
  final trace = FirebasePerformance.instance.newTrace(name);
  attributes.forEach(trace.putAttribute);
  await trace.start();
  try {
    return await body();
  } finally {
    await trace.stop();
  }
}
