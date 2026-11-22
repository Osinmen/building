import '../../kernel/result/result.dart';

/// Thrown by the data layer (DAOs, file/printer services, transport).
/// Repositories and use cases catch these and return a [Failure].
class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

class StorageException extends AppException {
  const StorageException(super.message, {super.cause, super.stackTrace});
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause, super.stackTrace});
}

/// A record that should exist was not found (e.g. updating a deleted row).
class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.cause, super.stackTrace});
}

/// Runs [action] and turns anything thrown into an [Err]. Wrap the body of
/// a use case or repository method with this so nothing leaks to the UI.
Future<Result<T>> guardResult<T>(Future<T> Function() action) async {
  try {
    return Result.ok(await action());
  } on AppException catch (e, st) {
    return Result.err(switch (e) {
      StorageException() =>
        StorageFailure('Could not read or save data.', cause: e.cause ?? e),
      NetworkException() =>
        NetworkFailure('Could not reach the server.', cause: e.cause ?? e),
      NotFoundException() => NotFoundFailure(e.message),
      _ => UnexpectedFailure(e.message, cause: e, stackTrace: st),
    });
  } catch (e, st) {
    return Result.err(
      UnexpectedFailure('Something went wrong.', cause: e, stackTrace: st),
    );
  }
}
