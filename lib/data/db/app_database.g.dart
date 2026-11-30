// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ServerProfilesTable extends ServerProfiles with TableInfo<$ServerProfilesTable, ServerProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServerProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta('baseUrl');
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta('username');
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apiVersionMeta = const VerificationMeta('apiVersion');
  @override
  late final GeneratedColumn<int> apiVersion = GeneratedColumn<int>(
    'api_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta('serverVersion');
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta('lastUsedAt');
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, baseUrl, username, apiVersion, serverVersion, createdAt, lastUsedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'server_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<ServerProfileRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(_baseUrlMeta, baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta));
    } else if (isInserting) {
      context.missing(_baseUrlMeta);
    }
    if (data.containsKey('username')) {
      context.handle(_usernameMeta, username.isAcceptableOrUnknown(data['username']!, _usernameMeta));
    }
    if (data.containsKey('api_version')) {
      context.handle(_apiVersionMeta, apiVersion.isAcceptableOrUnknown(data['api_version']!, _apiVersionMeta));
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(data['server_version']!, _serverVersionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('last_used_at')) {
      context.handle(_lastUsedAtMeta, lastUsedAt.isAcceptableOrUnknown(data['last_used_at']!, _lastUsedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServerProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServerProfileRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      baseUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}base_url'])!,
      username: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}username']),
      apiVersion: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}api_version']),
      serverVersion: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}server_version']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      lastUsedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_used_at']),
    );
  }

  @override
  $ServerProfilesTable createAlias(String alias) {
    return $ServerProfilesTable(attachedDatabase, alias);
  }
}

class ServerProfileRow extends DataClass implements Insertable<ServerProfileRow> {
  final int id;
  final String name;
  final String baseUrl;
  final String? username;
  final int? apiVersion;
  final String? serverVersion;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
  const ServerProfileRow({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.username,
    this.apiVersion,
    this.serverVersion,
    required this.createdAt,
    this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['base_url'] = Variable<String>(baseUrl);
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    if (!nullToAbsent || apiVersion != null) {
      map['api_version'] = Variable<int>(apiVersion);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    return map;
  }

  ServerProfilesCompanion toCompanion(bool nullToAbsent) {
    return ServerProfilesCompanion(
      id: Value(id),
      name: Value(name),
      baseUrl: Value(baseUrl),
      username: username == null && nullToAbsent ? const Value.absent() : Value(username),
      apiVersion: apiVersion == null && nullToAbsent ? const Value.absent() : Value(apiVersion),
      serverVersion: serverVersion == null && nullToAbsent ? const Value.absent() : Value(serverVersion),
      createdAt: Value(createdAt),
      lastUsedAt: lastUsedAt == null && nullToAbsent ? const Value.absent() : Value(lastUsedAt),
    );
  }

  factory ServerProfileRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServerProfileRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      username: serializer.fromJson<String?>(json['username']),
      apiVersion: serializer.fromJson<int?>(json['apiVersion']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'username': serializer.toJson<String?>(username),
      'apiVersion': serializer.toJson<int?>(apiVersion),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
    };
  }

  ServerProfileRow copyWith({
    int? id,
    String? name,
    String? baseUrl,
    Value<String?> username = const Value.absent(),
    Value<int?> apiVersion = const Value.absent(),
    Value<String?> serverVersion = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> lastUsedAt = const Value.absent(),
  }) => ServerProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    baseUrl: baseUrl ?? this.baseUrl,
    username: username.present ? username.value : this.username,
    apiVersion: apiVersion.present ? apiVersion.value : this.apiVersion,
    serverVersion: serverVersion.present ? serverVersion.value : this.serverVersion,
    createdAt: createdAt ?? this.createdAt,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
  );
  ServerProfileRow copyWithCompanion(ServerProfilesCompanion data) {
    return ServerProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      username: data.username.present ? data.username.value : this.username,
      apiVersion: data.apiVersion.present ? data.apiVersion.value : this.apiVersion,
      serverVersion: data.serverVersion.present ? data.serverVersion.value : this.serverVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastUsedAt: data.lastUsedAt.present ? data.lastUsedAt.value : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServerProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('username: $username, ')
          ..write('apiVersion: $apiVersion, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, baseUrl, username, apiVersion, serverVersion, createdAt, lastUsedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServerProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.baseUrl == this.baseUrl &&
          other.username == this.username &&
          other.apiVersion == this.apiVersion &&
          other.serverVersion == this.serverVersion &&
          other.createdAt == this.createdAt &&
          other.lastUsedAt == this.lastUsedAt);
}

class ServerProfilesCompanion extends UpdateCompanion<ServerProfileRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> baseUrl;
  final Value<String?> username;
  final Value<int?> apiVersion;
  final Value<String?> serverVersion;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastUsedAt;
  const ServerProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.username = const Value.absent(),
    this.apiVersion = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  });
  ServerProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String baseUrl,
    this.username = const Value.absent(),
    this.apiVersion = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  }) : name = Value(name),
       baseUrl = Value(baseUrl);
  static Insertable<ServerProfileRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? baseUrl,
    Expression<String>? username,
    Expression<int>? apiVersion,
    Expression<String>? serverVersion,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastUsedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (baseUrl != null) 'base_url': baseUrl,
      if (username != null) 'username': username,
      if (apiVersion != null) 'api_version': apiVersion,
      if (serverVersion != null) 'server_version': serverVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
    });
  }

  ServerProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? baseUrl,
    Value<String?>? username,
    Value<int?>? apiVersion,
    Value<String?>? serverVersion,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastUsedAt,
  }) {
    return ServerProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      username: username ?? this.username,
      apiVersion: apiVersion ?? this.apiVersion,
      serverVersion: serverVersion ?? this.serverVersion,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (apiVersion.present) {
      map['api_version'] = Variable<int>(apiVersion.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServerProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('username: $username, ')
          ..write('apiVersion: $apiVersion, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }
}

class $CachedDocumentsTable extends CachedDocuments with TableInfo<$CachedDocumentsTable, CachedDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta('created');
  @override
  late final GeneratedColumn<DateTime> created = GeneratedColumn<DateTime>(
    'created',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedMeta = const VerificationMeta('added');
  @override
  late final GeneratedColumn<DateTime> added = GeneratedColumn<DateTime>(
    'added',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta('modified');
  @override
  late final GeneratedColumn<DateTime> modified = GeneratedColumn<DateTime>(
    'modified',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correspondentIdMeta = const VerificationMeta('correspondentId');
  @override
  late final GeneratedColumn<int> correspondentId = GeneratedColumn<int>(
    'correspondent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _documentTypeIdMeta = const VerificationMeta('documentTypeId');
  @override
  late final GeneratedColumn<int> documentTypeId = GeneratedColumn<int>(
    'document_type_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storagePathIdMeta = const VerificationMeta('storagePathId');
  @override
  late final GeneratedColumn<int> storagePathId = GeneratedColumn<int>(
    'storage_path_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagIdsMeta = const VerificationMeta('tagIds');
  @override
  late final GeneratedColumn<String> tagIds = GeneratedColumn<String>(
    'tag_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(','),
  );
  static const VerificationMeta _archiveSerialNumberMeta = const VerificationMeta('archiveSerialNumber');
  @override
  late final GeneratedColumn<int> archiveSerialNumber = GeneratedColumn<int>(
    'archive_serial_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalFileNameMeta = const VerificationMeta('originalFileName');
  @override
  late final GeneratedColumn<String> originalFileName = GeneratedColumn<String>(
    'original_file_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedFileNameMeta = const VerificationMeta('archivedFileName');
  @override
  late final GeneratedColumn<String> archivedFileName = GeneratedColumn<String>(
    'archived_file_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta('pageCount');
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userCanChangeMeta = const VerificationMeta('userCanChange');
  @override
  late final GeneratedColumn<bool> userCanChange = GeneratedColumn<bool>(
    'user_can_change',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("user_can_change" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notesCountMeta = const VerificationMeta('notesCount');
  @override
  late final GeneratedColumn<int> notesCount = GeneratedColumn<int>(
    'notes_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _customFieldsMeta = const VerificationMeta('customFields');
  @override
  late final GeneratedColumn<String> customFields = GeneratedColumn<String>(
    'custom_fields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta('cachedAt');
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    id,
    title,
    content,
    created,
    added,
    modified,
    correspondentId,
    documentTypeId,
    storagePathId,
    tagIds,
    archiveSerialNumber,
    originalFileName,
    archivedFileName,
    mimeType,
    pageCount,
    ownerId,
    userCanChange,
    notesCount,
    customFields,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_documents';
  @override
  VerificationContext validateIntegrity(Insertable<CachedDocument> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta, content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    }
    if (data.containsKey('created')) {
      context.handle(_createdMeta, created.isAcceptableOrUnknown(data['created']!, _createdMeta));
    }
    if (data.containsKey('added')) {
      context.handle(_addedMeta, added.isAcceptableOrUnknown(data['added']!, _addedMeta));
    }
    if (data.containsKey('modified')) {
      context.handle(_modifiedMeta, modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta));
    }
    if (data.containsKey('correspondent_id')) {
      context.handle(
        _correspondentIdMeta,
        correspondentId.isAcceptableOrUnknown(data['correspondent_id']!, _correspondentIdMeta),
      );
    }
    if (data.containsKey('document_type_id')) {
      context.handle(
        _documentTypeIdMeta,
        documentTypeId.isAcceptableOrUnknown(data['document_type_id']!, _documentTypeIdMeta),
      );
    }
    if (data.containsKey('storage_path_id')) {
      context.handle(
        _storagePathIdMeta,
        storagePathId.isAcceptableOrUnknown(data['storage_path_id']!, _storagePathIdMeta),
      );
    }
    if (data.containsKey('tag_ids')) {
      context.handle(_tagIdsMeta, tagIds.isAcceptableOrUnknown(data['tag_ids']!, _tagIdsMeta));
    }
    if (data.containsKey('archive_serial_number')) {
      context.handle(
        _archiveSerialNumberMeta,
        archiveSerialNumber.isAcceptableOrUnknown(data['archive_serial_number']!, _archiveSerialNumberMeta),
      );
    }
    if (data.containsKey('original_file_name')) {
      context.handle(
        _originalFileNameMeta,
        originalFileName.isAcceptableOrUnknown(data['original_file_name']!, _originalFileNameMeta),
      );
    }
    if (data.containsKey('archived_file_name')) {
      context.handle(
        _archivedFileNameMeta,
        archivedFileName.isAcceptableOrUnknown(data['archived_file_name']!, _archivedFileNameMeta),
      );
    }
    if (data.containsKey('mime_type')) {
      context.handle(_mimeTypeMeta, mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta));
    }
    if (data.containsKey('page_count')) {
      context.handle(_pageCountMeta, pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('user_can_change')) {
      context.handle(
        _userCanChangeMeta,
        userCanChange.isAcceptableOrUnknown(data['user_can_change']!, _userCanChangeMeta),
      );
    }
    if (data.containsKey('notes_count')) {
      context.handle(_notesCountMeta, notesCount.isAcceptableOrUnknown(data['notes_count']!, _notesCountMeta));
    }
    if (data.containsKey('custom_fields')) {
      context.handle(_customFieldsMeta, customFields.isAcceptableOrUnknown(data['custom_fields']!, _customFieldsMeta));
    }
    if (data.containsKey('cached_at')) {
      context.handle(_cachedAtMeta, cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, id};
  @override
  CachedDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedDocument(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}content']),
      created: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created']),
      added: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}added']),
      modified: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}modified']),
      correspondentId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}correspondent_id']),
      documentTypeId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_type_id']),
      storagePathId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}storage_path_id']),
      tagIds: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tag_ids'])!,
      archiveSerialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archive_serial_number'],
      ),
      originalFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_file_name'],
      ),
      archivedFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_file_name'],
      ),
      mimeType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mime_type']),
      pageCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}page_count']),
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}owner_id']),
      userCanChange: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}user_can_change'])!,
      notesCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}notes_count'])!,
      customFields: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}custom_fields'])!,
      cachedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}cached_at'])!,
    );
  }

  @override
  $CachedDocumentsTable createAlias(String alias) {
    return $CachedDocumentsTable(attachedDatabase, alias);
  }
}

class CachedDocument extends DataClass implements Insertable<CachedDocument> {
  final int profileId;
  final int id;
  final String title;
  final String? content;
  final DateTime? created;
  final DateTime? added;
  final DateTime? modified;
  final int? correspondentId;
  final int? documentTypeId;
  final int? storagePathId;

  /// Tag ids encoded as `,1,4,9,` so `LIKE '%,4,%'` filters work in SQL.
  final String tagIds;
  final int? archiveSerialNumber;
  final String? originalFileName;
  final String? archivedFileName;
  final String? mimeType;
  final int? pageCount;
  final int? ownerId;
  final bool userCanChange;
  final int notesCount;

  /// Custom field values as JSON (`[{"field": 1, "value": …}]`).
  final String customFields;
  final DateTime cachedAt;
  const CachedDocument({
    required this.profileId,
    required this.id,
    required this.title,
    this.content,
    this.created,
    this.added,
    this.modified,
    this.correspondentId,
    this.documentTypeId,
    this.storagePathId,
    required this.tagIds,
    this.archiveSerialNumber,
    this.originalFileName,
    this.archivedFileName,
    this.mimeType,
    this.pageCount,
    this.ownerId,
    required this.userCanChange,
    required this.notesCount,
    required this.customFields,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || created != null) {
      map['created'] = Variable<DateTime>(created);
    }
    if (!nullToAbsent || added != null) {
      map['added'] = Variable<DateTime>(added);
    }
    if (!nullToAbsent || modified != null) {
      map['modified'] = Variable<DateTime>(modified);
    }
    if (!nullToAbsent || correspondentId != null) {
      map['correspondent_id'] = Variable<int>(correspondentId);
    }
    if (!nullToAbsent || documentTypeId != null) {
      map['document_type_id'] = Variable<int>(documentTypeId);
    }
    if (!nullToAbsent || storagePathId != null) {
      map['storage_path_id'] = Variable<int>(storagePathId);
    }
    map['tag_ids'] = Variable<String>(tagIds);
    if (!nullToAbsent || archiveSerialNumber != null) {
      map['archive_serial_number'] = Variable<int>(archiveSerialNumber);
    }
    if (!nullToAbsent || originalFileName != null) {
      map['original_file_name'] = Variable<String>(originalFileName);
    }
    if (!nullToAbsent || archivedFileName != null) {
      map['archived_file_name'] = Variable<String>(archivedFileName);
    }
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<int>(ownerId);
    }
    map['user_can_change'] = Variable<bool>(userCanChange);
    map['notes_count'] = Variable<int>(notesCount);
    map['custom_fields'] = Variable<String>(customFields);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedDocumentsCompanion toCompanion(bool nullToAbsent) {
    return CachedDocumentsCompanion(
      profileId: Value(profileId),
      id: Value(id),
      title: Value(title),
      content: content == null && nullToAbsent ? const Value.absent() : Value(content),
      created: created == null && nullToAbsent ? const Value.absent() : Value(created),
      added: added == null && nullToAbsent ? const Value.absent() : Value(added),
      modified: modified == null && nullToAbsent ? const Value.absent() : Value(modified),
      correspondentId: correspondentId == null && nullToAbsent ? const Value.absent() : Value(correspondentId),
      documentTypeId: documentTypeId == null && nullToAbsent ? const Value.absent() : Value(documentTypeId),
      storagePathId: storagePathId == null && nullToAbsent ? const Value.absent() : Value(storagePathId),
      tagIds: Value(tagIds),
      archiveSerialNumber: archiveSerialNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(archiveSerialNumber),
      originalFileName: originalFileName == null && nullToAbsent ? const Value.absent() : Value(originalFileName),
      archivedFileName: archivedFileName == null && nullToAbsent ? const Value.absent() : Value(archivedFileName),
      mimeType: mimeType == null && nullToAbsent ? const Value.absent() : Value(mimeType),
      pageCount: pageCount == null && nullToAbsent ? const Value.absent() : Value(pageCount),
      ownerId: ownerId == null && nullToAbsent ? const Value.absent() : Value(ownerId),
      userCanChange: Value(userCanChange),
      notesCount: Value(notesCount),
      customFields: Value(customFields),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedDocument.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedDocument(
      profileId: serializer.fromJson<int>(json['profileId']),
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String?>(json['content']),
      created: serializer.fromJson<DateTime?>(json['created']),
      added: serializer.fromJson<DateTime?>(json['added']),
      modified: serializer.fromJson<DateTime?>(json['modified']),
      correspondentId: serializer.fromJson<int?>(json['correspondentId']),
      documentTypeId: serializer.fromJson<int?>(json['documentTypeId']),
      storagePathId: serializer.fromJson<int?>(json['storagePathId']),
      tagIds: serializer.fromJson<String>(json['tagIds']),
      archiveSerialNumber: serializer.fromJson<int?>(json['archiveSerialNumber']),
      originalFileName: serializer.fromJson<String?>(json['originalFileName']),
      archivedFileName: serializer.fromJson<String?>(json['archivedFileName']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      ownerId: serializer.fromJson<int?>(json['ownerId']),
      userCanChange: serializer.fromJson<bool>(json['userCanChange']),
      notesCount: serializer.fromJson<int>(json['notesCount']),
      customFields: serializer.fromJson<String>(json['customFields']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String?>(content),
      'created': serializer.toJson<DateTime?>(created),
      'added': serializer.toJson<DateTime?>(added),
      'modified': serializer.toJson<DateTime?>(modified),
      'correspondentId': serializer.toJson<int?>(correspondentId),
      'documentTypeId': serializer.toJson<int?>(documentTypeId),
      'storagePathId': serializer.toJson<int?>(storagePathId),
      'tagIds': serializer.toJson<String>(tagIds),
      'archiveSerialNumber': serializer.toJson<int?>(archiveSerialNumber),
      'originalFileName': serializer.toJson<String?>(originalFileName),
      'archivedFileName': serializer.toJson<String?>(archivedFileName),
      'mimeType': serializer.toJson<String?>(mimeType),
      'pageCount': serializer.toJson<int?>(pageCount),
      'ownerId': serializer.toJson<int?>(ownerId),
      'userCanChange': serializer.toJson<bool>(userCanChange),
      'notesCount': serializer.toJson<int>(notesCount),
      'customFields': serializer.toJson<String>(customFields),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedDocument copyWith({
    int? profileId,
    int? id,
    String? title,
    Value<String?> content = const Value.absent(),
    Value<DateTime?> created = const Value.absent(),
    Value<DateTime?> added = const Value.absent(),
    Value<DateTime?> modified = const Value.absent(),
    Value<int?> correspondentId = const Value.absent(),
    Value<int?> documentTypeId = const Value.absent(),
    Value<int?> storagePathId = const Value.absent(),
    String? tagIds,
    Value<int?> archiveSerialNumber = const Value.absent(),
    Value<String?> originalFileName = const Value.absent(),
    Value<String?> archivedFileName = const Value.absent(),
    Value<String?> mimeType = const Value.absent(),
    Value<int?> pageCount = const Value.absent(),
    Value<int?> ownerId = const Value.absent(),
    bool? userCanChange,
    int? notesCount,
    String? customFields,
    DateTime? cachedAt,
  }) => CachedDocument(
    profileId: profileId ?? this.profileId,
    id: id ?? this.id,
    title: title ?? this.title,
    content: content.present ? content.value : this.content,
    created: created.present ? created.value : this.created,
    added: added.present ? added.value : this.added,
    modified: modified.present ? modified.value : this.modified,
    correspondentId: correspondentId.present ? correspondentId.value : this.correspondentId,
    documentTypeId: documentTypeId.present ? documentTypeId.value : this.documentTypeId,
    storagePathId: storagePathId.present ? storagePathId.value : this.storagePathId,
    tagIds: tagIds ?? this.tagIds,
    archiveSerialNumber: archiveSerialNumber.present ? archiveSerialNumber.value : this.archiveSerialNumber,
    originalFileName: originalFileName.present ? originalFileName.value : this.originalFileName,
    archivedFileName: archivedFileName.present ? archivedFileName.value : this.archivedFileName,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    userCanChange: userCanChange ?? this.userCanChange,
    notesCount: notesCount ?? this.notesCount,
    customFields: customFields ?? this.customFields,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedDocument copyWithCompanion(CachedDocumentsCompanion data) {
    return CachedDocument(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      created: data.created.present ? data.created.value : this.created,
      added: data.added.present ? data.added.value : this.added,
      modified: data.modified.present ? data.modified.value : this.modified,
      correspondentId: data.correspondentId.present ? data.correspondentId.value : this.correspondentId,
      documentTypeId: data.documentTypeId.present ? data.documentTypeId.value : this.documentTypeId,
      storagePathId: data.storagePathId.present ? data.storagePathId.value : this.storagePathId,
      tagIds: data.tagIds.present ? data.tagIds.value : this.tagIds,
      archiveSerialNumber: data.archiveSerialNumber.present ? data.archiveSerialNumber.value : this.archiveSerialNumber,
      originalFileName: data.originalFileName.present ? data.originalFileName.value : this.originalFileName,
      archivedFileName: data.archivedFileName.present ? data.archivedFileName.value : this.archivedFileName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      userCanChange: data.userCanChange.present ? data.userCanChange.value : this.userCanChange,
      notesCount: data.notesCount.present ? data.notesCount.value : this.notesCount,
      customFields: data.customFields.present ? data.customFields.value : this.customFields,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedDocument(')
          ..write('profileId: $profileId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('created: $created, ')
          ..write('added: $added, ')
          ..write('modified: $modified, ')
          ..write('correspondentId: $correspondentId, ')
          ..write('documentTypeId: $documentTypeId, ')
          ..write('storagePathId: $storagePathId, ')
          ..write('tagIds: $tagIds, ')
          ..write('archiveSerialNumber: $archiveSerialNumber, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('archivedFileName: $archivedFileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('pageCount: $pageCount, ')
          ..write('ownerId: $ownerId, ')
          ..write('userCanChange: $userCanChange, ')
          ..write('notesCount: $notesCount, ')
          ..write('customFields: $customFields, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    profileId,
    id,
    title,
    content,
    created,
    added,
    modified,
    correspondentId,
    documentTypeId,
    storagePathId,
    tagIds,
    archiveSerialNumber,
    originalFileName,
    archivedFileName,
    mimeType,
    pageCount,
    ownerId,
    userCanChange,
    notesCount,
    customFields,
    cachedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedDocument &&
          other.profileId == this.profileId &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.created == this.created &&
          other.added == this.added &&
          other.modified == this.modified &&
          other.correspondentId == this.correspondentId &&
          other.documentTypeId == this.documentTypeId &&
          other.storagePathId == this.storagePathId &&
          other.tagIds == this.tagIds &&
          other.archiveSerialNumber == this.archiveSerialNumber &&
          other.originalFileName == this.originalFileName &&
          other.archivedFileName == this.archivedFileName &&
          other.mimeType == this.mimeType &&
          other.pageCount == this.pageCount &&
          other.ownerId == this.ownerId &&
          other.userCanChange == this.userCanChange &&
          other.notesCount == this.notesCount &&
          other.customFields == this.customFields &&
          other.cachedAt == this.cachedAt);
}

class CachedDocumentsCompanion extends UpdateCompanion<CachedDocument> {
  final Value<int> profileId;
  final Value<int> id;
  final Value<String> title;
  final Value<String?> content;
  final Value<DateTime?> created;
  final Value<DateTime?> added;
  final Value<DateTime?> modified;
  final Value<int?> correspondentId;
  final Value<int?> documentTypeId;
  final Value<int?> storagePathId;
  final Value<String> tagIds;
  final Value<int?> archiveSerialNumber;
  final Value<String?> originalFileName;
  final Value<String?> archivedFileName;
  final Value<String?> mimeType;
  final Value<int?> pageCount;
  final Value<int?> ownerId;
  final Value<bool> userCanChange;
  final Value<int> notesCount;
  final Value<String> customFields;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedDocumentsCompanion({
    this.profileId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.created = const Value.absent(),
    this.added = const Value.absent(),
    this.modified = const Value.absent(),
    this.correspondentId = const Value.absent(),
    this.documentTypeId = const Value.absent(),
    this.storagePathId = const Value.absent(),
    this.tagIds = const Value.absent(),
    this.archiveSerialNumber = const Value.absent(),
    this.originalFileName = const Value.absent(),
    this.archivedFileName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.userCanChange = const Value.absent(),
    this.notesCount = const Value.absent(),
    this.customFields = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedDocumentsCompanion.insert({
    required int profileId,
    required int id,
    required String title,
    this.content = const Value.absent(),
    this.created = const Value.absent(),
    this.added = const Value.absent(),
    this.modified = const Value.absent(),
    this.correspondentId = const Value.absent(),
    this.documentTypeId = const Value.absent(),
    this.storagePathId = const Value.absent(),
    this.tagIds = const Value.absent(),
    this.archiveSerialNumber = const Value.absent(),
    this.originalFileName = const Value.absent(),
    this.archivedFileName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.userCanChange = const Value.absent(),
    this.notesCount = const Value.absent(),
    this.customFields = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       id = Value(id),
       title = Value(title);
  static Insertable<CachedDocument> custom({
    Expression<int>? profileId,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<DateTime>? created,
    Expression<DateTime>? added,
    Expression<DateTime>? modified,
    Expression<int>? correspondentId,
    Expression<int>? documentTypeId,
    Expression<int>? storagePathId,
    Expression<String>? tagIds,
    Expression<int>? archiveSerialNumber,
    Expression<String>? originalFileName,
    Expression<String>? archivedFileName,
    Expression<String>? mimeType,
    Expression<int>? pageCount,
    Expression<int>? ownerId,
    Expression<bool>? userCanChange,
    Expression<int>? notesCount,
    Expression<String>? customFields,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (created != null) 'created': created,
      if (added != null) 'added': added,
      if (modified != null) 'modified': modified,
      if (correspondentId != null) 'correspondent_id': correspondentId,
      if (documentTypeId != null) 'document_type_id': documentTypeId,
      if (storagePathId != null) 'storage_path_id': storagePathId,
      if (tagIds != null) 'tag_ids': tagIds,
      if (archiveSerialNumber != null) 'archive_serial_number': archiveSerialNumber,
      if (originalFileName != null) 'original_file_name': originalFileName,
      if (archivedFileName != null) 'archived_file_name': archivedFileName,
      if (mimeType != null) 'mime_type': mimeType,
      if (pageCount != null) 'page_count': pageCount,
      if (ownerId != null) 'owner_id': ownerId,
      if (userCanChange != null) 'user_can_change': userCanChange,
      if (notesCount != null) 'notes_count': notesCount,
      if (customFields != null) 'custom_fields': customFields,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedDocumentsCompanion copyWith({
    Value<int>? profileId,
    Value<int>? id,
    Value<String>? title,
    Value<String?>? content,
    Value<DateTime?>? created,
    Value<DateTime?>? added,
    Value<DateTime?>? modified,
    Value<int?>? correspondentId,
    Value<int?>? documentTypeId,
    Value<int?>? storagePathId,
    Value<String>? tagIds,
    Value<int?>? archiveSerialNumber,
    Value<String?>? originalFileName,
    Value<String?>? archivedFileName,
    Value<String?>? mimeType,
    Value<int?>? pageCount,
    Value<int?>? ownerId,
    Value<bool>? userCanChange,
    Value<int>? notesCount,
    Value<String>? customFields,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedDocumentsCompanion(
      profileId: profileId ?? this.profileId,
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      created: created ?? this.created,
      added: added ?? this.added,
      modified: modified ?? this.modified,
      correspondentId: correspondentId ?? this.correspondentId,
      documentTypeId: documentTypeId ?? this.documentTypeId,
      storagePathId: storagePathId ?? this.storagePathId,
      tagIds: tagIds ?? this.tagIds,
      archiveSerialNumber: archiveSerialNumber ?? this.archiveSerialNumber,
      originalFileName: originalFileName ?? this.originalFileName,
      archivedFileName: archivedFileName ?? this.archivedFileName,
      mimeType: mimeType ?? this.mimeType,
      pageCount: pageCount ?? this.pageCount,
      ownerId: ownerId ?? this.ownerId,
      userCanChange: userCanChange ?? this.userCanChange,
      notesCount: notesCount ?? this.notesCount,
      customFields: customFields ?? this.customFields,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (created.present) {
      map['created'] = Variable<DateTime>(created.value);
    }
    if (added.present) {
      map['added'] = Variable<DateTime>(added.value);
    }
    if (modified.present) {
      map['modified'] = Variable<DateTime>(modified.value);
    }
    if (correspondentId.present) {
      map['correspondent_id'] = Variable<int>(correspondentId.value);
    }
    if (documentTypeId.present) {
      map['document_type_id'] = Variable<int>(documentTypeId.value);
    }
    if (storagePathId.present) {
      map['storage_path_id'] = Variable<int>(storagePathId.value);
    }
    if (tagIds.present) {
      map['tag_ids'] = Variable<String>(tagIds.value);
    }
    if (archiveSerialNumber.present) {
      map['archive_serial_number'] = Variable<int>(archiveSerialNumber.value);
    }
    if (originalFileName.present) {
      map['original_file_name'] = Variable<String>(originalFileName.value);
    }
    if (archivedFileName.present) {
      map['archived_file_name'] = Variable<String>(archivedFileName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (userCanChange.present) {
      map['user_can_change'] = Variable<bool>(userCanChange.value);
    }
    if (notesCount.present) {
      map['notes_count'] = Variable<int>(notesCount.value);
    }
    if (customFields.present) {
      map['custom_fields'] = Variable<String>(customFields.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedDocumentsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('created: $created, ')
          ..write('added: $added, ')
          ..write('modified: $modified, ')
          ..write('correspondentId: $correspondentId, ')
          ..write('documentTypeId: $documentTypeId, ')
          ..write('storagePathId: $storagePathId, ')
          ..write('tagIds: $tagIds, ')
          ..write('archiveSerialNumber: $archiveSerialNumber, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('archivedFileName: $archivedFileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('pageCount: $pageCount, ')
          ..write('ownerId: $ownerId, ')
          ..write('userCanChange: $userCanChange, ')
          ..write('notesCount: $notesCount, ')
          ..write('customFields: $customFields, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedLabelsTable extends CachedLabels with TableInfo<$CachedLabelsTable, CachedLabel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedLabelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<int> kind = GeneratedColumn<int>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textColorMeta = const VerificationMeta('textColor');
  @override
  late final GeneratedColumn<String> textColor = GeneratedColumn<String>(
    'text_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isInboxTagMeta = const VerificationMeta('isInboxTag');
  @override
  late final GeneratedColumn<bool> isInboxTag = GeneratedColumn<bool>(
    'is_inbox_tag',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_inbox_tag" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _documentCountMeta = const VerificationMeta('documentCount');
  @override
  late final GeneratedColumn<int> documentCount = GeneratedColumn<int>(
    'document_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userCanChangeMeta = const VerificationMeta('userCanChange');
  @override
  late final GeneratedColumn<bool> userCanChange = GeneratedColumn<bool>(
    'user_can_change',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("user_can_change" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    kind,
    id,
    name,
    color,
    textColor,
    isInboxTag,
    documentCount,
    path,
    userCanChange,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_labels';
  @override
  VerificationContext validateIntegrity(Insertable<CachedLabel> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('text_color')) {
      context.handle(_textColorMeta, textColor.isAcceptableOrUnknown(data['text_color']!, _textColorMeta));
    }
    if (data.containsKey('is_inbox_tag')) {
      context.handle(_isInboxTagMeta, isInboxTag.isAcceptableOrUnknown(data['is_inbox_tag']!, _isInboxTagMeta));
    }
    if (data.containsKey('document_count')) {
      context.handle(
        _documentCountMeta,
        documentCount.isAcceptableOrUnknown(data['document_count']!, _documentCountMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(_pathMeta, path.isAcceptableOrUnknown(data['path']!, _pathMeta));
    }
    if (data.containsKey('user_can_change')) {
      context.handle(
        _userCanChangeMeta,
        userCanChange.isAcceptableOrUnknown(data['user_can_change']!, _userCanChangeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, kind, id};
  @override
  CachedLabel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedLabel(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}kind'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      color: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}color']),
      textColor: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}text_color']),
      isInboxTag: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_inbox_tag'])!,
      documentCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_count']),
      path: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}path']),
      userCanChange: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}user_can_change'])!,
    );
  }

  @override
  $CachedLabelsTable createAlias(String alias) {
    return $CachedLabelsTable(attachedDatabase, alias);
  }
}

class CachedLabel extends DataClass implements Insertable<CachedLabel> {
  final int profileId;

  /// [LabelKind.index]
  final int kind;
  final int id;
  final String name;
  final String? color;
  final String? textColor;
  final bool isInboxTag;
  final int? documentCount;
  final String? path;
  final bool userCanChange;
  const CachedLabel({
    required this.profileId,
    required this.kind,
    required this.id,
    required this.name,
    this.color,
    this.textColor,
    required this.isInboxTag,
    this.documentCount,
    this.path,
    required this.userCanChange,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['kind'] = Variable<int>(kind);
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || textColor != null) {
      map['text_color'] = Variable<String>(textColor);
    }
    map['is_inbox_tag'] = Variable<bool>(isInboxTag);
    if (!nullToAbsent || documentCount != null) {
      map['document_count'] = Variable<int>(documentCount);
    }
    if (!nullToAbsent || path != null) {
      map['path'] = Variable<String>(path);
    }
    map['user_can_change'] = Variable<bool>(userCanChange);
    return map;
  }

  CachedLabelsCompanion toCompanion(bool nullToAbsent) {
    return CachedLabelsCompanion(
      profileId: Value(profileId),
      kind: Value(kind),
      id: Value(id),
      name: Value(name),
      color: color == null && nullToAbsent ? const Value.absent() : Value(color),
      textColor: textColor == null && nullToAbsent ? const Value.absent() : Value(textColor),
      isInboxTag: Value(isInboxTag),
      documentCount: documentCount == null && nullToAbsent ? const Value.absent() : Value(documentCount),
      path: path == null && nullToAbsent ? const Value.absent() : Value(path),
      userCanChange: Value(userCanChange),
    );
  }

  factory CachedLabel.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedLabel(
      profileId: serializer.fromJson<int>(json['profileId']),
      kind: serializer.fromJson<int>(json['kind']),
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String?>(json['color']),
      textColor: serializer.fromJson<String?>(json['textColor']),
      isInboxTag: serializer.fromJson<bool>(json['isInboxTag']),
      documentCount: serializer.fromJson<int?>(json['documentCount']),
      path: serializer.fromJson<String?>(json['path']),
      userCanChange: serializer.fromJson<bool>(json['userCanChange']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'kind': serializer.toJson<int>(kind),
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String?>(color),
      'textColor': serializer.toJson<String?>(textColor),
      'isInboxTag': serializer.toJson<bool>(isInboxTag),
      'documentCount': serializer.toJson<int?>(documentCount),
      'path': serializer.toJson<String?>(path),
      'userCanChange': serializer.toJson<bool>(userCanChange),
    };
  }

  CachedLabel copyWith({
    int? profileId,
    int? kind,
    int? id,
    String? name,
    Value<String?> color = const Value.absent(),
    Value<String?> textColor = const Value.absent(),
    bool? isInboxTag,
    Value<int?> documentCount = const Value.absent(),
    Value<String?> path = const Value.absent(),
    bool? userCanChange,
  }) => CachedLabel(
    profileId: profileId ?? this.profileId,
    kind: kind ?? this.kind,
    id: id ?? this.id,
    name: name ?? this.name,
    color: color.present ? color.value : this.color,
    textColor: textColor.present ? textColor.value : this.textColor,
    isInboxTag: isInboxTag ?? this.isInboxTag,
    documentCount: documentCount.present ? documentCount.value : this.documentCount,
    path: path.present ? path.value : this.path,
    userCanChange: userCanChange ?? this.userCanChange,
  );
  CachedLabel copyWithCompanion(CachedLabelsCompanion data) {
    return CachedLabel(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      kind: data.kind.present ? data.kind.value : this.kind,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      textColor: data.textColor.present ? data.textColor.value : this.textColor,
      isInboxTag: data.isInboxTag.present ? data.isInboxTag.value : this.isInboxTag,
      documentCount: data.documentCount.present ? data.documentCount.value : this.documentCount,
      path: data.path.present ? data.path.value : this.path,
      userCanChange: data.userCanChange.present ? data.userCanChange.value : this.userCanChange,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedLabel(')
          ..write('profileId: $profileId, ')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor, ')
          ..write('isInboxTag: $isInboxTag, ')
          ..write('documentCount: $documentCount, ')
          ..write('path: $path, ')
          ..write('userCanChange: $userCanChange')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, kind, id, name, color, textColor, isInboxTag, documentCount, path, userCanChange);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedLabel &&
          other.profileId == this.profileId &&
          other.kind == this.kind &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.textColor == this.textColor &&
          other.isInboxTag == this.isInboxTag &&
          other.documentCount == this.documentCount &&
          other.path == this.path &&
          other.userCanChange == this.userCanChange);
}

class CachedLabelsCompanion extends UpdateCompanion<CachedLabel> {
  final Value<int> profileId;
  final Value<int> kind;
  final Value<int> id;
  final Value<String> name;
  final Value<String?> color;
  final Value<String?> textColor;
  final Value<bool> isInboxTag;
  final Value<int?> documentCount;
  final Value<String?> path;
  final Value<bool> userCanChange;
  final Value<int> rowid;
  const CachedLabelsCompanion({
    this.profileId = const Value.absent(),
    this.kind = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.isInboxTag = const Value.absent(),
    this.documentCount = const Value.absent(),
    this.path = const Value.absent(),
    this.userCanChange = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedLabelsCompanion.insert({
    required int profileId,
    required int kind,
    required int id,
    required String name,
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.isInboxTag = const Value.absent(),
    this.documentCount = const Value.absent(),
    this.path = const Value.absent(),
    this.userCanChange = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       kind = Value(kind),
       id = Value(id),
       name = Value(name);
  static Insertable<CachedLabel> custom({
    Expression<int>? profileId,
    Expression<int>? kind,
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? color,
    Expression<String>? textColor,
    Expression<bool>? isInboxTag,
    Expression<int>? documentCount,
    Expression<String>? path,
    Expression<bool>? userCanChange,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (kind != null) 'kind': kind,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (textColor != null) 'text_color': textColor,
      if (isInboxTag != null) 'is_inbox_tag': isInboxTag,
      if (documentCount != null) 'document_count': documentCount,
      if (path != null) 'path': path,
      if (userCanChange != null) 'user_can_change': userCanChange,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedLabelsCompanion copyWith({
    Value<int>? profileId,
    Value<int>? kind,
    Value<int>? id,
    Value<String>? name,
    Value<String?>? color,
    Value<String?>? textColor,
    Value<bool>? isInboxTag,
    Value<int?>? documentCount,
    Value<String?>? path,
    Value<bool>? userCanChange,
    Value<int>? rowid,
  }) {
    return CachedLabelsCompanion(
      profileId: profileId ?? this.profileId,
      kind: kind ?? this.kind,
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
      isInboxTag: isInboxTag ?? this.isInboxTag,
      documentCount: documentCount ?? this.documentCount,
      path: path ?? this.path,
      userCanChange: userCanChange ?? this.userCanChange,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(kind.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (textColor.present) {
      map['text_color'] = Variable<String>(textColor.value);
    }
    if (isInboxTag.present) {
      map['is_inbox_tag'] = Variable<bool>(isInboxTag.value);
    }
    if (documentCount.present) {
      map['document_count'] = Variable<int>(documentCount.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (userCanChange.present) {
      map['user_can_change'] = Variable<bool>(userCanChange.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedLabelsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor, ')
          ..write('isInboxTag: $isInboxTag, ')
          ..write('documentCount: $documentCount, ')
          ..write('path: $path, ')
          ..write('userCanChange: $userCanChange, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedCustomFieldsTable extends CachedCustomFields
    with TableInfo<$CachedCustomFieldsTable, CachedCustomFieldRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCustomFieldsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta('definition');
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, id, definition];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_custom_fields';
  @override
  VerificationContext validateIntegrity(Insertable<CachedCustomFieldRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(_definitionMeta, definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta));
    } else if (isInserting) {
      context.missing(_definitionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, id};
  @override
  CachedCustomFieldRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCustomFieldRow(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      definition: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}definition'])!,
    );
  }

  @override
  $CachedCustomFieldsTable createAlias(String alias) {
    return $CachedCustomFieldsTable(attachedDatabase, alias);
  }
}

class CachedCustomFieldRow extends DataClass implements Insertable<CachedCustomFieldRow> {
  final int profileId;
  final int id;
  final String definition;
  const CachedCustomFieldRow({required this.profileId, required this.id, required this.definition});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['id'] = Variable<int>(id);
    map['definition'] = Variable<String>(definition);
    return map;
  }

  CachedCustomFieldsCompanion toCompanion(bool nullToAbsent) {
    return CachedCustomFieldsCompanion(profileId: Value(profileId), id: Value(id), definition: Value(definition));
  }

  factory CachedCustomFieldRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCustomFieldRow(
      profileId: serializer.fromJson<int>(json['profileId']),
      id: serializer.fromJson<int>(json['id']),
      definition: serializer.fromJson<String>(json['definition']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'id': serializer.toJson<int>(id),
      'definition': serializer.toJson<String>(definition),
    };
  }

  CachedCustomFieldRow copyWith({int? profileId, int? id, String? definition}) => CachedCustomFieldRow(
    profileId: profileId ?? this.profileId,
    id: id ?? this.id,
    definition: definition ?? this.definition,
  );
  CachedCustomFieldRow copyWithCompanion(CachedCustomFieldsCompanion data) {
    return CachedCustomFieldRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      id: data.id.present ? data.id.value : this.id,
      definition: data.definition.present ? data.definition.value : this.definition,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCustomFieldRow(')
          ..write('profileId: $profileId, ')
          ..write('id: $id, ')
          ..write('definition: $definition')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, id, definition);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCustomFieldRow &&
          other.profileId == this.profileId &&
          other.id == this.id &&
          other.definition == this.definition);
}

class CachedCustomFieldsCompanion extends UpdateCompanion<CachedCustomFieldRow> {
  final Value<int> profileId;
  final Value<int> id;
  final Value<String> definition;
  final Value<int> rowid;
  const CachedCustomFieldsCompanion({
    this.profileId = const Value.absent(),
    this.id = const Value.absent(),
    this.definition = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCustomFieldsCompanion.insert({
    required int profileId,
    required int id,
    required String definition,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       id = Value(id),
       definition = Value(definition);
  static Insertable<CachedCustomFieldRow> custom({
    Expression<int>? profileId,
    Expression<int>? id,
    Expression<String>? definition,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (id != null) 'id': id,
      if (definition != null) 'definition': definition,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCustomFieldsCompanion copyWith({
    Value<int>? profileId,
    Value<int>? id,
    Value<String>? definition,
    Value<int>? rowid,
  }) {
    return CachedCustomFieldsCompanion(
      profileId: profileId ?? this.profileId,
      id: id ?? this.id,
      definition: definition ?? this.definition,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCustomFieldsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('id: $id, ')
          ..write('definition: $definition, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites with TableInfo<$FavoritesTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, documentId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(Insertable<FavoriteRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, documentId};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final int profileId;
  final int documentId;
  final DateTime createdAt;
  const FavoriteRow({required this.profileId, required this.documentId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['document_id'] = Variable<int>(documentId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(profileId: Value(profileId), documentId: Value(documentId), createdAt: Value(createdAt));
  }

  factory FavoriteRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      profileId: serializer.fromJson<int>(json['profileId']),
      documentId: serializer.fromJson<int>(json['documentId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'documentId': serializer.toJson<int>(documentId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FavoriteRow copyWith({int? profileId, int? documentId, DateTime? createdAt}) => FavoriteRow(
    profileId: profileId ?? this.profileId,
    documentId: documentId ?? this.documentId,
    createdAt: createdAt ?? this.createdAt,
  );
  FavoriteRow copyWithCompanion(FavoritesCompanion data) {
    return FavoriteRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, documentId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.profileId == this.profileId &&
          other.documentId == this.documentId &&
          other.createdAt == this.createdAt);
}

class FavoritesCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<int> profileId;
  final Value<int> documentId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.profileId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required int profileId,
    required int documentId,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       documentId = Value(documentId);
  static Insertable<FavoriteRow> custom({
    Expression<int>? profileId,
    Expression<int>? documentId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (documentId != null) 'document_id': documentId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<int>? profileId,
    Value<int>? documentId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      profileId: profileId ?? this.profileId,
      documentId: documentId ?? this.documentId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentDocumentsTable extends RecentDocuments with TableInfo<$RecentDocumentsTable, RecentDocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta('openedAt');
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, documentId, openedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_documents';
  @override
  VerificationContext validateIntegrity(Insertable<RecentDocumentRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(_openedAtMeta, openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta));
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, documentId};
  @override
  RecentDocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentDocumentRow(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_id'])!,
      openedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}opened_at'])!,
    );
  }

  @override
  $RecentDocumentsTable createAlias(String alias) {
    return $RecentDocumentsTable(attachedDatabase, alias);
  }
}

class RecentDocumentRow extends DataClass implements Insertable<RecentDocumentRow> {
  final int profileId;
  final int documentId;
  final DateTime openedAt;
  const RecentDocumentRow({required this.profileId, required this.documentId, required this.openedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['document_id'] = Variable<int>(documentId);
    map['opened_at'] = Variable<DateTime>(openedAt);
    return map;
  }

  RecentDocumentsCompanion toCompanion(bool nullToAbsent) {
    return RecentDocumentsCompanion(
      profileId: Value(profileId),
      documentId: Value(documentId),
      openedAt: Value(openedAt),
    );
  }

  factory RecentDocumentRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentDocumentRow(
      profileId: serializer.fromJson<int>(json['profileId']),
      documentId: serializer.fromJson<int>(json['documentId']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'documentId': serializer.toJson<int>(documentId),
      'openedAt': serializer.toJson<DateTime>(openedAt),
    };
  }

  RecentDocumentRow copyWith({int? profileId, int? documentId, DateTime? openedAt}) => RecentDocumentRow(
    profileId: profileId ?? this.profileId,
    documentId: documentId ?? this.documentId,
    openedAt: openedAt ?? this.openedAt,
  );
  RecentDocumentRow copyWithCompanion(RecentDocumentsCompanion data) {
    return RecentDocumentRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentDocumentRow(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, documentId, openedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentDocumentRow &&
          other.profileId == this.profileId &&
          other.documentId == this.documentId &&
          other.openedAt == this.openedAt);
}

class RecentDocumentsCompanion extends UpdateCompanion<RecentDocumentRow> {
  final Value<int> profileId;
  final Value<int> documentId;
  final Value<DateTime> openedAt;
  final Value<int> rowid;
  const RecentDocumentsCompanion({
    this.profileId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentDocumentsCompanion.insert({
    required int profileId,
    required int documentId,
    required DateTime openedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       documentId = Value(documentId),
       openedAt = Value(openedAt);
  static Insertable<RecentDocumentRow> custom({
    Expression<int>? profileId,
    Expression<int>? documentId,
    Expression<DateTime>? openedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (documentId != null) 'document_id': documentId,
      if (openedAt != null) 'opened_at': openedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentDocumentsCompanion copyWith({
    Value<int>? profileId,
    Value<int>? documentId,
    Value<DateTime>? openedAt,
    Value<int>? rowid,
  }) {
    return RecentDocumentsCompanion(
      profileId: profileId ?? this.profileId,
      documentId: documentId ?? this.documentId,
      openedAt: openedAt ?? this.openedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentDocumentsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('openedAt: $openedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineFilesTable extends OfflineFiles with TableInfo<$OfflineFilesTable, OfflineFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta('downloadedAt');
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastAccessedAtMeta = const VerificationMeta('lastAccessedAt');
  @override
  late final GeneratedColumn<DateTime> lastAccessedAt = GeneratedColumn<DateTime>(
    'last_accessed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("pinned" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceModifiedMeta = const VerificationMeta('sourceModified');
  @override
  late final GeneratedColumn<DateTime> sourceModified = GeneratedColumn<DateTime>(
    'source_modified',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    documentId,
    filePath,
    sizeBytes,
    downloadedAt,
    lastAccessedAt,
    pinned,
    sourceModified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_files';
  @override
  VerificationContext validateIntegrity(Insertable<OfflineFileRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta, filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta, sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(_downloadedAtMeta, downloadedAt.isAcceptableOrUnknown(data['downloaded_at']!, _downloadedAtMeta));
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    if (data.containsKey('last_accessed_at')) {
      context.handle(
        _lastAccessedAtMeta,
        lastAccessedAt.isAcceptableOrUnknown(data['last_accessed_at']!, _lastAccessedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_lastAccessedAtMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(_pinnedMeta, pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta));
    }
    if (data.containsKey('source_modified')) {
      context.handle(
        _sourceModifiedMeta,
        sourceModified.isAcceptableOrUnknown(data['source_modified']!, _sourceModifiedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, documentId};
  @override
  OfflineFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineFileRow(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_id'])!,
      filePath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      sizeBytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      downloadedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}downloaded_at'])!,
      lastAccessedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_accessed_at'],
      )!,
      pinned: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}pinned'])!,
      sourceModified: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}source_modified'],
      ),
    );
  }

  @override
  $OfflineFilesTable createAlias(String alias) {
    return $OfflineFilesTable(attachedDatabase, alias);
  }
}

class OfflineFileRow extends DataClass implements Insertable<OfflineFileRow> {
  final int profileId;
  final int documentId;
  final String filePath;
  final int sizeBytes;
  final DateTime downloadedAt;
  final DateTime lastAccessedAt;
  final bool pinned;

  /// `modified` of the document when the file was downloaded.
  final DateTime? sourceModified;
  const OfflineFileRow({
    required this.profileId,
    required this.documentId,
    required this.filePath,
    required this.sizeBytes,
    required this.downloadedAt,
    required this.lastAccessedAt,
    required this.pinned,
    this.sourceModified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['document_id'] = Variable<int>(documentId);
    map['file_path'] = Variable<String>(filePath);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt);
    map['pinned'] = Variable<bool>(pinned);
    if (!nullToAbsent || sourceModified != null) {
      map['source_modified'] = Variable<DateTime>(sourceModified);
    }
    return map;
  }

  OfflineFilesCompanion toCompanion(bool nullToAbsent) {
    return OfflineFilesCompanion(
      profileId: Value(profileId),
      documentId: Value(documentId),
      filePath: Value(filePath),
      sizeBytes: Value(sizeBytes),
      downloadedAt: Value(downloadedAt),
      lastAccessedAt: Value(lastAccessedAt),
      pinned: Value(pinned),
      sourceModified: sourceModified == null && nullToAbsent ? const Value.absent() : Value(sourceModified),
    );
  }

  factory OfflineFileRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineFileRow(
      profileId: serializer.fromJson<int>(json['profileId']),
      documentId: serializer.fromJson<int>(json['documentId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
      lastAccessedAt: serializer.fromJson<DateTime>(json['lastAccessedAt']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      sourceModified: serializer.fromJson<DateTime?>(json['sourceModified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'documentId': serializer.toJson<int>(documentId),
      'filePath': serializer.toJson<String>(filePath),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
      'lastAccessedAt': serializer.toJson<DateTime>(lastAccessedAt),
      'pinned': serializer.toJson<bool>(pinned),
      'sourceModified': serializer.toJson<DateTime?>(sourceModified),
    };
  }

  OfflineFileRow copyWith({
    int? profileId,
    int? documentId,
    String? filePath,
    int? sizeBytes,
    DateTime? downloadedAt,
    DateTime? lastAccessedAt,
    bool? pinned,
    Value<DateTime?> sourceModified = const Value.absent(),
  }) => OfflineFileRow(
    profileId: profileId ?? this.profileId,
    documentId: documentId ?? this.documentId,
    filePath: filePath ?? this.filePath,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    downloadedAt: downloadedAt ?? this.downloadedAt,
    lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
    pinned: pinned ?? this.pinned,
    sourceModified: sourceModified.present ? sourceModified.value : this.sourceModified,
  );
  OfflineFileRow copyWithCompanion(OfflineFilesCompanion data) {
    return OfflineFileRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      downloadedAt: data.downloadedAt.present ? data.downloadedAt.value : this.downloadedAt,
      lastAccessedAt: data.lastAccessedAt.present ? data.lastAccessedAt.value : this.lastAccessedAt,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      sourceModified: data.sourceModified.present ? data.sourceModified.value : this.sourceModified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineFileRow(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('filePath: $filePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('pinned: $pinned, ')
          ..write('sourceModified: $sourceModified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, documentId, filePath, sizeBytes, downloadedAt, lastAccessedAt, pinned, sourceModified);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineFileRow &&
          other.profileId == this.profileId &&
          other.documentId == this.documentId &&
          other.filePath == this.filePath &&
          other.sizeBytes == this.sizeBytes &&
          other.downloadedAt == this.downloadedAt &&
          other.lastAccessedAt == this.lastAccessedAt &&
          other.pinned == this.pinned &&
          other.sourceModified == this.sourceModified);
}

class OfflineFilesCompanion extends UpdateCompanion<OfflineFileRow> {
  final Value<int> profileId;
  final Value<int> documentId;
  final Value<String> filePath;
  final Value<int> sizeBytes;
  final Value<DateTime> downloadedAt;
  final Value<DateTime> lastAccessedAt;
  final Value<bool> pinned;
  final Value<DateTime?> sourceModified;
  final Value<int> rowid;
  const OfflineFilesCompanion({
    this.profileId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.lastAccessedAt = const Value.absent(),
    this.pinned = const Value.absent(),
    this.sourceModified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineFilesCompanion.insert({
    required int profileId,
    required int documentId,
    required String filePath,
    required int sizeBytes,
    required DateTime downloadedAt,
    required DateTime lastAccessedAt,
    this.pinned = const Value.absent(),
    this.sourceModified = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       documentId = Value(documentId),
       filePath = Value(filePath),
       sizeBytes = Value(sizeBytes),
       downloadedAt = Value(downloadedAt),
       lastAccessedAt = Value(lastAccessedAt);
  static Insertable<OfflineFileRow> custom({
    Expression<int>? profileId,
    Expression<int>? documentId,
    Expression<String>? filePath,
    Expression<int>? sizeBytes,
    Expression<DateTime>? downloadedAt,
    Expression<DateTime>? lastAccessedAt,
    Expression<bool>? pinned,
    Expression<DateTime>? sourceModified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (documentId != null) 'document_id': documentId,
      if (filePath != null) 'file_path': filePath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (lastAccessedAt != null) 'last_accessed_at': lastAccessedAt,
      if (pinned != null) 'pinned': pinned,
      if (sourceModified != null) 'source_modified': sourceModified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineFilesCompanion copyWith({
    Value<int>? profileId,
    Value<int>? documentId,
    Value<String>? filePath,
    Value<int>? sizeBytes,
    Value<DateTime>? downloadedAt,
    Value<DateTime>? lastAccessedAt,
    Value<bool>? pinned,
    Value<DateTime?>? sourceModified,
    Value<int>? rowid,
  }) {
    return OfflineFilesCompanion(
      profileId: profileId ?? this.profileId,
      documentId: documentId ?? this.documentId,
      filePath: filePath ?? this.filePath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      pinned: pinned ?? this.pinned,
      sourceModified: sourceModified ?? this.sourceModified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (lastAccessedAt.present) {
      map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (sourceModified.present) {
      map['source_modified'] = Variable<DateTime>(sourceModified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineFilesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('filePath: $filePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('pinned: $pinned, ')
          ..write('sourceModified: $sourceModified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingChangesTable extends PendingChanges with TableInfo<$PendingChangesTable, PendingChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changesMeta = const VerificationMeta('changes');
  @override
  late final GeneratedColumn<String> changes = GeneratedColumn<String>(
    'changes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _baseModifiedMeta = const VerificationMeta('baseModified');
  @override
  late final GeneratedColumn<DateTime> baseModified = GeneratedColumn<DateTime>(
    'base_modified',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _serverValuesMeta = const VerificationMeta('serverValues');
  @override
  late final GeneratedColumn<String> serverValues = GeneratedColumn<String>(
    'server_values',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    documentId,
    type,
    changes,
    base,
    baseModified,
    state,
    serverValues,
    attempts,
    lastError,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_changes';
  @override
  VerificationContext validateIntegrity(Insertable<PendingChangeRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('changes')) {
      context.handle(_changesMeta, changes.isAcceptableOrUnknown(data['changes']!, _changesMeta));
    }
    if (data.containsKey('base')) {
      context.handle(_baseMeta, base.isAcceptableOrUnknown(data['base']!, _baseMeta));
    }
    if (data.containsKey('base_modified')) {
      context.handle(_baseModifiedMeta, baseModified.isAcceptableOrUnknown(data['base_modified']!, _baseModifiedMeta));
    }
    if (data.containsKey('state')) {
      context.handle(_stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('server_values')) {
      context.handle(_serverValuesMeta, serverValues.isAcceptableOrUnknown(data['server_values']!, _serverValuesMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta, lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingChangeRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_id'])!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      changes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}changes'])!,
      base: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}base'])!,
      baseModified: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}base_modified']),
      state: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      serverValues: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}server_values']),
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      lastError: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PendingChangesTable createAlias(String alias) {
    return $PendingChangesTable(attachedDatabase, alias);
  }
}

class PendingChangeRow extends DataClass implements Insertable<PendingChangeRow> {
  final int id;
  final int profileId;
  final int documentId;

  /// [PendingChangeType.name]
  final String type;

  /// JSON: field → new value.
  final String changes;

  /// JSON: field → value before the edit.
  final String base;
  final DateTime? baseModified;

  /// [PendingChangeState.name]
  final String state;

  /// JSON: server values of conflicting fields.
  final String? serverValues;
  final int attempts;
  final String? lastError;
  final DateTime createdAt;
  const PendingChangeRow({
    required this.id,
    required this.profileId,
    required this.documentId,
    required this.type,
    required this.changes,
    required this.base,
    this.baseModified,
    required this.state,
    this.serverValues,
    required this.attempts,
    this.lastError,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['document_id'] = Variable<int>(documentId);
    map['type'] = Variable<String>(type);
    map['changes'] = Variable<String>(changes);
    map['base'] = Variable<String>(base);
    if (!nullToAbsent || baseModified != null) {
      map['base_modified'] = Variable<DateTime>(baseModified);
    }
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || serverValues != null) {
      map['server_values'] = Variable<String>(serverValues);
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingChangesCompanion toCompanion(bool nullToAbsent) {
    return PendingChangesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      documentId: Value(documentId),
      type: Value(type),
      changes: Value(changes),
      base: Value(base),
      baseModified: baseModified == null && nullToAbsent ? const Value.absent() : Value(baseModified),
      state: Value(state),
      serverValues: serverValues == null && nullToAbsent ? const Value.absent() : Value(serverValues),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent ? const Value.absent() : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory PendingChangeRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingChangeRow(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      documentId: serializer.fromJson<int>(json['documentId']),
      type: serializer.fromJson<String>(json['type']),
      changes: serializer.fromJson<String>(json['changes']),
      base: serializer.fromJson<String>(json['base']),
      baseModified: serializer.fromJson<DateTime?>(json['baseModified']),
      state: serializer.fromJson<String>(json['state']),
      serverValues: serializer.fromJson<String?>(json['serverValues']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'documentId': serializer.toJson<int>(documentId),
      'type': serializer.toJson<String>(type),
      'changes': serializer.toJson<String>(changes),
      'base': serializer.toJson<String>(base),
      'baseModified': serializer.toJson<DateTime?>(baseModified),
      'state': serializer.toJson<String>(state),
      'serverValues': serializer.toJson<String?>(serverValues),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingChangeRow copyWith({
    int? id,
    int? profileId,
    int? documentId,
    String? type,
    String? changes,
    String? base,
    Value<DateTime?> baseModified = const Value.absent(),
    String? state,
    Value<String?> serverValues = const Value.absent(),
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
  }) => PendingChangeRow(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    documentId: documentId ?? this.documentId,
    type: type ?? this.type,
    changes: changes ?? this.changes,
    base: base ?? this.base,
    baseModified: baseModified.present ? baseModified.value : this.baseModified,
    state: state ?? this.state,
    serverValues: serverValues.present ? serverValues.value : this.serverValues,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
  );
  PendingChangeRow copyWithCompanion(PendingChangesCompanion data) {
    return PendingChangeRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      type: data.type.present ? data.type.value : this.type,
      changes: data.changes.present ? data.changes.value : this.changes,
      base: data.base.present ? data.base.value : this.base,
      baseModified: data.baseModified.present ? data.baseModified.value : this.baseModified,
      state: data.state.present ? data.state.value : this.state,
      serverValues: data.serverValues.present ? data.serverValues.value : this.serverValues,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingChangeRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('type: $type, ')
          ..write('changes: $changes, ')
          ..write('base: $base, ')
          ..write('baseModified: $baseModified, ')
          ..write('state: $state, ')
          ..write('serverValues: $serverValues, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    documentId,
    type,
    changes,
    base,
    baseModified,
    state,
    serverValues,
    attempts,
    lastError,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingChangeRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.documentId == this.documentId &&
          other.type == this.type &&
          other.changes == this.changes &&
          other.base == this.base &&
          other.baseModified == this.baseModified &&
          other.state == this.state &&
          other.serverValues == this.serverValues &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class PendingChangesCompanion extends UpdateCompanion<PendingChangeRow> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<int> documentId;
  final Value<String> type;
  final Value<String> changes;
  final Value<String> base;
  final Value<DateTime?> baseModified;
  final Value<String> state;
  final Value<String?> serverValues;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  const PendingChangesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.type = const Value.absent(),
    this.changes = const Value.absent(),
    this.base = const Value.absent(),
    this.baseModified = const Value.absent(),
    this.state = const Value.absent(),
    this.serverValues = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PendingChangesCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required int documentId,
    required String type,
    this.changes = const Value.absent(),
    this.base = const Value.absent(),
    this.baseModified = const Value.absent(),
    this.state = const Value.absent(),
    this.serverValues = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : profileId = Value(profileId),
       documentId = Value(documentId),
       type = Value(type);
  static Insertable<PendingChangeRow> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<int>? documentId,
    Expression<String>? type,
    Expression<String>? changes,
    Expression<String>? base,
    Expression<DateTime>? baseModified,
    Expression<String>? state,
    Expression<String>? serverValues,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (documentId != null) 'document_id': documentId,
      if (type != null) 'type': type,
      if (changes != null) 'changes': changes,
      if (base != null) 'base': base,
      if (baseModified != null) 'base_modified': baseModified,
      if (state != null) 'state': state,
      if (serverValues != null) 'server_values': serverValues,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PendingChangesCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<int>? documentId,
    Value<String>? type,
    Value<String>? changes,
    Value<String>? base,
    Value<DateTime?>? baseModified,
    Value<String>? state,
    Value<String?>? serverValues,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
  }) {
    return PendingChangesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      documentId: documentId ?? this.documentId,
      type: type ?? this.type,
      changes: changes ?? this.changes,
      base: base ?? this.base,
      baseModified: baseModified ?? this.baseModified,
      state: state ?? this.state,
      serverValues: serverValues ?? this.serverValues,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (changes.present) {
      map['changes'] = Variable<String>(changes.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (baseModified.present) {
      map['base_modified'] = Variable<DateTime>(baseModified.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (serverValues.present) {
      map['server_values'] = Variable<String>(serverValues.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingChangesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('type: $type, ')
          ..write('changes: $changes, ')
          ..write('base: $base, ')
          ..write('baseModified: $baseModified, ')
          ..write('state: $state, ')
          ..write('serverValues: $serverValues, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UploadJobsTable extends UploadJobs with TableInfo<$UploadJobsTable, UploadJobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UploadJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataMeta = const VerificationMeta('metadata');
  @override
  late final GeneratedColumn<String> metadata = GeneratedColumn<String>(
    'metadata',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta('progress');
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    filePath,
    fileName,
    mimeType,
    sizeBytes,
    metadata,
    state,
    progress,
    taskId,
    documentId,
    error,
    attempts,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'upload_jobs';
  @override
  VerificationContext validateIntegrity(Insertable<UploadJobRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta, filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta, fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(_mimeTypeMeta, mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta));
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta, sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    }
    if (data.containsKey('metadata')) {
      context.handle(_metadataMeta, metadata.isAcceptableOrUnknown(data['metadata']!, _metadataMeta));
    }
    if (data.containsKey('state')) {
      context.handle(_stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('progress')) {
      context.handle(_progressMeta, progress.isAcceptableOrUnknown(data['progress']!, _progressMeta));
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta, taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    }
    if (data.containsKey('error')) {
      context.handle(_errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UploadJobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UploadJobRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      filePath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      fileName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      mimeType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mime_type']),
      sizeBytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size_bytes']),
      metadata: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}metadata'])!,
      state: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      progress: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}progress'])!,
      taskId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}task_id']),
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_id']),
      error: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}error']),
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UploadJobsTable createAlias(String alias) {
    return $UploadJobsTable(attachedDatabase, alias);
  }
}

class UploadJobRow extends DataClass implements Insertable<UploadJobRow> {
  final int id;
  final int profileId;
  final String filePath;
  final String fileName;
  final String? mimeType;
  final int? sizeBytes;

  /// JSON encoded [UploadMetadata].
  final String metadata;

  /// [UploadState.name]
  final String state;
  final double progress;
  final String? taskId;
  final int? documentId;
  final String? error;
  final int attempts;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UploadJobRow({
    required this.id,
    required this.profileId,
    required this.filePath,
    required this.fileName,
    this.mimeType,
    this.sizeBytes,
    required this.metadata,
    required this.state,
    required this.progress,
    this.taskId,
    this.documentId,
    this.error,
    required this.attempts,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['file_path'] = Variable<String>(filePath);
    map['file_name'] = Variable<String>(fileName);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    map['metadata'] = Variable<String>(metadata);
    map['state'] = Variable<String>(state);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    if (!nullToAbsent || documentId != null) {
      map['document_id'] = Variable<int>(documentId);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['attempts'] = Variable<int>(attempts);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UploadJobsCompanion toCompanion(bool nullToAbsent) {
    return UploadJobsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      filePath: Value(filePath),
      fileName: Value(fileName),
      mimeType: mimeType == null && nullToAbsent ? const Value.absent() : Value(mimeType),
      sizeBytes: sizeBytes == null && nullToAbsent ? const Value.absent() : Value(sizeBytes),
      metadata: Value(metadata),
      state: Value(state),
      progress: Value(progress),
      taskId: taskId == null && nullToAbsent ? const Value.absent() : Value(taskId),
      documentId: documentId == null && nullToAbsent ? const Value.absent() : Value(documentId),
      error: error == null && nullToAbsent ? const Value.absent() : Value(error),
      attempts: Value(attempts),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UploadJobRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UploadJobRow(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileName: serializer.fromJson<String>(json['fileName']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      metadata: serializer.fromJson<String>(json['metadata']),
      state: serializer.fromJson<String>(json['state']),
      progress: serializer.fromJson<double>(json['progress']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      documentId: serializer.fromJson<int?>(json['documentId']),
      error: serializer.fromJson<String?>(json['error']),
      attempts: serializer.fromJson<int>(json['attempts']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'filePath': serializer.toJson<String>(filePath),
      'fileName': serializer.toJson<String>(fileName),
      'mimeType': serializer.toJson<String?>(mimeType),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'metadata': serializer.toJson<String>(metadata),
      'state': serializer.toJson<String>(state),
      'progress': serializer.toJson<double>(progress),
      'taskId': serializer.toJson<String?>(taskId),
      'documentId': serializer.toJson<int?>(documentId),
      'error': serializer.toJson<String?>(error),
      'attempts': serializer.toJson<int>(attempts),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UploadJobRow copyWith({
    int? id,
    int? profileId,
    String? filePath,
    String? fileName,
    Value<String?> mimeType = const Value.absent(),
    Value<int?> sizeBytes = const Value.absent(),
    String? metadata,
    String? state,
    double? progress,
    Value<String?> taskId = const Value.absent(),
    Value<int?> documentId = const Value.absent(),
    Value<String?> error = const Value.absent(),
    int? attempts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UploadJobRow(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    filePath: filePath ?? this.filePath,
    fileName: fileName ?? this.fileName,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    metadata: metadata ?? this.metadata,
    state: state ?? this.state,
    progress: progress ?? this.progress,
    taskId: taskId.present ? taskId.value : this.taskId,
    documentId: documentId.present ? documentId.value : this.documentId,
    error: error.present ? error.value : this.error,
    attempts: attempts ?? this.attempts,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UploadJobRow copyWithCompanion(UploadJobsCompanion data) {
    return UploadJobRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      metadata: data.metadata.present ? data.metadata.value : this.metadata,
      state: data.state.present ? data.state.value : this.state,
      progress: data.progress.present ? data.progress.value : this.progress,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      error: data.error.present ? data.error.value : this.error,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UploadJobRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('filePath: $filePath, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('metadata: $metadata, ')
          ..write('state: $state, ')
          ..write('progress: $progress, ')
          ..write('taskId: $taskId, ')
          ..write('documentId: $documentId, ')
          ..write('error: $error, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    filePath,
    fileName,
    mimeType,
    sizeBytes,
    metadata,
    state,
    progress,
    taskId,
    documentId,
    error,
    attempts,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UploadJobRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.filePath == this.filePath &&
          other.fileName == this.fileName &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.metadata == this.metadata &&
          other.state == this.state &&
          other.progress == this.progress &&
          other.taskId == this.taskId &&
          other.documentId == this.documentId &&
          other.error == this.error &&
          other.attempts == this.attempts &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UploadJobsCompanion extends UpdateCompanion<UploadJobRow> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<String> filePath;
  final Value<String> fileName;
  final Value<String?> mimeType;
  final Value<int?> sizeBytes;
  final Value<String> metadata;
  final Value<String> state;
  final Value<double> progress;
  final Value<String?> taskId;
  final Value<int?> documentId;
  final Value<String?> error;
  final Value<int> attempts;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const UploadJobsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.metadata = const Value.absent(),
    this.state = const Value.absent(),
    this.progress = const Value.absent(),
    this.taskId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.error = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UploadJobsCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required String filePath,
    required String fileName,
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.metadata = const Value.absent(),
    this.state = const Value.absent(),
    this.progress = const Value.absent(),
    this.taskId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.error = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : profileId = Value(profileId),
       filePath = Value(filePath),
       fileName = Value(fileName);
  static Insertable<UploadJobRow> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<String>? filePath,
    Expression<String>? fileName,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<String>? metadata,
    Expression<String>? state,
    Expression<double>? progress,
    Expression<String>? taskId,
    Expression<int>? documentId,
    Expression<String>? error,
    Expression<int>? attempts,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (filePath != null) 'file_path': filePath,
      if (fileName != null) 'file_name': fileName,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (metadata != null) 'metadata': metadata,
      if (state != null) 'state': state,
      if (progress != null) 'progress': progress,
      if (taskId != null) 'task_id': taskId,
      if (documentId != null) 'document_id': documentId,
      if (error != null) 'error': error,
      if (attempts != null) 'attempts': attempts,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UploadJobsCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<String>? filePath,
    Value<String>? fileName,
    Value<String?>? mimeType,
    Value<int?>? sizeBytes,
    Value<String>? metadata,
    Value<String>? state,
    Value<double>? progress,
    Value<String?>? taskId,
    Value<int?>? documentId,
    Value<String?>? error,
    Value<int>? attempts,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return UploadJobsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      metadata: metadata ?? this.metadata,
      state: state ?? this.state,
      progress: progress ?? this.progress,
      taskId: taskId ?? this.taskId,
      documentId: documentId ?? this.documentId,
      error: error ?? this.error,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (metadata.present) {
      map['metadata'] = Variable<String>(metadata.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UploadJobsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('filePath: $filePath, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('metadata: $metadata, ')
          ..write('state: $state, ')
          ..write('progress: $progress, ')
          ..write('taskId: $taskId, ')
          ..write('documentId: $documentId, ')
          ..write('error: $error, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SearchHistoryTable extends SearchHistory with TableInfo<$SearchHistoryTable, SearchHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<DateTime> usedAt = GeneratedColumn<DateTime>(
    'used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, query, usedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_history';
  @override
  VerificationContext validateIntegrity(Insertable<SearchHistoryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('query')) {
      context.handle(_queryMeta, query.isAcceptableOrUnknown(data['query']!, _queryMeta));
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('used_at')) {
      context.handle(_usedAtMeta, usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta));
    } else if (isInserting) {
      context.missing(_usedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, query};
  @override
  SearchHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistoryRow(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      query: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}query'])!,
      usedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}used_at'])!,
    );
  }

  @override
  $SearchHistoryTable createAlias(String alias) {
    return $SearchHistoryTable(attachedDatabase, alias);
  }
}

class SearchHistoryRow extends DataClass implements Insertable<SearchHistoryRow> {
  final int profileId;
  final String query;
  final DateTime usedAt;
  const SearchHistoryRow({required this.profileId, required this.query, required this.usedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['query'] = Variable<String>(query);
    map['used_at'] = Variable<DateTime>(usedAt);
    return map;
  }

  SearchHistoryCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoryCompanion(profileId: Value(profileId), query: Value(query), usedAt: Value(usedAt));
  }

  factory SearchHistoryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistoryRow(
      profileId: serializer.fromJson<int>(json['profileId']),
      query: serializer.fromJson<String>(json['query']),
      usedAt: serializer.fromJson<DateTime>(json['usedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'query': serializer.toJson<String>(query),
      'usedAt': serializer.toJson<DateTime>(usedAt),
    };
  }

  SearchHistoryRow copyWith({int? profileId, String? query, DateTime? usedAt}) => SearchHistoryRow(
    profileId: profileId ?? this.profileId,
    query: query ?? this.query,
    usedAt: usedAt ?? this.usedAt,
  );
  SearchHistoryRow copyWithCompanion(SearchHistoryCompanion data) {
    return SearchHistoryRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      query: data.query.present ? data.query.value : this.query,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryRow(')
          ..write('profileId: $profileId, ')
          ..write('query: $query, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, query, usedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistoryRow &&
          other.profileId == this.profileId &&
          other.query == this.query &&
          other.usedAt == this.usedAt);
}

class SearchHistoryCompanion extends UpdateCompanion<SearchHistoryRow> {
  final Value<int> profileId;
  final Value<String> query;
  final Value<DateTime> usedAt;
  final Value<int> rowid;
  const SearchHistoryCompanion({
    this.profileId = const Value.absent(),
    this.query = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchHistoryCompanion.insert({
    required int profileId,
    required String query,
    required DateTime usedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       query = Value(query),
       usedAt = Value(usedAt);
  static Insertable<SearchHistoryRow> custom({
    Expression<int>? profileId,
    Expression<String>? query,
    Expression<DateTime>? usedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (query != null) 'query': query,
      if (usedAt != null) 'used_at': usedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchHistoryCompanion copyWith({
    Value<int>? profileId,
    Value<String>? query,
    Value<DateTime>? usedAt,
    Value<int>? rowid,
  }) {
    return SearchHistoryCompanion(
      profileId: profileId ?? this.profileId,
      query: query ?? this.query,
      usedAt: usedAt ?? this.usedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<DateTime>(usedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryCompanion(')
          ..write('profileId: $profileId, ')
          ..write('query: $query, ')
          ..write('usedAt: $usedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedSearchesTable extends SavedSearches with TableInfo<$SavedSearchesTable, SavedSearchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedSearchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filterMeta = const VerificationMeta('filter');
  @override
  late final GeneratedColumn<String> filter = GeneratedColumn<String>(
    'filter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, profileId, name, filter, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_searches';
  @override
  VerificationContext validateIntegrity(Insertable<SavedSearchRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('filter')) {
      context.handle(_filterMeta, filter.isAcceptableOrUnknown(data['filter']!, _filterMeta));
    } else if (isInserting) {
      context.missing(_filterMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedSearchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedSearchRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      filter: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}filter'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SavedSearchesTable createAlias(String alias) {
    return $SavedSearchesTable(attachedDatabase, alias);
  }
}

class SavedSearchRow extends DataClass implements Insertable<SavedSearchRow> {
  final int id;
  final int profileId;
  final String name;

  /// JSON encoded [DocumentFilter].
  final String filter;
  final DateTime createdAt;
  const SavedSearchRow({
    required this.id,
    required this.profileId,
    required this.name,
    required this.filter,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['name'] = Variable<String>(name);
    map['filter'] = Variable<String>(filter);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavedSearchesCompanion toCompanion(bool nullToAbsent) {
    return SavedSearchesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      filter: Value(filter),
      createdAt: Value(createdAt),
    );
  }

  factory SavedSearchRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedSearchRow(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      filter: serializer.fromJson<String>(json['filter']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'name': serializer.toJson<String>(name),
      'filter': serializer.toJson<String>(filter),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavedSearchRow copyWith({int? id, int? profileId, String? name, String? filter, DateTime? createdAt}) =>
      SavedSearchRow(
        id: id ?? this.id,
        profileId: profileId ?? this.profileId,
        name: name ?? this.name,
        filter: filter ?? this.filter,
        createdAt: createdAt ?? this.createdAt,
      );
  SavedSearchRow copyWithCompanion(SavedSearchesCompanion data) {
    return SavedSearchRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      filter: data.filter.present ? data.filter.value : this.filter,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedSearchRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('filter: $filter, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, profileId, name, filter, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedSearchRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.filter == this.filter &&
          other.createdAt == this.createdAt);
}

class SavedSearchesCompanion extends UpdateCompanion<SavedSearchRow> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<String> name;
  final Value<String> filter;
  final Value<DateTime> createdAt;
  const SavedSearchesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.filter = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SavedSearchesCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required String name,
    required String filter,
    this.createdAt = const Value.absent(),
  }) : profileId = Value(profileId),
       name = Value(name),
       filter = Value(filter);
  static Insertable<SavedSearchRow> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<String>? name,
    Expression<String>? filter,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (filter != null) 'filter': filter,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SavedSearchesCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<String>? name,
    Value<String>? filter,
    Value<DateTime>? createdAt,
  }) {
    return SavedSearchesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      filter: filter ?? this.filter,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (filter.present) {
      map['filter'] = Variable<String>(filter.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedSearchesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('filter: $filter, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $NotifiedDocumentsTable extends NotifiedDocuments with TableInfo<$NotifiedDocumentsTable, NotifiedDocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotifiedDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notifiedAtMeta = const VerificationMeta('notifiedAt');
  @override
  late final GeneratedColumn<DateTime> notifiedAt = GeneratedColumn<DateTime>(
    'notified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, documentId, notifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notified_documents';
  @override
  VerificationContext validateIntegrity(Insertable<NotifiedDocumentRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('notified_at')) {
      context.handle(_notifiedAtMeta, notifiedAt.isAcceptableOrUnknown(data['notified_at']!, _notifiedAtMeta));
    } else if (isInserting) {
      context.missing(_notifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, documentId};
  @override
  NotifiedDocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotifiedDocumentRow(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}document_id'])!,
      notifiedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}notified_at'])!,
    );
  }

  @override
  $NotifiedDocumentsTable createAlias(String alias) {
    return $NotifiedDocumentsTable(attachedDatabase, alias);
  }
}

class NotifiedDocumentRow extends DataClass implements Insertable<NotifiedDocumentRow> {
  final int profileId;
  final int documentId;
  final DateTime notifiedAt;
  const NotifiedDocumentRow({required this.profileId, required this.documentId, required this.notifiedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['document_id'] = Variable<int>(documentId);
    map['notified_at'] = Variable<DateTime>(notifiedAt);
    return map;
  }

  NotifiedDocumentsCompanion toCompanion(bool nullToAbsent) {
    return NotifiedDocumentsCompanion(
      profileId: Value(profileId),
      documentId: Value(documentId),
      notifiedAt: Value(notifiedAt),
    );
  }

  factory NotifiedDocumentRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotifiedDocumentRow(
      profileId: serializer.fromJson<int>(json['profileId']),
      documentId: serializer.fromJson<int>(json['documentId']),
      notifiedAt: serializer.fromJson<DateTime>(json['notifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'documentId': serializer.toJson<int>(documentId),
      'notifiedAt': serializer.toJson<DateTime>(notifiedAt),
    };
  }

  NotifiedDocumentRow copyWith({int? profileId, int? documentId, DateTime? notifiedAt}) => NotifiedDocumentRow(
    profileId: profileId ?? this.profileId,
    documentId: documentId ?? this.documentId,
    notifiedAt: notifiedAt ?? this.notifiedAt,
  );
  NotifiedDocumentRow copyWithCompanion(NotifiedDocumentsCompanion data) {
    return NotifiedDocumentRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      notifiedAt: data.notifiedAt.present ? data.notifiedAt.value : this.notifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotifiedDocumentRow(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('notifiedAt: $notifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, documentId, notifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotifiedDocumentRow &&
          other.profileId == this.profileId &&
          other.documentId == this.documentId &&
          other.notifiedAt == this.notifiedAt);
}

class NotifiedDocumentsCompanion extends UpdateCompanion<NotifiedDocumentRow> {
  final Value<int> profileId;
  final Value<int> documentId;
  final Value<DateTime> notifiedAt;
  final Value<int> rowid;
  const NotifiedDocumentsCompanion({
    this.profileId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotifiedDocumentsCompanion.insert({
    required int profileId,
    required int documentId,
    required DateTime notifiedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       documentId = Value(documentId),
       notifiedAt = Value(notifiedAt);
  static Insertable<NotifiedDocumentRow> custom({
    Expression<int>? profileId,
    Expression<int>? documentId,
    Expression<DateTime>? notifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (documentId != null) 'document_id': documentId,
      if (notifiedAt != null) 'notified_at': notifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotifiedDocumentsCompanion copyWith({
    Value<int>? profileId,
    Value<int>? documentId,
    Value<DateTime>? notifiedAt,
    Value<int>? rowid,
  }) {
    return NotifiedDocumentsCompanion(
      profileId: profileId ?? this.profileId,
      documentId: documentId ?? this.documentId,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (notifiedAt.present) {
      map['notified_at'] = Variable<DateTime>(notifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotifiedDocumentsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('documentId: $documentId, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, key};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id'])!,
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final int profileId;
  final String key;
  final String value;
  const SyncStateRow({required this.profileId, required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(profileId: Value(profileId), key: Value(key), value: Value(value));
  }

  factory SyncStateRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      profileId: serializer.fromJson<int>(json['profileId']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncStateRow copyWith({int? profileId, String? key, String? value}) =>
      SyncStateRow(profileId: profileId ?? this.profileId, key: key ?? this.key, value: value ?? this.value);
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('profileId: $profileId, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.profileId == this.profileId &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<int> profileId;
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.profileId = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required int profileId,
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       key = Value(key),
       value = Value(value);
  static Insertable<SyncStateRow> custom({
    Expression<int>? profileId,
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({Value<int>? profileId, Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SyncStateCompanion(
      profileId: profileId ?? this.profileId,
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('profileId: $profileId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactsTable extends Contacts with TableInfo<$ContactsTable, ContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _companyMeta = const VerificationMeta('company');
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
    'company',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _salutationMeta = const VerificationMeta('salutation');
  @override
  late final GeneratedColumn<String> salutation = GeneratedColumn<String>(
    'salutation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta('firstName');
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta('lastName');
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _departmentMeta = const VerificationMeta('department');
  @override
  late final GeneratedColumn<String> department = GeneratedColumn<String>(
    'department',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _streetMeta = const VerificationMeta('street');
  @override
  late final GeneratedColumn<String> street = GeneratedColumn<String>(
    'street',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _addressExtraMeta = const VerificationMeta('addressExtra');
  @override
  late final GeneratedColumn<String> addressExtra = GeneratedColumn<String>(
    'address_extra',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _postalCodeMeta = const VerificationMeta('postalCode');
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
    'postal_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _countryMeta = const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _extraMeta = const VerificationMeta('extra');
  @override
  late final GeneratedColumn<String> extra = GeneratedColumn<String>(
    'extra',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta('favorite');
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("favorite" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isOwnMeta = const VerificationMeta('isOwn');
  @override
  late final GeneratedColumn<bool> isOwn = GeneratedColumn<bool>(
    'is_own',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_own" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    company,
    salutation,
    title,
    firstName,
    lastName,
    department,
    street,
    addressExtra,
    postalCode,
    city,
    state,
    country,
    extra,
    phone,
    email,
    favorite,
    isOwn,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(Insertable<ContactRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('company')) {
      context.handle(_companyMeta, company.isAcceptableOrUnknown(data['company']!, _companyMeta));
    }
    if (data.containsKey('salutation')) {
      context.handle(_salutationMeta, salutation.isAcceptableOrUnknown(data['salutation']!, _salutationMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('first_name')) {
      context.handle(_firstNameMeta, firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta));
    }
    if (data.containsKey('last_name')) {
      context.handle(_lastNameMeta, lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta));
    }
    if (data.containsKey('department')) {
      context.handle(_departmentMeta, department.isAcceptableOrUnknown(data['department']!, _departmentMeta));
    }
    if (data.containsKey('street')) {
      context.handle(_streetMeta, street.isAcceptableOrUnknown(data['street']!, _streetMeta));
    }
    if (data.containsKey('address_extra')) {
      context.handle(_addressExtraMeta, addressExtra.isAcceptableOrUnknown(data['address_extra']!, _addressExtraMeta));
    }
    if (data.containsKey('postal_code')) {
      context.handle(_postalCodeMeta, postalCode.isAcceptableOrUnknown(data['postal_code']!, _postalCodeMeta));
    }
    if (data.containsKey('city')) {
      context.handle(_cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('state')) {
      context.handle(_stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('extra')) {
      context.handle(_extraMeta, extra.isAcceptableOrUnknown(data['extra']!, _extraMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(_phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('email')) {
      context.handle(_emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('favorite')) {
      context.handle(_favoriteMeta, favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta));
    }
    if (data.containsKey('is_own')) {
      context.handle(_isOwnMeta, isOwn.isAcceptableOrUnknown(data['is_own']!, _isOwnMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      company: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}company'])!,
      salutation: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}salutation'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      firstName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}first_name'])!,
      lastName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_name'])!,
      department: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}department'])!,
      street: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}street'])!,
      addressExtra: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}address_extra'])!,
      postalCode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}postal_code'])!,
      city: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}city'])!,
      state: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      extra: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}extra'])!,
      phone: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}phone'])!,
      email: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      favorite: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}favorite'])!,
      isOwn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_own'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ContactsTable createAlias(String alias) {
    return $ContactsTable(attachedDatabase, alias);
  }
}

class ContactRow extends DataClass implements Insertable<ContactRow> {
  final int id;
  final String company;
  final String salutation;
  final String title;
  final String firstName;
  final String lastName;
  final String department;
  final String street;
  final String addressExtra;
  final String postalCode;
  final String city;
  final String state;

  /// ISO 3166-1 alpha-2, empty = not specified.
  final String country;
  final String extra;
  final String phone;
  final String email;
  final bool favorite;
  final bool isOwn;
  final DateTime updatedAt;
  const ContactRow({
    required this.id,
    required this.company,
    required this.salutation,
    required this.title,
    required this.firstName,
    required this.lastName,
    required this.department,
    required this.street,
    required this.addressExtra,
    required this.postalCode,
    required this.city,
    required this.state,
    required this.country,
    required this.extra,
    required this.phone,
    required this.email,
    required this.favorite,
    required this.isOwn,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['company'] = Variable<String>(company);
    map['salutation'] = Variable<String>(salutation);
    map['title'] = Variable<String>(title);
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    map['department'] = Variable<String>(department);
    map['street'] = Variable<String>(street);
    map['address_extra'] = Variable<String>(addressExtra);
    map['postal_code'] = Variable<String>(postalCode);
    map['city'] = Variable<String>(city);
    map['state'] = Variable<String>(state);
    map['country'] = Variable<String>(country);
    map['extra'] = Variable<String>(extra);
    map['phone'] = Variable<String>(phone);
    map['email'] = Variable<String>(email);
    map['favorite'] = Variable<bool>(favorite);
    map['is_own'] = Variable<bool>(isOwn);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ContactsCompanion toCompanion(bool nullToAbsent) {
    return ContactsCompanion(
      id: Value(id),
      company: Value(company),
      salutation: Value(salutation),
      title: Value(title),
      firstName: Value(firstName),
      lastName: Value(lastName),
      department: Value(department),
      street: Value(street),
      addressExtra: Value(addressExtra),
      postalCode: Value(postalCode),
      city: Value(city),
      state: Value(state),
      country: Value(country),
      extra: Value(extra),
      phone: Value(phone),
      email: Value(email),
      favorite: Value(favorite),
      isOwn: Value(isOwn),
      updatedAt: Value(updatedAt),
    );
  }

  factory ContactRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactRow(
      id: serializer.fromJson<int>(json['id']),
      company: serializer.fromJson<String>(json['company']),
      salutation: serializer.fromJson<String>(json['salutation']),
      title: serializer.fromJson<String>(json['title']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      department: serializer.fromJson<String>(json['department']),
      street: serializer.fromJson<String>(json['street']),
      addressExtra: serializer.fromJson<String>(json['addressExtra']),
      postalCode: serializer.fromJson<String>(json['postalCode']),
      city: serializer.fromJson<String>(json['city']),
      state: serializer.fromJson<String>(json['state']),
      country: serializer.fromJson<String>(json['country']),
      extra: serializer.fromJson<String>(json['extra']),
      phone: serializer.fromJson<String>(json['phone']),
      email: serializer.fromJson<String>(json['email']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      isOwn: serializer.fromJson<bool>(json['isOwn']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'company': serializer.toJson<String>(company),
      'salutation': serializer.toJson<String>(salutation),
      'title': serializer.toJson<String>(title),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'department': serializer.toJson<String>(department),
      'street': serializer.toJson<String>(street),
      'addressExtra': serializer.toJson<String>(addressExtra),
      'postalCode': serializer.toJson<String>(postalCode),
      'city': serializer.toJson<String>(city),
      'state': serializer.toJson<String>(state),
      'country': serializer.toJson<String>(country),
      'extra': serializer.toJson<String>(extra),
      'phone': serializer.toJson<String>(phone),
      'email': serializer.toJson<String>(email),
      'favorite': serializer.toJson<bool>(favorite),
      'isOwn': serializer.toJson<bool>(isOwn),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ContactRow copyWith({
    int? id,
    String? company,
    String? salutation,
    String? title,
    String? firstName,
    String? lastName,
    String? department,
    String? street,
    String? addressExtra,
    String? postalCode,
    String? city,
    String? state,
    String? country,
    String? extra,
    String? phone,
    String? email,
    bool? favorite,
    bool? isOwn,
    DateTime? updatedAt,
  }) => ContactRow(
    id: id ?? this.id,
    company: company ?? this.company,
    salutation: salutation ?? this.salutation,
    title: title ?? this.title,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    department: department ?? this.department,
    street: street ?? this.street,
    addressExtra: addressExtra ?? this.addressExtra,
    postalCode: postalCode ?? this.postalCode,
    city: city ?? this.city,
    state: state ?? this.state,
    country: country ?? this.country,
    extra: extra ?? this.extra,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    favorite: favorite ?? this.favorite,
    isOwn: isOwn ?? this.isOwn,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ContactRow copyWithCompanion(ContactsCompanion data) {
    return ContactRow(
      id: data.id.present ? data.id.value : this.id,
      company: data.company.present ? data.company.value : this.company,
      salutation: data.salutation.present ? data.salutation.value : this.salutation,
      title: data.title.present ? data.title.value : this.title,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      department: data.department.present ? data.department.value : this.department,
      street: data.street.present ? data.street.value : this.street,
      addressExtra: data.addressExtra.present ? data.addressExtra.value : this.addressExtra,
      postalCode: data.postalCode.present ? data.postalCode.value : this.postalCode,
      city: data.city.present ? data.city.value : this.city,
      state: data.state.present ? data.state.value : this.state,
      country: data.country.present ? data.country.value : this.country,
      extra: data.extra.present ? data.extra.value : this.extra,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      isOwn: data.isOwn.present ? data.isOwn.value : this.isOwn,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactRow(')
          ..write('id: $id, ')
          ..write('company: $company, ')
          ..write('salutation: $salutation, ')
          ..write('title: $title, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('department: $department, ')
          ..write('street: $street, ')
          ..write('addressExtra: $addressExtra, ')
          ..write('postalCode: $postalCode, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('country: $country, ')
          ..write('extra: $extra, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('favorite: $favorite, ')
          ..write('isOwn: $isOwn, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    company,
    salutation,
    title,
    firstName,
    lastName,
    department,
    street,
    addressExtra,
    postalCode,
    city,
    state,
    country,
    extra,
    phone,
    email,
    favorite,
    isOwn,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactRow &&
          other.id == this.id &&
          other.company == this.company &&
          other.salutation == this.salutation &&
          other.title == this.title &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.department == this.department &&
          other.street == this.street &&
          other.addressExtra == this.addressExtra &&
          other.postalCode == this.postalCode &&
          other.city == this.city &&
          other.state == this.state &&
          other.country == this.country &&
          other.extra == this.extra &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.favorite == this.favorite &&
          other.isOwn == this.isOwn &&
          other.updatedAt == this.updatedAt);
}

class ContactsCompanion extends UpdateCompanion<ContactRow> {
  final Value<int> id;
  final Value<String> company;
  final Value<String> salutation;
  final Value<String> title;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<String> department;
  final Value<String> street;
  final Value<String> addressExtra;
  final Value<String> postalCode;
  final Value<String> city;
  final Value<String> state;
  final Value<String> country;
  final Value<String> extra;
  final Value<String> phone;
  final Value<String> email;
  final Value<bool> favorite;
  final Value<bool> isOwn;
  final Value<DateTime> updatedAt;
  const ContactsCompanion({
    this.id = const Value.absent(),
    this.company = const Value.absent(),
    this.salutation = const Value.absent(),
    this.title = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.department = const Value.absent(),
    this.street = const Value.absent(),
    this.addressExtra = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.country = const Value.absent(),
    this.extra = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.favorite = const Value.absent(),
    this.isOwn = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ContactsCompanion.insert({
    this.id = const Value.absent(),
    this.company = const Value.absent(),
    this.salutation = const Value.absent(),
    this.title = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.department = const Value.absent(),
    this.street = const Value.absent(),
    this.addressExtra = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.country = const Value.absent(),
    this.extra = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.favorite = const Value.absent(),
    this.isOwn = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<ContactRow> custom({
    Expression<int>? id,
    Expression<String>? company,
    Expression<String>? salutation,
    Expression<String>? title,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? department,
    Expression<String>? street,
    Expression<String>? addressExtra,
    Expression<String>? postalCode,
    Expression<String>? city,
    Expression<String>? state,
    Expression<String>? country,
    Expression<String>? extra,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<bool>? favorite,
    Expression<bool>? isOwn,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (company != null) 'company': company,
      if (salutation != null) 'salutation': salutation,
      if (title != null) 'title': title,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (department != null) 'department': department,
      if (street != null) 'street': street,
      if (addressExtra != null) 'address_extra': addressExtra,
      if (postalCode != null) 'postal_code': postalCode,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (extra != null) 'extra': extra,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (favorite != null) 'favorite': favorite,
      if (isOwn != null) 'is_own': isOwn,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ContactsCompanion copyWith({
    Value<int>? id,
    Value<String>? company,
    Value<String>? salutation,
    Value<String>? title,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<String>? department,
    Value<String>? street,
    Value<String>? addressExtra,
    Value<String>? postalCode,
    Value<String>? city,
    Value<String>? state,
    Value<String>? country,
    Value<String>? extra,
    Value<String>? phone,
    Value<String>? email,
    Value<bool>? favorite,
    Value<bool>? isOwn,
    Value<DateTime>? updatedAt,
  }) {
    return ContactsCompanion(
      id: id ?? this.id,
      company: company ?? this.company,
      salutation: salutation ?? this.salutation,
      title: title ?? this.title,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      department: department ?? this.department,
      street: street ?? this.street,
      addressExtra: addressExtra ?? this.addressExtra,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      extra: extra ?? this.extra,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      favorite: favorite ?? this.favorite,
      isOwn: isOwn ?? this.isOwn,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (salutation.present) {
      map['salutation'] = Variable<String>(salutation.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (department.present) {
      map['department'] = Variable<String>(department.value);
    }
    if (street.present) {
      map['street'] = Variable<String>(street.value);
    }
    if (addressExtra.present) {
      map['address_extra'] = Variable<String>(addressExtra.value);
    }
    if (postalCode.present) {
      map['postal_code'] = Variable<String>(postalCode.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (extra.present) {
      map['extra'] = Variable<String>(extra.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (isOwn.present) {
      map['is_own'] = Variable<bool>(isOwn.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsCompanion(')
          ..write('id: $id, ')
          ..write('company: $company, ')
          ..write('salutation: $salutation, ')
          ..write('title: $title, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('department: $department, ')
          ..write('street: $street, ')
          ..write('addressExtra: $addressExtra, ')
          ..write('postalCode: $postalCode, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('country: $country, ')
          ..write('extra: $extra, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('favorite: $favorite, ')
          ..write('isOwn: $isOwn, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LettersTable extends Letters with TableInfo<$LettersTable, LetterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LettersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta('subject');
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _recipientMeta = const VerificationMeta('recipient');
  @override
  late final GeneratedColumn<String> recipient = GeneratedColumn<String>(
    'recipient',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadJobIdMeta = const VerificationMeta('uploadJobId');
  @override
  late final GeneratedColumn<int> uploadJobId = GeneratedColumn<int>(
    'upload_job_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filedAtMeta = const VerificationMeta('filedAt');
  @override
  late final GeneratedColumn<DateTime> filedAt = GeneratedColumn<DateTime>(
    'filed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subject,
    recipient,
    data,
    profileId,
    uploadJobId,
    filedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'letters';
  @override
  VerificationContext validateIntegrity(Insertable<LetterRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('subject')) {
      context.handle(_subjectMeta, subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta));
    }
    if (data.containsKey('recipient')) {
      context.handle(_recipientMeta, recipient.isAcceptableOrUnknown(data['recipient']!, _recipientMeta));
    }
    if (data.containsKey('data')) {
      context.handle(_dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta, profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    }
    if (data.containsKey('upload_job_id')) {
      context.handle(_uploadJobIdMeta, uploadJobId.isAcceptableOrUnknown(data['upload_job_id']!, _uploadJobIdMeta));
    }
    if (data.containsKey('filed_at')) {
      context.handle(_filedAtMeta, filedAt.isAcceptableOrUnknown(data['filed_at']!, _filedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LetterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LetterRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      subject: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}subject'])!,
      recipient: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}recipient'])!,
      data: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}data'])!,
      profileId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}profile_id']),
      uploadJobId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}upload_job_id']),
      filedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}filed_at']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LettersTable createAlias(String alias) {
    return $LettersTable(attachedDatabase, alias);
  }
}

class LetterRow extends DataClass implements Insertable<LetterRow> {
  final int id;
  final String subject;
  final String recipient;
  final String data;

  /// Server profile and upload job once the letter was filed in Paperless.
  final int? profileId;
  final int? uploadJobId;
  final DateTime? filedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LetterRow({
    required this.id,
    required this.subject,
    required this.recipient,
    required this.data,
    this.profileId,
    this.uploadJobId,
    this.filedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['subject'] = Variable<String>(subject);
    map['recipient'] = Variable<String>(recipient);
    map['data'] = Variable<String>(data);
    if (!nullToAbsent || profileId != null) {
      map['profile_id'] = Variable<int>(profileId);
    }
    if (!nullToAbsent || uploadJobId != null) {
      map['upload_job_id'] = Variable<int>(uploadJobId);
    }
    if (!nullToAbsent || filedAt != null) {
      map['filed_at'] = Variable<DateTime>(filedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LettersCompanion toCompanion(bool nullToAbsent) {
    return LettersCompanion(
      id: Value(id),
      subject: Value(subject),
      recipient: Value(recipient),
      data: Value(data),
      profileId: profileId == null && nullToAbsent ? const Value.absent() : Value(profileId),
      uploadJobId: uploadJobId == null && nullToAbsent ? const Value.absent() : Value(uploadJobId),
      filedAt: filedAt == null && nullToAbsent ? const Value.absent() : Value(filedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LetterRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LetterRow(
      id: serializer.fromJson<int>(json['id']),
      subject: serializer.fromJson<String>(json['subject']),
      recipient: serializer.fromJson<String>(json['recipient']),
      data: serializer.fromJson<String>(json['data']),
      profileId: serializer.fromJson<int?>(json['profileId']),
      uploadJobId: serializer.fromJson<int?>(json['uploadJobId']),
      filedAt: serializer.fromJson<DateTime?>(json['filedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'subject': serializer.toJson<String>(subject),
      'recipient': serializer.toJson<String>(recipient),
      'data': serializer.toJson<String>(data),
      'profileId': serializer.toJson<int?>(profileId),
      'uploadJobId': serializer.toJson<int?>(uploadJobId),
      'filedAt': serializer.toJson<DateTime?>(filedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LetterRow copyWith({
    int? id,
    String? subject,
    String? recipient,
    String? data,
    Value<int?> profileId = const Value.absent(),
    Value<int?> uploadJobId = const Value.absent(),
    Value<DateTime?> filedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LetterRow(
    id: id ?? this.id,
    subject: subject ?? this.subject,
    recipient: recipient ?? this.recipient,
    data: data ?? this.data,
    profileId: profileId.present ? profileId.value : this.profileId,
    uploadJobId: uploadJobId.present ? uploadJobId.value : this.uploadJobId,
    filedAt: filedAt.present ? filedAt.value : this.filedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LetterRow copyWithCompanion(LettersCompanion data) {
    return LetterRow(
      id: data.id.present ? data.id.value : this.id,
      subject: data.subject.present ? data.subject.value : this.subject,
      recipient: data.recipient.present ? data.recipient.value : this.recipient,
      data: data.data.present ? data.data.value : this.data,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      uploadJobId: data.uploadJobId.present ? data.uploadJobId.value : this.uploadJobId,
      filedAt: data.filedAt.present ? data.filedAt.value : this.filedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LetterRow(')
          ..write('id: $id, ')
          ..write('subject: $subject, ')
          ..write('recipient: $recipient, ')
          ..write('data: $data, ')
          ..write('profileId: $profileId, ')
          ..write('uploadJobId: $uploadJobId, ')
          ..write('filedAt: $filedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, subject, recipient, data, profileId, uploadJobId, filedAt, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LetterRow &&
          other.id == this.id &&
          other.subject == this.subject &&
          other.recipient == this.recipient &&
          other.data == this.data &&
          other.profileId == this.profileId &&
          other.uploadJobId == this.uploadJobId &&
          other.filedAt == this.filedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LettersCompanion extends UpdateCompanion<LetterRow> {
  final Value<int> id;
  final Value<String> subject;
  final Value<String> recipient;
  final Value<String> data;
  final Value<int?> profileId;
  final Value<int?> uploadJobId;
  final Value<DateTime?> filedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LettersCompanion({
    this.id = const Value.absent(),
    this.subject = const Value.absent(),
    this.recipient = const Value.absent(),
    this.data = const Value.absent(),
    this.profileId = const Value.absent(),
    this.uploadJobId = const Value.absent(),
    this.filedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LettersCompanion.insert({
    this.id = const Value.absent(),
    this.subject = const Value.absent(),
    this.recipient = const Value.absent(),
    required String data,
    this.profileId = const Value.absent(),
    this.uploadJobId = const Value.absent(),
    this.filedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : data = Value(data);
  static Insertable<LetterRow> custom({
    Expression<int>? id,
    Expression<String>? subject,
    Expression<String>? recipient,
    Expression<String>? data,
    Expression<int>? profileId,
    Expression<int>? uploadJobId,
    Expression<DateTime>? filedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subject != null) 'subject': subject,
      if (recipient != null) 'recipient': recipient,
      if (data != null) 'data': data,
      if (profileId != null) 'profile_id': profileId,
      if (uploadJobId != null) 'upload_job_id': uploadJobId,
      if (filedAt != null) 'filed_at': filedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LettersCompanion copyWith({
    Value<int>? id,
    Value<String>? subject,
    Value<String>? recipient,
    Value<String>? data,
    Value<int?>? profileId,
    Value<int?>? uploadJobId,
    Value<DateTime?>? filedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return LettersCompanion(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      recipient: recipient ?? this.recipient,
      data: data ?? this.data,
      profileId: profileId ?? this.profileId,
      uploadJobId: uploadJobId ?? this.uploadJobId,
      filedAt: filedAt ?? this.filedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (recipient.present) {
      map['recipient'] = Variable<String>(recipient.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (uploadJobId.present) {
      map['upload_job_id'] = Variable<int>(uploadJobId.value);
    }
    if (filedAt.present) {
      map['filed_at'] = Variable<DateTime>(filedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LettersCompanion(')
          ..write('id: $id, ')
          ..write('subject: $subject, ')
          ..write('recipient: $recipient, ')
          ..write('data: $data, ')
          ..write('profileId: $profileId, ')
          ..write('uploadJobId: $uploadJobId, ')
          ..write('filedAt: $filedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LetterTemplatesTable extends LetterTemplates with TableInfo<$LetterTemplatesTable, LetterTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LetterTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta('subject');
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _enclosuresMeta = const VerificationMeta('enclosures');
  @override
  late final GeneratedColumn<String> enclosures = GeneratedColumn<String>(
    'enclosures',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, subject, body, enclosures, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'letter_templates';
  @override
  VerificationContext validateIntegrity(Insertable<LetterTemplateRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(_subjectMeta, subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta));
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('enclosures')) {
      context.handle(_enclosuresMeta, enclosures.isAcceptableOrUnknown(data['enclosures']!, _enclosuresMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LetterTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LetterTemplateRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      subject: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}subject'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      enclosures: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}enclosures'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LetterTemplatesTable createAlias(String alias) {
    return $LetterTemplatesTable(attachedDatabase, alias);
  }
}

class LetterTemplateRow extends DataClass implements Insertable<LetterTemplateRow> {
  final int id;
  final String name;
  final String subject;
  final String body;
  final String enclosures;
  final DateTime updatedAt;
  const LetterTemplateRow({
    required this.id,
    required this.name,
    required this.subject,
    required this.body,
    required this.enclosures,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['subject'] = Variable<String>(subject);
    map['body'] = Variable<String>(body);
    map['enclosures'] = Variable<String>(enclosures);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LetterTemplatesCompanion toCompanion(bool nullToAbsent) {
    return LetterTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      subject: Value(subject),
      body: Value(body),
      enclosures: Value(enclosures),
      updatedAt: Value(updatedAt),
    );
  }

  factory LetterTemplateRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LetterTemplateRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      subject: serializer.fromJson<String>(json['subject']),
      body: serializer.fromJson<String>(json['body']),
      enclosures: serializer.fromJson<String>(json['enclosures']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'subject': serializer.toJson<String>(subject),
      'body': serializer.toJson<String>(body),
      'enclosures': serializer.toJson<String>(enclosures),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LetterTemplateRow copyWith({
    int? id,
    String? name,
    String? subject,
    String? body,
    String? enclosures,
    DateTime? updatedAt,
  }) => LetterTemplateRow(
    id: id ?? this.id,
    name: name ?? this.name,
    subject: subject ?? this.subject,
    body: body ?? this.body,
    enclosures: enclosures ?? this.enclosures,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LetterTemplateRow copyWithCompanion(LetterTemplatesCompanion data) {
    return LetterTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      subject: data.subject.present ? data.subject.value : this.subject,
      body: data.body.present ? data.body.value : this.body,
      enclosures: data.enclosures.present ? data.enclosures.value : this.enclosures,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LetterTemplateRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('subject: $subject, ')
          ..write('body: $body, ')
          ..write('enclosures: $enclosures, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, subject, body, enclosures, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LetterTemplateRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.subject == this.subject &&
          other.body == this.body &&
          other.enclosures == this.enclosures &&
          other.updatedAt == this.updatedAt);
}

class LetterTemplatesCompanion extends UpdateCompanion<LetterTemplateRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> subject;
  final Value<String> body;
  final Value<String> enclosures;
  final Value<DateTime> updatedAt;
  const LetterTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.subject = const Value.absent(),
    this.body = const Value.absent(),
    this.enclosures = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LetterTemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.subject = const Value.absent(),
    this.body = const Value.absent(),
    this.enclosures = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<LetterTemplateRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? subject,
    Expression<String>? body,
    Expression<String>? enclosures,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (subject != null) 'subject': subject,
      if (body != null) 'body': body,
      if (enclosures != null) 'enclosures': enclosures,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LetterTemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? subject,
    Value<String>? body,
    Value<String>? enclosures,
    Value<DateTime>? updatedAt,
  }) {
    return LetterTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      enclosures: enclosures ?? this.enclosures,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (enclosures.present) {
      map['enclosures'] = Variable<String>(enclosures.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LetterTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('subject: $subject, ')
          ..write('body: $body, ')
          ..write('enclosures: $enclosures, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ServerProfilesTable serverProfiles = $ServerProfilesTable(this);
  late final $CachedDocumentsTable cachedDocuments = $CachedDocumentsTable(this);
  late final $CachedLabelsTable cachedLabels = $CachedLabelsTable(this);
  late final $CachedCustomFieldsTable cachedCustomFields = $CachedCustomFieldsTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $RecentDocumentsTable recentDocuments = $RecentDocumentsTable(this);
  late final $OfflineFilesTable offlineFiles = $OfflineFilesTable(this);
  late final $PendingChangesTable pendingChanges = $PendingChangesTable(this);
  late final $UploadJobsTable uploadJobs = $UploadJobsTable(this);
  late final $SearchHistoryTable searchHistory = $SearchHistoryTable(this);
  late final $SavedSearchesTable savedSearches = $SavedSearchesTable(this);
  late final $NotifiedDocumentsTable notifiedDocuments = $NotifiedDocumentsTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $ContactsTable contacts = $ContactsTable(this);
  late final $LettersTable letters = $LettersTable(this);
  late final $LetterTemplatesTable letterTemplates = $LetterTemplatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    serverProfiles,
    cachedDocuments,
    cachedLabels,
    cachedCustomFields,
    favorites,
    recentDocuments,
    offlineFiles,
    pendingChanges,
    uploadJobs,
    searchHistory,
    savedSearches,
    notifiedDocuments,
    syncState,
    contacts,
    letters,
    letterTemplates,
  ];
}

typedef $$ServerProfilesTableCreateCompanionBuilder = ServerProfilesCompanion Function({
  Value<int> id,
  required String name,
  required String baseUrl,
  Value<String?> username,
  Value<int?> apiVersion,
  Value<String?> serverVersion,
  Value<DateTime> createdAt,
  Value<DateTime?> lastUsedAt,
});
typedef $$ServerProfilesTableUpdateCompanionBuilder = ServerProfilesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> baseUrl,
  Value<String?> username,
  Value<int?> apiVersion,
  Value<String?> serverVersion,
  Value<DateTime> createdAt,
  Value<DateTime?> lastUsedAt,
});

class $$ServerProfilesTableFilterComposer extends Composer<_$AppDatabase, $ServerProfilesTable> {
  $$ServerProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get apiVersion =>
      $composableBuilder(column: $table.apiVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverVersion =>
      $composableBuilder(column: $table.serverVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnFilters(column));
}

class $$ServerProfilesTableOrderingComposer extends Composer<_$AppDatabase, $ServerProfilesTable> {
  $$ServerProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get apiVersion =>
      $composableBuilder(column: $table.apiVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverVersion =>
      $composableBuilder(column: $table.serverVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnOrderings(column));
}

class $$ServerProfilesTableAnnotationComposer extends Composer<_$AppDatabase, $ServerProfilesTable> {
  $$ServerProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseUrl => $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get username => $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<int> get apiVersion => $composableBuilder(column: $table.apiVersion, builder: (column) => column);

  GeneratedColumn<String> get serverVersion =>
      $composableBuilder(column: $table.serverVersion, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => column);
}

class $$ServerProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServerProfilesTable,
          ServerProfileRow,
          $$ServerProfilesTableFilterComposer,
          $$ServerProfilesTableOrderingComposer,
          $$ServerProfilesTableAnnotationComposer,
          $$ServerProfilesTableCreateCompanionBuilder,
          $$ServerProfilesTableUpdateCompanionBuilder,
          (ServerProfileRow, BaseReferences<_$AppDatabase, $ServerProfilesTable, ServerProfileRow>),
          ServerProfileRow,
          PrefetchHooks Function()
        > {
  $$ServerProfilesTableTableManager(_$AppDatabase db, $ServerProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ServerProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ServerProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ServerProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<int?> apiVersion = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
              }) => ServerProfilesCompanion(
                id: id,
                name: name,
                baseUrl: baseUrl,
                username: username,
                apiVersion: apiVersion,
                serverVersion: serverVersion,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String baseUrl,
                Value<String?> username = const Value.absent(),
                Value<int?> apiVersion = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
              }) => ServerProfilesCompanion.insert(
                id: id,
                name: name,
                baseUrl: baseUrl,
                username: username,
                apiVersion: apiVersion,
                serverVersion: serverVersion,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServerProfilesTable, ServerProfileRow>(table),
                  BaseReferences<_$AppDatabase, $ServerProfilesTable, ServerProfileRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServerProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServerProfilesTable,
      ServerProfileRow,
      $$ServerProfilesTableFilterComposer,
      $$ServerProfilesTableOrderingComposer,
      $$ServerProfilesTableAnnotationComposer,
      $$ServerProfilesTableCreateCompanionBuilder,
      $$ServerProfilesTableUpdateCompanionBuilder,
      (ServerProfileRow, BaseReferences<_$AppDatabase, $ServerProfilesTable, ServerProfileRow>),
      ServerProfileRow,
      PrefetchHooks Function()
    >;
typedef $$CachedDocumentsTableCreateCompanionBuilder = CachedDocumentsCompanion Function({
  required int profileId,
  required int id,
  required String title,
  Value<String?> content,
  Value<DateTime?> created,
  Value<DateTime?> added,
  Value<DateTime?> modified,
  Value<int?> correspondentId,
  Value<int?> documentTypeId,
  Value<int?> storagePathId,
  Value<String> tagIds,
  Value<int?> archiveSerialNumber,
  Value<String?> originalFileName,
  Value<String?> archivedFileName,
  Value<String?> mimeType,
  Value<int?> pageCount,
  Value<int?> ownerId,
  Value<bool> userCanChange,
  Value<int> notesCount,
  Value<String> customFields,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});
typedef $$CachedDocumentsTableUpdateCompanionBuilder = CachedDocumentsCompanion Function({
  Value<int> profileId,
  Value<int> id,
  Value<String> title,
  Value<String?> content,
  Value<DateTime?> created,
  Value<DateTime?> added,
  Value<DateTime?> modified,
  Value<int?> correspondentId,
  Value<int?> documentTypeId,
  Value<int?> storagePathId,
  Value<String> tagIds,
  Value<int?> archiveSerialNumber,
  Value<String?> originalFileName,
  Value<String?> archivedFileName,
  Value<String?> mimeType,
  Value<int?> pageCount,
  Value<int?> ownerId,
  Value<bool> userCanChange,
  Value<int> notesCount,
  Value<String> customFields,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});

class $$CachedDocumentsTableFilterComposer extends Composer<_$AppDatabase, $CachedDocumentsTable> {
  $$CachedDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get created =>
      $composableBuilder(column: $table.created, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get added =>
      $composableBuilder(column: $table.added, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correspondentId =>
      $composableBuilder(column: $table.correspondentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentTypeId =>
      $composableBuilder(column: $table.documentTypeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get storagePathId =>
      $composableBuilder(column: $table.storagePathId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagIds =>
      $composableBuilder(column: $table.tagIds, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get archiveSerialNumber =>
      $composableBuilder(column: $table.archiveSerialNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originalFileName =>
      $composableBuilder(column: $table.originalFileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get archivedFileName =>
      $composableBuilder(column: $table.archivedFileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get userCanChange =>
      $composableBuilder(column: $table.userCanChange, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get notesCount =>
      $composableBuilder(column: $table.notesCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customFields =>
      $composableBuilder(column: $table.customFields, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedDocumentsTableOrderingComposer extends Composer<_$AppDatabase, $CachedDocumentsTable> {
  $$CachedDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get created =>
      $composableBuilder(column: $table.created, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get added =>
      $composableBuilder(column: $table.added, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correspondentId =>
      $composableBuilder(column: $table.correspondentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentTypeId =>
      $composableBuilder(column: $table.documentTypeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get storagePathId =>
      $composableBuilder(column: $table.storagePathId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagIds =>
      $composableBuilder(column: $table.tagIds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get archiveSerialNumber =>
      $composableBuilder(column: $table.archiveSerialNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originalFileName =>
      $composableBuilder(column: $table.originalFileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get archivedFileName =>
      $composableBuilder(column: $table.archivedFileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get userCanChange =>
      $composableBuilder(column: $table.userCanChange, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get notesCount =>
      $composableBuilder(column: $table.notesCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customFields =>
      $composableBuilder(column: $table.customFields, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedDocumentsTableAnnotationComposer extends Composer<_$AppDatabase, $CachedDocumentsTable> {
  $$CachedDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content => $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get created => $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<DateTime> get added => $composableBuilder(column: $table.added, builder: (column) => column);

  GeneratedColumn<DateTime> get modified => $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<int> get correspondentId =>
      $composableBuilder(column: $table.correspondentId, builder: (column) => column);

  GeneratedColumn<int> get documentTypeId =>
      $composableBuilder(column: $table.documentTypeId, builder: (column) => column);

  GeneratedColumn<int> get storagePathId =>
      $composableBuilder(column: $table.storagePathId, builder: (column) => column);

  GeneratedColumn<String> get tagIds => $composableBuilder(column: $table.tagIds, builder: (column) => column);

  GeneratedColumn<int> get archiveSerialNumber =>
      $composableBuilder(column: $table.archiveSerialNumber, builder: (column) => column);

  GeneratedColumn<String> get originalFileName =>
      $composableBuilder(column: $table.originalFileName, builder: (column) => column);

  GeneratedColumn<String> get archivedFileName =>
      $composableBuilder(column: $table.archivedFileName, builder: (column) => column);

  GeneratedColumn<String> get mimeType => $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get pageCount => $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<int> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<bool> get userCanChange =>
      $composableBuilder(column: $table.userCanChange, builder: (column) => column);

  GeneratedColumn<int> get notesCount => $composableBuilder(column: $table.notesCount, builder: (column) => column);

  GeneratedColumn<String> get customFields =>
      $composableBuilder(column: $table.customFields, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt => $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedDocumentsTable,
          CachedDocument,
          $$CachedDocumentsTableFilterComposer,
          $$CachedDocumentsTableOrderingComposer,
          $$CachedDocumentsTableAnnotationComposer,
          $$CachedDocumentsTableCreateCompanionBuilder,
          $$CachedDocumentsTableUpdateCompanionBuilder,
          (CachedDocument, BaseReferences<_$AppDatabase, $CachedDocumentsTable, CachedDocument>),
          CachedDocument,
          PrefetchHooks Function()
        > {
  $$CachedDocumentsTableTableManager(_$AppDatabase db, $CachedDocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CachedDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CachedDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CachedDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<DateTime?> created = const Value.absent(),
                Value<DateTime?> added = const Value.absent(),
                Value<DateTime?> modified = const Value.absent(),
                Value<int?> correspondentId = const Value.absent(),
                Value<int?> documentTypeId = const Value.absent(),
                Value<int?> storagePathId = const Value.absent(),
                Value<String> tagIds = const Value.absent(),
                Value<int?> archiveSerialNumber = const Value.absent(),
                Value<String?> originalFileName = const Value.absent(),
                Value<String?> archivedFileName = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<int?> ownerId = const Value.absent(),
                Value<bool> userCanChange = const Value.absent(),
                Value<int> notesCount = const Value.absent(),
                Value<String> customFields = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedDocumentsCompanion(
                profileId: profileId,
                id: id,
                title: title,
                content: content,
                created: created,
                added: added,
                modified: modified,
                correspondentId: correspondentId,
                documentTypeId: documentTypeId,
                storagePathId: storagePathId,
                tagIds: tagIds,
                archiveSerialNumber: archiveSerialNumber,
                originalFileName: originalFileName,
                archivedFileName: archivedFileName,
                mimeType: mimeType,
                pageCount: pageCount,
                ownerId: ownerId,
                userCanChange: userCanChange,
                notesCount: notesCount,
                customFields: customFields,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required int id,
                required String title,
                Value<String?> content = const Value.absent(),
                Value<DateTime?> created = const Value.absent(),
                Value<DateTime?> added = const Value.absent(),
                Value<DateTime?> modified = const Value.absent(),
                Value<int?> correspondentId = const Value.absent(),
                Value<int?> documentTypeId = const Value.absent(),
                Value<int?> storagePathId = const Value.absent(),
                Value<String> tagIds = const Value.absent(),
                Value<int?> archiveSerialNumber = const Value.absent(),
                Value<String?> originalFileName = const Value.absent(),
                Value<String?> archivedFileName = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<int?> ownerId = const Value.absent(),
                Value<bool> userCanChange = const Value.absent(),
                Value<int> notesCount = const Value.absent(),
                Value<String> customFields = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedDocumentsCompanion.insert(
                profileId: profileId,
                id: id,
                title: title,
                content: content,
                created: created,
                added: added,
                modified: modified,
                correspondentId: correspondentId,
                documentTypeId: documentTypeId,
                storagePathId: storagePathId,
                tagIds: tagIds,
                archiveSerialNumber: archiveSerialNumber,
                originalFileName: originalFileName,
                archivedFileName: archivedFileName,
                mimeType: mimeType,
                pageCount: pageCount,
                ownerId: ownerId,
                userCanChange: userCanChange,
                notesCount: notesCount,
                customFields: customFields,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedDocumentsTable, CachedDocument>(table),
                  BaseReferences<_$AppDatabase, $CachedDocumentsTable, CachedDocument>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedDocumentsTable,
      CachedDocument,
      $$CachedDocumentsTableFilterComposer,
      $$CachedDocumentsTableOrderingComposer,
      $$CachedDocumentsTableAnnotationComposer,
      $$CachedDocumentsTableCreateCompanionBuilder,
      $$CachedDocumentsTableUpdateCompanionBuilder,
      (CachedDocument, BaseReferences<_$AppDatabase, $CachedDocumentsTable, CachedDocument>),
      CachedDocument,
      PrefetchHooks Function()
    >;
typedef $$CachedLabelsTableCreateCompanionBuilder = CachedLabelsCompanion Function({
  required int profileId,
  required int kind,
  required int id,
  required String name,
  Value<String?> color,
  Value<String?> textColor,
  Value<bool> isInboxTag,
  Value<int?> documentCount,
  Value<String?> path,
  Value<bool> userCanChange,
  Value<int> rowid,
});
typedef $$CachedLabelsTableUpdateCompanionBuilder = CachedLabelsCompanion Function({
  Value<int> profileId,
  Value<int> kind,
  Value<int> id,
  Value<String> name,
  Value<String?> color,
  Value<String?> textColor,
  Value<bool> isInboxTag,
  Value<int?> documentCount,
  Value<String?> path,
  Value<bool> userCanChange,
  Value<int> rowid,
});

class $$CachedLabelsTableFilterComposer extends Composer<_$AppDatabase, $CachedLabelsTable> {
  $$CachedLabelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get textColor =>
      $composableBuilder(column: $table.textColor, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isInboxTag =>
      $composableBuilder(column: $table.isInboxTag, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentCount =>
      $composableBuilder(column: $table.documentCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get path => $composableBuilder(column: $table.path, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get userCanChange =>
      $composableBuilder(column: $table.userCanChange, builder: (column) => ColumnFilters(column));
}

class $$CachedLabelsTableOrderingComposer extends Composer<_$AppDatabase, $CachedLabelsTable> {
  $$CachedLabelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get textColor =>
      $composableBuilder(column: $table.textColor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isInboxTag =>
      $composableBuilder(column: $table.isInboxTag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentCount =>
      $composableBuilder(column: $table.documentCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get userCanChange =>
      $composableBuilder(column: $table.userCanChange, builder: (column) => ColumnOrderings(column));
}

class $$CachedLabelsTableAnnotationComposer extends Composer<_$AppDatabase, $CachedLabelsTable> {
  $$CachedLabelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color => $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get textColor => $composableBuilder(column: $table.textColor, builder: (column) => column);

  GeneratedColumn<bool> get isInboxTag => $composableBuilder(column: $table.isInboxTag, builder: (column) => column);

  GeneratedColumn<int> get documentCount =>
      $composableBuilder(column: $table.documentCount, builder: (column) => column);

  GeneratedColumn<String> get path => $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<bool> get userCanChange =>
      $composableBuilder(column: $table.userCanChange, builder: (column) => column);
}

class $$CachedLabelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedLabelsTable,
          CachedLabel,
          $$CachedLabelsTableFilterComposer,
          $$CachedLabelsTableOrderingComposer,
          $$CachedLabelsTableAnnotationComposer,
          $$CachedLabelsTableCreateCompanionBuilder,
          $$CachedLabelsTableUpdateCompanionBuilder,
          (CachedLabel, BaseReferences<_$AppDatabase, $CachedLabelsTable, CachedLabel>),
          CachedLabel,
          PrefetchHooks Function()
        > {
  $$CachedLabelsTableTableManager(_$AppDatabase db, $CachedLabelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CachedLabelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CachedLabelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CachedLabelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int> kind = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> textColor = const Value.absent(),
                Value<bool> isInboxTag = const Value.absent(),
                Value<int?> documentCount = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<bool> userCanChange = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedLabelsCompanion(
                profileId: profileId,
                kind: kind,
                id: id,
                name: name,
                color: color,
                textColor: textColor,
                isInboxTag: isInboxTag,
                documentCount: documentCount,
                path: path,
                userCanChange: userCanChange,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required int kind,
                required int id,
                required String name,
                Value<String?> color = const Value.absent(),
                Value<String?> textColor = const Value.absent(),
                Value<bool> isInboxTag = const Value.absent(),
                Value<int?> documentCount = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<bool> userCanChange = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedLabelsCompanion.insert(
                profileId: profileId,
                kind: kind,
                id: id,
                name: name,
                color: color,
                textColor: textColor,
                isInboxTag: isInboxTag,
                documentCount: documentCount,
                path: path,
                userCanChange: userCanChange,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedLabelsTable, CachedLabel>(table),
                  BaseReferences<_$AppDatabase, $CachedLabelsTable, CachedLabel>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedLabelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedLabelsTable,
      CachedLabel,
      $$CachedLabelsTableFilterComposer,
      $$CachedLabelsTableOrderingComposer,
      $$CachedLabelsTableAnnotationComposer,
      $$CachedLabelsTableCreateCompanionBuilder,
      $$CachedLabelsTableUpdateCompanionBuilder,
      (CachedLabel, BaseReferences<_$AppDatabase, $CachedLabelsTable, CachedLabel>),
      CachedLabel,
      PrefetchHooks Function()
    >;
typedef $$CachedCustomFieldsTableCreateCompanionBuilder = CachedCustomFieldsCompanion Function({
  required int profileId,
  required int id,
  required String definition,
  Value<int> rowid,
});
typedef $$CachedCustomFieldsTableUpdateCompanionBuilder = CachedCustomFieldsCompanion Function({
  Value<int> profileId,
  Value<int> id,
  Value<String> definition,
  Value<int> rowid,
});

class $$CachedCustomFieldsTableFilterComposer extends Composer<_$AppDatabase, $CachedCustomFieldsTable> {
  $$CachedCustomFieldsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get definition =>
      $composableBuilder(column: $table.definition, builder: (column) => ColumnFilters(column));
}

class $$CachedCustomFieldsTableOrderingComposer extends Composer<_$AppDatabase, $CachedCustomFieldsTable> {
  $$CachedCustomFieldsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get definition =>
      $composableBuilder(column: $table.definition, builder: (column) => ColumnOrderings(column));
}

class $$CachedCustomFieldsTableAnnotationComposer extends Composer<_$AppDatabase, $CachedCustomFieldsTable> {
  $$CachedCustomFieldsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get definition => $composableBuilder(column: $table.definition, builder: (column) => column);
}

class $$CachedCustomFieldsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCustomFieldsTable,
          CachedCustomFieldRow,
          $$CachedCustomFieldsTableFilterComposer,
          $$CachedCustomFieldsTableOrderingComposer,
          $$CachedCustomFieldsTableAnnotationComposer,
          $$CachedCustomFieldsTableCreateCompanionBuilder,
          $$CachedCustomFieldsTableUpdateCompanionBuilder,
          (CachedCustomFieldRow, BaseReferences<_$AppDatabase, $CachedCustomFieldsTable, CachedCustomFieldRow>),
          CachedCustomFieldRow,
          PrefetchHooks Function()
        > {
  $$CachedCustomFieldsTableTableManager(_$AppDatabase db, $CachedCustomFieldsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CachedCustomFieldsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CachedCustomFieldsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CachedCustomFieldsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> profileId = const Value.absent(),
            Value<int> id = const Value.absent(),
            Value<String> definition = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CachedCustomFieldsCompanion(profileId: profileId, id: id, definition: definition, rowid: rowid),
          createCompanionCallback: ({
            required int profileId,
            required int id,
            required String definition,
            Value<int> rowid = const Value.absent(),
          }) => CachedCustomFieldsCompanion.insert(profileId: profileId, id: id, definition: definition, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedCustomFieldsTable, CachedCustomFieldRow>(table),
                  BaseReferences<_$AppDatabase, $CachedCustomFieldsTable, CachedCustomFieldRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedCustomFieldsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCustomFieldsTable,
      CachedCustomFieldRow,
      $$CachedCustomFieldsTableFilterComposer,
      $$CachedCustomFieldsTableOrderingComposer,
      $$CachedCustomFieldsTableAnnotationComposer,
      $$CachedCustomFieldsTableCreateCompanionBuilder,
      $$CachedCustomFieldsTableUpdateCompanionBuilder,
      (CachedCustomFieldRow, BaseReferences<_$AppDatabase, $CachedCustomFieldsTable, CachedCustomFieldRow>),
      CachedCustomFieldRow,
      PrefetchHooks Function()
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required int profileId,
  required int documentId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<int> profileId,
  Value<int> documentId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$FavoritesTableFilterComposer extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$FavoritesTableOrderingComposer extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$FavoritesTableAnnotationComposer extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get documentId => $composableBuilder(column: $table.documentId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          FavoriteRow,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (FavoriteRow, BaseReferences<_$AppDatabase, $FavoritesTable, FavoriteRow>),
          FavoriteRow,
          PrefetchHooks Function()
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> profileId = const Value.absent(),
            Value<int> documentId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => FavoritesCompanion(profileId: profileId, documentId: documentId, createdAt: createdAt, rowid: rowid),
          createCompanionCallback:
              ({
                required int profileId,
                required int documentId,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                profileId: profileId,
                documentId: documentId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, FavoriteRow>(table),
                  BaseReferences<_$AppDatabase, $FavoritesTable, FavoriteRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      FavoriteRow,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (FavoriteRow, BaseReferences<_$AppDatabase, $FavoritesTable, FavoriteRow>),
      FavoriteRow,
      PrefetchHooks Function()
    >;
typedef $$RecentDocumentsTableCreateCompanionBuilder = RecentDocumentsCompanion Function({
  required int profileId,
  required int documentId,
  required DateTime openedAt,
  Value<int> rowid,
});
typedef $$RecentDocumentsTableUpdateCompanionBuilder = RecentDocumentsCompanion Function({
  Value<int> profileId,
  Value<int> documentId,
  Value<DateTime> openedAt,
  Value<int> rowid,
});

class $$RecentDocumentsTableFilterComposer extends Composer<_$AppDatabase, $RecentDocumentsTable> {
  $$RecentDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => ColumnFilters(column));
}

class $$RecentDocumentsTableOrderingComposer extends Composer<_$AppDatabase, $RecentDocumentsTable> {
  $$RecentDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => ColumnOrderings(column));
}

class $$RecentDocumentsTableAnnotationComposer extends Composer<_$AppDatabase, $RecentDocumentsTable> {
  $$RecentDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get documentId => $composableBuilder(column: $table.documentId, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt => $composableBuilder(column: $table.openedAt, builder: (column) => column);
}

class $$RecentDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentDocumentsTable,
          RecentDocumentRow,
          $$RecentDocumentsTableFilterComposer,
          $$RecentDocumentsTableOrderingComposer,
          $$RecentDocumentsTableAnnotationComposer,
          $$RecentDocumentsTableCreateCompanionBuilder,
          $$RecentDocumentsTableUpdateCompanionBuilder,
          (RecentDocumentRow, BaseReferences<_$AppDatabase, $RecentDocumentsTable, RecentDocumentRow>),
          RecentDocumentRow,
          PrefetchHooks Function()
        > {
  $$RecentDocumentsTableTableManager(_$AppDatabase db, $RecentDocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RecentDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RecentDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RecentDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentDocumentsCompanion(
                profileId: profileId,
                documentId: documentId,
                openedAt: openedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required int documentId,
                required DateTime openedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentDocumentsCompanion.insert(
                profileId: profileId,
                documentId: documentId,
                openedAt: openedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentDocumentsTable, RecentDocumentRow>(table),
                  BaseReferences<_$AppDatabase, $RecentDocumentsTable, RecentDocumentRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentDocumentsTable,
      RecentDocumentRow,
      $$RecentDocumentsTableFilterComposer,
      $$RecentDocumentsTableOrderingComposer,
      $$RecentDocumentsTableAnnotationComposer,
      $$RecentDocumentsTableCreateCompanionBuilder,
      $$RecentDocumentsTableUpdateCompanionBuilder,
      (RecentDocumentRow, BaseReferences<_$AppDatabase, $RecentDocumentsTable, RecentDocumentRow>),
      RecentDocumentRow,
      PrefetchHooks Function()
    >;
typedef $$OfflineFilesTableCreateCompanionBuilder = OfflineFilesCompanion Function({
  required int profileId,
  required int documentId,
  required String filePath,
  required int sizeBytes,
  required DateTime downloadedAt,
  required DateTime lastAccessedAt,
  Value<bool> pinned,
  Value<DateTime?> sourceModified,
  Value<int> rowid,
});
typedef $$OfflineFilesTableUpdateCompanionBuilder = OfflineFilesCompanion Function({
  Value<int> profileId,
  Value<int> documentId,
  Value<String> filePath,
  Value<int> sizeBytes,
  Value<DateTime> downloadedAt,
  Value<DateTime> lastAccessedAt,
  Value<bool> pinned,
  Value<DateTime?> sourceModified,
  Value<int> rowid,
});

class $$OfflineFilesTableFilterComposer extends Composer<_$AppDatabase, $OfflineFilesTable> {
  $$OfflineFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get downloadedAt =>
      $composableBuilder(column: $table.downloadedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAccessedAt =>
      $composableBuilder(column: $table.lastAccessedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get sourceModified =>
      $composableBuilder(column: $table.sourceModified, builder: (column) => ColumnFilters(column));
}

class $$OfflineFilesTableOrderingComposer extends Composer<_$AppDatabase, $OfflineFilesTable> {
  $$OfflineFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get downloadedAt =>
      $composableBuilder(column: $table.downloadedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAccessedAt =>
      $composableBuilder(column: $table.lastAccessedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get sourceModified =>
      $composableBuilder(column: $table.sourceModified, builder: (column) => ColumnOrderings(column));
}

class $$OfflineFilesTableAnnotationComposer extends Composer<_$AppDatabase, $OfflineFilesTable> {
  $$OfflineFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get documentId => $composableBuilder(column: $table.documentId, builder: (column) => column);

  GeneratedColumn<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes => $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt =>
      $composableBuilder(column: $table.downloadedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAccessedAt =>
      $composableBuilder(column: $table.lastAccessedAt, builder: (column) => column);

  GeneratedColumn<bool> get pinned => $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<DateTime> get sourceModified =>
      $composableBuilder(column: $table.sourceModified, builder: (column) => column);
}

class $$OfflineFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineFilesTable,
          OfflineFileRow,
          $$OfflineFilesTableFilterComposer,
          $$OfflineFilesTableOrderingComposer,
          $$OfflineFilesTableAnnotationComposer,
          $$OfflineFilesTableCreateCompanionBuilder,
          $$OfflineFilesTableUpdateCompanionBuilder,
          (OfflineFileRow, BaseReferences<_$AppDatabase, $OfflineFilesTable, OfflineFileRow>),
          OfflineFileRow,
          PrefetchHooks Function()
        > {
  $$OfflineFilesTableTableManager(_$AppDatabase db, $OfflineFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OfflineFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OfflineFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OfflineFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
                Value<DateTime> lastAccessedAt = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<DateTime?> sourceModified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineFilesCompanion(
                profileId: profileId,
                documentId: documentId,
                filePath: filePath,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                lastAccessedAt: lastAccessedAt,
                pinned: pinned,
                sourceModified: sourceModified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required int documentId,
                required String filePath,
                required int sizeBytes,
                required DateTime downloadedAt,
                required DateTime lastAccessedAt,
                Value<bool> pinned = const Value.absent(),
                Value<DateTime?> sourceModified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineFilesCompanion.insert(
                profileId: profileId,
                documentId: documentId,
                filePath: filePath,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                lastAccessedAt: lastAccessedAt,
                pinned: pinned,
                sourceModified: sourceModified,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineFilesTable, OfflineFileRow>(table),
                  BaseReferences<_$AppDatabase, $OfflineFilesTable, OfflineFileRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineFilesTable,
      OfflineFileRow,
      $$OfflineFilesTableFilterComposer,
      $$OfflineFilesTableOrderingComposer,
      $$OfflineFilesTableAnnotationComposer,
      $$OfflineFilesTableCreateCompanionBuilder,
      $$OfflineFilesTableUpdateCompanionBuilder,
      (OfflineFileRow, BaseReferences<_$AppDatabase, $OfflineFilesTable, OfflineFileRow>),
      OfflineFileRow,
      PrefetchHooks Function()
    >;
typedef $$PendingChangesTableCreateCompanionBuilder = PendingChangesCompanion Function({
  Value<int> id,
  required int profileId,
  required int documentId,
  required String type,
  Value<String> changes,
  Value<String> base,
  Value<DateTime?> baseModified,
  Value<String> state,
  Value<String?> serverValues,
  Value<int> attempts,
  Value<String?> lastError,
  Value<DateTime> createdAt,
});
typedef $$PendingChangesTableUpdateCompanionBuilder = PendingChangesCompanion Function({
  Value<int> id,
  Value<int> profileId,
  Value<int> documentId,
  Value<String> type,
  Value<String> changes,
  Value<String> base,
  Value<DateTime?> baseModified,
  Value<String> state,
  Value<String?> serverValues,
  Value<int> attempts,
  Value<String?> lastError,
  Value<DateTime> createdAt,
});

class $$PendingChangesTableFilterComposer extends Composer<_$AppDatabase, $PendingChangesTable> {
  $$PendingChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get changes =>
      $composableBuilder(column: $table.changes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get base => $composableBuilder(column: $table.base, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get baseModified =>
      $composableBuilder(column: $table.baseModified, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverValues =>
      $composableBuilder(column: $table.serverValues, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$PendingChangesTableOrderingComposer extends Composer<_$AppDatabase, $PendingChangesTable> {
  $$PendingChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get changes =>
      $composableBuilder(column: $table.changes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get baseModified =>
      $composableBuilder(column: $table.baseModified, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverValues =>
      $composableBuilder(column: $table.serverValues, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PendingChangesTableAnnotationComposer extends Composer<_$AppDatabase, $PendingChangesTable> {
  $$PendingChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get documentId => $composableBuilder(column: $table.documentId, builder: (column) => column);

  GeneratedColumn<String> get type => $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get changes => $composableBuilder(column: $table.changes, builder: (column) => column);

  GeneratedColumn<String> get base => $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<DateTime> get baseModified =>
      $composableBuilder(column: $table.baseModified, builder: (column) => column);

  GeneratedColumn<String> get state => $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get serverValues =>
      $composableBuilder(column: $table.serverValues, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError => $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingChangesTable,
          PendingChangeRow,
          $$PendingChangesTableFilterComposer,
          $$PendingChangesTableOrderingComposer,
          $$PendingChangesTableAnnotationComposer,
          $$PendingChangesTableCreateCompanionBuilder,
          $$PendingChangesTableUpdateCompanionBuilder,
          (PendingChangeRow, BaseReferences<_$AppDatabase, $PendingChangesTable, PendingChangeRow>),
          PendingChangeRow,
          PrefetchHooks Function()
        > {
  $$PendingChangesTableTableManager(_$AppDatabase db, $PendingChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PendingChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PendingChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PendingChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> changes = const Value.absent(),
                Value<String> base = const Value.absent(),
                Value<DateTime?> baseModified = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> serverValues = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PendingChangesCompanion(
                id: id,
                profileId: profileId,
                documentId: documentId,
                type: type,
                changes: changes,
                base: base,
                baseModified: baseModified,
                state: state,
                serverValues: serverValues,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required int documentId,
                required String type,
                Value<String> changes = const Value.absent(),
                Value<String> base = const Value.absent(),
                Value<DateTime?> baseModified = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> serverValues = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PendingChangesCompanion.insert(
                id: id,
                profileId: profileId,
                documentId: documentId,
                type: type,
                changes: changes,
                base: base,
                baseModified: baseModified,
                state: state,
                serverValues: serverValues,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingChangesTable, PendingChangeRow>(table),
                  BaseReferences<_$AppDatabase, $PendingChangesTable, PendingChangeRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingChangesTable,
      PendingChangeRow,
      $$PendingChangesTableFilterComposer,
      $$PendingChangesTableOrderingComposer,
      $$PendingChangesTableAnnotationComposer,
      $$PendingChangesTableCreateCompanionBuilder,
      $$PendingChangesTableUpdateCompanionBuilder,
      (PendingChangeRow, BaseReferences<_$AppDatabase, $PendingChangesTable, PendingChangeRow>),
      PendingChangeRow,
      PrefetchHooks Function()
    >;
typedef $$UploadJobsTableCreateCompanionBuilder = UploadJobsCompanion Function({
  Value<int> id,
  required int profileId,
  required String filePath,
  required String fileName,
  Value<String?> mimeType,
  Value<int?> sizeBytes,
  Value<String> metadata,
  Value<String> state,
  Value<double> progress,
  Value<String?> taskId,
  Value<int?> documentId,
  Value<String?> error,
  Value<int> attempts,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$UploadJobsTableUpdateCompanionBuilder = UploadJobsCompanion Function({
  Value<int> id,
  Value<int> profileId,
  Value<String> filePath,
  Value<String> fileName,
  Value<String?> mimeType,
  Value<int?> sizeBytes,
  Value<String> metadata,
  Value<String> state,
  Value<double> progress,
  Value<String?> taskId,
  Value<int?> documentId,
  Value<String?> error,
  Value<int> attempts,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$UploadJobsTableFilterComposer extends Composer<_$AppDatabase, $UploadJobsTable> {
  $$UploadJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metadata =>
      $composableBuilder(column: $table.metadata, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UploadJobsTableOrderingComposer extends Composer<_$AppDatabase, $UploadJobsTable> {
  $$UploadJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metadata =>
      $composableBuilder(column: $table.metadata, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UploadJobsTableAnnotationComposer extends Composer<_$AppDatabase, $UploadJobsTable> {
  $$UploadJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get fileName => $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get mimeType => $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes => $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get metadata => $composableBuilder(column: $table.metadata, builder: (column) => column);

  GeneratedColumn<String> get state => $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get documentId => $composableBuilder(column: $table.documentId, builder: (column) => column);

  GeneratedColumn<String> get error => $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UploadJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UploadJobsTable,
          UploadJobRow,
          $$UploadJobsTableFilterComposer,
          $$UploadJobsTableOrderingComposer,
          $$UploadJobsTableAnnotationComposer,
          $$UploadJobsTableCreateCompanionBuilder,
          $$UploadJobsTableUpdateCompanionBuilder,
          (UploadJobRow, BaseReferences<_$AppDatabase, $UploadJobsTable, UploadJobRow>),
          UploadJobRow,
          PrefetchHooks Function()
        > {
  $$UploadJobsTableTableManager(_$AppDatabase db, $UploadJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$UploadJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$UploadJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$UploadJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<String> metadata = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int?> documentId = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UploadJobsCompanion(
                id: id,
                profileId: profileId,
                filePath: filePath,
                fileName: fileName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                metadata: metadata,
                state: state,
                progress: progress,
                taskId: taskId,
                documentId: documentId,
                error: error,
                attempts: attempts,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required String filePath,
                required String fileName,
                Value<String?> mimeType = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<String> metadata = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int?> documentId = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UploadJobsCompanion.insert(
                id: id,
                profileId: profileId,
                filePath: filePath,
                fileName: fileName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                metadata: metadata,
                state: state,
                progress: progress,
                taskId: taskId,
                documentId: documentId,
                error: error,
                attempts: attempts,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UploadJobsTable, UploadJobRow>(table),
                  BaseReferences<_$AppDatabase, $UploadJobsTable, UploadJobRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UploadJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UploadJobsTable,
      UploadJobRow,
      $$UploadJobsTableFilterComposer,
      $$UploadJobsTableOrderingComposer,
      $$UploadJobsTableAnnotationComposer,
      $$UploadJobsTableCreateCompanionBuilder,
      $$UploadJobsTableUpdateCompanionBuilder,
      (UploadJobRow, BaseReferences<_$AppDatabase, $UploadJobsTable, UploadJobRow>),
      UploadJobRow,
      PrefetchHooks Function()
    >;
typedef $$SearchHistoryTableCreateCompanionBuilder = SearchHistoryCompanion Function({
  required int profileId,
  required String query,
  required DateTime usedAt,
  Value<int> rowid,
});
typedef $$SearchHistoryTableUpdateCompanionBuilder = SearchHistoryCompanion Function({
  Value<int> profileId,
  Value<String> query,
  Value<DateTime> usedAt,
  Value<int> rowid,
});

class $$SearchHistoryTableFilterComposer extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => ColumnFilters(column));
}

class $$SearchHistoryTableOrderingComposer extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => ColumnOrderings(column));
}

class $$SearchHistoryTableAnnotationComposer extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get query => $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<DateTime> get usedAt => $composableBuilder(column: $table.usedAt, builder: (column) => column);
}

class $$SearchHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchHistoryTable,
          SearchHistoryRow,
          $$SearchHistoryTableFilterComposer,
          $$SearchHistoryTableOrderingComposer,
          $$SearchHistoryTableAnnotationComposer,
          $$SearchHistoryTableCreateCompanionBuilder,
          $$SearchHistoryTableUpdateCompanionBuilder,
          (SearchHistoryRow, BaseReferences<_$AppDatabase, $SearchHistoryTable, SearchHistoryRow>),
          SearchHistoryRow,
          PrefetchHooks Function()
        > {
  $$SearchHistoryTableTableManager(_$AppDatabase db, $SearchHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SearchHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SearchHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SearchHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> profileId = const Value.absent(),
            Value<String> query = const Value.absent(),
            Value<DateTime> usedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SearchHistoryCompanion(profileId: profileId, query: query, usedAt: usedAt, rowid: rowid),
          createCompanionCallback: ({
            required int profileId,
            required String query,
            required DateTime usedAt,
            Value<int> rowid = const Value.absent(),
          }) => SearchHistoryCompanion.insert(profileId: profileId, query: query, usedAt: usedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchHistoryTable, SearchHistoryRow>(table),
                  BaseReferences<_$AppDatabase, $SearchHistoryTable, SearchHistoryRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchHistoryTable,
      SearchHistoryRow,
      $$SearchHistoryTableFilterComposer,
      $$SearchHistoryTableOrderingComposer,
      $$SearchHistoryTableAnnotationComposer,
      $$SearchHistoryTableCreateCompanionBuilder,
      $$SearchHistoryTableUpdateCompanionBuilder,
      (SearchHistoryRow, BaseReferences<_$AppDatabase, $SearchHistoryTable, SearchHistoryRow>),
      SearchHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$SavedSearchesTableCreateCompanionBuilder = SavedSearchesCompanion Function({
  Value<int> id,
  required int profileId,
  required String name,
  required String filter,
  Value<DateTime> createdAt,
});
typedef $$SavedSearchesTableUpdateCompanionBuilder = SavedSearchesCompanion Function({
  Value<int> id,
  Value<int> profileId,
  Value<String> name,
  Value<String> filter,
  Value<DateTime> createdAt,
});

class $$SavedSearchesTableFilterComposer extends Composer<_$AppDatabase, $SavedSearchesTable> {
  $$SavedSearchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filter =>
      $composableBuilder(column: $table.filter, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SavedSearchesTableOrderingComposer extends Composer<_$AppDatabase, $SavedSearchesTable> {
  $$SavedSearchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filter =>
      $composableBuilder(column: $table.filter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedSearchesTableAnnotationComposer extends Composer<_$AppDatabase, $SavedSearchesTable> {
  $$SavedSearchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get filter => $composableBuilder(column: $table.filter, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedSearchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedSearchesTable,
          SavedSearchRow,
          $$SavedSearchesTableFilterComposer,
          $$SavedSearchesTableOrderingComposer,
          $$SavedSearchesTableAnnotationComposer,
          $$SavedSearchesTableCreateCompanionBuilder,
          $$SavedSearchesTableUpdateCompanionBuilder,
          (SavedSearchRow, BaseReferences<_$AppDatabase, $SavedSearchesTable, SavedSearchRow>),
          SavedSearchRow,
          PrefetchHooks Function()
        > {
  $$SavedSearchesTableTableManager(_$AppDatabase db, $SavedSearchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SavedSearchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SavedSearchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SavedSearchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> profileId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> filter = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) => SavedSearchesCompanion(id: id, profileId: profileId, name: name, filter: filter, createdAt: createdAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required String name,
                required String filter,
                Value<DateTime> createdAt = const Value.absent(),
              }) => SavedSearchesCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                filter: filter,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedSearchesTable, SavedSearchRow>(table),
                  BaseReferences<_$AppDatabase, $SavedSearchesTable, SavedSearchRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedSearchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedSearchesTable,
      SavedSearchRow,
      $$SavedSearchesTableFilterComposer,
      $$SavedSearchesTableOrderingComposer,
      $$SavedSearchesTableAnnotationComposer,
      $$SavedSearchesTableCreateCompanionBuilder,
      $$SavedSearchesTableUpdateCompanionBuilder,
      (SavedSearchRow, BaseReferences<_$AppDatabase, $SavedSearchesTable, SavedSearchRow>),
      SavedSearchRow,
      PrefetchHooks Function()
    >;
typedef $$NotifiedDocumentsTableCreateCompanionBuilder = NotifiedDocumentsCompanion Function({
  required int profileId,
  required int documentId,
  required DateTime notifiedAt,
  Value<int> rowid,
});
typedef $$NotifiedDocumentsTableUpdateCompanionBuilder = NotifiedDocumentsCompanion Function({
  Value<int> profileId,
  Value<int> documentId,
  Value<DateTime> notifiedAt,
  Value<int> rowid,
});

class $$NotifiedDocumentsTableFilterComposer extends Composer<_$AppDatabase, $NotifiedDocumentsTable> {
  $$NotifiedDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get notifiedAt =>
      $composableBuilder(column: $table.notifiedAt, builder: (column) => ColumnFilters(column));
}

class $$NotifiedDocumentsTableOrderingComposer extends Composer<_$AppDatabase, $NotifiedDocumentsTable> {
  $$NotifiedDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get notifiedAt =>
      $composableBuilder(column: $table.notifiedAt, builder: (column) => ColumnOrderings(column));
}

class $$NotifiedDocumentsTableAnnotationComposer extends Composer<_$AppDatabase, $NotifiedDocumentsTable> {
  $$NotifiedDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get documentId => $composableBuilder(column: $table.documentId, builder: (column) => column);

  GeneratedColumn<DateTime> get notifiedAt =>
      $composableBuilder(column: $table.notifiedAt, builder: (column) => column);
}

class $$NotifiedDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotifiedDocumentsTable,
          NotifiedDocumentRow,
          $$NotifiedDocumentsTableFilterComposer,
          $$NotifiedDocumentsTableOrderingComposer,
          $$NotifiedDocumentsTableAnnotationComposer,
          $$NotifiedDocumentsTableCreateCompanionBuilder,
          $$NotifiedDocumentsTableUpdateCompanionBuilder,
          (NotifiedDocumentRow, BaseReferences<_$AppDatabase, $NotifiedDocumentsTable, NotifiedDocumentRow>),
          NotifiedDocumentRow,
          PrefetchHooks Function()
        > {
  $$NotifiedDocumentsTableTableManager(_$AppDatabase db, $NotifiedDocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$NotifiedDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$NotifiedDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$NotifiedDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<DateTime> notifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotifiedDocumentsCompanion(
                profileId: profileId,
                documentId: documentId,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required int documentId,
                required DateTime notifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotifiedDocumentsCompanion.insert(
                profileId: profileId,
                documentId: documentId,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotifiedDocumentsTable, NotifiedDocumentRow>(table),
                  BaseReferences<_$AppDatabase, $NotifiedDocumentsTable, NotifiedDocumentRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotifiedDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotifiedDocumentsTable,
      NotifiedDocumentRow,
      $$NotifiedDocumentsTableFilterComposer,
      $$NotifiedDocumentsTableOrderingComposer,
      $$NotifiedDocumentsTableAnnotationComposer,
      $$NotifiedDocumentsTableCreateCompanionBuilder,
      $$NotifiedDocumentsTableUpdateCompanionBuilder,
      (NotifiedDocumentRow, BaseReferences<_$AppDatabase, $NotifiedDocumentsTable, NotifiedDocumentRow>),
      NotifiedDocumentRow,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required int profileId,
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<int> profileId,
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SyncStateTableOrderingComposer extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SyncStateTableAnnotationComposer extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateRow,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (SyncStateRow, BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> profileId = const Value.absent(),
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion(profileId: profileId, key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required int profileId,
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion.insert(profileId: profileId, key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTable, SyncStateRow>(table),
                  BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateRow,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (SyncStateRow, BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$ContactsTableCreateCompanionBuilder = ContactsCompanion Function({
  Value<int> id,
  Value<String> company,
  Value<String> salutation,
  Value<String> title,
  Value<String> firstName,
  Value<String> lastName,
  Value<String> department,
  Value<String> street,
  Value<String> addressExtra,
  Value<String> postalCode,
  Value<String> city,
  Value<String> state,
  Value<String> country,
  Value<String> extra,
  Value<String> phone,
  Value<String> email,
  Value<bool> favorite,
  Value<bool> isOwn,
  Value<DateTime> updatedAt,
});
typedef $$ContactsTableUpdateCompanionBuilder = ContactsCompanion Function({
  Value<int> id,
  Value<String> company,
  Value<String> salutation,
  Value<String> title,
  Value<String> firstName,
  Value<String> lastName,
  Value<String> department,
  Value<String> street,
  Value<String> addressExtra,
  Value<String> postalCode,
  Value<String> city,
  Value<String> state,
  Value<String> country,
  Value<String> extra,
  Value<String> phone,
  Value<String> email,
  Value<bool> favorite,
  Value<bool> isOwn,
  Value<DateTime> updatedAt,
});

class $$ContactsTableFilterComposer extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get company =>
      $composableBuilder(column: $table.company, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get salutation =>
      $composableBuilder(column: $table.salutation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get department =>
      $composableBuilder(column: $table.department, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get street =>
      $composableBuilder(column: $table.street, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressExtra =>
      $composableBuilder(column: $table.addressExtra, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get postalCode =>
      $composableBuilder(column: $table.postalCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get extra =>
      $composableBuilder(column: $table.extra, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isOwn => $composableBuilder(column: $table.isOwn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ContactsTableOrderingComposer extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get company =>
      $composableBuilder(column: $table.company, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get salutation =>
      $composableBuilder(column: $table.salutation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get department =>
      $composableBuilder(column: $table.department, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get street =>
      $composableBuilder(column: $table.street, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressExtra =>
      $composableBuilder(column: $table.addressExtra, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get postalCode =>
      $composableBuilder(column: $table.postalCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get extra =>
      $composableBuilder(column: $table.extra, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isOwn =>
      $composableBuilder(column: $table.isOwn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ContactsTableAnnotationComposer extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get company => $composableBuilder(column: $table.company, builder: (column) => column);

  GeneratedColumn<String> get salutation => $composableBuilder(column: $table.salutation, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get firstName => $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName => $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get department => $composableBuilder(column: $table.department, builder: (column) => column);

  GeneratedColumn<String> get street => $composableBuilder(column: $table.street, builder: (column) => column);

  GeneratedColumn<String> get addressExtra =>
      $composableBuilder(column: $table.addressExtra, builder: (column) => column);

  GeneratedColumn<String> get postalCode => $composableBuilder(column: $table.postalCode, builder: (column) => column);

  GeneratedColumn<String> get city => $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get state => $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get extra => $composableBuilder(column: $table.extra, builder: (column) => column);

  GeneratedColumn<String> get phone => $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email => $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<bool> get favorite => $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<bool> get isOwn => $composableBuilder(column: $table.isOwn, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ContactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContactsTable,
          ContactRow,
          $$ContactsTableFilterComposer,
          $$ContactsTableOrderingComposer,
          $$ContactsTableAnnotationComposer,
          $$ContactsTableCreateCompanionBuilder,
          $$ContactsTableUpdateCompanionBuilder,
          (ContactRow, BaseReferences<_$AppDatabase, $ContactsTable, ContactRow>),
          ContactRow,
          PrefetchHooks Function()
        > {
  $$ContactsTableTableManager(_$AppDatabase db, $ContactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> company = const Value.absent(),
                Value<String> salutation = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String> department = const Value.absent(),
                Value<String> street = const Value.absent(),
                Value<String> addressExtra = const Value.absent(),
                Value<String> postalCode = const Value.absent(),
                Value<String> city = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> extra = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<bool> isOwn = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ContactsCompanion(
                id: id,
                company: company,
                salutation: salutation,
                title: title,
                firstName: firstName,
                lastName: lastName,
                department: department,
                street: street,
                addressExtra: addressExtra,
                postalCode: postalCode,
                city: city,
                state: state,
                country: country,
                extra: extra,
                phone: phone,
                email: email,
                favorite: favorite,
                isOwn: isOwn,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> company = const Value.absent(),
                Value<String> salutation = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String> department = const Value.absent(),
                Value<String> street = const Value.absent(),
                Value<String> addressExtra = const Value.absent(),
                Value<String> postalCode = const Value.absent(),
                Value<String> city = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> extra = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<bool> isOwn = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ContactsCompanion.insert(
                id: id,
                company: company,
                salutation: salutation,
                title: title,
                firstName: firstName,
                lastName: lastName,
                department: department,
                street: street,
                addressExtra: addressExtra,
                postalCode: postalCode,
                city: city,
                state: state,
                country: country,
                extra: extra,
                phone: phone,
                email: email,
                favorite: favorite,
                isOwn: isOwn,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactsTable, ContactRow>(table),
                  BaseReferences<_$AppDatabase, $ContactsTable, ContactRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContactsTable,
      ContactRow,
      $$ContactsTableFilterComposer,
      $$ContactsTableOrderingComposer,
      $$ContactsTableAnnotationComposer,
      $$ContactsTableCreateCompanionBuilder,
      $$ContactsTableUpdateCompanionBuilder,
      (ContactRow, BaseReferences<_$AppDatabase, $ContactsTable, ContactRow>),
      ContactRow,
      PrefetchHooks Function()
    >;
typedef $$LettersTableCreateCompanionBuilder = LettersCompanion Function({
  Value<int> id,
  Value<String> subject,
  Value<String> recipient,
  required String data,
  Value<int?> profileId,
  Value<int?> uploadJobId,
  Value<DateTime?> filedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$LettersTableUpdateCompanionBuilder = LettersCompanion Function({
  Value<int> id,
  Value<String> subject,
  Value<String> recipient,
  Value<String> data,
  Value<int?> profileId,
  Value<int?> uploadJobId,
  Value<DateTime?> filedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$LettersTableFilterComposer extends Composer<_$AppDatabase, $LettersTable> {
  $$LettersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recipient =>
      $composableBuilder(column: $table.recipient, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get data => $composableBuilder(column: $table.data, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get uploadJobId =>
      $composableBuilder(column: $table.uploadJobId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get filedAt =>
      $composableBuilder(column: $table.filedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LettersTableOrderingComposer extends Composer<_$AppDatabase, $LettersTable> {
  $$LettersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recipient =>
      $composableBuilder(column: $table.recipient, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get uploadJobId =>
      $composableBuilder(column: $table.uploadJobId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get filedAt =>
      $composableBuilder(column: $table.filedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LettersTableAnnotationComposer extends Composer<_$AppDatabase, $LettersTable> {
  $$LettersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subject => $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get recipient => $composableBuilder(column: $table.recipient, builder: (column) => column);

  GeneratedColumn<String> get data => $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<int> get profileId => $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get uploadJobId => $composableBuilder(column: $table.uploadJobId, builder: (column) => column);

  GeneratedColumn<DateTime> get filedAt => $composableBuilder(column: $table.filedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LettersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LettersTable,
          LetterRow,
          $$LettersTableFilterComposer,
          $$LettersTableOrderingComposer,
          $$LettersTableAnnotationComposer,
          $$LettersTableCreateCompanionBuilder,
          $$LettersTableUpdateCompanionBuilder,
          (LetterRow, BaseReferences<_$AppDatabase, $LettersTable, LetterRow>),
          LetterRow,
          PrefetchHooks Function()
        > {
  $$LettersTableTableManager(_$AppDatabase db, $LettersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LettersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LettersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LettersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> recipient = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int?> profileId = const Value.absent(),
                Value<int?> uploadJobId = const Value.absent(),
                Value<DateTime?> filedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LettersCompanion(
                id: id,
                subject: subject,
                recipient: recipient,
                data: data,
                profileId: profileId,
                uploadJobId: uploadJobId,
                filedAt: filedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> recipient = const Value.absent(),
                required String data,
                Value<int?> profileId = const Value.absent(),
                Value<int?> uploadJobId = const Value.absent(),
                Value<DateTime?> filedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LettersCompanion.insert(
                id: id,
                subject: subject,
                recipient: recipient,
                data: data,
                profileId: profileId,
                uploadJobId: uploadJobId,
                filedAt: filedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LettersTable, LetterRow>(table),
                  BaseReferences<_$AppDatabase, $LettersTable, LetterRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LettersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LettersTable,
      LetterRow,
      $$LettersTableFilterComposer,
      $$LettersTableOrderingComposer,
      $$LettersTableAnnotationComposer,
      $$LettersTableCreateCompanionBuilder,
      $$LettersTableUpdateCompanionBuilder,
      (LetterRow, BaseReferences<_$AppDatabase, $LettersTable, LetterRow>),
      LetterRow,
      PrefetchHooks Function()
    >;
typedef $$LetterTemplatesTableCreateCompanionBuilder = LetterTemplatesCompanion Function({
  Value<int> id,
  required String name,
  Value<String> subject,
  Value<String> body,
  Value<String> enclosures,
  Value<DateTime> updatedAt,
});
typedef $$LetterTemplatesTableUpdateCompanionBuilder = LetterTemplatesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> subject,
  Value<String> body,
  Value<String> enclosures,
  Value<DateTime> updatedAt,
});

class $$LetterTemplatesTableFilterComposer extends Composer<_$AppDatabase, $LetterTemplatesTable> {
  $$LetterTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get enclosures =>
      $composableBuilder(column: $table.enclosures, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LetterTemplatesTableOrderingComposer extends Composer<_$AppDatabase, $LetterTemplatesTable> {
  $$LetterTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get enclosures =>
      $composableBuilder(column: $table.enclosures, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LetterTemplatesTableAnnotationComposer extends Composer<_$AppDatabase, $LetterTemplatesTable> {
  $$LetterTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get subject => $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get enclosures => $composableBuilder(column: $table.enclosures, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LetterTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LetterTemplatesTable,
          LetterTemplateRow,
          $$LetterTemplatesTableFilterComposer,
          $$LetterTemplatesTableOrderingComposer,
          $$LetterTemplatesTableAnnotationComposer,
          $$LetterTemplatesTableCreateCompanionBuilder,
          $$LetterTemplatesTableUpdateCompanionBuilder,
          (LetterTemplateRow, BaseReferences<_$AppDatabase, $LetterTemplatesTable, LetterTemplateRow>),
          LetterTemplateRow,
          PrefetchHooks Function()
        > {
  $$LetterTemplatesTableTableManager(_$AppDatabase db, $LetterTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LetterTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LetterTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LetterTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> enclosures = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LetterTemplatesCompanion(
                id: id,
                name: name,
                subject: subject,
                body: body,
                enclosures: enclosures,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> subject = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> enclosures = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LetterTemplatesCompanion.insert(
                id: id,
                name: name,
                subject: subject,
                body: body,
                enclosures: enclosures,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LetterTemplatesTable, LetterTemplateRow>(table),
                  BaseReferences<_$AppDatabase, $LetterTemplatesTable, LetterTemplateRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LetterTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LetterTemplatesTable,
      LetterTemplateRow,
      $$LetterTemplatesTableFilterComposer,
      $$LetterTemplatesTableOrderingComposer,
      $$LetterTemplatesTableAnnotationComposer,
      $$LetterTemplatesTableCreateCompanionBuilder,
      $$LetterTemplatesTableUpdateCompanionBuilder,
      (LetterTemplateRow, BaseReferences<_$AppDatabase, $LetterTemplatesTable, LetterTemplateRow>),
      LetterTemplateRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ServerProfilesTableTableManager get serverProfiles => $$ServerProfilesTableTableManager(_db, _db.serverProfiles);
  $$CachedDocumentsTableTableManager get cachedDocuments =>
      $$CachedDocumentsTableTableManager(_db, _db.cachedDocuments);
  $$CachedLabelsTableTableManager get cachedLabels => $$CachedLabelsTableTableManager(_db, _db.cachedLabels);
  $$CachedCustomFieldsTableTableManager get cachedCustomFields =>
      $$CachedCustomFieldsTableTableManager(_db, _db.cachedCustomFields);
  $$FavoritesTableTableManager get favorites => $$FavoritesTableTableManager(_db, _db.favorites);
  $$RecentDocumentsTableTableManager get recentDocuments =>
      $$RecentDocumentsTableTableManager(_db, _db.recentDocuments);
  $$OfflineFilesTableTableManager get offlineFiles => $$OfflineFilesTableTableManager(_db, _db.offlineFiles);
  $$PendingChangesTableTableManager get pendingChanges => $$PendingChangesTableTableManager(_db, _db.pendingChanges);
  $$UploadJobsTableTableManager get uploadJobs => $$UploadJobsTableTableManager(_db, _db.uploadJobs);
  $$SearchHistoryTableTableManager get searchHistory => $$SearchHistoryTableTableManager(_db, _db.searchHistory);
  $$SavedSearchesTableTableManager get savedSearches => $$SavedSearchesTableTableManager(_db, _db.savedSearches);
  $$NotifiedDocumentsTableTableManager get notifiedDocuments =>
      $$NotifiedDocumentsTableTableManager(_db, _db.notifiedDocuments);
  $$SyncStateTableTableManager get syncState => $$SyncStateTableTableManager(_db, _db.syncState);
  $$ContactsTableTableManager get contacts => $$ContactsTableTableManager(_db, _db.contacts);
  $$LettersTableTableManager get letters => $$LettersTableTableManager(_db, _db.letters);
  $$LetterTemplatesTableTableManager get letterTemplates =>
      $$LetterTemplatesTableTableManager(_db, _db.letterTemplates);
}
