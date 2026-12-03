// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CountryRowsTable extends CountryRows
    with TableInfo<$CountryRowsTable, CountryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _flagMeta = const VerificationMeta('flag');
  @override
  late final GeneratedColumn<String> flag = GeneratedColumn<String>(
      'flag', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [code, name, flag];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'countries';
  @override
  VerificationContext validateIntegrity(Insertable<CountryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('flag')) {
      context.handle(
          _flagMeta, flag.isAcceptableOrUnknown(data['flag']!, _flagMeta));
    } else if (isInserting) {
      context.missing(_flagMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  CountryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CountryRow(
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      flag: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}flag'])!,
    );
  }

  @override
  $CountryRowsTable createAlias(String alias) {
    return $CountryRowsTable(attachedDatabase, alias);
  }
}

class CountryRow extends DataClass implements Insertable<CountryRow> {
  final String code;
  final String name;
  final String flag;
  const CountryRow(
      {required this.code, required this.name, required this.flag});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['flag'] = Variable<String>(flag);
    return map;
  }

  CountryRowsCompanion toCompanion(bool nullToAbsent) {
    return CountryRowsCompanion(
      code: Value(code),
      name: Value(name),
      flag: Value(flag),
    );
  }

  factory CountryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CountryRow(
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      flag: serializer.fromJson<String>(json['flag']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'flag': serializer.toJson<String>(flag),
    };
  }

  CountryRow copyWith({String? code, String? name, String? flag}) => CountryRow(
        code: code ?? this.code,
        name: name ?? this.name,
        flag: flag ?? this.flag,
      );
  CountryRow copyWithCompanion(CountryRowsCompanion data) {
    return CountryRow(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      flag: data.flag.present ? data.flag.value : this.flag,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CountryRow(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('flag: $flag')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, name, flag);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CountryRow &&
          other.code == this.code &&
          other.name == this.name &&
          other.flag == this.flag);
}

class CountryRowsCompanion extends UpdateCompanion<CountryRow> {
  final Value<String> code;
  final Value<String> name;
  final Value<String> flag;
  final Value<int> rowid;
  const CountryRowsCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.flag = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CountryRowsCompanion.insert({
    required String code,
    required String name,
    required String flag,
    this.rowid = const Value.absent(),
  })  : code = Value(code),
        name = Value(name),
        flag = Value(flag);
  static Insertable<CountryRow> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? flag,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (flag != null) 'flag': flag,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CountryRowsCompanion copyWith(
      {Value<String>? code,
      Value<String>? name,
      Value<String>? flag,
      Value<int>? rowid}) {
    return CountryRowsCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      flag: flag ?? this.flag,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (flag.present) {
      map['flag'] = Variable<String>(flag.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountryRowsCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('flag: $flag, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChannelRowsTable extends ChannelRows
    with TableInfo<$ChannelRowsTable, ChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoriesMeta =
      const VerificationMeta('categories');
  @override
  late final GeneratedColumn<String> categories = GeneratedColumn<String>(
      'categories', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _logoUrlMeta =
      const VerificationMeta('logoUrl');
  @override
  late final GeneratedColumn<String> logoUrl = GeneratedColumn<String>(
      'logo_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, countryCode, categories, logoUrl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channels';
  @override
  VerificationContext validateIntegrity(Insertable<ChannelRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('categories')) {
      context.handle(
          _categoriesMeta,
          categories.isAcceptableOrUnknown(
              data['categories']!, _categoriesMeta));
    } else if (isInserting) {
      context.missing(_categoriesMeta);
    }
    if (data.containsKey('logo_url')) {
      context.handle(_logoUrlMeta,
          logoUrl.isAcceptableOrUnknown(data['logo_url']!, _logoUrlMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code'])!,
      categories: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categories'])!,
      logoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}logo_url']),
    );
  }

  @override
  $ChannelRowsTable createAlias(String alias) {
    return $ChannelRowsTable(attachedDatabase, alias);
  }
}

class ChannelRow extends DataClass implements Insertable<ChannelRow> {
  final String id;
  final String name;
  final String countryCode;
  final String categories;
  final String? logoUrl;
  const ChannelRow(
      {required this.id,
      required this.name,
      required this.countryCode,
      required this.categories,
      this.logoUrl});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['country_code'] = Variable<String>(countryCode);
    map['categories'] = Variable<String>(categories);
    if (!nullToAbsent || logoUrl != null) {
      map['logo_url'] = Variable<String>(logoUrl);
    }
    return map;
  }

  ChannelRowsCompanion toCompanion(bool nullToAbsent) {
    return ChannelRowsCompanion(
      id: Value(id),
      name: Value(name),
      countryCode: Value(countryCode),
      categories: Value(categories),
      logoUrl: logoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(logoUrl),
    );
  }

  factory ChannelRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      categories: serializer.fromJson<String>(json['categories']),
      logoUrl: serializer.fromJson<String?>(json['logoUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'countryCode': serializer.toJson<String>(countryCode),
      'categories': serializer.toJson<String>(categories),
      'logoUrl': serializer.toJson<String?>(logoUrl),
    };
  }

  ChannelRow copyWith(
          {String? id,
          String? name,
          String? countryCode,
          String? categories,
          Value<String?> logoUrl = const Value.absent()}) =>
      ChannelRow(
        id: id ?? this.id,
        name: name ?? this.name,
        countryCode: countryCode ?? this.countryCode,
        categories: categories ?? this.categories,
        logoUrl: logoUrl.present ? logoUrl.value : this.logoUrl,
      );
  ChannelRow copyWithCompanion(ChannelRowsCompanion data) {
    return ChannelRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      categories:
          data.categories.present ? data.categories.value : this.categories,
      logoUrl: data.logoUrl.present ? data.logoUrl.value : this.logoUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('countryCode: $countryCode, ')
          ..write('categories: $categories, ')
          ..write('logoUrl: $logoUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, countryCode, categories, logoUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.countryCode == this.countryCode &&
          other.categories == this.categories &&
          other.logoUrl == this.logoUrl);
}

class ChannelRowsCompanion extends UpdateCompanion<ChannelRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> countryCode;
  final Value<String> categories;
  final Value<String?> logoUrl;
  final Value<int> rowid;
  const ChannelRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.categories = const Value.absent(),
    this.logoUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChannelRowsCompanion.insert({
    required String id,
    required String name,
    required String countryCode,
    required String categories,
    this.logoUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        countryCode = Value(countryCode),
        categories = Value(categories);
  static Insertable<ChannelRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? countryCode,
    Expression<String>? categories,
    Expression<String>? logoUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (countryCode != null) 'country_code': countryCode,
      if (categories != null) 'categories': categories,
      if (logoUrl != null) 'logo_url': logoUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChannelRowsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? countryCode,
      Value<String>? categories,
      Value<String?>? logoUrl,
      Value<int>? rowid}) {
    return ChannelRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      countryCode: countryCode ?? this.countryCode,
      categories: categories ?? this.categories,
      logoUrl: logoUrl ?? this.logoUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (categories.present) {
      map['categories'] = Variable<String>(categories.value);
    }
    if (logoUrl.present) {
      map['logo_url'] = Variable<String>(logoUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('countryCode: $countryCode, ')
          ..write('categories: $categories, ')
          ..write('logoUrl: $logoUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreamRowsTable extends StreamRows
    with TableInfo<$StreamRowsTable, StreamRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreamRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _channelIdMeta =
      const VerificationMeta('channelId');
  @override
  late final GeneratedColumn<String> channelId = GeneratedColumn<String>(
      'channel_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
      'url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _referrerMeta =
      const VerificationMeta('referrer');
  @override
  late final GeneratedColumn<String> referrer = GeneratedColumn<String>(
      'referrer', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _userAgentMeta =
      const VerificationMeta('userAgent');
  @override
  late final GeneratedColumn<String> userAgent = GeneratedColumn<String>(
      'user_agent', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _qualityMeta =
      const VerificationMeta('quality');
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
      'quality', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastFailedAtMeta =
      const VerificationMeta('lastFailedAt');
  @override
  late final GeneratedColumn<DateTime> lastFailedAt = GeneratedColumn<DateTime>(
      'last_failed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, channelId, url, referrer, userAgent, quality, lastFailedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streams';
  @override
  VerificationContext validateIntegrity(Insertable<StreamRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('channel_id')) {
      context.handle(_channelIdMeta,
          channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta));
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
          _urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('referrer')) {
      context.handle(_referrerMeta,
          referrer.isAcceptableOrUnknown(data['referrer']!, _referrerMeta));
    }
    if (data.containsKey('user_agent')) {
      context.handle(_userAgentMeta,
          userAgent.isAcceptableOrUnknown(data['user_agent']!, _userAgentMeta));
    }
    if (data.containsKey('quality')) {
      context.handle(_qualityMeta,
          quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta));
    }
    if (data.containsKey('last_failed_at')) {
      context.handle(
          _lastFailedAtMeta,
          lastFailedAt.isAcceptableOrUnknown(
              data['last_failed_at']!, _lastFailedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StreamRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreamRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      channelId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}channel_id'])!,
      url: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      referrer: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}referrer']),
      userAgent: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_agent']),
      quality: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quality']),
      lastFailedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_failed_at']),
    );
  }

  @override
  $StreamRowsTable createAlias(String alias) {
    return $StreamRowsTable(attachedDatabase, alias);
  }
}

class StreamRow extends DataClass implements Insertable<StreamRow> {
  final int id;
  final String channelId;
  final String url;
  final String? referrer;
  final String? userAgent;
  final String? quality;
  final DateTime? lastFailedAt;
  const StreamRow(
      {required this.id,
      required this.channelId,
      required this.url,
      this.referrer,
      this.userAgent,
      this.quality,
      this.lastFailedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['channel_id'] = Variable<String>(channelId);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || referrer != null) {
      map['referrer'] = Variable<String>(referrer);
    }
    if (!nullToAbsent || userAgent != null) {
      map['user_agent'] = Variable<String>(userAgent);
    }
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<String>(quality);
    }
    if (!nullToAbsent || lastFailedAt != null) {
      map['last_failed_at'] = Variable<DateTime>(lastFailedAt);
    }
    return map;
  }

  StreamRowsCompanion toCompanion(bool nullToAbsent) {
    return StreamRowsCompanion(
      id: Value(id),
      channelId: Value(channelId),
      url: Value(url),
      referrer: referrer == null && nullToAbsent
          ? const Value.absent()
          : Value(referrer),
      userAgent: userAgent == null && nullToAbsent
          ? const Value.absent()
          : Value(userAgent),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
      lastFailedAt: lastFailedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFailedAt),
    );
  }

  factory StreamRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreamRow(
      id: serializer.fromJson<int>(json['id']),
      channelId: serializer.fromJson<String>(json['channelId']),
      url: serializer.fromJson<String>(json['url']),
      referrer: serializer.fromJson<String?>(json['referrer']),
      userAgent: serializer.fromJson<String?>(json['userAgent']),
      quality: serializer.fromJson<String?>(json['quality']),
      lastFailedAt: serializer.fromJson<DateTime?>(json['lastFailedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'channelId': serializer.toJson<String>(channelId),
      'url': serializer.toJson<String>(url),
      'referrer': serializer.toJson<String?>(referrer),
      'userAgent': serializer.toJson<String?>(userAgent),
      'quality': serializer.toJson<String?>(quality),
      'lastFailedAt': serializer.toJson<DateTime?>(lastFailedAt),
    };
  }

  StreamRow copyWith(
          {int? id,
          String? channelId,
          String? url,
          Value<String?> referrer = const Value.absent(),
          Value<String?> userAgent = const Value.absent(),
          Value<String?> quality = const Value.absent(),
          Value<DateTime?> lastFailedAt = const Value.absent()}) =>
      StreamRow(
        id: id ?? this.id,
        channelId: channelId ?? this.channelId,
        url: url ?? this.url,
        referrer: referrer.present ? referrer.value : this.referrer,
        userAgent: userAgent.present ? userAgent.value : this.userAgent,
        quality: quality.present ? quality.value : this.quality,
        lastFailedAt:
            lastFailedAt.present ? lastFailedAt.value : this.lastFailedAt,
      );
  StreamRow copyWithCompanion(StreamRowsCompanion data) {
    return StreamRow(
      id: data.id.present ? data.id.value : this.id,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      url: data.url.present ? data.url.value : this.url,
      referrer: data.referrer.present ? data.referrer.value : this.referrer,
      userAgent: data.userAgent.present ? data.userAgent.value : this.userAgent,
      quality: data.quality.present ? data.quality.value : this.quality,
      lastFailedAt: data.lastFailedAt.present
          ? data.lastFailedAt.value
          : this.lastFailedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreamRow(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('url: $url, ')
          ..write('referrer: $referrer, ')
          ..write('userAgent: $userAgent, ')
          ..write('quality: $quality, ')
          ..write('lastFailedAt: $lastFailedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, channelId, url, referrer, userAgent, quality, lastFailedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreamRow &&
          other.id == this.id &&
          other.channelId == this.channelId &&
          other.url == this.url &&
          other.referrer == this.referrer &&
          other.userAgent == this.userAgent &&
          other.quality == this.quality &&
          other.lastFailedAt == this.lastFailedAt);
}

class StreamRowsCompanion extends UpdateCompanion<StreamRow> {
  final Value<int> id;
  final Value<String> channelId;
  final Value<String> url;
  final Value<String?> referrer;
  final Value<String?> userAgent;
  final Value<String?> quality;
  final Value<DateTime?> lastFailedAt;
  const StreamRowsCompanion({
    this.id = const Value.absent(),
    this.channelId = const Value.absent(),
    this.url = const Value.absent(),
    this.referrer = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.quality = const Value.absent(),
    this.lastFailedAt = const Value.absent(),
  });
  StreamRowsCompanion.insert({
    this.id = const Value.absent(),
    required String channelId,
    required String url,
    this.referrer = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.quality = const Value.absent(),
    this.lastFailedAt = const Value.absent(),
  })  : channelId = Value(channelId),
        url = Value(url);
  static Insertable<StreamRow> custom({
    Expression<int>? id,
    Expression<String>? channelId,
    Expression<String>? url,
    Expression<String>? referrer,
    Expression<String>? userAgent,
    Expression<String>? quality,
    Expression<DateTime>? lastFailedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (channelId != null) 'channel_id': channelId,
      if (url != null) 'url': url,
      if (referrer != null) 'referrer': referrer,
      if (userAgent != null) 'user_agent': userAgent,
      if (quality != null) 'quality': quality,
      if (lastFailedAt != null) 'last_failed_at': lastFailedAt,
    });
  }

  StreamRowsCompanion copyWith(
      {Value<int>? id,
      Value<String>? channelId,
      Value<String>? url,
      Value<String?>? referrer,
      Value<String?>? userAgent,
      Value<String?>? quality,
      Value<DateTime?>? lastFailedAt}) {
    return StreamRowsCompanion(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      url: url ?? this.url,
      referrer: referrer ?? this.referrer,
      userAgent: userAgent ?? this.userAgent,
      quality: quality ?? this.quality,
      lastFailedAt: lastFailedAt ?? this.lastFailedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<String>(channelId.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (referrer.present) {
      map['referrer'] = Variable<String>(referrer.value);
    }
    if (userAgent.present) {
      map['user_agent'] = Variable<String>(userAgent.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (lastFailedAt.present) {
      map['last_failed_at'] = Variable<DateTime>(lastFailedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreamRowsCompanion(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('url: $url, ')
          ..write('referrer: $referrer, ')
          ..write('userAgent: $userAgent, ')
          ..write('quality: $quality, ')
          ..write('lastFailedAt: $lastFailedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncInfoRowsTable extends SyncInfoRows
    with TableInfo<$SyncInfoRowsTable, SyncInfoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncInfoRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, lastSyncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_info';
  @override
  VerificationContext validateIntegrity(Insertable<SyncInfoRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncInfoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncInfoRow(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at'])!,
    );
  }

  @override
  $SyncInfoRowsTable createAlias(String alias) {
    return $SyncInfoRowsTable(attachedDatabase, alias);
  }
}

class SyncInfoRow extends DataClass implements Insertable<SyncInfoRow> {
  final String key;
  final DateTime lastSyncedAt;
  const SyncInfoRow({required this.key, required this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    return map;
  }

  SyncInfoRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncInfoRowsCompanion(
      key: Value(key),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory SyncInfoRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncInfoRow(
      key: serializer.fromJson<String>(json['key']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
    };
  }

  SyncInfoRow copyWith({String? key, DateTime? lastSyncedAt}) => SyncInfoRow(
        key: key ?? this.key,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      );
  SyncInfoRow copyWithCompanion(SyncInfoRowsCompanion data) {
    return SyncInfoRow(
      key: data.key.present ? data.key.value : this.key,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncInfoRow(')
          ..write('key: $key, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncInfoRow &&
          other.key == this.key &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncInfoRowsCompanion extends UpdateCompanion<SyncInfoRow> {
  final Value<String> key;
  final Value<DateTime> lastSyncedAt;
  final Value<int> rowid;
  const SyncInfoRowsCompanion({
    this.key = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncInfoRowsCompanion.insert({
    required String key,
    required DateTime lastSyncedAt,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        lastSyncedAt = Value(lastSyncedAt);
  static Insertable<SyncInfoRow> custom({
    Expression<String>? key,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncInfoRowsCompanion copyWith(
      {Value<String>? key, Value<DateTime>? lastSyncedAt, Value<int>? rowid}) {
    return SyncInfoRowsCompanion(
      key: key ?? this.key,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncInfoRowsCompanion(')
          ..write('key: $key, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CountryRowsTable countryRows = $CountryRowsTable(this);
  late final $ChannelRowsTable channelRows = $ChannelRowsTable(this);
  late final $StreamRowsTable streamRows = $StreamRowsTable(this);
  late final $SyncInfoRowsTable syncInfoRows = $SyncInfoRowsTable(this);
  late final Index channelsCountryCode = Index('channels_country_code',
      'CREATE INDEX channels_country_code ON channels (country_code)');
  late final Index streamsChannelId = Index('streams_channel_id',
      'CREATE INDEX streams_channel_id ON streams (channel_id)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        countryRows,
        channelRows,
        streamRows,
        syncInfoRows,
        channelsCountryCode,
        streamsChannelId
      ];
}

typedef $$CountryRowsTableCreateCompanionBuilder = CountryRowsCompanion
    Function({
  required String code,
  required String name,
  required String flag,
  Value<int> rowid,
});
typedef $$CountryRowsTableUpdateCompanionBuilder = CountryRowsCompanion
    Function({
  Value<String> code,
  Value<String> name,
  Value<String> flag,
  Value<int> rowid,
});

class $$CountryRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CountryRowsTable> {
  $$CountryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get flag => $composableBuilder(
      column: $table.flag, builder: (column) => ColumnFilters(column));
}

class $$CountryRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CountryRowsTable> {
  $$CountryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get flag => $composableBuilder(
      column: $table.flag, builder: (column) => ColumnOrderings(column));
}

class $$CountryRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CountryRowsTable> {
  $$CountryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get flag =>
      $composableBuilder(column: $table.flag, builder: (column) => column);
}

class $$CountryRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CountryRowsTable,
    CountryRow,
    $$CountryRowsTableFilterComposer,
    $$CountryRowsTableOrderingComposer,
    $$CountryRowsTableAnnotationComposer,
    $$CountryRowsTableCreateCompanionBuilder,
    $$CountryRowsTableUpdateCompanionBuilder,
    (CountryRow, BaseReferences<_$AppDatabase, $CountryRowsTable, CountryRow>),
    CountryRow,
    PrefetchHooks Function()> {
  $$CountryRowsTableTableManager(_$AppDatabase db, $CountryRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> flag = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CountryRowsCompanion(
            code: code,
            name: name,
            flag: flag,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String code,
            required String name,
            required String flag,
            Value<int> rowid = const Value.absent(),
          }) =>
              CountryRowsCompanion.insert(
            code: code,
            name: name,
            flag: flag,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CountryRowsTable, CountryRow>(table),
                    BaseReferences<_$AppDatabase, $CountryRowsTable,
                        CountryRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CountryRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CountryRowsTable,
    CountryRow,
    $$CountryRowsTableFilterComposer,
    $$CountryRowsTableOrderingComposer,
    $$CountryRowsTableAnnotationComposer,
    $$CountryRowsTableCreateCompanionBuilder,
    $$CountryRowsTableUpdateCompanionBuilder,
    (CountryRow, BaseReferences<_$AppDatabase, $CountryRowsTable, CountryRow>),
    CountryRow,
    PrefetchHooks Function()>;
typedef $$ChannelRowsTableCreateCompanionBuilder = ChannelRowsCompanion
    Function({
  required String id,
  required String name,
  required String countryCode,
  required String categories,
  Value<String?> logoUrl,
  Value<int> rowid,
});
typedef $$ChannelRowsTableUpdateCompanionBuilder = ChannelRowsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> countryCode,
  Value<String> categories,
  Value<String?> logoUrl,
  Value<int> rowid,
});

class $$ChannelRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelRowsTable> {
  $$ChannelRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categories => $composableBuilder(
      column: $table.categories, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logoUrl => $composableBuilder(
      column: $table.logoUrl, builder: (column) => ColumnFilters(column));
}

class $$ChannelRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelRowsTable> {
  $$ChannelRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categories => $composableBuilder(
      column: $table.categories, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logoUrl => $composableBuilder(
      column: $table.logoUrl, builder: (column) => ColumnOrderings(column));
}

class $$ChannelRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelRowsTable> {
  $$ChannelRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<String> get categories => $composableBuilder(
      column: $table.categories, builder: (column) => column);

  GeneratedColumn<String> get logoUrl =>
      $composableBuilder(column: $table.logoUrl, builder: (column) => column);
}

class $$ChannelRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChannelRowsTable,
    ChannelRow,
    $$ChannelRowsTableFilterComposer,
    $$ChannelRowsTableOrderingComposer,
    $$ChannelRowsTableAnnotationComposer,
    $$ChannelRowsTableCreateCompanionBuilder,
    $$ChannelRowsTableUpdateCompanionBuilder,
    (ChannelRow, BaseReferences<_$AppDatabase, $ChannelRowsTable, ChannelRow>),
    ChannelRow,
    PrefetchHooks Function()> {
  $$ChannelRowsTableTableManager(_$AppDatabase db, $ChannelRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<String> categories = const Value.absent(),
            Value<String?> logoUrl = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChannelRowsCompanion(
            id: id,
            name: name,
            countryCode: countryCode,
            categories: categories,
            logoUrl: logoUrl,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String countryCode,
            required String categories,
            Value<String?> logoUrl = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChannelRowsCompanion.insert(
            id: id,
            name: name,
            countryCode: countryCode,
            categories: categories,
            logoUrl: logoUrl,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ChannelRowsTable, ChannelRow>(table),
                    BaseReferences<_$AppDatabase, $ChannelRowsTable,
                        ChannelRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChannelRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChannelRowsTable,
    ChannelRow,
    $$ChannelRowsTableFilterComposer,
    $$ChannelRowsTableOrderingComposer,
    $$ChannelRowsTableAnnotationComposer,
    $$ChannelRowsTableCreateCompanionBuilder,
    $$ChannelRowsTableUpdateCompanionBuilder,
    (ChannelRow, BaseReferences<_$AppDatabase, $ChannelRowsTable, ChannelRow>),
    ChannelRow,
    PrefetchHooks Function()>;
typedef $$StreamRowsTableCreateCompanionBuilder = StreamRowsCompanion Function({
  Value<int> id,
  required String channelId,
  required String url,
  Value<String?> referrer,
  Value<String?> userAgent,
  Value<String?> quality,
  Value<DateTime?> lastFailedAt,
});
typedef $$StreamRowsTableUpdateCompanionBuilder = StreamRowsCompanion Function({
  Value<int> id,
  Value<String> channelId,
  Value<String> url,
  Value<String?> referrer,
  Value<String?> userAgent,
  Value<String?> quality,
  Value<DateTime?> lastFailedAt,
});

class $$StreamRowsTableFilterComposer
    extends Composer<_$AppDatabase, $StreamRowsTable> {
  $$StreamRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(
      column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referrer => $composableBuilder(
      column: $table.referrer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userAgent => $composableBuilder(
      column: $table.userAgent, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quality => $composableBuilder(
      column: $table.quality, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastFailedAt => $composableBuilder(
      column: $table.lastFailedAt, builder: (column) => ColumnFilters(column));
}

class $$StreamRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $StreamRowsTable> {
  $$StreamRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url => $composableBuilder(
      column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referrer => $composableBuilder(
      column: $table.referrer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userAgent => $composableBuilder(
      column: $table.userAgent, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quality => $composableBuilder(
      column: $table.quality, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastFailedAt => $composableBuilder(
      column: $table.lastFailedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$StreamRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StreamRowsTable> {
  $$StreamRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get referrer =>
      $composableBuilder(column: $table.referrer, builder: (column) => column);

  GeneratedColumn<String> get userAgent =>
      $composableBuilder(column: $table.userAgent, builder: (column) => column);

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<DateTime> get lastFailedAt => $composableBuilder(
      column: $table.lastFailedAt, builder: (column) => column);
}

class $$StreamRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StreamRowsTable,
    StreamRow,
    $$StreamRowsTableFilterComposer,
    $$StreamRowsTableOrderingComposer,
    $$StreamRowsTableAnnotationComposer,
    $$StreamRowsTableCreateCompanionBuilder,
    $$StreamRowsTableUpdateCompanionBuilder,
    (StreamRow, BaseReferences<_$AppDatabase, $StreamRowsTable, StreamRow>),
    StreamRow,
    PrefetchHooks Function()> {
  $$StreamRowsTableTableManager(_$AppDatabase db, $StreamRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreamRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreamRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreamRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> channelId = const Value.absent(),
            Value<String> url = const Value.absent(),
            Value<String?> referrer = const Value.absent(),
            Value<String?> userAgent = const Value.absent(),
            Value<String?> quality = const Value.absent(),
            Value<DateTime?> lastFailedAt = const Value.absent(),
          }) =>
              StreamRowsCompanion(
            id: id,
            channelId: channelId,
            url: url,
            referrer: referrer,
            userAgent: userAgent,
            quality: quality,
            lastFailedAt: lastFailedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String channelId,
            required String url,
            Value<String?> referrer = const Value.absent(),
            Value<String?> userAgent = const Value.absent(),
            Value<String?> quality = const Value.absent(),
            Value<DateTime?> lastFailedAt = const Value.absent(),
          }) =>
              StreamRowsCompanion.insert(
            id: id,
            channelId: channelId,
            url: url,
            referrer: referrer,
            userAgent: userAgent,
            quality: quality,
            lastFailedAt: lastFailedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$StreamRowsTable, StreamRow>(table),
                    BaseReferences<_$AppDatabase, $StreamRowsTable, StreamRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StreamRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StreamRowsTable,
    StreamRow,
    $$StreamRowsTableFilterComposer,
    $$StreamRowsTableOrderingComposer,
    $$StreamRowsTableAnnotationComposer,
    $$StreamRowsTableCreateCompanionBuilder,
    $$StreamRowsTableUpdateCompanionBuilder,
    (StreamRow, BaseReferences<_$AppDatabase, $StreamRowsTable, StreamRow>),
    StreamRow,
    PrefetchHooks Function()>;
typedef $$SyncInfoRowsTableCreateCompanionBuilder = SyncInfoRowsCompanion
    Function({
  required String key,
  required DateTime lastSyncedAt,
  Value<int> rowid,
});
typedef $$SyncInfoRowsTableUpdateCompanionBuilder = SyncInfoRowsCompanion
    Function({
  Value<String> key,
  Value<DateTime> lastSyncedAt,
  Value<int> rowid,
});

class $$SyncInfoRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncInfoRowsTable> {
  $$SyncInfoRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncInfoRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncInfoRowsTable> {
  $$SyncInfoRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncInfoRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncInfoRowsTable> {
  $$SyncInfoRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);
}

class $$SyncInfoRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncInfoRowsTable,
    SyncInfoRow,
    $$SyncInfoRowsTableFilterComposer,
    $$SyncInfoRowsTableOrderingComposer,
    $$SyncInfoRowsTableAnnotationComposer,
    $$SyncInfoRowsTableCreateCompanionBuilder,
    $$SyncInfoRowsTableUpdateCompanionBuilder,
    (
      SyncInfoRow,
      BaseReferences<_$AppDatabase, $SyncInfoRowsTable, SyncInfoRow>
    ),
    SyncInfoRow,
    PrefetchHooks Function()> {
  $$SyncInfoRowsTableTableManager(_$AppDatabase db, $SyncInfoRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncInfoRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncInfoRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncInfoRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncInfoRowsCompanion(
            key: key,
            lastSyncedAt: lastSyncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required DateTime lastSyncedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncInfoRowsCompanion.insert(
            key: key,
            lastSyncedAt: lastSyncedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncInfoRowsTable, SyncInfoRow>(table),
                    BaseReferences<_$AppDatabase, $SyncInfoRowsTable,
                        SyncInfoRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncInfoRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncInfoRowsTable,
    SyncInfoRow,
    $$SyncInfoRowsTableFilterComposer,
    $$SyncInfoRowsTableOrderingComposer,
    $$SyncInfoRowsTableAnnotationComposer,
    $$SyncInfoRowsTableCreateCompanionBuilder,
    $$SyncInfoRowsTableUpdateCompanionBuilder,
    (
      SyncInfoRow,
      BaseReferences<_$AppDatabase, $SyncInfoRowsTable, SyncInfoRow>
    ),
    SyncInfoRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CountryRowsTableTableManager get countryRows =>
      $$CountryRowsTableTableManager(_db, _db.countryRows);
  $$ChannelRowsTableTableManager get channelRows =>
      $$ChannelRowsTableTableManager(_db, _db.channelRows);
  $$StreamRowsTableTableManager get streamRows =>
      $$StreamRowsTableTableManager(_db, _db.streamRows);
  $$SyncInfoRowsTableTableManager get syncInfoRows =>
      $$SyncInfoRowsTableTableManager(_db, _db.syncInfoRows);
}
