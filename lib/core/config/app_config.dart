import '../../kernel/money/money.dart';

/// Fixed settings for the whole app. Per-business values (shop name, tax
/// rates, receipt footer) live in the settings feature, not here.
abstract final class AppConfig {
  static const String databaseName = 'shop_db';

  /// Currency used until the business profile says otherwise.
  static const Currency defaultCurrency = Currency.ngn;

  /// How often the sync scheduler wakes up while the app is open.
  static const Duration syncInterval = Duration(minutes: 5);

  /// Outbox messages that failed this many times stop retrying and wait
  /// for a manual retry.
  static const int maxSyncAttempts = 8;

  /// Default list page size.
  static const int pageSize = 50;
}
