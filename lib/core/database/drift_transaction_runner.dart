import 'package:drift/drift.dart';

import 'transaction_runner.dart';

final class DriftTransactionRunner implements TransactionRunner {
  const DriftTransactionRunner(this._db);

  final GeneratedDatabase _db;

  /// Nested calls join the outer transaction automatically (Drift tracks
  /// the current transaction through zones).
  @override
  Future<T> run<T>(Future<T> Function() action) => _db.transaction(action);
}
