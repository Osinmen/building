import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class Users extends Table with SyncableColumns {
  TextColumn get username => text().withLength(min: 1, max: 50)();
  TextColumn get displayName => text()();

  /// Hash only, never the password itself (see core/security).
  TextColumn get passwordHash => text()();

  /// Optional quick-login PIN hash for cashiers.
  TextColumn get pinHash => text().nullable()();
  TextColumn get roleId => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get lastLoginAt => dateTime().nullable()();
}
