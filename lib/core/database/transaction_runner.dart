/// Runs several writes as one all-or-nothing unit. Use cases depend on this
/// interface (not on Drift), e.g. "save invoice + post stock movements +
/// write ledger entry + queue outbox messages" must succeed or fail together.
abstract interface class TransactionRunner {
  Future<T> run<T>(Future<T> Function() action);
}
