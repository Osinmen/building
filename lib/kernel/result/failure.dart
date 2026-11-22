/// Expected, recoverable problems. Use cases return these inside a
/// [Result] instead of throwing, so the UI can show a clear message.
/// Bugs and truly unexpected errors are wrapped as [UnexpectedFailure].
sealed class Failure {
  const Failure(this.message);

  /// Human-readable text, safe to show to the user.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Input broke a rule (empty name, negative price, bad format).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.field});

  /// Which form field the problem belongs to, if any.
  final String? field;
}

/// The record asked for does not exist (or was deleted).
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// The action clashes with current data (duplicate SKU, stock would go
/// negative, invoice already voided, sync conflict).
final class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// The signed-in user is not allowed to do this.
final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// Local database or file problem.
final class StorageFailure extends Failure {
  const StorageFailure(super.message, {this.cause});
  final Object? cause;
}

/// Server unreachable or sync transport failed. The app is offline-first,
/// so callers normally queue the work instead of surfacing this.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {this.cause});
  final Object? cause;
}

/// Anything not anticipated. Log [cause] and [stackTrace]; show a generic
/// message to the user.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(
    super.message, {
    this.cause,
    this.stackTrace,
  });
  final Object? cause;
  final StackTrace? stackTrace;
}
