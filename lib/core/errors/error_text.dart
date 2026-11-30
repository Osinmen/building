import '../../kernel/result/result.dart';

/// Turns any error into a message that is safe to show to the user.
String errorText(Object error) => error is Failure
    ? error.message
    : 'Something went wrong. Please try again.';
