import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'result.freezed.dart';

/// A freezed sealed union: equality, toString and copyWith for free (session 24, "Unions").
@freezed
sealed class AppError with _$AppError {
  const factory AppError.offline() = Offline;
  const factory AppError.timeout() = Timeout;
  const factory AppError.http(int status, {String? code}) = HttpError;
  const factory AppError.unexpected(String detail) = Unexpected;
}

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.error);
  final AppError error;
}

/// The ONLY place that knows about DioException (session 24, "One wrapper").
Future<Result<T>> guard<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on DioException catch (e) {
    return Err(switch (e.type) {
      DioExceptionType.connectionError => const AppError.offline(),
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        const AppError.timeout(),
      DioExceptionType.badResponse => AppError.http(
          e.response?.statusCode ?? 0,
          code: switch (e.response?.data) { {'code': final String code} => code, _ => null },
        ),
      _ => AppError.unexpected(e.message ?? e.type.name),
    });
  } on TypeError catch (e) {
    // Bad JSON is a bug, not a network problem: report it loudly in a real app.
    debugPrint('parse error: $e');
    return Err(AppError.unexpected('$e'));
  }
}
