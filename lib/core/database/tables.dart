import 'package:drift/drift.dart';

/// Countries that have at least one playable channel.
class CountryRows extends Table {
  @override
  String get tableName => 'countries';

  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get flag => text()();

  @override
  Set<Column> get primaryKey => {code};
}

/// Playable channels. [categories] is a comma-separated list.
@TableIndex(name: 'channels_country_code', columns: {#countryCode})
class ChannelRows extends Table {
  @override
  String get tableName => 'channels';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get countryCode => text()();
  TextColumn get categories => text()();
  TextColumn get logoUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Stream links. Rows are inserted best quality first, so ordering by [id]
/// keeps that order.
@TableIndex(name: 'streams_channel_id', columns: {#channelId})
class StreamRows extends Table {
  @override
  String get tableName => 'streams';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get channelId => text()();
  TextColumn get url => text()();
  TextColumn get referrer => text().nullable()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get quality => text().nullable()();
  DateTimeColumn get lastFailedAt => dateTime().nullable()();
}

/// When each kind of data was last downloaded, for example `catalog`.
class SyncInfoRows extends Table {
  @override
  String get tableName => 'sync_info';

  TextColumn get key => text()();
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}
