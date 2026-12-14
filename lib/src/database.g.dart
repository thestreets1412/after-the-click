// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class Rolls extends Table with TableInfo<Rolls, Roll> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Rolls(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (state IN (\'shooting\', \'full\', \'developing\', \'ready\', \'sealed\', \'opened\'))',
  );
  static const VerificationMeta _submittedUsMeta = const VerificationMeta(
    'submittedUs',
  );
  late final GeneratedColumn<int> submittedUs = GeneratedColumn<int>(
    'submitted_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _readyUsMeta = const VerificationMeta(
    'readyUs',
  );
  late final GeneratedColumn<int> readyUs = GeneratedColumn<int>(
    'ready_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [id, state, submittedUs, readyUs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rolls';
  @override
  VerificationContext validateIntegrity(
    Insertable<Roll> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('submitted_us')) {
      context.handle(
        _submittedUsMeta,
        submittedUs.isAcceptableOrUnknown(
          data['submitted_us']!,
          _submittedUsMeta,
        ),
      );
    }
    if (data.containsKey('ready_us')) {
      context.handle(
        _readyUsMeta,
        readyUs.isAcceptableOrUnknown(data['ready_us']!, _readyUsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Roll map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Roll(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      submittedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}submitted_us'],
      ),
      readyUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ready_us'],
      ),
    );
  }

  @override
  Rolls createAlias(String alias) {
    return Rolls(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK ((state IN (\'shooting\', \'full\') AND submitted_us IS NULL AND ready_us IS NULL) OR (state NOT IN (\'shooting\', \'full\') AND submitted_us IS NOT NULL AND ready_us IS NOT NULL AND ready_us - submitted_us = 172800000000))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Roll extends DataClass implements Insertable<Roll> {
  final String id;
  final String state;
  final int? submittedUs;
  final int? readyUs;
  const Roll({
    required this.id,
    required this.state,
    this.submittedUs,
    this.readyUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || submittedUs != null) {
      map['submitted_us'] = Variable<int>(submittedUs);
    }
    if (!nullToAbsent || readyUs != null) {
      map['ready_us'] = Variable<int>(readyUs);
    }
    return map;
  }

  RollsCompanion toCompanion(bool nullToAbsent) {
    return RollsCompanion(
      id: Value(id),
      state: Value(state),
      submittedUs: submittedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(submittedUs),
      readyUs: readyUs == null && nullToAbsent
          ? const Value.absent()
          : Value(readyUs),
    );
  }

  factory Roll.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Roll(
      id: serializer.fromJson<String>(json['id']),
      state: serializer.fromJson<String>(json['state']),
      submittedUs: serializer.fromJson<int?>(json['submitted_us']),
      readyUs: serializer.fromJson<int?>(json['ready_us']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'state': serializer.toJson<String>(state),
      'submitted_us': serializer.toJson<int?>(submittedUs),
      'ready_us': serializer.toJson<int?>(readyUs),
    };
  }

  Roll copyWith({
    String? id,
    String? state,
    Value<int?> submittedUs = const Value.absent(),
    Value<int?> readyUs = const Value.absent(),
  }) => Roll(
    id: id ?? this.id,
    state: state ?? this.state,
    submittedUs: submittedUs.present ? submittedUs.value : this.submittedUs,
    readyUs: readyUs.present ? readyUs.value : this.readyUs,
  );
  Roll copyWithCompanion(RollsCompanion data) {
    return Roll(
      id: data.id.present ? data.id.value : this.id,
      state: data.state.present ? data.state.value : this.state,
      submittedUs: data.submittedUs.present
          ? data.submittedUs.value
          : this.submittedUs,
      readyUs: data.readyUs.present ? data.readyUs.value : this.readyUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Roll(')
          ..write('id: $id, ')
          ..write('state: $state, ')
          ..write('submittedUs: $submittedUs, ')
          ..write('readyUs: $readyUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, state, submittedUs, readyUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Roll &&
          other.id == this.id &&
          other.state == this.state &&
          other.submittedUs == this.submittedUs &&
          other.readyUs == this.readyUs);
}

class RollsCompanion extends UpdateCompanion<Roll> {
  final Value<String> id;
  final Value<String> state;
  final Value<int?> submittedUs;
  final Value<int?> readyUs;
  final Value<int> rowid;
  const RollsCompanion({
    this.id = const Value.absent(),
    this.state = const Value.absent(),
    this.submittedUs = const Value.absent(),
    this.readyUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RollsCompanion.insert({
    required String id,
    required String state,
    this.submittedUs = const Value.absent(),
    this.readyUs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       state = Value(state);
  static Insertable<Roll> custom({
    Expression<String>? id,
    Expression<String>? state,
    Expression<int>? submittedUs,
    Expression<int>? readyUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (state != null) 'state': state,
      if (submittedUs != null) 'submitted_us': submittedUs,
      if (readyUs != null) 'ready_us': readyUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RollsCompanion copyWith({
    Value<String>? id,
    Value<String>? state,
    Value<int?>? submittedUs,
    Value<int?>? readyUs,
    Value<int>? rowid,
  }) {
    return RollsCompanion(
      id: id ?? this.id,
      state: state ?? this.state,
      submittedUs: submittedUs ?? this.submittedUs,
      readyUs: readyUs ?? this.readyUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (submittedUs.present) {
      map['submitted_us'] = Variable<int>(submittedUs.value);
    }
    if (readyUs.present) {
      map['ready_us'] = Variable<int>(readyUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RollsCompanion(')
          ..write('id: $id, ')
          ..write('state: $state, ')
          ..write('submittedUs: $submittedUs, ')
          ..write('readyUs: $readyUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Assets extends Table with TableInfo<Assets, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Assets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (size_bytes > 0)',
  );
  static const VerificationMeta _digestMeta = const VerificationMeta('digest');
  late final GeneratedColumn<String> digest = GeneratedColumn<String>(
    'digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(digest) = 64)',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'source\', \'render\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    relativePath,
    sizeBytes,
    digest,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('digest')) {
      context.handle(
        _digestMeta,
        digest.isAcceptableOrUnknown(data['digest']!, _digestMeta),
      );
    } else if (isInserting) {
      context.missing(_digestMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      digest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}digest'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  Assets createAlias(String alias) {
    return Assets(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Asset extends DataClass implements Insertable<Asset> {
  final String id;
  final String relativePath;
  final int sizeBytes;
  final String digest;
  final String kind;
  const Asset({
    required this.id,
    required this.relativePath,
    required this.sizeBytes,
    required this.digest,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['relative_path'] = Variable<String>(relativePath);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['digest'] = Variable<String>(digest);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      relativePath: Value(relativePath),
      sizeBytes: Value(sizeBytes),
      digest: Value(digest),
      kind: Value(kind),
    );
  }

  factory Asset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<String>(json['id']),
      relativePath: serializer.fromJson<String>(json['relative_path']),
      sizeBytes: serializer.fromJson<int>(json['size_bytes']),
      digest: serializer.fromJson<String>(json['digest']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'relative_path': serializer.toJson<String>(relativePath),
      'size_bytes': serializer.toJson<int>(sizeBytes),
      'digest': serializer.toJson<String>(digest),
      'kind': serializer.toJson<String>(kind),
    };
  }

  Asset copyWith({
    String? id,
    String? relativePath,
    int? sizeBytes,
    String? digest,
    String? kind,
  }) => Asset(
    id: id ?? this.id,
    relativePath: relativePath ?? this.relativePath,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    digest: digest ?? this.digest,
    kind: kind ?? this.kind,
  );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      digest: data.digest.present ? data.digest.value : this.digest,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('relativePath: $relativePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('digest: $digest, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, relativePath, sizeBytes, digest, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.relativePath == this.relativePath &&
          other.sizeBytes == this.sizeBytes &&
          other.digest == this.digest &&
          other.kind == this.kind);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<String> id;
  final Value<String> relativePath;
  final Value<int> sizeBytes;
  final Value<String> digest;
  final Value<String> kind;
  final Value<int> rowid;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.digest = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetsCompanion.insert({
    required String id,
    required String relativePath,
    required int sizeBytes,
    required String digest,
    required String kind,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       relativePath = Value(relativePath),
       sizeBytes = Value(sizeBytes),
       digest = Value(digest),
       kind = Value(kind);
  static Insertable<Asset> custom({
    Expression<String>? id,
    Expression<String>? relativePath,
    Expression<int>? sizeBytes,
    Expression<String>? digest,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (relativePath != null) 'relative_path': relativePath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (digest != null) 'digest': digest,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? relativePath,
    Value<int>? sizeBytes,
    Value<String>? digest,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      relativePath: relativePath ?? this.relativePath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      digest: digest ?? this.digest,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (digest.present) {
      map['digest'] = Variable<String>(digest.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('relativePath: $relativePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('digest: $digest, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Frames extends Table with TableInfo<Frames, Frame> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Frames(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _rollIdMeta = const VerificationMeta('rollId');
  late final GeneratedColumn<String> rollId = GeneratedColumn<String>(
    'roll_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES rolls(id)',
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta(
    'ordinal',
  );
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (ordinal BETWEEN 1 AND 12)',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE REFERENCES assets(id)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, rollId, ordinal, sourceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'frames';
  @override
  VerificationContext validateIntegrity(
    Insertable<Frame> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('roll_id')) {
      context.handle(
        _rollIdMeta,
        rollId.isAcceptableOrUnknown(data['roll_id']!, _rollIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rollIdMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(
        _ordinalMeta,
        ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta),
      );
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {rollId, ordinal},
  ];
  @override
  Frame map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Frame(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      rollId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roll_id'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
    );
  }

  @override
  Frames createAlias(String alias) {
    return Frames(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE (roll_id, ordinal)'];
  @override
  bool get dontWriteConstraints => true;
}

class Frame extends DataClass implements Insertable<Frame> {
  final String id;
  final String rollId;
  final int ordinal;
  final String? sourceId;
  const Frame({
    required this.id,
    required this.rollId,
    required this.ordinal,
    this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['roll_id'] = Variable<String>(rollId);
    map['ordinal'] = Variable<int>(ordinal);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    return map;
  }

  FramesCompanion toCompanion(bool nullToAbsent) {
    return FramesCompanion(
      id: Value(id),
      rollId: Value(rollId),
      ordinal: Value(ordinal),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
    );
  }

  factory Frame.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Frame(
      id: serializer.fromJson<String>(json['id']),
      rollId: serializer.fromJson<String>(json['roll_id']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      sourceId: serializer.fromJson<String?>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'roll_id': serializer.toJson<String>(rollId),
      'ordinal': serializer.toJson<int>(ordinal),
      'source_id': serializer.toJson<String?>(sourceId),
    };
  }

  Frame copyWith({
    String? id,
    String? rollId,
    int? ordinal,
    Value<String?> sourceId = const Value.absent(),
  }) => Frame(
    id: id ?? this.id,
    rollId: rollId ?? this.rollId,
    ordinal: ordinal ?? this.ordinal,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
  );
  Frame copyWithCompanion(FramesCompanion data) {
    return Frame(
      id: data.id.present ? data.id.value : this.id,
      rollId: data.rollId.present ? data.rollId.value : this.rollId,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Frame(')
          ..write('id: $id, ')
          ..write('rollId: $rollId, ')
          ..write('ordinal: $ordinal, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, rollId, ordinal, sourceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Frame &&
          other.id == this.id &&
          other.rollId == this.rollId &&
          other.ordinal == this.ordinal &&
          other.sourceId == this.sourceId);
}

class FramesCompanion extends UpdateCompanion<Frame> {
  final Value<String> id;
  final Value<String> rollId;
  final Value<int> ordinal;
  final Value<String?> sourceId;
  final Value<int> rowid;
  const FramesCompanion({
    this.id = const Value.absent(),
    this.rollId = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FramesCompanion.insert({
    required String id,
    required String rollId,
    required int ordinal,
    this.sourceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       rollId = Value(rollId),
       ordinal = Value(ordinal);
  static Insertable<Frame> custom({
    Expression<String>? id,
    Expression<String>? rollId,
    Expression<int>? ordinal,
    Expression<String>? sourceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rollId != null) 'roll_id': rollId,
      if (ordinal != null) 'ordinal': ordinal,
      if (sourceId != null) 'source_id': sourceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FramesCompanion copyWith({
    Value<String>? id,
    Value<String>? rollId,
    Value<int>? ordinal,
    Value<String?>? sourceId,
    Value<int>? rowid,
  }) {
    return FramesCompanion(
      id: id ?? this.id,
      rollId: rollId ?? this.rollId,
      ordinal: ordinal ?? this.ordinal,
      sourceId: sourceId ?? this.sourceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rollId.present) {
      map['roll_id'] = Variable<String>(rollId.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FramesCompanion(')
          ..write('id: $id, ')
          ..write('rollId: $rollId, ')
          ..write('ordinal: $ordinal, ')
          ..write('sourceId: $sourceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Envelopes extends Table with TableInfo<Envelopes, Envelope> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Envelopes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rollIdMeta = const VerificationMeta('rollId');
  late final GeneratedColumn<String> rollId = GeneratedColumn<String>(
    'roll_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES rolls(id)',
  );
  static const VerificationMeta _claimedUsMeta = const VerificationMeta(
    'claimedUs',
  );
  late final GeneratedColumn<int> claimedUs = GeneratedColumn<int>(
    'claimed_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _openedUsMeta = const VerificationMeta(
    'openedUs',
  );
  late final GeneratedColumn<int> openedUs = GeneratedColumn<int>(
    'opened_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [rollId, claimedUs, openedUs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelopes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Envelope> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('roll_id')) {
      context.handle(
        _rollIdMeta,
        rollId.isAcceptableOrUnknown(data['roll_id']!, _rollIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rollIdMeta);
    }
    if (data.containsKey('claimed_us')) {
      context.handle(
        _claimedUsMeta,
        claimedUs.isAcceptableOrUnknown(data['claimed_us']!, _claimedUsMeta),
      );
    }
    if (data.containsKey('opened_us')) {
      context.handle(
        _openedUsMeta,
        openedUs.isAcceptableOrUnknown(data['opened_us']!, _openedUsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rollId};
  @override
  Envelope map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Envelope(
      rollId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roll_id'],
      )!,
      claimedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claimed_us'],
      ),
      openedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opened_us'],
      ),
    );
  }

  @override
  Envelopes createAlias(String alias) {
    return Envelopes(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK (opened_us IS NULL OR claimed_us IS NOT NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Envelope extends DataClass implements Insertable<Envelope> {
  final String rollId;
  final int? claimedUs;
  final int? openedUs;
  const Envelope({required this.rollId, this.claimedUs, this.openedUs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['roll_id'] = Variable<String>(rollId);
    if (!nullToAbsent || claimedUs != null) {
      map['claimed_us'] = Variable<int>(claimedUs);
    }
    if (!nullToAbsent || openedUs != null) {
      map['opened_us'] = Variable<int>(openedUs);
    }
    return map;
  }

  EnvelopesCompanion toCompanion(bool nullToAbsent) {
    return EnvelopesCompanion(
      rollId: Value(rollId),
      claimedUs: claimedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(claimedUs),
      openedUs: openedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(openedUs),
    );
  }

  factory Envelope.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Envelope(
      rollId: serializer.fromJson<String>(json['roll_id']),
      claimedUs: serializer.fromJson<int?>(json['claimed_us']),
      openedUs: serializer.fromJson<int?>(json['opened_us']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roll_id': serializer.toJson<String>(rollId),
      'claimed_us': serializer.toJson<int?>(claimedUs),
      'opened_us': serializer.toJson<int?>(openedUs),
    };
  }

  Envelope copyWith({
    String? rollId,
    Value<int?> claimedUs = const Value.absent(),
    Value<int?> openedUs = const Value.absent(),
  }) => Envelope(
    rollId: rollId ?? this.rollId,
    claimedUs: claimedUs.present ? claimedUs.value : this.claimedUs,
    openedUs: openedUs.present ? openedUs.value : this.openedUs,
  );
  Envelope copyWithCompanion(EnvelopesCompanion data) {
    return Envelope(
      rollId: data.rollId.present ? data.rollId.value : this.rollId,
      claimedUs: data.claimedUs.present ? data.claimedUs.value : this.claimedUs,
      openedUs: data.openedUs.present ? data.openedUs.value : this.openedUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Envelope(')
          ..write('rollId: $rollId, ')
          ..write('claimedUs: $claimedUs, ')
          ..write('openedUs: $openedUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(rollId, claimedUs, openedUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Envelope &&
          other.rollId == this.rollId &&
          other.claimedUs == this.claimedUs &&
          other.openedUs == this.openedUs);
}

class EnvelopesCompanion extends UpdateCompanion<Envelope> {
  final Value<String> rollId;
  final Value<int?> claimedUs;
  final Value<int?> openedUs;
  final Value<int> rowid;
  const EnvelopesCompanion({
    this.rollId = const Value.absent(),
    this.claimedUs = const Value.absent(),
    this.openedUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnvelopesCompanion.insert({
    required String rollId,
    this.claimedUs = const Value.absent(),
    this.openedUs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : rollId = Value(rollId);
  static Insertable<Envelope> custom({
    Expression<String>? rollId,
    Expression<int>? claimedUs,
    Expression<int>? openedUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rollId != null) 'roll_id': rollId,
      if (claimedUs != null) 'claimed_us': claimedUs,
      if (openedUs != null) 'opened_us': openedUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnvelopesCompanion copyWith({
    Value<String>? rollId,
    Value<int?>? claimedUs,
    Value<int?>? openedUs,
    Value<int>? rowid,
  }) {
    return EnvelopesCompanion(
      rollId: rollId ?? this.rollId,
      claimedUs: claimedUs ?? this.claimedUs,
      openedUs: openedUs ?? this.openedUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rollId.present) {
      map['roll_id'] = Variable<String>(rollId.value);
    }
    if (claimedUs.present) {
      map['claimed_us'] = Variable<int>(claimedUs.value);
    }
    if (openedUs.present) {
      map['opened_us'] = Variable<int>(openedUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopesCompanion(')
          ..write('rollId: $rollId, ')
          ..write('claimedUs: $claimedUs, ')
          ..write('openedUs: $openedUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Negatives extends Table with TableInfo<Negatives, Negative> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Negatives(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rollIdMeta = const VerificationMeta('rollId');
  late final GeneratedColumn<String> rollId = GeneratedColumn<String>(
    'roll_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES envelopes(roll_id)',
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE CHECK (slot > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [rollId, slot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'negatives';
  @override
  VerificationContext validateIntegrity(
    Insertable<Negative> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('roll_id')) {
      context.handle(
        _rollIdMeta,
        rollId.isAcceptableOrUnknown(data['roll_id']!, _rollIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rollIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rollId};
  @override
  Negative map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Negative(
      rollId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roll_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
    );
  }

  @override
  Negatives createAlias(String alias) {
    return Negatives(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Negative extends DataClass implements Insertable<Negative> {
  final String rollId;
  final int slot;
  const Negative({required this.rollId, required this.slot});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['roll_id'] = Variable<String>(rollId);
    map['slot'] = Variable<int>(slot);
    return map;
  }

  NegativesCompanion toCompanion(bool nullToAbsent) {
    return NegativesCompanion(rollId: Value(rollId), slot: Value(slot));
  }

  factory Negative.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Negative(
      rollId: serializer.fromJson<String>(json['roll_id']),
      slot: serializer.fromJson<int>(json['slot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roll_id': serializer.toJson<String>(rollId),
      'slot': serializer.toJson<int>(slot),
    };
  }

  Negative copyWith({String? rollId, int? slot}) =>
      Negative(rollId: rollId ?? this.rollId, slot: slot ?? this.slot);
  Negative copyWithCompanion(NegativesCompanion data) {
    return Negative(
      rollId: data.rollId.present ? data.rollId.value : this.rollId,
      slot: data.slot.present ? data.slot.value : this.slot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Negative(')
          ..write('rollId: $rollId, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(rollId, slot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Negative &&
          other.rollId == this.rollId &&
          other.slot == this.slot);
}

class NegativesCompanion extends UpdateCompanion<Negative> {
  final Value<String> rollId;
  final Value<int> slot;
  final Value<int> rowid;
  const NegativesCompanion({
    this.rollId = const Value.absent(),
    this.slot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NegativesCompanion.insert({
    required String rollId,
    required int slot,
    this.rowid = const Value.absent(),
  }) : rollId = Value(rollId),
       slot = Value(slot);
  static Insertable<Negative> custom({
    Expression<String>? rollId,
    Expression<int>? slot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rollId != null) 'roll_id': rollId,
      if (slot != null) 'slot': slot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NegativesCompanion copyWith({
    Value<String>? rollId,
    Value<int>? slot,
    Value<int>? rowid,
  }) {
    return NegativesCompanion(
      rollId: rollId ?? this.rollId,
      slot: slot ?? this.slot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rollId.present) {
      map['roll_id'] = Variable<String>(rollId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NegativesCompanion(')
          ..write('rollId: $rollId, ')
          ..write('slot: $slot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Albums extends Table with TableInfo<Albums, Album> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Albums(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _capacityMeta = const VerificationMeta(
    'capacity',
  );
  late final GeneratedColumn<int> capacity = GeneratedColumn<int>(
    'capacity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (capacity IS NULL OR capacity > 0)',
  );
  static const VerificationMeta _coverIdMeta = const VerificationMeta(
    'coverId',
  );
  late final GeneratedColumn<String> coverId = GeneratedColumn<String>(
    'cover_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, capacity, coverId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'albums';
  @override
  VerificationContext validateIntegrity(
    Insertable<Album> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('capacity')) {
      context.handle(
        _capacityMeta,
        capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta),
      );
    }
    if (data.containsKey('cover_id')) {
      context.handle(
        _coverIdMeta,
        coverId.isAcceptableOrUnknown(data['cover_id']!, _coverIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Album map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Album(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity'],
      ),
      coverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_id'],
      ),
    );
  }

  @override
  Albums createAlias(String alias) {
    return Albums(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Album extends DataClass implements Insertable<Album> {
  final String id;
  final String title;
  final int? capacity;
  final String? coverId;
  const Album({
    required this.id,
    required this.title,
    this.capacity,
    this.coverId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || capacity != null) {
      map['capacity'] = Variable<int>(capacity);
    }
    if (!nullToAbsent || coverId != null) {
      map['cover_id'] = Variable<String>(coverId);
    }
    return map;
  }

  AlbumsCompanion toCompanion(bool nullToAbsent) {
    return AlbumsCompanion(
      id: Value(id),
      title: Value(title),
      capacity: capacity == null && nullToAbsent
          ? const Value.absent()
          : Value(capacity),
      coverId: coverId == null && nullToAbsent
          ? const Value.absent()
          : Value(coverId),
    );
  }

  factory Album.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Album(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      capacity: serializer.fromJson<int?>(json['capacity']),
      coverId: serializer.fromJson<String?>(json['cover_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'capacity': serializer.toJson<int?>(capacity),
      'cover_id': serializer.toJson<String?>(coverId),
    };
  }

  Album copyWith({
    String? id,
    String? title,
    Value<int?> capacity = const Value.absent(),
    Value<String?> coverId = const Value.absent(),
  }) => Album(
    id: id ?? this.id,
    title: title ?? this.title,
    capacity: capacity.present ? capacity.value : this.capacity,
    coverId: coverId.present ? coverId.value : this.coverId,
  );
  Album copyWithCompanion(AlbumsCompanion data) {
    return Album(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      coverId: data.coverId.present ? data.coverId.value : this.coverId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Album(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('capacity: $capacity, ')
          ..write('coverId: $coverId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, capacity, coverId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Album &&
          other.id == this.id &&
          other.title == this.title &&
          other.capacity == this.capacity &&
          other.coverId == this.coverId);
}

class AlbumsCompanion extends UpdateCompanion<Album> {
  final Value<String> id;
  final Value<String> title;
  final Value<int?> capacity;
  final Value<String?> coverId;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.capacity = const Value.absent(),
    this.coverId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    required String id,
    required String title,
    this.capacity = const Value.absent(),
    this.coverId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<Album> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? capacity,
    Expression<String>? coverId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (capacity != null) 'capacity': capacity,
      if (coverId != null) 'cover_id': coverId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int?>? capacity,
    Value<String?>? coverId,
    Value<int>? rowid,
  }) {
    return AlbumsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      capacity: capacity ?? this.capacity,
      coverId: coverId ?? this.coverId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (coverId.present) {
      map['cover_id'] = Variable<String>(coverId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('capacity: $capacity, ')
          ..write('coverId: $coverId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Operations extends Table with TableInfo<Operations, Operation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Operations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (phase IN (\'pending\', \'done\', \'aborted\'))',
  );
  static const VerificationMeta _manifestMeta = const VerificationMeta(
    'manifest',
  );
  late final GeneratedColumn<String> manifest = GeneratedColumn<String>(
    'manifest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, target, phase, manifest];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Operation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('manifest')) {
      context.handle(
        _manifestMeta,
        manifest.isAcceptableOrUnknown(data['manifest']!, _manifestMeta),
      );
    } else if (isInserting) {
      context.missing(_manifestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Operation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Operation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      manifest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manifest'],
      )!,
    );
  }

  @override
  Operations createAlias(String alias) {
    return Operations(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Operation extends DataClass implements Insertable<Operation> {
  final String id;
  final String kind;
  final String target;
  final String phase;
  final String manifest;
  const Operation({
    required this.id,
    required this.kind,
    required this.target,
    required this.phase,
    required this.manifest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['target'] = Variable<String>(target);
    map['phase'] = Variable<String>(phase);
    map['manifest'] = Variable<String>(manifest);
    return map;
  }

  OperationsCompanion toCompanion(bool nullToAbsent) {
    return OperationsCompanion(
      id: Value(id),
      kind: Value(kind),
      target: Value(target),
      phase: Value(phase),
      manifest: Value(manifest),
    );
  }

  factory Operation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Operation(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      target: serializer.fromJson<String>(json['target']),
      phase: serializer.fromJson<String>(json['phase']),
      manifest: serializer.fromJson<String>(json['manifest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'target': serializer.toJson<String>(target),
      'phase': serializer.toJson<String>(phase),
      'manifest': serializer.toJson<String>(manifest),
    };
  }

  Operation copyWith({
    String? id,
    String? kind,
    String? target,
    String? phase,
    String? manifest,
  }) => Operation(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    target: target ?? this.target,
    phase: phase ?? this.phase,
    manifest: manifest ?? this.manifest,
  );
  Operation copyWithCompanion(OperationsCompanion data) {
    return Operation(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      target: data.target.present ? data.target.value : this.target,
      phase: data.phase.present ? data.phase.value : this.phase,
      manifest: data.manifest.present ? data.manifest.value : this.manifest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Operation(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('target: $target, ')
          ..write('phase: $phase, ')
          ..write('manifest: $manifest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, target, phase, manifest);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Operation &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.target == this.target &&
          other.phase == this.phase &&
          other.manifest == this.manifest);
}

class OperationsCompanion extends UpdateCompanion<Operation> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> target;
  final Value<String> phase;
  final Value<String> manifest;
  final Value<int> rowid;
  const OperationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.target = const Value.absent(),
    this.phase = const Value.absent(),
    this.manifest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OperationsCompanion.insert({
    required String id,
    required String kind,
    required String target,
    required String phase,
    required String manifest,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       target = Value(target),
       phase = Value(phase),
       manifest = Value(manifest);
  static Insertable<Operation> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? target,
    Expression<String>? phase,
    Expression<String>? manifest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (target != null) 'target': target,
      if (phase != null) 'phase': phase,
      if (manifest != null) 'manifest': manifest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OperationsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? target,
    Value<String>? phase,
    Value<String>? manifest,
    Value<int>? rowid,
  }) {
    return OperationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      target: target ?? this.target,
      phase: phase ?? this.phase,
      manifest: manifest ?? this.manifest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (manifest.present) {
      map['manifest'] = Variable<String>(manifest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('target: $target, ')
          ..write('phase: $phase, ')
          ..write('manifest: $manifest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Prints extends Table with TableInfo<Prints, Print> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Prints(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _frameIdMeta = const VerificationMeta(
    'frameId',
  );
  late final GeneratedColumn<String> frameId = GeneratedColumn<String>(
    'frame_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES frames(id)',
  );
  static const VerificationMeta _renderIdMeta = const VerificationMeta(
    'renderId',
  );
  late final GeneratedColumn<String> renderId = GeneratedColumn<String>(
    'render_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES assets(id)',
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES envelopes(roll_id)',
  );
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES albums(id)',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (origin IN (\'initial\', \'copy\'))',
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES operations(id)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    frameId,
    renderId,
    envelopeId,
    albumId,
    note,
    origin,
    opId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prints';
  @override
  VerificationContext validateIntegrity(
    Insertable<Print> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('frame_id')) {
      context.handle(
        _frameIdMeta,
        frameId.isAcceptableOrUnknown(data['frame_id']!, _frameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_frameIdMeta);
    }
    if (data.containsKey('render_id')) {
      context.handle(
        _renderIdMeta,
        renderId.isAcceptableOrUnknown(data['render_id']!, _renderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_renderIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    }
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {opId, frameId},
  ];
  @override
  Print map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Print(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      frameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frame_id'],
      )!,
      renderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}render_id'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      ),
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
    );
  }

  @override
  Prints createAlias(String alias) {
    return Prints(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK ((album_id IS NULL) != (envelope_id IS NULL))',
    'UNIQUE (op_id, frame_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Print extends DataClass implements Insertable<Print> {
  final String id;
  final String frameId;
  final String renderId;
  final String? envelopeId;
  final String? albumId;
  final String note;
  final String origin;
  final String opId;
  const Print({
    required this.id,
    required this.frameId,
    required this.renderId,
    this.envelopeId,
    this.albumId,
    required this.note,
    required this.origin,
    required this.opId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['frame_id'] = Variable<String>(frameId);
    map['render_id'] = Variable<String>(renderId);
    if (!nullToAbsent || envelopeId != null) {
      map['envelope_id'] = Variable<String>(envelopeId);
    }
    if (!nullToAbsent || albumId != null) {
      map['album_id'] = Variable<String>(albumId);
    }
    map['note'] = Variable<String>(note);
    map['origin'] = Variable<String>(origin);
    map['op_id'] = Variable<String>(opId);
    return map;
  }

  PrintsCompanion toCompanion(bool nullToAbsent) {
    return PrintsCompanion(
      id: Value(id),
      frameId: Value(frameId),
      renderId: Value(renderId),
      envelopeId: envelopeId == null && nullToAbsent
          ? const Value.absent()
          : Value(envelopeId),
      albumId: albumId == null && nullToAbsent
          ? const Value.absent()
          : Value(albumId),
      note: Value(note),
      origin: Value(origin),
      opId: Value(opId),
    );
  }

  factory Print.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Print(
      id: serializer.fromJson<String>(json['id']),
      frameId: serializer.fromJson<String>(json['frame_id']),
      renderId: serializer.fromJson<String>(json['render_id']),
      envelopeId: serializer.fromJson<String?>(json['envelope_id']),
      albumId: serializer.fromJson<String?>(json['album_id']),
      note: serializer.fromJson<String>(json['note']),
      origin: serializer.fromJson<String>(json['origin']),
      opId: serializer.fromJson<String>(json['op_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'frame_id': serializer.toJson<String>(frameId),
      'render_id': serializer.toJson<String>(renderId),
      'envelope_id': serializer.toJson<String?>(envelopeId),
      'album_id': serializer.toJson<String?>(albumId),
      'note': serializer.toJson<String>(note),
      'origin': serializer.toJson<String>(origin),
      'op_id': serializer.toJson<String>(opId),
    };
  }

  Print copyWith({
    String? id,
    String? frameId,
    String? renderId,
    Value<String?> envelopeId = const Value.absent(),
    Value<String?> albumId = const Value.absent(),
    String? note,
    String? origin,
    String? opId,
  }) => Print(
    id: id ?? this.id,
    frameId: frameId ?? this.frameId,
    renderId: renderId ?? this.renderId,
    envelopeId: envelopeId.present ? envelopeId.value : this.envelopeId,
    albumId: albumId.present ? albumId.value : this.albumId,
    note: note ?? this.note,
    origin: origin ?? this.origin,
    opId: opId ?? this.opId,
  );
  Print copyWithCompanion(PrintsCompanion data) {
    return Print(
      id: data.id.present ? data.id.value : this.id,
      frameId: data.frameId.present ? data.frameId.value : this.frameId,
      renderId: data.renderId.present ? data.renderId.value : this.renderId,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      note: data.note.present ? data.note.value : this.note,
      origin: data.origin.present ? data.origin.value : this.origin,
      opId: data.opId.present ? data.opId.value : this.opId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Print(')
          ..write('id: $id, ')
          ..write('frameId: $frameId, ')
          ..write('renderId: $renderId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('albumId: $albumId, ')
          ..write('note: $note, ')
          ..write('origin: $origin, ')
          ..write('opId: $opId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    frameId,
    renderId,
    envelopeId,
    albumId,
    note,
    origin,
    opId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Print &&
          other.id == this.id &&
          other.frameId == this.frameId &&
          other.renderId == this.renderId &&
          other.envelopeId == this.envelopeId &&
          other.albumId == this.albumId &&
          other.note == this.note &&
          other.origin == this.origin &&
          other.opId == this.opId);
}

class PrintsCompanion extends UpdateCompanion<Print> {
  final Value<String> id;
  final Value<String> frameId;
  final Value<String> renderId;
  final Value<String?> envelopeId;
  final Value<String?> albumId;
  final Value<String> note;
  final Value<String> origin;
  final Value<String> opId;
  final Value<int> rowid;
  const PrintsCompanion({
    this.id = const Value.absent(),
    this.frameId = const Value.absent(),
    this.renderId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.albumId = const Value.absent(),
    this.note = const Value.absent(),
    this.origin = const Value.absent(),
    this.opId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrintsCompanion.insert({
    required String id,
    required String frameId,
    required String renderId,
    this.envelopeId = const Value.absent(),
    this.albumId = const Value.absent(),
    this.note = const Value.absent(),
    required String origin,
    required String opId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       frameId = Value(frameId),
       renderId = Value(renderId),
       origin = Value(origin),
       opId = Value(opId);
  static Insertable<Print> custom({
    Expression<String>? id,
    Expression<String>? frameId,
    Expression<String>? renderId,
    Expression<String>? envelopeId,
    Expression<String>? albumId,
    Expression<String>? note,
    Expression<String>? origin,
    Expression<String>? opId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (frameId != null) 'frame_id': frameId,
      if (renderId != null) 'render_id': renderId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (albumId != null) 'album_id': albumId,
      if (note != null) 'note': note,
      if (origin != null) 'origin': origin,
      if (opId != null) 'op_id': opId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrintsCompanion copyWith({
    Value<String>? id,
    Value<String>? frameId,
    Value<String>? renderId,
    Value<String?>? envelopeId,
    Value<String?>? albumId,
    Value<String>? note,
    Value<String>? origin,
    Value<String>? opId,
    Value<int>? rowid,
  }) {
    return PrintsCompanion(
      id: id ?? this.id,
      frameId: frameId ?? this.frameId,
      renderId: renderId ?? this.renderId,
      envelopeId: envelopeId ?? this.envelopeId,
      albumId: albumId ?? this.albumId,
      note: note ?? this.note,
      origin: origin ?? this.origin,
      opId: opId ?? this.opId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (frameId.present) {
      map['frame_id'] = Variable<String>(frameId.value);
    }
    if (renderId.present) {
      map['render_id'] = Variable<String>(renderId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintsCompanion(')
          ..write('id: $id, ')
          ..write('frameId: $frameId, ')
          ..write('renderId: $renderId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('albumId: $albumId, ')
          ..write('note: $note, ')
          ..write('origin: $origin, ')
          ..write('opId: $opId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Cleanup extends Table with TableInfo<Cleanup, CleanupData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Cleanup(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES assets(id)',
  );
  @override
  List<GeneratedColumn> get $columns => [assetId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cleanup';
  @override
  VerificationContext validateIntegrity(
    Insertable<CleanupData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  CleanupData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CleanupData(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
    );
  }

  @override
  Cleanup createAlias(String alias) {
    return Cleanup(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class CleanupData extends DataClass implements Insertable<CleanupData> {
  final String assetId;
  const CleanupData({required this.assetId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    return map;
  }

  CleanupCompanion toCompanion(bool nullToAbsent) {
    return CleanupCompanion(assetId: Value(assetId));
  }

  factory CleanupData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CleanupData(assetId: serializer.fromJson<String>(json['asset_id']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'asset_id': serializer.toJson<String>(assetId)};
  }

  CleanupData copyWith({String? assetId}) =>
      CleanupData(assetId: assetId ?? this.assetId);
  CleanupData copyWithCompanion(CleanupCompanion data) {
    return CleanupData(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CleanupData(')
          ..write('assetId: $assetId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => assetId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CleanupData && other.assetId == this.assetId);
}

class CleanupCompanion extends UpdateCompanion<CleanupData> {
  final Value<String> assetId;
  final Value<int> rowid;
  const CleanupCompanion({
    this.assetId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CleanupCompanion.insert({
    required String assetId,
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId);
  static Insertable<CleanupData> custom({
    Expression<String>? assetId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CleanupCompanion copyWith({Value<String>? assetId, Value<int>? rowid}) {
    return CleanupCompanion(
      assetId: assetId ?? this.assetId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CleanupCompanion(')
          ..write('assetId: $assetId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LabDatabase extends GeneratedDatabase {
  _$LabDatabase(QueryExecutor e) : super(e);
  $LabDatabaseManager get managers => $LabDatabaseManager(this);
  late final Rolls rolls = Rolls(this);
  late final Index singleActiveRoll = Index(
    'single_active_roll',
    'CREATE UNIQUE INDEX single_active_roll ON rolls ((1)) WHERE state IN (\'shooting\', \'full\')',
  );
  late final Assets assets = Assets(this);
  late final Frames frames = Frames(this);
  late final Envelopes envelopes = Envelopes(this);
  late final Negatives negatives = Negatives(this);
  late final Albums albums = Albums(this);
  late final Operations operations = Operations(this);
  late final Prints prints = Prints(this);
  late final Index firstPrint = Index(
    'first_print',
    'CREATE UNIQUE INDEX first_print ON prints (frame_id) WHERE origin = \'initial\'',
  );
  late final Index printAsset = Index(
    'print_asset',
    'CREATE INDEX print_asset ON prints (render_id)',
  );
  late final Cleanup cleanup = Cleanup(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    rolls,
    singleActiveRoll,
    assets,
    frames,
    envelopes,
    negatives,
    albums,
    operations,
    prints,
    firstPrint,
    printAsset,
    cleanup,
  ];
}

typedef $RollsCreateCompanionBuilder = RollsCompanion Function({
  required String id,
  required String state,
  Value<int?> submittedUs,
  Value<int?> readyUs,
  Value<int> rowid,
});
typedef $RollsUpdateCompanionBuilder = RollsCompanion Function({
  Value<String> id,
  Value<String> state,
  Value<int?> submittedUs,
  Value<int?> readyUs,
  Value<int> rowid,
});

final class $RollsReferences
    extends BaseReferences<_$LabDatabase, Rolls, Roll> {
  $RollsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Frames, List<Frame>> _framesRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.frames,
    aliasName: 'rolls__id__frames__roll_id',
  );

  $FramesProcessedTableManager get framesRefs {
    final manager = $FramesTableManager(
      $_db,
      $_db.frames,
    ).filter((f) => f.rollId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_framesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Envelopes, List<Envelope>> _envelopesRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.envelopes,
    aliasName: 'rolls__id__envelopes__roll_id',
  );

  $EnvelopesProcessedTableManager get envelopesRefs {
    final manager = $EnvelopesTableManager(
      $_db,
      $_db.envelopes,
    ).filter((f) => f.rollId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_envelopesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $RollsFilterComposer extends Composer<_$LabDatabase, Rolls> {
  $RollsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get submittedUs => $composableBuilder(
    column: $table.submittedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readyUs => $composableBuilder(
    column: $table.readyUs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> framesRefs(
    Expression<bool> Function($FramesFilterComposer f) f,
  ) {
    final $FramesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.rollId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FramesFilterComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> envelopesRefs(
    Expression<bool> Function($EnvelopesFilterComposer f) f,
  ) {
    final $EnvelopesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.rollId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EnvelopesFilterComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $RollsOrderingComposer extends Composer<_$LabDatabase, Rolls> {
  $RollsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get submittedUs => $composableBuilder(
    column: $table.submittedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readyUs => $composableBuilder(
    column: $table.readyUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $RollsAnnotationComposer extends Composer<_$LabDatabase, Rolls> {
  $RollsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get submittedUs => $composableBuilder(
    column: $table.submittedUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readyUs =>
      $composableBuilder(column: $table.readyUs, builder: (column) => column);

  Expression<T> framesRefs<T extends Object>(
    Expression<T> Function($FramesAnnotationComposer a) f,
  ) {
    final $FramesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.rollId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FramesAnnotationComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> envelopesRefs<T extends Object>(
    Expression<T> Function($EnvelopesAnnotationComposer a) f,
  ) {
    final $EnvelopesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.rollId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EnvelopesAnnotationComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $RollsTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Rolls,
          Roll,
          $RollsFilterComposer,
          $RollsOrderingComposer,
          $RollsAnnotationComposer,
          $RollsCreateCompanionBuilder,
          $RollsUpdateCompanionBuilder,
          (Roll, $RollsReferences),
          Roll,
          PrefetchHooks Function({bool framesRefs, bool envelopesRefs})
        > {
  $RollsTableManager(_$LabDatabase db, Rolls table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RollsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RollsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RollsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> submittedUs = const Value.absent(),
                Value<int?> readyUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RollsCompanion(
                id: id,
                state: state,
                submittedUs: submittedUs,
                readyUs: readyUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String state,
                Value<int?> submittedUs = const Value.absent(),
                Value<int?> readyUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RollsCompanion.insert(
                id: id,
                state: state,
                submittedUs: submittedUs,
                readyUs: readyUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Rolls, Roll>(table),
                  $RollsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({framesRefs = false, envelopesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (framesRefs) db.frames,
                if (envelopesRefs) db.envelopes,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (framesRefs)
                    await $_getPrefetchedDataByColumns<
                      Roll,
                      Rolls,
                      Frame,
                      Frames
                    >(
                      currentTable: table,
                      referencedTable: $RollsReferences._framesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $RollsReferences(db, table, p0).framesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'roll_id',
                      typedResults: items,
                    ),
                  if (envelopesRefs)
                    await $_getPrefetchedDataByColumns<
                      Roll,
                      Rolls,
                      Envelope,
                      Envelopes
                    >(
                      currentTable: table,
                      referencedTable: $RollsReferences._envelopesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $RollsReferences(db, table, p0).envelopesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'roll_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $RollsProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Rolls,
      Roll,
      $RollsFilterComposer,
      $RollsOrderingComposer,
      $RollsAnnotationComposer,
      $RollsCreateCompanionBuilder,
      $RollsUpdateCompanionBuilder,
      (Roll, $RollsReferences),
      Roll,
      PrefetchHooks Function({bool framesRefs, bool envelopesRefs})
    >;
typedef $AssetsCreateCompanionBuilder = AssetsCompanion Function({
  required String id,
  required String relativePath,
  required int sizeBytes,
  required String digest,
  required String kind,
  Value<int> rowid,
});
typedef $AssetsUpdateCompanionBuilder = AssetsCompanion Function({
  Value<String> id,
  Value<String> relativePath,
  Value<int> sizeBytes,
  Value<String> digest,
  Value<String> kind,
  Value<int> rowid,
});

final class $AssetsReferences
    extends BaseReferences<_$LabDatabase, Assets, Asset> {
  $AssetsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Frames, List<Frame>> _framesRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.frames,
    aliasName: 'assets__id__frames__source_id',
  );

  $FramesProcessedTableManager get framesRefs {
    final manager = $FramesTableManager(
      $_db,
      $_db.frames,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_framesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Prints, List<Print>> _printsRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.prints,
    aliasName: 'assets__id__prints__render_id',
  );

  $PrintsProcessedTableManager get printsRefs {
    final manager = $PrintsTableManager(
      $_db,
      $_db.prints,
    ).filter((f) => f.renderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Cleanup, List<CleanupData>> _cleanupRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cleanup,
    aliasName: 'assets__id__cleanup__asset_id',
  );

  $CleanupProcessedTableManager get cleanupRefs {
    final manager = $CleanupTableManager(
      $_db,
      $_db.cleanup,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cleanupRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $AssetsFilterComposer extends Composer<_$LabDatabase, Assets> {
  $AssetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> framesRefs(
    Expression<bool> Function($FramesFilterComposer f) f,
  ) {
    final $FramesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FramesFilterComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> printsRefs(
    Expression<bool> Function($PrintsFilterComposer f) f,
  ) {
    final $PrintsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.renderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsFilterComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cleanupRefs(
    Expression<bool> Function($CleanupFilterComposer f) f,
  ) {
    final $CleanupFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cleanup,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CleanupFilterComposer(
            $db: $db,
            $table: $db.cleanup,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AssetsOrderingComposer extends Composer<_$LabDatabase, Assets> {
  $AssetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AssetsAnnotationComposer extends Composer<_$LabDatabase, Assets> {
  $AssetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get digest =>
      $composableBuilder(column: $table.digest, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  Expression<T> framesRefs<T extends Object>(
    Expression<T> Function($FramesAnnotationComposer a) f,
  ) {
    final $FramesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FramesAnnotationComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> printsRefs<T extends Object>(
    Expression<T> Function($PrintsAnnotationComposer a) f,
  ) {
    final $PrintsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.renderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsAnnotationComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cleanupRefs<T extends Object>(
    Expression<T> Function($CleanupAnnotationComposer a) f,
  ) {
    final $CleanupAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cleanup,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CleanupAnnotationComposer(
            $db: $db,
            $table: $db.cleanup,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AssetsTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Assets,
          Asset,
          $AssetsFilterComposer,
          $AssetsOrderingComposer,
          $AssetsAnnotationComposer,
          $AssetsCreateCompanionBuilder,
          $AssetsUpdateCompanionBuilder,
          (Asset, $AssetsReferences),
          Asset,
          PrefetchHooks Function({
            bool framesRefs,
            bool printsRefs,
            bool cleanupRefs,
          })
        > {
  $AssetsTableManager(_$LabDatabase db, Assets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AssetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AssetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AssetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> digest = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                relativePath: relativePath,
                sizeBytes: sizeBytes,
                digest: digest,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String relativePath,
                required int sizeBytes,
                required String digest,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                relativePath: relativePath,
                sizeBytes: sizeBytes,
                digest: digest,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Assets, Asset>(table),
                  $AssetsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({framesRefs = false, printsRefs = false, cleanupRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (framesRefs) db.frames,
                    if (printsRefs) db.prints,
                    if (cleanupRefs) db.cleanup,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (framesRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          Assets,
                          Frame,
                          Frames
                        >(
                          currentTable: table,
                          referencedTable: $AssetsReferences._framesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $AssetsReferences(db, table, p0).framesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (printsRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          Assets,
                          Print,
                          Prints
                        >(
                          currentTable: table,
                          referencedTable: $AssetsReferences._printsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $AssetsReferences(db, table, p0).printsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'render_id',
                          typedResults: items,
                        ),
                      if (cleanupRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          Assets,
                          CleanupData,
                          Cleanup
                        >(
                          currentTable: table,
                          referencedTable: $AssetsReferences._cleanupRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $AssetsReferences(db, table, p0).cleanupRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $AssetsProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Assets,
      Asset,
      $AssetsFilterComposer,
      $AssetsOrderingComposer,
      $AssetsAnnotationComposer,
      $AssetsCreateCompanionBuilder,
      $AssetsUpdateCompanionBuilder,
      (Asset, $AssetsReferences),
      Asset,
      PrefetchHooks Function({
        bool framesRefs,
        bool printsRefs,
        bool cleanupRefs,
      })
    >;
typedef $FramesCreateCompanionBuilder = FramesCompanion Function({
  required String id,
  required String rollId,
  required int ordinal,
  Value<String?> sourceId,
  Value<int> rowid,
});
typedef $FramesUpdateCompanionBuilder = FramesCompanion Function({
  Value<String> id,
  Value<String> rollId,
  Value<int> ordinal,
  Value<String?> sourceId,
  Value<int> rowid,
});

final class $FramesReferences
    extends BaseReferences<_$LabDatabase, Frames, Frame> {
  $FramesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Rolls _rollIdTable(_$LabDatabase db) =>
      db.rolls.createAlias('frames__roll_id__rolls__id');

  $RollsProcessedTableManager get rollId {
    final $_column = $_itemColumn<String>('roll_id')!;

    final manager = $RollsTableManager(
      $_db,
      $_db.rolls,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rollIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Assets _sourceIdTable(_$LabDatabase db) =>
      db.assets.createAlias('frames__source_id__assets__id');

  $AssetsProcessedTableManager? get sourceId {
    final $_column = $_itemColumn<String>('source_id');
    if ($_column == null) return null;
    final manager = $AssetsTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Prints, List<Print>> _printsRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.prints,
    aliasName: 'frames__id__prints__frame_id',
  );

  $PrintsProcessedTableManager get printsRefs {
    final manager = $PrintsTableManager(
      $_db,
      $_db.prints,
    ).filter((f) => f.frameId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $FramesFilterComposer extends Composer<_$LabDatabase, Frames> {
  $FramesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnFilters(column),
  );

  $RollsFilterComposer get rollId {
    final $RollsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rollId,
      referencedTable: $db.rolls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RollsFilterComposer(
            $db: $db,
            $table: $db.rolls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AssetsFilterComposer get sourceId {
    final $AssetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> printsRefs(
    Expression<bool> Function($PrintsFilterComposer f) f,
  ) {
    final $PrintsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.frameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsFilterComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $FramesOrderingComposer extends Composer<_$LabDatabase, Frames> {
  $FramesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnOrderings(column),
  );

  $RollsOrderingComposer get rollId {
    final $RollsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rollId,
      referencedTable: $db.rolls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RollsOrderingComposer(
            $db: $db,
            $table: $db.rolls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AssetsOrderingComposer get sourceId {
    final $AssetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $FramesAnnotationComposer extends Composer<_$LabDatabase, Frames> {
  $FramesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  $RollsAnnotationComposer get rollId {
    final $RollsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rollId,
      referencedTable: $db.rolls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RollsAnnotationComposer(
            $db: $db,
            $table: $db.rolls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AssetsAnnotationComposer get sourceId {
    final $AssetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> printsRefs<T extends Object>(
    Expression<T> Function($PrintsAnnotationComposer a) f,
  ) {
    final $PrintsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.frameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsAnnotationComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $FramesTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Frames,
          Frame,
          $FramesFilterComposer,
          $FramesOrderingComposer,
          $FramesAnnotationComposer,
          $FramesCreateCompanionBuilder,
          $FramesUpdateCompanionBuilder,
          (Frame, $FramesReferences),
          Frame,
          PrefetchHooks Function({bool rollId, bool sourceId, bool printsRefs})
        > {
  $FramesTableManager(_$LabDatabase db, Frames table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FramesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FramesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FramesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> rollId = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FramesCompanion(
                id: id,
                rollId: rollId,
                ordinal: ordinal,
                sourceId: sourceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String rollId,
                required int ordinal,
                Value<String?> sourceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FramesCompanion.insert(
                id: id,
                rollId: rollId,
                ordinal: ordinal,
                sourceId: sourceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Frames, Frame>(table),
                  $FramesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({rollId = false, sourceId = false, printsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (printsRefs) db.prints],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (rollId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.rollId,
                            referencedTable: $FramesReferences._rollIdTable(db),
                            referencedColumn: $FramesReferences
                                ._rollIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceId,
                            referencedTable: $FramesReferences._sourceIdTable(
                              db,
                            ),
                            referencedColumn: $FramesReferences
                                ._sourceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (printsRefs)
                        await $_getPrefetchedDataByColumns<
                          Frame,
                          Frames,
                          Print,
                          Prints
                        >(
                          currentTable: table,
                          referencedTable: $FramesReferences._printsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $FramesReferences(db, table, p0).printsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'frame_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $FramesProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Frames,
      Frame,
      $FramesFilterComposer,
      $FramesOrderingComposer,
      $FramesAnnotationComposer,
      $FramesCreateCompanionBuilder,
      $FramesUpdateCompanionBuilder,
      (Frame, $FramesReferences),
      Frame,
      PrefetchHooks Function({bool rollId, bool sourceId, bool printsRefs})
    >;
typedef $EnvelopesCreateCompanionBuilder = EnvelopesCompanion Function({
  required String rollId,
  Value<int?> claimedUs,
  Value<int?> openedUs,
  Value<int> rowid,
});
typedef $EnvelopesUpdateCompanionBuilder = EnvelopesCompanion Function({
  Value<String> rollId,
  Value<int?> claimedUs,
  Value<int?> openedUs,
  Value<int> rowid,
});

final class $EnvelopesReferences
    extends BaseReferences<_$LabDatabase, Envelopes, Envelope> {
  $EnvelopesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Rolls _rollIdTable(_$LabDatabase db) =>
      db.rolls.createAlias('envelopes__roll_id__rolls__id');

  $RollsProcessedTableManager get rollId {
    final $_column = $_itemColumn<String>('roll_id')!;

    final manager = $RollsTableManager(
      $_db,
      $_db.rolls,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rollIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $EnvelopesFilterComposer extends Composer<_$LabDatabase, Envelopes> {
  $EnvelopesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get claimedUs => $composableBuilder(
    column: $table.claimedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openedUs => $composableBuilder(
    column: $table.openedUs,
    builder: (column) => ColumnFilters(column),
  );

  $RollsFilterComposer get rollId {
    final $RollsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rollId,
      referencedTable: $db.rolls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RollsFilterComposer(
            $db: $db,
            $table: $db.rolls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EnvelopesOrderingComposer extends Composer<_$LabDatabase, Envelopes> {
  $EnvelopesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get claimedUs => $composableBuilder(
    column: $table.claimedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openedUs => $composableBuilder(
    column: $table.openedUs,
    builder: (column) => ColumnOrderings(column),
  );

  $RollsOrderingComposer get rollId {
    final $RollsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rollId,
      referencedTable: $db.rolls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RollsOrderingComposer(
            $db: $db,
            $table: $db.rolls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EnvelopesAnnotationComposer extends Composer<_$LabDatabase, Envelopes> {
  $EnvelopesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get claimedUs =>
      $composableBuilder(column: $table.claimedUs, builder: (column) => column);

  GeneratedColumn<int> get openedUs =>
      $composableBuilder(column: $table.openedUs, builder: (column) => column);

  $RollsAnnotationComposer get rollId {
    final $RollsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rollId,
      referencedTable: $db.rolls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RollsAnnotationComposer(
            $db: $db,
            $table: $db.rolls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EnvelopesTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Envelopes,
          Envelope,
          $EnvelopesFilterComposer,
          $EnvelopesOrderingComposer,
          $EnvelopesAnnotationComposer,
          $EnvelopesCreateCompanionBuilder,
          $EnvelopesUpdateCompanionBuilder,
          (Envelope, $EnvelopesReferences),
          Envelope,
          PrefetchHooks Function({bool rollId})
        > {
  $EnvelopesTableManager(_$LabDatabase db, Envelopes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EnvelopesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EnvelopesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EnvelopesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> rollId = const Value.absent(),
                Value<int?> claimedUs = const Value.absent(),
                Value<int?> openedUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesCompanion(
                rollId: rollId,
                claimedUs: claimedUs,
                openedUs: openedUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String rollId,
                Value<int?> claimedUs = const Value.absent(),
                Value<int?> openedUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesCompanion.insert(
                rollId: rollId,
                claimedUs: claimedUs,
                openedUs: openedUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Envelopes, Envelope>(table),
                  $EnvelopesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({rollId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (rollId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.rollId,
                        referencedTable: $EnvelopesReferences._rollIdTable(db),
                        referencedColumn: $EnvelopesReferences
                            ._rollIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $EnvelopesProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Envelopes,
      Envelope,
      $EnvelopesFilterComposer,
      $EnvelopesOrderingComposer,
      $EnvelopesAnnotationComposer,
      $EnvelopesCreateCompanionBuilder,
      $EnvelopesUpdateCompanionBuilder,
      (Envelope, $EnvelopesReferences),
      Envelope,
      PrefetchHooks Function({bool rollId})
    >;
typedef $NegativesCreateCompanionBuilder = NegativesCompanion Function({
  required String rollId,
  required int slot,
  Value<int> rowid,
});
typedef $NegativesUpdateCompanionBuilder = NegativesCompanion Function({
  Value<String> rollId,
  Value<int> slot,
  Value<int> rowid,
});

class $NegativesFilterComposer extends Composer<_$LabDatabase, Negatives> {
  $NegativesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );
}

class $NegativesOrderingComposer extends Composer<_$LabDatabase, Negatives> {
  $NegativesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $NegativesAnnotationComposer extends Composer<_$LabDatabase, Negatives> {
  $NegativesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);
}

class $NegativesTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Negatives,
          Negative,
          $NegativesFilterComposer,
          $NegativesOrderingComposer,
          $NegativesAnnotationComposer,
          $NegativesCreateCompanionBuilder,
          $NegativesUpdateCompanionBuilder,
          (Negative, BaseReferences<_$LabDatabase, Negatives, Negative>),
          Negative,
          PrefetchHooks Function()
        > {
  $NegativesTableManager(_$LabDatabase db, Negatives table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $NegativesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $NegativesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $NegativesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> rollId = const Value.absent(),
            Value<int> slot = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => NegativesCompanion(rollId: rollId, slot: slot, rowid: rowid),
          createCompanionCallback:
              ({
                required String rollId,
                required int slot,
                Value<int> rowid = const Value.absent(),
              }) => NegativesCompanion.insert(
                rollId: rollId,
                slot: slot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Negatives, Negative>(table),
                  BaseReferences<_$LabDatabase, Negatives, Negative>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $NegativesProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Negatives,
      Negative,
      $NegativesFilterComposer,
      $NegativesOrderingComposer,
      $NegativesAnnotationComposer,
      $NegativesCreateCompanionBuilder,
      $NegativesUpdateCompanionBuilder,
      (Negative, BaseReferences<_$LabDatabase, Negatives, Negative>),
      Negative,
      PrefetchHooks Function()
    >;
typedef $AlbumsCreateCompanionBuilder = AlbumsCompanion Function({
  required String id,
  required String title,
  Value<int?> capacity,
  Value<String?> coverId,
  Value<int> rowid,
});
typedef $AlbumsUpdateCompanionBuilder = AlbumsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<int?> capacity,
  Value<String?> coverId,
  Value<int> rowid,
});

final class $AlbumsReferences
    extends BaseReferences<_$LabDatabase, Albums, Album> {
  $AlbumsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Prints, List<Print>> _printsRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.prints,
    aliasName: 'albums__id__prints__album_id',
  );

  $PrintsProcessedTableManager get printsRefs {
    final manager = $PrintsTableManager(
      $_db,
      $_db.prints,
    ).filter((f) => f.albumId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $AlbumsFilterComposer extends Composer<_$LabDatabase, Albums> {
  $AlbumsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverId => $composableBuilder(
    column: $table.coverId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> printsRefs(
    Expression<bool> Function($PrintsFilterComposer f) f,
  ) {
    final $PrintsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsFilterComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AlbumsOrderingComposer extends Composer<_$LabDatabase, Albums> {
  $AlbumsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverId => $composableBuilder(
    column: $table.coverId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AlbumsAnnotationComposer extends Composer<_$LabDatabase, Albums> {
  $AlbumsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<String> get coverId =>
      $composableBuilder(column: $table.coverId, builder: (column) => column);

  Expression<T> printsRefs<T extends Object>(
    Expression<T> Function($PrintsAnnotationComposer a) f,
  ) {
    final $PrintsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsAnnotationComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AlbumsTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Albums,
          Album,
          $AlbumsFilterComposer,
          $AlbumsOrderingComposer,
          $AlbumsAnnotationComposer,
          $AlbumsCreateCompanionBuilder,
          $AlbumsUpdateCompanionBuilder,
          (Album, $AlbumsReferences),
          Album,
          PrefetchHooks Function({bool printsRefs})
        > {
  $AlbumsTableManager(_$LabDatabase db, Albums table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AlbumsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AlbumsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AlbumsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int?> capacity = const Value.absent(),
                Value<String?> coverId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion(
                id: id,
                title: title,
                capacity: capacity,
                coverId: coverId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<int?> capacity = const Value.absent(),
                Value<String?> coverId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion.insert(
                id: id,
                title: title,
                capacity: capacity,
                coverId: coverId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Albums, Album>(table),
                  $AlbumsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({printsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (printsRefs) db.prints],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (printsRefs)
                    await $_getPrefetchedDataByColumns<
                      Album,
                      Albums,
                      Print,
                      Prints
                    >(
                      currentTable: table,
                      referencedTable: $AlbumsReferences._printsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $AlbumsReferences(db, table, p0).printsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'album_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $AlbumsProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Albums,
      Album,
      $AlbumsFilterComposer,
      $AlbumsOrderingComposer,
      $AlbumsAnnotationComposer,
      $AlbumsCreateCompanionBuilder,
      $AlbumsUpdateCompanionBuilder,
      (Album, $AlbumsReferences),
      Album,
      PrefetchHooks Function({bool printsRefs})
    >;
typedef $OperationsCreateCompanionBuilder = OperationsCompanion Function({
  required String id,
  required String kind,
  required String target,
  required String phase,
  required String manifest,
  Value<int> rowid,
});
typedef $OperationsUpdateCompanionBuilder = OperationsCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> target,
  Value<String> phase,
  Value<String> manifest,
  Value<int> rowid,
});

final class $OperationsReferences
    extends BaseReferences<_$LabDatabase, Operations, Operation> {
  $OperationsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Prints, List<Print>> _printsRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.prints,
    aliasName: 'operations__id__prints__op_id',
  );

  $PrintsProcessedTableManager get printsRefs {
    final manager = $PrintsTableManager(
      $_db,
      $_db.prints,
    ).filter((f) => f.opId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $OperationsFilterComposer extends Composer<_$LabDatabase, Operations> {
  $OperationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manifest => $composableBuilder(
    column: $table.manifest,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> printsRefs(
    Expression<bool> Function($PrintsFilterComposer f) f,
  ) {
    final $PrintsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.opId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsFilterComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OperationsOrderingComposer extends Composer<_$LabDatabase, Operations> {
  $OperationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manifest => $composableBuilder(
    column: $table.manifest,
    builder: (column) => ColumnOrderings(column),
  );
}

class $OperationsAnnotationComposer
    extends Composer<_$LabDatabase, Operations> {
  $OperationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<String> get manifest =>
      $composableBuilder(column: $table.manifest, builder: (column) => column);

  Expression<T> printsRefs<T extends Object>(
    Expression<T> Function($PrintsAnnotationComposer a) f,
  ) {
    final $PrintsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.opId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsAnnotationComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OperationsTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Operations,
          Operation,
          $OperationsFilterComposer,
          $OperationsOrderingComposer,
          $OperationsAnnotationComposer,
          $OperationsCreateCompanionBuilder,
          $OperationsUpdateCompanionBuilder,
          (Operation, $OperationsReferences),
          Operation,
          PrefetchHooks Function({bool printsRefs})
        > {
  $OperationsTableManager(_$LabDatabase db, Operations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OperationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OperationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OperationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<String> manifest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion(
                id: id,
                kind: kind,
                target: target,
                phase: phase,
                manifest: manifest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String target,
                required String phase,
                required String manifest,
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion.insert(
                id: id,
                kind: kind,
                target: target,
                phase: phase,
                manifest: manifest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Operations, Operation>(table),
                  $OperationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({printsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (printsRefs) db.prints],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (printsRefs)
                    await $_getPrefetchedDataByColumns<
                      Operation,
                      Operations,
                      Print,
                      Prints
                    >(
                      currentTable: table,
                      referencedTable: $OperationsReferences._printsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $OperationsReferences(db, table, p0).printsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'op_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $OperationsProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Operations,
      Operation,
      $OperationsFilterComposer,
      $OperationsOrderingComposer,
      $OperationsAnnotationComposer,
      $OperationsCreateCompanionBuilder,
      $OperationsUpdateCompanionBuilder,
      (Operation, $OperationsReferences),
      Operation,
      PrefetchHooks Function({bool printsRefs})
    >;
typedef $PrintsCreateCompanionBuilder = PrintsCompanion Function({
  required String id,
  required String frameId,
  required String renderId,
  Value<String?> envelopeId,
  Value<String?> albumId,
  Value<String> note,
  required String origin,
  required String opId,
  Value<int> rowid,
});
typedef $PrintsUpdateCompanionBuilder = PrintsCompanion Function({
  Value<String> id,
  Value<String> frameId,
  Value<String> renderId,
  Value<String?> envelopeId,
  Value<String?> albumId,
  Value<String> note,
  Value<String> origin,
  Value<String> opId,
  Value<int> rowid,
});

final class $PrintsReferences
    extends BaseReferences<_$LabDatabase, Prints, Print> {
  $PrintsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Frames _frameIdTable(_$LabDatabase db) =>
      db.frames.createAlias('prints__frame_id__frames__id');

  $FramesProcessedTableManager get frameId {
    final $_column = $_itemColumn<String>('frame_id')!;

    final manager = $FramesTableManager(
      $_db,
      $_db.frames,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_frameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Assets _renderIdTable(_$LabDatabase db) =>
      db.assets.createAlias('prints__render_id__assets__id');

  $AssetsProcessedTableManager get renderId {
    final $_column = $_itemColumn<String>('render_id')!;

    final manager = $AssetsTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_renderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Albums _albumIdTable(_$LabDatabase db) =>
      db.albums.createAlias('prints__album_id__albums__id');

  $AlbumsProcessedTableManager? get albumId {
    final $_column = $_itemColumn<String>('album_id');
    if ($_column == null) return null;
    final manager = $AlbumsTableManager(
      $_db,
      $_db.albums,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_albumIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Operations _opIdTable(_$LabDatabase db) =>
      db.operations.createAlias('prints__op_id__operations__id');

  $OperationsProcessedTableManager get opId {
    final $_column = $_itemColumn<String>('op_id')!;

    final manager = $OperationsTableManager(
      $_db,
      $_db.operations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PrintsFilterComposer extends Composer<_$LabDatabase, Prints> {
  $PrintsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  $FramesFilterComposer get frameId {
    final $FramesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.frameId,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FramesFilterComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AssetsFilterComposer get renderId {
    final $AssetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.renderId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AlbumsFilterComposer get albumId {
    final $AlbumsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AlbumsFilterComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $OperationsFilterComposer get opId {
    final $OperationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsFilterComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PrintsOrderingComposer extends Composer<_$LabDatabase, Prints> {
  $PrintsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  $FramesOrderingComposer get frameId {
    final $FramesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.frameId,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FramesOrderingComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AssetsOrderingComposer get renderId {
    final $AssetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.renderId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AlbumsOrderingComposer get albumId {
    final $AlbumsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AlbumsOrderingComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $OperationsOrderingComposer get opId {
    final $OperationsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsOrderingComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PrintsAnnotationComposer extends Composer<_$LabDatabase, Prints> {
  $PrintsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  $FramesAnnotationComposer get frameId {
    final $FramesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.frameId,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FramesAnnotationComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AssetsAnnotationComposer get renderId {
    final $AssetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.renderId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AlbumsAnnotationComposer get albumId {
    final $AlbumsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AlbumsAnnotationComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $OperationsAnnotationComposer get opId {
    final $OperationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsAnnotationComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PrintsTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Prints,
          Print,
          $PrintsFilterComposer,
          $PrintsOrderingComposer,
          $PrintsAnnotationComposer,
          $PrintsCreateCompanionBuilder,
          $PrintsUpdateCompanionBuilder,
          (Print, $PrintsReferences),
          Print,
          PrefetchHooks Function({
            bool frameId,
            bool renderId,
            bool albumId,
            bool opId,
          })
        > {
  $PrintsTableManager(_$LabDatabase db, Prints table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PrintsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PrintsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PrintsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> frameId = const Value.absent(),
                Value<String> renderId = const Value.absent(),
                Value<String?> envelopeId = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrintsCompanion(
                id: id,
                frameId: frameId,
                renderId: renderId,
                envelopeId: envelopeId,
                albumId: albumId,
                note: note,
                origin: origin,
                opId: opId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String frameId,
                required String renderId,
                Value<String?> envelopeId = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String> note = const Value.absent(),
                required String origin,
                required String opId,
                Value<int> rowid = const Value.absent(),
              }) => PrintsCompanion.insert(
                id: id,
                frameId: frameId,
                renderId: renderId,
                envelopeId: envelopeId,
                albumId: albumId,
                note: note,
                origin: origin,
                opId: opId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Prints, Print>(table),
                  $PrintsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                frameId = false,
                renderId = false,
                albumId = false,
                opId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (frameId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.frameId,
                            referencedTable: $PrintsReferences._frameIdTable(
                              db,
                            ),
                            referencedColumn: $PrintsReferences
                                ._frameIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (renderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.renderId,
                            referencedTable: $PrintsReferences._renderIdTable(
                              db,
                            ),
                            referencedColumn: $PrintsReferences
                                ._renderIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (albumId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.albumId,
                            referencedTable: $PrintsReferences._albumIdTable(
                              db,
                            ),
                            referencedColumn: $PrintsReferences
                                ._albumIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (opId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.opId,
                            referencedTable: $PrintsReferences._opIdTable(db),
                            referencedColumn: $PrintsReferences
                                ._opIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $PrintsProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Prints,
      Print,
      $PrintsFilterComposer,
      $PrintsOrderingComposer,
      $PrintsAnnotationComposer,
      $PrintsCreateCompanionBuilder,
      $PrintsUpdateCompanionBuilder,
      (Print, $PrintsReferences),
      Print,
      PrefetchHooks Function({
        bool frameId,
        bool renderId,
        bool albumId,
        bool opId,
      })
    >;
typedef $CleanupCreateCompanionBuilder = CleanupCompanion Function({
  required String assetId,
  Value<int> rowid,
});
typedef $CleanupUpdateCompanionBuilder = CleanupCompanion Function({
  Value<String> assetId,
  Value<int> rowid,
});

final class $CleanupReferences
    extends BaseReferences<_$LabDatabase, Cleanup, CleanupData> {
  $CleanupReferences(super.$_db, super.$_table, super.$_typedResult);

  static Assets _assetIdTable(_$LabDatabase db) =>
      db.assets.createAlias('cleanup__asset_id__assets__id');

  $AssetsProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $AssetsTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CleanupFilterComposer extends Composer<_$LabDatabase, Cleanup> {
  $CleanupFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $AssetsFilterComposer get assetId {
    final $AssetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CleanupOrderingComposer extends Composer<_$LabDatabase, Cleanup> {
  $CleanupOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $AssetsOrderingComposer get assetId {
    final $AssetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CleanupAnnotationComposer extends Composer<_$LabDatabase, Cleanup> {
  $CleanupAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $AssetsAnnotationComposer get assetId {
    final $AssetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AssetsAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CleanupTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Cleanup,
          CleanupData,
          $CleanupFilterComposer,
          $CleanupOrderingComposer,
          $CleanupAnnotationComposer,
          $CleanupCreateCompanionBuilder,
          $CleanupUpdateCompanionBuilder,
          (CleanupData, $CleanupReferences),
          CleanupData,
          PrefetchHooks Function({bool assetId})
        > {
  $CleanupTableManager(_$LabDatabase db, Cleanup table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CleanupFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CleanupOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CleanupAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> assetId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CleanupCompanion(assetId: assetId, rowid: rowid),
          createCompanionCallback: ({
            required String assetId,
            Value<int> rowid = const Value.absent(),
          }) => CleanupCompanion.insert(assetId: assetId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Cleanup, CleanupData>(table),
                  $CleanupReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $CleanupReferences._assetIdTable(db),
                        referencedColumn: $CleanupReferences
                            ._assetIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $CleanupProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Cleanup,
      CleanupData,
      $CleanupFilterComposer,
      $CleanupOrderingComposer,
      $CleanupAnnotationComposer,
      $CleanupCreateCompanionBuilder,
      $CleanupUpdateCompanionBuilder,
      (CleanupData, $CleanupReferences),
      CleanupData,
      PrefetchHooks Function({bool assetId})
    >;

class $LabDatabaseManager {
  final _$LabDatabase _db;
  $LabDatabaseManager(this._db);
  $RollsTableManager get rolls => $RollsTableManager(_db, _db.rolls);
  $AssetsTableManager get assets => $AssetsTableManager(_db, _db.assets);
  $FramesTableManager get frames => $FramesTableManager(_db, _db.frames);
  $EnvelopesTableManager get envelopes =>
      $EnvelopesTableManager(_db, _db.envelopes);
  $NegativesTableManager get negatives =>
      $NegativesTableManager(_db, _db.negatives);
  $AlbumsTableManager get albums => $AlbumsTableManager(_db, _db.albums);
  $OperationsTableManager get operations =>
      $OperationsTableManager(_db, _db.operations);
  $PrintsTableManager get prints => $PrintsTableManager(_db, _db.prints);
  $CleanupTableManager get cleanup => $CleanupTableManager(_db, _db.cleanup);
}
