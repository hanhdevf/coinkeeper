import 'package:flutter/foundation.dart';

/// Base failure type for use across the application.
@immutable
abstract class Failure {
  const Failure(this.message, {this.cause, this.stackTrace});

  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'Failure(message: $message)';
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    String message = 'Unknown failure',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.cause, super.stackTrace});
}

class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    super.cause,
    super.stackTrace,
  });
}
