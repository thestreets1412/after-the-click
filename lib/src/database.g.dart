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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _openAtUsMeta = const VerificationMeta(
    'openAtUs',
  );
  late final GeneratedColumn<int> openAtUs = GeneratedColumn<int>(
    'open_at_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _letterMeta = const VerificationMeta('letter');
  late final GeneratedColumn<String> letter = GeneratedColumn<String>(
    'letter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    state,
    submittedUs,
    readyUs,
    label,
    openAtUs,
    letter,
  ];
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
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('open_at_us')) {
      context.handle(
        _openAtUsMeta,
        openAtUs.isAcceptableOrUnknown(data['open_at_us']!, _openAtUsMeta),
      );
    }
    if (data.containsKey('letter')) {
      context.handle(
        _letterMeta,
        letter.isAcceptableOrUnknown(data['letter']!, _letterMeta),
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
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      openAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}open_at_us'],
      ),
      letter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}letter'],
      )!,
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
  final String label;
  final int? openAtUs;
  final String letter;
  const Roll({
    required this.id,
    required this.state,
    this.submittedUs,
    this.readyUs,
    required this.label,
    this.openAtUs,
    required this.letter,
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
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || openAtUs != null) {
      map['open_at_us'] = Variable<int>(openAtUs);
    }
    map['letter'] = Variable<String>(letter);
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
      label: Value(label),
      openAtUs: openAtUs == null && nullToAbsent
          ? const Value.absent()
          : Value(openAtUs),
      letter: Value(letter),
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
      label: serializer.fromJson<String>(json['label']),
      openAtUs: serializer.fromJson<int?>(json['open_at_us']),
      letter: serializer.fromJson<String>(json['letter']),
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
      'label': serializer.toJson<String>(label),
      'open_at_us': serializer.toJson<int?>(openAtUs),
      'letter': serializer.toJson<String>(letter),
    };
  }

  Roll copyWith({
    String? id,
    String? state,
    Value<int?> submittedUs = const Value.absent(),
    Value<int?> readyUs = const Value.absent(),
    String? label,
    Value<int?> openAtUs = const Value.absent(),
    String? letter,
  }) => Roll(
    id: id ?? this.id,
    state: state ?? this.state,
    submittedUs: submittedUs.present ? submittedUs.value : this.submittedUs,
    readyUs: readyUs.present ? readyUs.value : this.readyUs,
    label: label ?? this.label,
    openAtUs: openAtUs.present ? openAtUs.value : this.openAtUs,
    letter: letter ?? this.letter,
  );
  Roll copyWithCompanion(RollsCompanion data) {
    return Roll(
      id: data.id.present ? data.id.value : this.id,
      state: data.state.present ? data.state.value : this.state,
      submittedUs: data.submittedUs.present
          ? data.submittedUs.value
          : this.submittedUs,
      readyUs: data.readyUs.present ? data.readyUs.value : this.readyUs,
      label: data.label.present ? data.label.value : this.label,
      openAtUs: data.openAtUs.present ? data.openAtUs.value : this.openAtUs,
      letter: data.letter.present ? data.letter.value : this.letter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Roll(')
          ..write('id: $id, ')
          ..write('state: $state, ')
          ..write('submittedUs: $submittedUs, ')
          ..write('readyUs: $readyUs, ')
          ..write('label: $label, ')
          ..write('openAtUs: $openAtUs, ')
          ..write('letter: $letter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, state, submittedUs, readyUs, label, openAtUs, letter);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Roll &&
          other.id == this.id &&
          other.state == this.state &&
          other.submittedUs == this.submittedUs &&
          other.readyUs == this.readyUs &&
          other.label == this.label &&
          other.openAtUs == this.openAtUs &&
          other.letter == this.letter);
}

class RollsCompanion extends UpdateCompanion<Roll> {
  final Value<String> id;
  final Value<String> state;
  final Value<int?> submittedUs;
  final Value<int?> readyUs;
  final Value<String> label;
  final Value<int?> openAtUs;
  final Value<String> letter;
  final Value<int> rowid;
  const RollsCompanion({
    this.id = const Value.absent(),
    this.state = const Value.absent(),
    this.submittedUs = const Value.absent(),
    this.readyUs = const Value.absent(),
    this.label = const Value.absent(),
    this.openAtUs = const Value.absent(),
    this.letter = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RollsCompanion.insert({
    required String id,
    required String state,
    this.submittedUs = const Value.absent(),
    this.readyUs = const Value.absent(),
    this.label = const Value.absent(),
    this.openAtUs = const Value.absent(),
    this.letter = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       state = Value(state);
  static Insertable<Roll> custom({
    Expression<String>? id,
    Expression<String>? state,
    Expression<int>? submittedUs,
    Expression<int>? readyUs,
    Expression<String>? label,
    Expression<int>? openAtUs,
    Expression<String>? letter,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (state != null) 'state': state,
      if (submittedUs != null) 'submitted_us': submittedUs,
      if (readyUs != null) 'ready_us': readyUs,
      if (label != null) 'label': label,
      if (openAtUs != null) 'open_at_us': openAtUs,
      if (letter != null) 'letter': letter,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RollsCompanion copyWith({
    Value<String>? id,
    Value<String>? state,
    Value<int?>? submittedUs,
    Value<int?>? readyUs,
    Value<String>? label,
    Value<int?>? openAtUs,
    Value<String>? letter,
    Value<int>? rowid,
  }) {
    return RollsCompanion(
      id: id ?? this.id,
      state: state ?? this.state,
      submittedUs: submittedUs ?? this.submittedUs,
      readyUs: readyUs ?? this.readyUs,
      label: label ?? this.label,
      openAtUs: openAtUs ?? this.openAtUs,
      letter: letter ?? this.letter,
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
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (openAtUs.present) {
      map['open_at_us'] = Variable<int>(openAtUs.value);
    }
    if (letter.present) {
      map['letter'] = Variable<String>(letter.value);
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
          ..write('label: $label, ')
          ..write('openAtUs: $openAtUs, ')
          ..write('letter: $letter, ')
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
  static const VerificationMeta _memoryExcludedMeta = const VerificationMeta(
    'memoryExcluded',
  );
  late final GeneratedColumn<int> memoryExcluded = GeneratedColumn<int>(
    'memory_excluded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (memory_excluded IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    capacity,
    coverId,
    memoryExcluded,
  ];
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
    if (data.containsKey('memory_excluded')) {
      context.handle(
        _memoryExcludedMeta,
        memoryExcluded.isAcceptableOrUnknown(
          data['memory_excluded']!,
          _memoryExcludedMeta,
        ),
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
      memoryExcluded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}memory_excluded'],
      )!,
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
  final int memoryExcluded;
  const Album({
    required this.id,
    required this.title,
    this.capacity,
    this.coverId,
    required this.memoryExcluded,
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
    map['memory_excluded'] = Variable<int>(memoryExcluded);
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
      memoryExcluded: Value(memoryExcluded),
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
      memoryExcluded: serializer.fromJson<int>(json['memory_excluded']),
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
      'memory_excluded': serializer.toJson<int>(memoryExcluded),
    };
  }

  Album copyWith({
    String? id,
    String? title,
    Value<int?> capacity = const Value.absent(),
    Value<String?> coverId = const Value.absent(),
    int? memoryExcluded,
  }) => Album(
    id: id ?? this.id,
    title: title ?? this.title,
    capacity: capacity.present ? capacity.value : this.capacity,
    coverId: coverId.present ? coverId.value : this.coverId,
    memoryExcluded: memoryExcluded ?? this.memoryExcluded,
  );
  Album copyWithCompanion(AlbumsCompanion data) {
    return Album(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      coverId: data.coverId.present ? data.coverId.value : this.coverId,
      memoryExcluded: data.memoryExcluded.present
          ? data.memoryExcluded.value
          : this.memoryExcluded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Album(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('capacity: $capacity, ')
          ..write('coverId: $coverId, ')
          ..write('memoryExcluded: $memoryExcluded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, capacity, coverId, memoryExcluded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Album &&
          other.id == this.id &&
          other.title == this.title &&
          other.capacity == this.capacity &&
          other.coverId == this.coverId &&
          other.memoryExcluded == this.memoryExcluded);
}

class AlbumsCompanion extends UpdateCompanion<Album> {
  final Value<String> id;
  final Value<String> title;
  final Value<int?> capacity;
  final Value<String?> coverId;
  final Value<int> memoryExcluded;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.capacity = const Value.absent(),
    this.coverId = const Value.absent(),
    this.memoryExcluded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    required String id,
    required String title,
    this.capacity = const Value.absent(),
    this.coverId = const Value.absent(),
    this.memoryExcluded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<Album> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? capacity,
    Expression<String>? coverId,
    Expression<int>? memoryExcluded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (capacity != null) 'capacity': capacity,
      if (coverId != null) 'cover_id': coverId,
      if (memoryExcluded != null) 'memory_excluded': memoryExcluded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int?>? capacity,
    Value<String?>? coverId,
    Value<int>? memoryExcluded,
    Value<int>? rowid,
  }) {
    return AlbumsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      capacity: capacity ?? this.capacity,
      coverId: coverId ?? this.coverId,
      memoryExcluded: memoryExcluded ?? this.memoryExcluded,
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
    if (memoryExcluded.present) {
      map['memory_excluded'] = Variable<int>(memoryExcluded.value);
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
          ..write('memoryExcluded: $memoryExcluded, ')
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
  static const VerificationMeta _designMeta = const VerificationMeta('design');
  late final GeneratedColumn<String> design = GeneratedColumn<String>(
    'design',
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
    design,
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
    if (data.containsKey('design')) {
      context.handle(
        _designMeta,
        design.isAcceptableOrUnknown(data['design']!, _designMeta),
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
      design: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}design'],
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
  final String design;
  final String origin;
  final String opId;
  const Print({
    required this.id,
    required this.frameId,
    required this.renderId,
    this.envelopeId,
    this.albumId,
    required this.note,
    required this.design,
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
    map['design'] = Variable<String>(design);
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
      design: Value(design),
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
      design: serializer.fromJson<String>(json['design']),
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
      'design': serializer.toJson<String>(design),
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
    String? design,
    String? origin,
    String? opId,
  }) => Print(
    id: id ?? this.id,
    frameId: frameId ?? this.frameId,
    renderId: renderId ?? this.renderId,
    envelopeId: envelopeId.present ? envelopeId.value : this.envelopeId,
    albumId: albumId.present ? albumId.value : this.albumId,
    note: note ?? this.note,
    design: design ?? this.design,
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
      design: data.design.present ? data.design.value : this.design,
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
          ..write('design: $design, ')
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
    design,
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
          other.design == this.design &&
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
  final Value<String> design;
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
    this.design = const Value.absent(),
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
    this.design = const Value.absent(),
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
    Expression<String>? design,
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
      if (design != null) 'design': design,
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
    Value<String>? design,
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
      design: design ?? this.design,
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
    if (design.present) {
      map['design'] = Variable<String>(design.value);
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
          ..write('design: $design, ')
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

class Supplies extends Table with TableInfo<Supplies, Supply> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Supplies(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY CHECK (singleton = 1)',
  );
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  late final GeneratedColumn<int> stock = GeneratedColumn<int>(
    'stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (stock >= 0 AND stock <= bag)',
  );
  static const VerificationMeta _bagMeta = const VerificationMeta('bag');
  late final GeneratedColumn<int> bag = GeneratedColumn<int>(
    'bag',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (bag >= 10)',
  );
  static const VerificationMeta _slotsMeta = const VerificationMeta('slots');
  late final GeneratedColumn<int> slots = GeneratedColumn<int>(
    'slots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (slots > 0)',
  );
  static const VerificationMeta _lastDayMeta = const VerificationMeta(
    'lastDay',
  );
  late final GeneratedColumn<int> lastDay = GeneratedColumn<int>(
    'last_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [singleton, stock, bag, slots, lastDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Supply> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    }
    if (data.containsKey('stock')) {
      context.handle(
        _stockMeta,
        stock.isAcceptableOrUnknown(data['stock']!, _stockMeta),
      );
    } else if (isInserting) {
      context.missing(_stockMeta);
    }
    if (data.containsKey('bag')) {
      context.handle(
        _bagMeta,
        bag.isAcceptableOrUnknown(data['bag']!, _bagMeta),
      );
    } else if (isInserting) {
      context.missing(_bagMeta);
    }
    if (data.containsKey('slots')) {
      context.handle(
        _slotsMeta,
        slots.isAcceptableOrUnknown(data['slots']!, _slotsMeta),
      );
    } else if (isInserting) {
      context.missing(_slotsMeta);
    }
    if (data.containsKey('last_day')) {
      context.handle(
        _lastDayMeta,
        lastDay.isAcceptableOrUnknown(data['last_day']!, _lastDayMeta),
      );
    } else if (isInserting) {
      context.missing(_lastDayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {singleton};
  @override
  Supply map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supply(
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      stock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock'],
      )!,
      bag: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bag'],
      )!,
      slots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slots'],
      )!,
      lastDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_day'],
      )!,
    );
  }

  @override
  Supplies createAlias(String alias) {
    return Supplies(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Supply extends DataClass implements Insertable<Supply> {
  final int singleton;
  final int stock;
  final int bag;
  final int slots;
  final int lastDay;
  const Supply({
    required this.singleton,
    required this.stock,
    required this.bag,
    required this.slots,
    required this.lastDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['singleton'] = Variable<int>(singleton);
    map['stock'] = Variable<int>(stock);
    map['bag'] = Variable<int>(bag);
    map['slots'] = Variable<int>(slots);
    map['last_day'] = Variable<int>(lastDay);
    return map;
  }

  SuppliesCompanion toCompanion(bool nullToAbsent) {
    return SuppliesCompanion(
      singleton: Value(singleton),
      stock: Value(stock),
      bag: Value(bag),
      slots: Value(slots),
      lastDay: Value(lastDay),
    );
  }

  factory Supply.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supply(
      singleton: serializer.fromJson<int>(json['singleton']),
      stock: serializer.fromJson<int>(json['stock']),
      bag: serializer.fromJson<int>(json['bag']),
      slots: serializer.fromJson<int>(json['slots']),
      lastDay: serializer.fromJson<int>(json['last_day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'singleton': serializer.toJson<int>(singleton),
      'stock': serializer.toJson<int>(stock),
      'bag': serializer.toJson<int>(bag),
      'slots': serializer.toJson<int>(slots),
      'last_day': serializer.toJson<int>(lastDay),
    };
  }

  Supply copyWith({
    int? singleton,
    int? stock,
    int? bag,
    int? slots,
    int? lastDay,
  }) => Supply(
    singleton: singleton ?? this.singleton,
    stock: stock ?? this.stock,
    bag: bag ?? this.bag,
    slots: slots ?? this.slots,
    lastDay: lastDay ?? this.lastDay,
  );
  Supply copyWithCompanion(SuppliesCompanion data) {
    return Supply(
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      stock: data.stock.present ? data.stock.value : this.stock,
      bag: data.bag.present ? data.bag.value : this.bag,
      slots: data.slots.present ? data.slots.value : this.slots,
      lastDay: data.lastDay.present ? data.lastDay.value : this.lastDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supply(')
          ..write('singleton: $singleton, ')
          ..write('stock: $stock, ')
          ..write('bag: $bag, ')
          ..write('slots: $slots, ')
          ..write('lastDay: $lastDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(singleton, stock, bag, slots, lastDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supply &&
          other.singleton == this.singleton &&
          other.stock == this.stock &&
          other.bag == this.bag &&
          other.slots == this.slots &&
          other.lastDay == this.lastDay);
}

class SuppliesCompanion extends UpdateCompanion<Supply> {
  final Value<int> singleton;
  final Value<int> stock;
  final Value<int> bag;
  final Value<int> slots;
  final Value<int> lastDay;
  const SuppliesCompanion({
    this.singleton = const Value.absent(),
    this.stock = const Value.absent(),
    this.bag = const Value.absent(),
    this.slots = const Value.absent(),
    this.lastDay = const Value.absent(),
  });
  SuppliesCompanion.insert({
    this.singleton = const Value.absent(),
    required int stock,
    required int bag,
    required int slots,
    required int lastDay,
  }) : stock = Value(stock),
       bag = Value(bag),
       slots = Value(slots),
       lastDay = Value(lastDay);
  static Insertable<Supply> custom({
    Expression<int>? singleton,
    Expression<int>? stock,
    Expression<int>? bag,
    Expression<int>? slots,
    Expression<int>? lastDay,
  }) {
    return RawValuesInsertable({
      if (singleton != null) 'singleton': singleton,
      if (stock != null) 'stock': stock,
      if (bag != null) 'bag': bag,
      if (slots != null) 'slots': slots,
      if (lastDay != null) 'last_day': lastDay,
    });
  }

  SuppliesCompanion copyWith({
    Value<int>? singleton,
    Value<int>? stock,
    Value<int>? bag,
    Value<int>? slots,
    Value<int>? lastDay,
  }) {
    return SuppliesCompanion(
      singleton: singleton ?? this.singleton,
      stock: stock ?? this.stock,
      bag: bag ?? this.bag,
      slots: slots ?? this.slots,
      lastDay: lastDay ?? this.lastDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (stock.present) {
      map['stock'] = Variable<int>(stock.value);
    }
    if (bag.present) {
      map['bag'] = Variable<int>(bag.value);
    }
    if (slots.present) {
      map['slots'] = Variable<int>(slots.value);
    }
    if (lastDay.present) {
      map['last_day'] = Variable<int>(lastDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuppliesCompanion(')
          ..write('singleton: $singleton, ')
          ..write('stock: $stock, ')
          ..write('bag: $bag, ')
          ..write('slots: $slots, ')
          ..write('lastDay: $lastDay')
          ..write(')'))
        .toString();
  }
}

class TransferKeys extends Table with TableInfo<TransferKeys, TransferKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TransferKeys(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transfer_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransferKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  TransferKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransferKey(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  TransferKeys createAlias(String alias) {
    return TransferKeys(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TransferKey extends DataClass implements Insertable<TransferKey> {
  final String name;
  final String value;
  const TransferKey({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  TransferKeysCompanion toCompanion(bool nullToAbsent) {
    return TransferKeysCompanion(name: Value(name), value: Value(value));
  }

  factory TransferKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransferKey(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  TransferKey copyWith({String? name, String? value}) =>
      TransferKey(name: name ?? this.name, value: value ?? this.value);
  TransferKey copyWithCompanion(TransferKeysCompanion data) {
    return TransferKey(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransferKey(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransferKey &&
          other.name == this.name &&
          other.value == this.value);
}

class TransferKeysCompanion extends UpdateCompanion<TransferKey> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const TransferKeysCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransferKeysCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<TransferKey> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransferKeysCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return TransferKeysCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('TransferKeysCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Transfers extends Table with TableInfo<Transfers, Transfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Transfers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _peerMeta = const VerificationMeta('peer');
  late final GeneratedColumn<String> peer = GeneratedColumn<String>(
    'peer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _digestMeta = const VerificationMeta('digest');
  late final GeneratedColumn<String> digest = GeneratedColumn<String>(
    'digest',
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
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<Uint8List> payload = GeneratedColumn<Uint8List>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    peer,
    item,
    digest,
    phase,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transfer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('peer')) {
      context.handle(
        _peerMeta,
        peer.isAcceptableOrUnknown(data['peer']!, _peerMeta),
      );
    } else if (isInserting) {
      context.missing(_peerMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('digest')) {
      context.handle(
        _digestMeta,
        digest.isAcceptableOrUnknown(data['digest']!, _digestMeta),
      );
    } else if (isInserting) {
      context.missing(_digestMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transfer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      peer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      digest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}digest'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}payload'],
      ),
    );
  }

  @override
  Transfers createAlias(String alias) {
    return Transfers(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Transfer extends DataClass implements Insertable<Transfer> {
  final String id;
  final String peer;
  final String item;
  final String digest;
  final String phase;
  final Uint8List? payload;
  const Transfer({
    required this.id,
    required this.peer,
    required this.item,
    required this.digest,
    required this.phase,
    this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['peer'] = Variable<String>(peer);
    map['item'] = Variable<String>(item);
    map['digest'] = Variable<String>(digest);
    map['phase'] = Variable<String>(phase);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<Uint8List>(payload);
    }
    return map;
  }

  TransfersCompanion toCompanion(bool nullToAbsent) {
    return TransfersCompanion(
      id: Value(id),
      peer: Value(peer),
      item: Value(item),
      digest: Value(digest),
      phase: Value(phase),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
    );
  }

  factory Transfer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transfer(
      id: serializer.fromJson<String>(json['id']),
      peer: serializer.fromJson<String>(json['peer']),
      item: serializer.fromJson<String>(json['item']),
      digest: serializer.fromJson<String>(json['digest']),
      phase: serializer.fromJson<String>(json['phase']),
      payload: serializer.fromJson<Uint8List?>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'peer': serializer.toJson<String>(peer),
      'item': serializer.toJson<String>(item),
      'digest': serializer.toJson<String>(digest),
      'phase': serializer.toJson<String>(phase),
      'payload': serializer.toJson<Uint8List?>(payload),
    };
  }

  Transfer copyWith({
    String? id,
    String? peer,
    String? item,
    String? digest,
    String? phase,
    Value<Uint8List?> payload = const Value.absent(),
  }) => Transfer(
    id: id ?? this.id,
    peer: peer ?? this.peer,
    item: item ?? this.item,
    digest: digest ?? this.digest,
    phase: phase ?? this.phase,
    payload: payload.present ? payload.value : this.payload,
  );
  Transfer copyWithCompanion(TransfersCompanion data) {
    return Transfer(
      id: data.id.present ? data.id.value : this.id,
      peer: data.peer.present ? data.peer.value : this.peer,
      item: data.item.present ? data.item.value : this.item,
      digest: data.digest.present ? data.digest.value : this.digest,
      phase: data.phase.present ? data.phase.value : this.phase,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transfer(')
          ..write('id: $id, ')
          ..write('peer: $peer, ')
          ..write('item: $item, ')
          ..write('digest: $digest, ')
          ..write('phase: $phase, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    peer,
    item,
    digest,
    phase,
    $driftBlobEquality.hash(payload),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transfer &&
          other.id == this.id &&
          other.peer == this.peer &&
          other.item == this.item &&
          other.digest == this.digest &&
          other.phase == this.phase &&
          $driftBlobEquality.equals(other.payload, this.payload));
}

class TransfersCompanion extends UpdateCompanion<Transfer> {
  final Value<String> id;
  final Value<String> peer;
  final Value<String> item;
  final Value<String> digest;
  final Value<String> phase;
  final Value<Uint8List?> payload;
  final Value<int> rowid;
  const TransfersCompanion({
    this.id = const Value.absent(),
    this.peer = const Value.absent(),
    this.item = const Value.absent(),
    this.digest = const Value.absent(),
    this.phase = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransfersCompanion.insert({
    required String id,
    required String peer,
    required String item,
    required String digest,
    required String phase,
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       peer = Value(peer),
       item = Value(item),
       digest = Value(digest),
       phase = Value(phase);
  static Insertable<Transfer> custom({
    Expression<String>? id,
    Expression<String>? peer,
    Expression<String>? item,
    Expression<String>? digest,
    Expression<String>? phase,
    Expression<Uint8List>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (peer != null) 'peer': peer,
      if (item != null) 'item': item,
      if (digest != null) 'digest': digest,
      if (phase != null) 'phase': phase,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransfersCompanion copyWith({
    Value<String>? id,
    Value<String>? peer,
    Value<String>? item,
    Value<String>? digest,
    Value<String>? phase,
    Value<Uint8List?>? payload,
    Value<int>? rowid,
  }) {
    return TransfersCompanion(
      id: id ?? this.id,
      peer: peer ?? this.peer,
      item: item ?? this.item,
      digest: digest ?? this.digest,
      phase: phase ?? this.phase,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (peer.present) {
      map['peer'] = Variable<String>(peer.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (digest.present) {
      map['digest'] = Variable<String>(digest.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (payload.present) {
      map['payload'] = Variable<Uint8List>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransfersCompanion(')
          ..write('id: $id, ')
          ..write('peer: $peer, ')
          ..write('item: $item, ')
          ..write('digest: $digest, ')
          ..write('phase: $phase, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class BookPages extends Table with TableInfo<BookPages, BookPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BookPages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES albums(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _pageNoMeta = const VerificationMeta('pageNo');
  late final GeneratedColumn<int> pageNo = GeneratedColumn<int>(
    'page_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (page_no >= 0)',
  );
  static const VerificationMeta _layoutMeta = const VerificationMeta('layout');
  late final GeneratedColumn<String> layout = GeneratedColumn<String>(
    'layout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (layout IN (\'single\', \'pair\', \'trio\'))',
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [albumId, pageNo, layout, caption];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookPage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('page_no')) {
      context.handle(
        _pageNoMeta,
        pageNo.isAcceptableOrUnknown(data['page_no']!, _pageNoMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNoMeta);
    }
    if (data.containsKey('layout')) {
      context.handle(
        _layoutMeta,
        layout.isAcceptableOrUnknown(data['layout']!, _layoutMeta),
      );
    } else if (isInserting) {
      context.missing(_layoutMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    } else if (isInserting) {
      context.missing(_captionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId, pageNo};
  @override
  BookPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookPage(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      pageNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_no'],
      )!,
      layout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layout'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
    );
  }

  @override
  BookPages createAlias(String alias) {
    return BookPages(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (album_id, page_no)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class BookPage extends DataClass implements Insertable<BookPage> {
  final String albumId;
  final int pageNo;
  final String layout;
  final String caption;
  const BookPage({
    required this.albumId,
    required this.pageNo,
    required this.layout,
    required this.caption,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['page_no'] = Variable<int>(pageNo);
    map['layout'] = Variable<String>(layout);
    map['caption'] = Variable<String>(caption);
    return map;
  }

  BookPagesCompanion toCompanion(bool nullToAbsent) {
    return BookPagesCompanion(
      albumId: Value(albumId),
      pageNo: Value(pageNo),
      layout: Value(layout),
      caption: Value(caption),
    );
  }

  factory BookPage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookPage(
      albumId: serializer.fromJson<String>(json['album_id']),
      pageNo: serializer.fromJson<int>(json['page_no']),
      layout: serializer.fromJson<String>(json['layout']),
      caption: serializer.fromJson<String>(json['caption']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'album_id': serializer.toJson<String>(albumId),
      'page_no': serializer.toJson<int>(pageNo),
      'layout': serializer.toJson<String>(layout),
      'caption': serializer.toJson<String>(caption),
    };
  }

  BookPage copyWith({
    String? albumId,
    int? pageNo,
    String? layout,
    String? caption,
  }) => BookPage(
    albumId: albumId ?? this.albumId,
    pageNo: pageNo ?? this.pageNo,
    layout: layout ?? this.layout,
    caption: caption ?? this.caption,
  );
  BookPage copyWithCompanion(BookPagesCompanion data) {
    return BookPage(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      pageNo: data.pageNo.present ? data.pageNo.value : this.pageNo,
      layout: data.layout.present ? data.layout.value : this.layout,
      caption: data.caption.present ? data.caption.value : this.caption,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookPage(')
          ..write('albumId: $albumId, ')
          ..write('pageNo: $pageNo, ')
          ..write('layout: $layout, ')
          ..write('caption: $caption')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(albumId, pageNo, layout, caption);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookPage &&
          other.albumId == this.albumId &&
          other.pageNo == this.pageNo &&
          other.layout == this.layout &&
          other.caption == this.caption);
}

class BookPagesCompanion extends UpdateCompanion<BookPage> {
  final Value<String> albumId;
  final Value<int> pageNo;
  final Value<String> layout;
  final Value<String> caption;
  final Value<int> rowid;
  const BookPagesCompanion({
    this.albumId = const Value.absent(),
    this.pageNo = const Value.absent(),
    this.layout = const Value.absent(),
    this.caption = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookPagesCompanion.insert({
    required String albumId,
    required int pageNo,
    required String layout,
    required String caption,
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       pageNo = Value(pageNo),
       layout = Value(layout),
       caption = Value(caption);
  static Insertable<BookPage> custom({
    Expression<String>? albumId,
    Expression<int>? pageNo,
    Expression<String>? layout,
    Expression<String>? caption,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (pageNo != null) 'page_no': pageNo,
      if (layout != null) 'layout': layout,
      if (caption != null) 'caption': caption,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookPagesCompanion copyWith({
    Value<String>? albumId,
    Value<int>? pageNo,
    Value<String>? layout,
    Value<String>? caption,
    Value<int>? rowid,
  }) {
    return BookPagesCompanion(
      albumId: albumId ?? this.albumId,
      pageNo: pageNo ?? this.pageNo,
      layout: layout ?? this.layout,
      caption: caption ?? this.caption,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (pageNo.present) {
      map['page_no'] = Variable<int>(pageNo.value);
    }
    if (layout.present) {
      map['layout'] = Variable<String>(layout.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookPagesCompanion(')
          ..write('albumId: $albumId, ')
          ..write('pageNo: $pageNo, ')
          ..write('layout: $layout, ')
          ..write('caption: $caption, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class BookSlots extends Table with TableInfo<BookSlots, BookSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BookSlots(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pageNoMeta = const VerificationMeta('pageNo');
  late final GeneratedColumn<int> pageNo = GeneratedColumn<int>(
    'page_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (position BETWEEN 0 AND 2)',
  );
  static const VerificationMeta _printIdMeta = const VerificationMeta(
    'printId',
  );
  late final GeneratedColumn<String> printId = GeneratedColumn<String>(
    'print_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES prints(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [albumId, pageNo, position, printId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('page_no')) {
      context.handle(
        _pageNoMeta,
        pageNo.isAcceptableOrUnknown(data['page_no']!, _pageNoMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNoMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('print_id')) {
      context.handle(
        _printIdMeta,
        printId.isAcceptableOrUnknown(data['print_id']!, _printIdMeta),
      );
    } else if (isInserting) {
      context.missing(_printIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId, pageNo, position};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {albumId, pageNo, printId},
  ];
  @override
  BookSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookSlot(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      pageNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_no'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      printId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}print_id'],
      )!,
    );
  }

  @override
  BookSlots createAlias(String alias) {
    return BookSlots(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (album_id, page_no, position)',
    'UNIQUE (album_id, page_no, print_id)',
    'FOREIGN KEY (album_id, page_no) REFERENCES book_pages(album_id, page_no) ON DELETE CASCADE',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class BookSlot extends DataClass implements Insertable<BookSlot> {
  final String albumId;
  final int pageNo;
  final int position;
  final String printId;
  const BookSlot({
    required this.albumId,
    required this.pageNo,
    required this.position,
    required this.printId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['page_no'] = Variable<int>(pageNo);
    map['position'] = Variable<int>(position);
    map['print_id'] = Variable<String>(printId);
    return map;
  }

  BookSlotsCompanion toCompanion(bool nullToAbsent) {
    return BookSlotsCompanion(
      albumId: Value(albumId),
      pageNo: Value(pageNo),
      position: Value(position),
      printId: Value(printId),
    );
  }

  factory BookSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookSlot(
      albumId: serializer.fromJson<String>(json['album_id']),
      pageNo: serializer.fromJson<int>(json['page_no']),
      position: serializer.fromJson<int>(json['position']),
      printId: serializer.fromJson<String>(json['print_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'album_id': serializer.toJson<String>(albumId),
      'page_no': serializer.toJson<int>(pageNo),
      'position': serializer.toJson<int>(position),
      'print_id': serializer.toJson<String>(printId),
    };
  }

  BookSlot copyWith({
    String? albumId,
    int? pageNo,
    int? position,
    String? printId,
  }) => BookSlot(
    albumId: albumId ?? this.albumId,
    pageNo: pageNo ?? this.pageNo,
    position: position ?? this.position,
    printId: printId ?? this.printId,
  );
  BookSlot copyWithCompanion(BookSlotsCompanion data) {
    return BookSlot(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      pageNo: data.pageNo.present ? data.pageNo.value : this.pageNo,
      position: data.position.present ? data.position.value : this.position,
      printId: data.printId.present ? data.printId.value : this.printId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookSlot(')
          ..write('albumId: $albumId, ')
          ..write('pageNo: $pageNo, ')
          ..write('position: $position, ')
          ..write('printId: $printId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(albumId, pageNo, position, printId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookSlot &&
          other.albumId == this.albumId &&
          other.pageNo == this.pageNo &&
          other.position == this.position &&
          other.printId == this.printId);
}

class BookSlotsCompanion extends UpdateCompanion<BookSlot> {
  final Value<String> albumId;
  final Value<int> pageNo;
  final Value<int> position;
  final Value<String> printId;
  final Value<int> rowid;
  const BookSlotsCompanion({
    this.albumId = const Value.absent(),
    this.pageNo = const Value.absent(),
    this.position = const Value.absent(),
    this.printId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookSlotsCompanion.insert({
    required String albumId,
    required int pageNo,
    required int position,
    required String printId,
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       pageNo = Value(pageNo),
       position = Value(position),
       printId = Value(printId);
  static Insertable<BookSlot> custom({
    Expression<String>? albumId,
    Expression<int>? pageNo,
    Expression<int>? position,
    Expression<String>? printId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (pageNo != null) 'page_no': pageNo,
      if (position != null) 'position': position,
      if (printId != null) 'print_id': printId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookSlotsCompanion copyWith({
    Value<String>? albumId,
    Value<int>? pageNo,
    Value<int>? position,
    Value<String>? printId,
    Value<int>? rowid,
  }) {
    return BookSlotsCompanion(
      albumId: albumId ?? this.albumId,
      pageNo: pageNo ?? this.pageNo,
      position: position ?? this.position,
      printId: printId ?? this.printId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (pageNo.present) {
      map['page_no'] = Variable<int>(pageNo.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (printId.present) {
      map['print_id'] = Variable<String>(printId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookSlotsCompanion(')
          ..write('albumId: $albumId, ')
          ..write('pageNo: $pageNo, ')
          ..write('position: $position, ')
          ..write('printId: $printId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CameraCabinet extends Table
    with TableInfo<CameraCabinet, CameraCabinetData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CameraCabinet(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (singleton = 1)',
  );
  static const VerificationMeta _unlockedMeta = const VerificationMeta(
    'unlocked',
  );
  late final GeneratedColumn<int> unlocked = GeneratedColumn<int>(
    'unlocked',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (unlocked IN (0, 1))',
  );
  static const VerificationMeta _pocket90Meta = const VerificationMeta(
    'pocket90',
  );
  late final GeneratedColumn<int> pocket90 = GeneratedColumn<int>(
    'pocket90',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (pocket90 IN (0, 1) AND pocket90 <= unlocked)',
  );
  static const VerificationMeta _nextBangkokMeta = const VerificationMeta(
    'nextBangkok',
  );
  late final GeneratedColumn<int> nextBangkok = GeneratedColumn<int>(
    'next_bangkok',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (next_bangkok IN (0, 1) AND next_bangkok <= unlocked)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    singleton,
    unlocked,
    pocket90,
    nextBangkok,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'camera_cabinet';
  @override
  VerificationContext validateIntegrity(
    Insertable<CameraCabinetData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    }
    if (data.containsKey('unlocked')) {
      context.handle(
        _unlockedMeta,
        unlocked.isAcceptableOrUnknown(data['unlocked']!, _unlockedMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedMeta);
    }
    if (data.containsKey('pocket90')) {
      context.handle(
        _pocket90Meta,
        pocket90.isAcceptableOrUnknown(data['pocket90']!, _pocket90Meta),
      );
    } else if (isInserting) {
      context.missing(_pocket90Meta);
    }
    if (data.containsKey('next_bangkok')) {
      context.handle(
        _nextBangkokMeta,
        nextBangkok.isAcceptableOrUnknown(
          data['next_bangkok']!,
          _nextBangkokMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextBangkokMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {singleton};
  @override
  CameraCabinetData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CameraCabinetData(
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      unlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked'],
      )!,
      pocket90: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pocket90'],
      )!,
      nextBangkok: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_bangkok'],
      )!,
    );
  }

  @override
  CameraCabinet createAlias(String alias) {
    return CameraCabinet(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class CameraCabinetData extends DataClass
    implements Insertable<CameraCabinetData> {
  final int singleton;
  final int unlocked;
  final int pocket90;
  final int nextBangkok;
  const CameraCabinetData({
    required this.singleton,
    required this.unlocked,
    required this.pocket90,
    required this.nextBangkok,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['singleton'] = Variable<int>(singleton);
    map['unlocked'] = Variable<int>(unlocked);
    map['pocket90'] = Variable<int>(pocket90);
    map['next_bangkok'] = Variable<int>(nextBangkok);
    return map;
  }

  CameraCabinetCompanion toCompanion(bool nullToAbsent) {
    return CameraCabinetCompanion(
      singleton: Value(singleton),
      unlocked: Value(unlocked),
      pocket90: Value(pocket90),
      nextBangkok: Value(nextBangkok),
    );
  }

  factory CameraCabinetData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CameraCabinetData(
      singleton: serializer.fromJson<int>(json['singleton']),
      unlocked: serializer.fromJson<int>(json['unlocked']),
      pocket90: serializer.fromJson<int>(json['pocket90']),
      nextBangkok: serializer.fromJson<int>(json['next_bangkok']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'singleton': serializer.toJson<int>(singleton),
      'unlocked': serializer.toJson<int>(unlocked),
      'pocket90': serializer.toJson<int>(pocket90),
      'next_bangkok': serializer.toJson<int>(nextBangkok),
    };
  }

  CameraCabinetData copyWith({
    int? singleton,
    int? unlocked,
    int? pocket90,
    int? nextBangkok,
  }) => CameraCabinetData(
    singleton: singleton ?? this.singleton,
    unlocked: unlocked ?? this.unlocked,
    pocket90: pocket90 ?? this.pocket90,
    nextBangkok: nextBangkok ?? this.nextBangkok,
  );
  CameraCabinetData copyWithCompanion(CameraCabinetCompanion data) {
    return CameraCabinetData(
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      unlocked: data.unlocked.present ? data.unlocked.value : this.unlocked,
      pocket90: data.pocket90.present ? data.pocket90.value : this.pocket90,
      nextBangkok: data.nextBangkok.present
          ? data.nextBangkok.value
          : this.nextBangkok,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CameraCabinetData(')
          ..write('singleton: $singleton, ')
          ..write('unlocked: $unlocked, ')
          ..write('pocket90: $pocket90, ')
          ..write('nextBangkok: $nextBangkok')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(singleton, unlocked, pocket90, nextBangkok);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CameraCabinetData &&
          other.singleton == this.singleton &&
          other.unlocked == this.unlocked &&
          other.pocket90 == this.pocket90 &&
          other.nextBangkok == this.nextBangkok);
}

class CameraCabinetCompanion extends UpdateCompanion<CameraCabinetData> {
  final Value<int> singleton;
  final Value<int> unlocked;
  final Value<int> pocket90;
  final Value<int> nextBangkok;
  const CameraCabinetCompanion({
    this.singleton = const Value.absent(),
    this.unlocked = const Value.absent(),
    this.pocket90 = const Value.absent(),
    this.nextBangkok = const Value.absent(),
  });
  CameraCabinetCompanion.insert({
    this.singleton = const Value.absent(),
    required int unlocked,
    required int pocket90,
    required int nextBangkok,
  }) : unlocked = Value(unlocked),
       pocket90 = Value(pocket90),
       nextBangkok = Value(nextBangkok);
  static Insertable<CameraCabinetData> custom({
    Expression<int>? singleton,
    Expression<int>? unlocked,
    Expression<int>? pocket90,
    Expression<int>? nextBangkok,
  }) {
    return RawValuesInsertable({
      if (singleton != null) 'singleton': singleton,
      if (unlocked != null) 'unlocked': unlocked,
      if (pocket90 != null) 'pocket90': pocket90,
      if (nextBangkok != null) 'next_bangkok': nextBangkok,
    });
  }

  CameraCabinetCompanion copyWith({
    Value<int>? singleton,
    Value<int>? unlocked,
    Value<int>? pocket90,
    Value<int>? nextBangkok,
  }) {
    return CameraCabinetCompanion(
      singleton: singleton ?? this.singleton,
      unlocked: unlocked ?? this.unlocked,
      pocket90: pocket90 ?? this.pocket90,
      nextBangkok: nextBangkok ?? this.nextBangkok,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (unlocked.present) {
      map['unlocked'] = Variable<int>(unlocked.value);
    }
    if (pocket90.present) {
      map['pocket90'] = Variable<int>(pocket90.value);
    }
    if (nextBangkok.present) {
      map['next_bangkok'] = Variable<int>(nextBangkok.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CameraCabinetCompanion(')
          ..write('singleton: $singleton, ')
          ..write('unlocked: $unlocked, ')
          ..write('pocket90: $pocket90, ')
          ..write('nextBangkok: $nextBangkok')
          ..write(')'))
        .toString();
  }
}

class BangkokRolls extends Table with TableInfo<BangkokRolls, BangkokRoll> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BangkokRolls(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rollIdMeta = const VerificationMeta('rollId');
  late final GeneratedColumn<String> rollId = GeneratedColumn<String>(
    'roll_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY REFERENCES rolls(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [rollId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bangkok_rolls';
  @override
  VerificationContext validateIntegrity(
    Insertable<BangkokRoll> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rollId};
  @override
  BangkokRoll map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BangkokRoll(
      rollId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roll_id'],
      )!,
    );
  }

  @override
  BangkokRolls createAlias(String alias) {
    return BangkokRolls(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class BangkokRoll extends DataClass implements Insertable<BangkokRoll> {
  final String rollId;
  const BangkokRoll({required this.rollId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['roll_id'] = Variable<String>(rollId);
    return map;
  }

  BangkokRollsCompanion toCompanion(bool nullToAbsent) {
    return BangkokRollsCompanion(rollId: Value(rollId));
  }

  factory BangkokRoll.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BangkokRoll(rollId: serializer.fromJson<String>(json['roll_id']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'roll_id': serializer.toJson<String>(rollId)};
  }

  BangkokRoll copyWith({String? rollId}) =>
      BangkokRoll(rollId: rollId ?? this.rollId);
  BangkokRoll copyWithCompanion(BangkokRollsCompanion data) {
    return BangkokRoll(
      rollId: data.rollId.present ? data.rollId.value : this.rollId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BangkokRoll(')
          ..write('rollId: $rollId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => rollId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BangkokRoll && other.rollId == this.rollId);
}

class BangkokRollsCompanion extends UpdateCompanion<BangkokRoll> {
  final Value<String> rollId;
  final Value<int> rowid;
  const BangkokRollsCompanion({
    this.rollId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BangkokRollsCompanion.insert({
    required String rollId,
    this.rowid = const Value.absent(),
  }) : rollId = Value(rollId);
  static Insertable<BangkokRoll> custom({
    Expression<String>? rollId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rollId != null) 'roll_id': rollId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BangkokRollsCompanion copyWith({Value<String>? rollId, Value<int>? rowid}) {
    return BangkokRollsCompanion(
      rollId: rollId ?? this.rollId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rollId.present) {
      map['roll_id'] = Variable<String>(rollId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BangkokRollsCompanion(')
          ..write('rollId: $rollId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class BangkokCovers extends Table with TableInfo<BangkokCovers, BangkokCover> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BangkokCovers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY REFERENCES albums(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [albumId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bangkok_covers';
  @override
  VerificationContext validateIntegrity(
    Insertable<BangkokCover> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId};
  @override
  BangkokCover map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BangkokCover(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
    );
  }

  @override
  BangkokCovers createAlias(String alias) {
    return BangkokCovers(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class BangkokCover extends DataClass implements Insertable<BangkokCover> {
  final String albumId;
  const BangkokCover({required this.albumId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    return map;
  }

  BangkokCoversCompanion toCompanion(bool nullToAbsent) {
    return BangkokCoversCompanion(albumId: Value(albumId));
  }

  factory BangkokCover.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BangkokCover(albumId: serializer.fromJson<String>(json['album_id']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'album_id': serializer.toJson<String>(albumId)};
  }

  BangkokCover copyWith({String? albumId}) =>
      BangkokCover(albumId: albumId ?? this.albumId);
  BangkokCover copyWithCompanion(BangkokCoversCompanion data) {
    return BangkokCover(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BangkokCover(')
          ..write('albumId: $albumId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => albumId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BangkokCover && other.albumId == this.albumId);
}

class BangkokCoversCompanion extends UpdateCompanion<BangkokCover> {
  final Value<String> albumId;
  final Value<int> rowid;
  const BangkokCoversCompanion({
    this.albumId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BangkokCoversCompanion.insert({
    required String albumId,
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId);
  static Insertable<BangkokCover> custom({
    Expression<String>? albumId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BangkokCoversCompanion copyWith({Value<String>? albumId, Value<int>? rowid}) {
    return BangkokCoversCompanion(
      albumId: albumId ?? this.albumId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BangkokCoversCompanion(')
          ..write('albumId: $albumId, ')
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
  late final Supplies supplies = Supplies(this);
  late final TransferKeys transferKeys = TransferKeys(this);
  late final Transfers transfers = Transfers(this);
  late final Index outgoingItem = Index(
    'outgoing_item',
    'CREATE UNIQUE INDEX outgoing_item ON transfers (item) WHERE phase = \'sending\'',
  );
  late final BookPages bookPages = BookPages(this);
  late final BookSlots bookSlots = BookSlots(this);
  late final Index slotsByPrint = Index(
    'slots_by_print',
    'CREATE INDEX slots_by_print ON book_slots (print_id)',
  );
  late final CameraCabinet cameraCabinet = CameraCabinet(this);
  late final BangkokRolls bangkokRolls = BangkokRolls(this);
  late final BangkokCovers bangkokCovers = BangkokCovers(this);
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
    supplies,
    transferKeys,
    transfers,
    outgoingItem,
    bookPages,
    bookSlots,
    slotsByPrint,
    cameraCabinet,
    bangkokRolls,
    bangkokCovers,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'albums',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('book_pages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'prints',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('book_slots', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'book_pages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('book_slots', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rolls',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bangkok_rolls', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'albums',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bangkok_covers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $RollsCreateCompanionBuilder = RollsCompanion Function({
  required String id,
  required String state,
  Value<int?> submittedUs,
  Value<int?> readyUs,
  Value<String> label,
  Value<int?> openAtUs,
  Value<String> letter,
  Value<int> rowid,
});
typedef $RollsUpdateCompanionBuilder = RollsCompanion Function({
  Value<String> id,
  Value<String> state,
  Value<int?> submittedUs,
  Value<int?> readyUs,
  Value<String> label,
  Value<int?> openAtUs,
  Value<String> letter,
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

  static MultiTypedResultKey<BangkokRolls, List<BangkokRoll>>
  _bangkokRollsRefsTable(_$LabDatabase db) => MultiTypedResultKey.fromTable(
    db.bangkokRolls,
    aliasName: 'rolls__id__bangkok_rolls__roll_id',
  );

  $BangkokRollsProcessedTableManager get bangkokRollsRefs {
    final manager = $BangkokRollsTableManager(
      $_db,
      $_db.bangkokRolls,
    ).filter((f) => f.rollId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bangkokRollsRefsTable($_db));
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openAtUs => $composableBuilder(
    column: $table.openAtUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get letter => $composableBuilder(
    column: $table.letter,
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

  Expression<bool> bangkokRollsRefs(
    Expression<bool> Function($BangkokRollsFilterComposer f) f,
  ) {
    final $BangkokRollsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bangkokRolls,
      getReferencedColumn: (t) => t.rollId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BangkokRollsFilterComposer(
            $db: $db,
            $table: $db.bangkokRolls,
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openAtUs => $composableBuilder(
    column: $table.openAtUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get letter => $composableBuilder(
    column: $table.letter,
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

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get openAtUs =>
      $composableBuilder(column: $table.openAtUs, builder: (column) => column);

  GeneratedColumn<String> get letter =>
      $composableBuilder(column: $table.letter, builder: (column) => column);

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

  Expression<T> bangkokRollsRefs<T extends Object>(
    Expression<T> Function($BangkokRollsAnnotationComposer a) f,
  ) {
    final $BangkokRollsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bangkokRolls,
      getReferencedColumn: (t) => t.rollId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BangkokRollsAnnotationComposer(
            $db: $db,
            $table: $db.bangkokRolls,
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
          PrefetchHooks Function({
            bool framesRefs,
            bool envelopesRefs,
            bool bangkokRollsRefs,
          })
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
                Value<String> label = const Value.absent(),
                Value<int?> openAtUs = const Value.absent(),
                Value<String> letter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RollsCompanion(
                id: id,
                state: state,
                submittedUs: submittedUs,
                readyUs: readyUs,
                label: label,
                openAtUs: openAtUs,
                letter: letter,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String state,
                Value<int?> submittedUs = const Value.absent(),
                Value<int?> readyUs = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int?> openAtUs = const Value.absent(),
                Value<String> letter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RollsCompanion.insert(
                id: id,
                state: state,
                submittedUs: submittedUs,
                readyUs: readyUs,
                label: label,
                openAtUs: openAtUs,
                letter: letter,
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
          prefetchHooksCallback:
              ({
                framesRefs = false,
                envelopesRefs = false,
                bangkokRollsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (framesRefs) db.frames,
                    if (envelopesRefs) db.envelopes,
                    if (bangkokRollsRefs) db.bangkokRolls,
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
                          referencedTable: $RollsReferences._framesRefsTable(
                            db,
                          ),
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
                          referencedTable: $RollsReferences._envelopesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $RollsReferences(db, table, p0).envelopesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'roll_id',
                          typedResults: items,
                        ),
                      if (bangkokRollsRefs)
                        await $_getPrefetchedDataByColumns<
                          Roll,
                          Rolls,
                          BangkokRoll,
                          BangkokRolls
                        >(
                          currentTable: table,
                          referencedTable: $RollsReferences
                              ._bangkokRollsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $RollsReferences(db, table, p0).bangkokRollsRefs,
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
      PrefetchHooks Function({
        bool framesRefs,
        bool envelopesRefs,
        bool bangkokRollsRefs,
      })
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
  Value<int> memoryExcluded,
  Value<int> rowid,
});
typedef $AlbumsUpdateCompanionBuilder = AlbumsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<int?> capacity,
  Value<String?> coverId,
  Value<int> memoryExcluded,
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

  static MultiTypedResultKey<BookPages, List<BookPage>> _bookPagesRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bookPages,
    aliasName: 'albums__id__book_pages__album_id',
  );

  $BookPagesProcessedTableManager get bookPagesRefs {
    final manager = $BookPagesTableManager(
      $_db,
      $_db.bookPages,
    ).filter((f) => f.albumId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookPagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<BangkokCovers, List<BangkokCover>>
  _bangkokCoversRefsTable(_$LabDatabase db) => MultiTypedResultKey.fromTable(
    db.bangkokCovers,
    aliasName: 'albums__id__bangkok_covers__album_id',
  );

  $BangkokCoversProcessedTableManager get bangkokCoversRefs {
    final manager = $BangkokCoversTableManager(
      $_db,
      $_db.bangkokCovers,
    ).filter((f) => f.albumId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bangkokCoversRefsTable($_db));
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

  ColumnFilters<int> get memoryExcluded => $composableBuilder(
    column: $table.memoryExcluded,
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

  Expression<bool> bookPagesRefs(
    Expression<bool> Function($BookPagesFilterComposer f) f,
  ) {
    final $BookPagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookPages,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BookPagesFilterComposer(
            $db: $db,
            $table: $db.bookPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bangkokCoversRefs(
    Expression<bool> Function($BangkokCoversFilterComposer f) f,
  ) {
    final $BangkokCoversFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bangkokCovers,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BangkokCoversFilterComposer(
            $db: $db,
            $table: $db.bangkokCovers,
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

  ColumnOrderings<int> get memoryExcluded => $composableBuilder(
    column: $table.memoryExcluded,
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

  GeneratedColumn<int> get memoryExcluded => $composableBuilder(
    column: $table.memoryExcluded,
    builder: (column) => column,
  );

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

  Expression<T> bookPagesRefs<T extends Object>(
    Expression<T> Function($BookPagesAnnotationComposer a) f,
  ) {
    final $BookPagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookPages,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BookPagesAnnotationComposer(
            $db: $db,
            $table: $db.bookPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bangkokCoversRefs<T extends Object>(
    Expression<T> Function($BangkokCoversAnnotationComposer a) f,
  ) {
    final $BangkokCoversAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bangkokCovers,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BangkokCoversAnnotationComposer(
            $db: $db,
            $table: $db.bangkokCovers,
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
          PrefetchHooks Function({
            bool printsRefs,
            bool bookPagesRefs,
            bool bangkokCoversRefs,
          })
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
                Value<int> memoryExcluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion(
                id: id,
                title: title,
                capacity: capacity,
                coverId: coverId,
                memoryExcluded: memoryExcluded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<int?> capacity = const Value.absent(),
                Value<String?> coverId = const Value.absent(),
                Value<int> memoryExcluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion.insert(
                id: id,
                title: title,
                capacity: capacity,
                coverId: coverId,
                memoryExcluded: memoryExcluded,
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
          prefetchHooksCallback:
              ({
                printsRefs = false,
                bookPagesRefs = false,
                bangkokCoversRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (printsRefs) db.prints,
                    if (bookPagesRefs) db.bookPages,
                    if (bangkokCoversRefs) db.bangkokCovers,
                  ],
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
                          referencedTable: $AlbumsReferences._printsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $AlbumsReferences(db, table, p0).printsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'album_id',
                          typedResults: items,
                        ),
                      if (bookPagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Album,
                          Albums,
                          BookPage,
                          BookPages
                        >(
                          currentTable: table,
                          referencedTable: $AlbumsReferences
                              ._bookPagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $AlbumsReferences(db, table, p0).bookPagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'album_id',
                          typedResults: items,
                        ),
                      if (bangkokCoversRefs)
                        await $_getPrefetchedDataByColumns<
                          Album,
                          Albums,
                          BangkokCover,
                          BangkokCovers
                        >(
                          currentTable: table,
                          referencedTable: $AlbumsReferences
                              ._bangkokCoversRefsTable(db),
                          managerFromTypedResult: (p0) => $AlbumsReferences(
                            db,
                            table,
                            p0,
                          ).bangkokCoversRefs,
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
      PrefetchHooks Function({
        bool printsRefs,
        bool bookPagesRefs,
        bool bangkokCoversRefs,
      })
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
  Value<String> design,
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
  Value<String> design,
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

  static MultiTypedResultKey<BookSlots, List<BookSlot>> _bookSlotsRefsTable(
    _$LabDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bookSlots,
    aliasName: 'prints__id__book_slots__print_id',
  );

  $BookSlotsProcessedTableManager get bookSlotsRefs {
    final manager = $BookSlotsTableManager(
      $_db,
      $_db.bookSlots,
    ).filter((f) => f.printId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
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

  ColumnFilters<String> get design => $composableBuilder(
    column: $table.design,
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

  Expression<bool> bookSlotsRefs(
    Expression<bool> Function($BookSlotsFilterComposer f) f,
  ) {
    final $BookSlotsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookSlots,
      getReferencedColumn: (t) => t.printId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BookSlotsFilterComposer(
            $db: $db,
            $table: $db.bookSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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

  ColumnOrderings<String> get design => $composableBuilder(
    column: $table.design,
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

  GeneratedColumn<String> get design =>
      $composableBuilder(column: $table.design, builder: (column) => column);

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

  Expression<T> bookSlotsRefs<T extends Object>(
    Expression<T> Function($BookSlotsAnnotationComposer a) f,
  ) {
    final $BookSlotsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookSlots,
      getReferencedColumn: (t) => t.printId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BookSlotsAnnotationComposer(
            $db: $db,
            $table: $db.bookSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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
            bool bookSlotsRefs,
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
                Value<String> design = const Value.absent(),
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
                design: design,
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
                Value<String> design = const Value.absent(),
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
                design: design,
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
                bookSlotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (bookSlotsRefs) db.bookSlots],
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
                    return [
                      if (bookSlotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Print,
                          Prints,
                          BookSlot,
                          BookSlots
                        >(
                          currentTable: table,
                          referencedTable: $PrintsReferences
                              ._bookSlotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $PrintsReferences(db, table, p0).bookSlotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'print_id',
                          typedResults: items,
                        ),
                    ];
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
        bool bookSlotsRefs,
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
typedef $SuppliesCreateCompanionBuilder = SuppliesCompanion Function({
  Value<int> singleton,
  required int stock,
  required int bag,
  required int slots,
  required int lastDay,
});
typedef $SuppliesUpdateCompanionBuilder = SuppliesCompanion Function({
  Value<int> singleton,
  Value<int> stock,
  Value<int> bag,
  Value<int> slots,
  Value<int> lastDay,
});

class $SuppliesFilterComposer extends Composer<_$LabDatabase, Supplies> {
  $SuppliesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bag => $composableBuilder(
    column: $table.bag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastDay => $composableBuilder(
    column: $table.lastDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $SuppliesOrderingComposer extends Composer<_$LabDatabase, Supplies> {
  $SuppliesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bag => $composableBuilder(
    column: $table.bag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastDay => $composableBuilder(
    column: $table.lastDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SuppliesAnnotationComposer extends Composer<_$LabDatabase, Supplies> {
  $SuppliesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<int> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<int> get bag =>
      $composableBuilder(column: $table.bag, builder: (column) => column);

  GeneratedColumn<int> get slots =>
      $composableBuilder(column: $table.slots, builder: (column) => column);

  GeneratedColumn<int> get lastDay =>
      $composableBuilder(column: $table.lastDay, builder: (column) => column);
}

class $SuppliesTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Supplies,
          Supply,
          $SuppliesFilterComposer,
          $SuppliesOrderingComposer,
          $SuppliesAnnotationComposer,
          $SuppliesCreateCompanionBuilder,
          $SuppliesUpdateCompanionBuilder,
          (Supply, BaseReferences<_$LabDatabase, Supplies, Supply>),
          Supply,
          PrefetchHooks Function()
        > {
  $SuppliesTableManager(_$LabDatabase db, Supplies table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SuppliesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SuppliesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SuppliesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                Value<int> stock = const Value.absent(),
                Value<int> bag = const Value.absent(),
                Value<int> slots = const Value.absent(),
                Value<int> lastDay = const Value.absent(),
              }) => SuppliesCompanion(
                singleton: singleton,
                stock: stock,
                bag: bag,
                slots: slots,
                lastDay: lastDay,
              ),
          createCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                required int stock,
                required int bag,
                required int slots,
                required int lastDay,
              }) => SuppliesCompanion.insert(
                singleton: singleton,
                stock: stock,
                bag: bag,
                slots: slots,
                lastDay: lastDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Supplies, Supply>(table),
                  BaseReferences<_$LabDatabase, Supplies, Supply>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SuppliesProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Supplies,
      Supply,
      $SuppliesFilterComposer,
      $SuppliesOrderingComposer,
      $SuppliesAnnotationComposer,
      $SuppliesCreateCompanionBuilder,
      $SuppliesUpdateCompanionBuilder,
      (Supply, BaseReferences<_$LabDatabase, Supplies, Supply>),
      Supply,
      PrefetchHooks Function()
    >;
typedef $TransferKeysCreateCompanionBuilder = TransferKeysCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $TransferKeysUpdateCompanionBuilder = TransferKeysCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $TransferKeysFilterComposer
    extends Composer<_$LabDatabase, TransferKeys> {
  $TransferKeysFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $TransferKeysOrderingComposer
    extends Composer<_$LabDatabase, TransferKeys> {
  $TransferKeysOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransferKeysAnnotationComposer
    extends Composer<_$LabDatabase, TransferKeys> {
  $TransferKeysAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $TransferKeysTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          TransferKeys,
          TransferKey,
          $TransferKeysFilterComposer,
          $TransferKeysOrderingComposer,
          $TransferKeysAnnotationComposer,
          $TransferKeysCreateCompanionBuilder,
          $TransferKeysUpdateCompanionBuilder,
          (
            TransferKey,
            BaseReferences<_$LabDatabase, TransferKeys, TransferKey>,
          ),
          TransferKey,
          PrefetchHooks Function()
        > {
  $TransferKeysTableManager(_$LabDatabase db, TransferKeys table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransferKeysFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransferKeysOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransferKeysAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => TransferKeysCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => TransferKeysCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TransferKeys, TransferKey>(table),
                  BaseReferences<_$LabDatabase, TransferKeys, TransferKey>(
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

typedef $TransferKeysProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      TransferKeys,
      TransferKey,
      $TransferKeysFilterComposer,
      $TransferKeysOrderingComposer,
      $TransferKeysAnnotationComposer,
      $TransferKeysCreateCompanionBuilder,
      $TransferKeysUpdateCompanionBuilder,
      (TransferKey, BaseReferences<_$LabDatabase, TransferKeys, TransferKey>),
      TransferKey,
      PrefetchHooks Function()
    >;
typedef $TransfersCreateCompanionBuilder = TransfersCompanion Function({
  required String id,
  required String peer,
  required String item,
  required String digest,
  required String phase,
  Value<Uint8List?> payload,
  Value<int> rowid,
});
typedef $TransfersUpdateCompanionBuilder = TransfersCompanion Function({
  Value<String> id,
  Value<String> peer,
  Value<String> item,
  Value<String> digest,
  Value<String> phase,
  Value<Uint8List?> payload,
  Value<int> rowid,
});

class $TransfersFilterComposer extends Composer<_$LabDatabase, Transfers> {
  $TransfersFilterComposer({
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

  ColumnFilters<String> get peer => $composableBuilder(
    column: $table.peer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $TransfersOrderingComposer extends Composer<_$LabDatabase, Transfers> {
  $TransfersOrderingComposer({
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

  ColumnOrderings<String> get peer => $composableBuilder(
    column: $table.peer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransfersAnnotationComposer extends Composer<_$LabDatabase, Transfers> {
  $TransfersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get peer =>
      $composableBuilder(column: $table.peer, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get digest =>
      $composableBuilder(column: $table.digest, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<Uint8List> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $TransfersTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          Transfers,
          Transfer,
          $TransfersFilterComposer,
          $TransfersOrderingComposer,
          $TransfersAnnotationComposer,
          $TransfersCreateCompanionBuilder,
          $TransfersUpdateCompanionBuilder,
          (Transfer, BaseReferences<_$LabDatabase, Transfers, Transfer>),
          Transfer,
          PrefetchHooks Function()
        > {
  $TransfersTableManager(_$LabDatabase db, Transfers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransfersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransfersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransfersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> peer = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<String> digest = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<Uint8List?> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransfersCompanion(
                id: id,
                peer: peer,
                item: item,
                digest: digest,
                phase: phase,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String peer,
                required String item,
                required String digest,
                required String phase,
                Value<Uint8List?> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransfersCompanion.insert(
                id: id,
                peer: peer,
                item: item,
                digest: digest,
                phase: phase,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Transfers, Transfer>(table),
                  BaseReferences<_$LabDatabase, Transfers, Transfer>(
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

typedef $TransfersProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      Transfers,
      Transfer,
      $TransfersFilterComposer,
      $TransfersOrderingComposer,
      $TransfersAnnotationComposer,
      $TransfersCreateCompanionBuilder,
      $TransfersUpdateCompanionBuilder,
      (Transfer, BaseReferences<_$LabDatabase, Transfers, Transfer>),
      Transfer,
      PrefetchHooks Function()
    >;
typedef $BookPagesCreateCompanionBuilder = BookPagesCompanion Function({
  required String albumId,
  required int pageNo,
  required String layout,
  required String caption,
  Value<int> rowid,
});
typedef $BookPagesUpdateCompanionBuilder = BookPagesCompanion Function({
  Value<String> albumId,
  Value<int> pageNo,
  Value<String> layout,
  Value<String> caption,
  Value<int> rowid,
});

final class $BookPagesReferences
    extends BaseReferences<_$LabDatabase, BookPages, BookPage> {
  $BookPagesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Albums _albumIdTable(_$LabDatabase db) =>
      db.albums.createAlias('book_pages__album_id__albums__id');

  $AlbumsProcessedTableManager get albumId {
    final $_column = $_itemColumn<String>('album_id')!;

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
}

class $BookPagesFilterComposer extends Composer<_$LabDatabase, BookPages> {
  $BookPagesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layout => $composableBuilder(
    column: $table.layout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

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
}

class $BookPagesOrderingComposer extends Composer<_$LabDatabase, BookPages> {
  $BookPagesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layout => $composableBuilder(
    column: $table.layout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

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
}

class $BookPagesAnnotationComposer extends Composer<_$LabDatabase, BookPages> {
  $BookPagesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pageNo =>
      $composableBuilder(column: $table.pageNo, builder: (column) => column);

  GeneratedColumn<String> get layout =>
      $composableBuilder(column: $table.layout, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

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
}

class $BookPagesTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          BookPages,
          BookPage,
          $BookPagesFilterComposer,
          $BookPagesOrderingComposer,
          $BookPagesAnnotationComposer,
          $BookPagesCreateCompanionBuilder,
          $BookPagesUpdateCompanionBuilder,
          (BookPage, $BookPagesReferences),
          BookPage,
          PrefetchHooks Function({bool albumId})
        > {
  $BookPagesTableManager(_$LabDatabase db, BookPages table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BookPagesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BookPagesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BookPagesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumId = const Value.absent(),
                Value<int> pageNo = const Value.absent(),
                Value<String> layout = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookPagesCompanion(
                albumId: albumId,
                pageNo: pageNo,
                layout: layout,
                caption: caption,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required int pageNo,
                required String layout,
                required String caption,
                Value<int> rowid = const Value.absent(),
              }) => BookPagesCompanion.insert(
                albumId: albumId,
                pageNo: pageNo,
                layout: layout,
                caption: caption,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<BookPages, BookPage>(table),
                  $BookPagesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({albumId = false}) {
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
                    if (albumId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.albumId,
                        referencedTable: $BookPagesReferences._albumIdTable(db),
                        referencedColumn: $BookPagesReferences
                            ._albumIdTable(db)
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

typedef $BookPagesProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      BookPages,
      BookPage,
      $BookPagesFilterComposer,
      $BookPagesOrderingComposer,
      $BookPagesAnnotationComposer,
      $BookPagesCreateCompanionBuilder,
      $BookPagesUpdateCompanionBuilder,
      (BookPage, $BookPagesReferences),
      BookPage,
      PrefetchHooks Function({bool albumId})
    >;
typedef $BookSlotsCreateCompanionBuilder = BookSlotsCompanion Function({
  required String albumId,
  required int pageNo,
  required int position,
  required String printId,
  Value<int> rowid,
});
typedef $BookSlotsUpdateCompanionBuilder = BookSlotsCompanion Function({
  Value<String> albumId,
  Value<int> pageNo,
  Value<int> position,
  Value<String> printId,
  Value<int> rowid,
});

final class $BookSlotsReferences
    extends BaseReferences<_$LabDatabase, BookSlots, BookSlot> {
  $BookSlotsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Prints _printIdTable(_$LabDatabase db) =>
      db.prints.createAlias('book_slots__print_id__prints__id');

  $PrintsProcessedTableManager get printId {
    final $_column = $_itemColumn<String>('print_id')!;

    final manager = $PrintsTableManager(
      $_db,
      $_db.prints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_printIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $BookSlotsFilterComposer extends Composer<_$LabDatabase, BookSlots> {
  $BookSlotsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $PrintsFilterComposer get printId {
    final $PrintsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printId,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $BookSlotsOrderingComposer extends Composer<_$LabDatabase, BookSlots> {
  $BookSlotsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $PrintsOrderingComposer get printId {
    final $PrintsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printId,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintsOrderingComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BookSlotsAnnotationComposer extends Composer<_$LabDatabase, BookSlots> {
  $BookSlotsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get albumId =>
      $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<int> get pageNo =>
      $composableBuilder(column: $table.pageNo, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $PrintsAnnotationComposer get printId {
    final $PrintsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printId,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $BookSlotsTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          BookSlots,
          BookSlot,
          $BookSlotsFilterComposer,
          $BookSlotsOrderingComposer,
          $BookSlotsAnnotationComposer,
          $BookSlotsCreateCompanionBuilder,
          $BookSlotsUpdateCompanionBuilder,
          (BookSlot, $BookSlotsReferences),
          BookSlot,
          PrefetchHooks Function({bool printId})
        > {
  $BookSlotsTableManager(_$LabDatabase db, BookSlots table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BookSlotsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BookSlotsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BookSlotsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumId = const Value.absent(),
                Value<int> pageNo = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> printId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookSlotsCompanion(
                albumId: albumId,
                pageNo: pageNo,
                position: position,
                printId: printId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required int pageNo,
                required int position,
                required String printId,
                Value<int> rowid = const Value.absent(),
              }) => BookSlotsCompanion.insert(
                albumId: albumId,
                pageNo: pageNo,
                position: position,
                printId: printId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<BookSlots, BookSlot>(table),
                  $BookSlotsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({printId = false}) {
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
                    if (printId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.printId,
                        referencedTable: $BookSlotsReferences._printIdTable(db),
                        referencedColumn: $BookSlotsReferences
                            ._printIdTable(db)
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

typedef $BookSlotsProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      BookSlots,
      BookSlot,
      $BookSlotsFilterComposer,
      $BookSlotsOrderingComposer,
      $BookSlotsAnnotationComposer,
      $BookSlotsCreateCompanionBuilder,
      $BookSlotsUpdateCompanionBuilder,
      (BookSlot, $BookSlotsReferences),
      BookSlot,
      PrefetchHooks Function({bool printId})
    >;
typedef $CameraCabinetCreateCompanionBuilder = CameraCabinetCompanion Function({
  Value<int> singleton,
  required int unlocked,
  required int pocket90,
  required int nextBangkok,
});
typedef $CameraCabinetUpdateCompanionBuilder = CameraCabinetCompanion Function({
  Value<int> singleton,
  Value<int> unlocked,
  Value<int> pocket90,
  Value<int> nextBangkok,
});

class $CameraCabinetFilterComposer
    extends Composer<_$LabDatabase, CameraCabinet> {
  $CameraCabinetFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlocked => $composableBuilder(
    column: $table.unlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pocket90 => $composableBuilder(
    column: $table.pocket90,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextBangkok => $composableBuilder(
    column: $table.nextBangkok,
    builder: (column) => ColumnFilters(column),
  );
}

class $CameraCabinetOrderingComposer
    extends Composer<_$LabDatabase, CameraCabinet> {
  $CameraCabinetOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlocked => $composableBuilder(
    column: $table.unlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pocket90 => $composableBuilder(
    column: $table.pocket90,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextBangkok => $composableBuilder(
    column: $table.nextBangkok,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CameraCabinetAnnotationComposer
    extends Composer<_$LabDatabase, CameraCabinet> {
  $CameraCabinetAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<int> get unlocked =>
      $composableBuilder(column: $table.unlocked, builder: (column) => column);

  GeneratedColumn<int> get pocket90 =>
      $composableBuilder(column: $table.pocket90, builder: (column) => column);

  GeneratedColumn<int> get nextBangkok => $composableBuilder(
    column: $table.nextBangkok,
    builder: (column) => column,
  );
}

class $CameraCabinetTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          CameraCabinet,
          CameraCabinetData,
          $CameraCabinetFilterComposer,
          $CameraCabinetOrderingComposer,
          $CameraCabinetAnnotationComposer,
          $CameraCabinetCreateCompanionBuilder,
          $CameraCabinetUpdateCompanionBuilder,
          (
            CameraCabinetData,
            BaseReferences<_$LabDatabase, CameraCabinet, CameraCabinetData>,
          ),
          CameraCabinetData,
          PrefetchHooks Function()
        > {
  $CameraCabinetTableManager(_$LabDatabase db, CameraCabinet table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CameraCabinetFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CameraCabinetOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CameraCabinetAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                Value<int> unlocked = const Value.absent(),
                Value<int> pocket90 = const Value.absent(),
                Value<int> nextBangkok = const Value.absent(),
              }) => CameraCabinetCompanion(
                singleton: singleton,
                unlocked: unlocked,
                pocket90: pocket90,
                nextBangkok: nextBangkok,
              ),
          createCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                required int unlocked,
                required int pocket90,
                required int nextBangkok,
              }) => CameraCabinetCompanion.insert(
                singleton: singleton,
                unlocked: unlocked,
                pocket90: pocket90,
                nextBangkok: nextBangkok,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CameraCabinet, CameraCabinetData>(table),
                  BaseReferences<
                    _$LabDatabase,
                    CameraCabinet,
                    CameraCabinetData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CameraCabinetProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      CameraCabinet,
      CameraCabinetData,
      $CameraCabinetFilterComposer,
      $CameraCabinetOrderingComposer,
      $CameraCabinetAnnotationComposer,
      $CameraCabinetCreateCompanionBuilder,
      $CameraCabinetUpdateCompanionBuilder,
      (
        CameraCabinetData,
        BaseReferences<_$LabDatabase, CameraCabinet, CameraCabinetData>,
      ),
      CameraCabinetData,
      PrefetchHooks Function()
    >;
typedef $BangkokRollsCreateCompanionBuilder = BangkokRollsCompanion Function({
  required String rollId,
  Value<int> rowid,
});
typedef $BangkokRollsUpdateCompanionBuilder = BangkokRollsCompanion Function({
  Value<String> rollId,
  Value<int> rowid,
});

final class $BangkokRollsReferences
    extends BaseReferences<_$LabDatabase, BangkokRolls, BangkokRoll> {
  $BangkokRollsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Rolls _rollIdTable(_$LabDatabase db) =>
      db.rolls.createAlias('bangkok_rolls__roll_id__rolls__id');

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

class $BangkokRollsFilterComposer
    extends Composer<_$LabDatabase, BangkokRolls> {
  $BangkokRollsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

class $BangkokRollsOrderingComposer
    extends Composer<_$LabDatabase, BangkokRolls> {
  $BangkokRollsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

class $BangkokRollsAnnotationComposer
    extends Composer<_$LabDatabase, BangkokRolls> {
  $BangkokRollsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

class $BangkokRollsTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          BangkokRolls,
          BangkokRoll,
          $BangkokRollsFilterComposer,
          $BangkokRollsOrderingComposer,
          $BangkokRollsAnnotationComposer,
          $BangkokRollsCreateCompanionBuilder,
          $BangkokRollsUpdateCompanionBuilder,
          (BangkokRoll, $BangkokRollsReferences),
          BangkokRoll,
          PrefetchHooks Function({bool rollId})
        > {
  $BangkokRollsTableManager(_$LabDatabase db, BangkokRolls table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BangkokRollsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BangkokRollsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BangkokRollsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> rollId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BangkokRollsCompanion(rollId: rollId, rowid: rowid),
          createCompanionCallback: ({
            required String rollId,
            Value<int> rowid = const Value.absent(),
          }) => BangkokRollsCompanion.insert(rollId: rollId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<BangkokRolls, BangkokRoll>(table),
                  $BangkokRollsReferences(db, table, e),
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
                        referencedTable: $BangkokRollsReferences._rollIdTable(
                          db,
                        ),
                        referencedColumn: $BangkokRollsReferences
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

typedef $BangkokRollsProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      BangkokRolls,
      BangkokRoll,
      $BangkokRollsFilterComposer,
      $BangkokRollsOrderingComposer,
      $BangkokRollsAnnotationComposer,
      $BangkokRollsCreateCompanionBuilder,
      $BangkokRollsUpdateCompanionBuilder,
      (BangkokRoll, $BangkokRollsReferences),
      BangkokRoll,
      PrefetchHooks Function({bool rollId})
    >;
typedef $BangkokCoversCreateCompanionBuilder = BangkokCoversCompanion Function({
  required String albumId,
  Value<int> rowid,
});
typedef $BangkokCoversUpdateCompanionBuilder = BangkokCoversCompanion Function({
  Value<String> albumId,
  Value<int> rowid,
});

final class $BangkokCoversReferences
    extends BaseReferences<_$LabDatabase, BangkokCovers, BangkokCover> {
  $BangkokCoversReferences(super.$_db, super.$_table, super.$_typedResult);

  static Albums _albumIdTable(_$LabDatabase db) =>
      db.albums.createAlias('bangkok_covers__album_id__albums__id');

  $AlbumsProcessedTableManager get albumId {
    final $_column = $_itemColumn<String>('album_id')!;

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
}

class $BangkokCoversFilterComposer
    extends Composer<_$LabDatabase, BangkokCovers> {
  $BangkokCoversFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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
}

class $BangkokCoversOrderingComposer
    extends Composer<_$LabDatabase, BangkokCovers> {
  $BangkokCoversOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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
}

class $BangkokCoversAnnotationComposer
    extends Composer<_$LabDatabase, BangkokCovers> {
  $BangkokCoversAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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
}

class $BangkokCoversTableManager
    extends
        RootTableManager<
          _$LabDatabase,
          BangkokCovers,
          BangkokCover,
          $BangkokCoversFilterComposer,
          $BangkokCoversOrderingComposer,
          $BangkokCoversAnnotationComposer,
          $BangkokCoversCreateCompanionBuilder,
          $BangkokCoversUpdateCompanionBuilder,
          (BangkokCover, $BangkokCoversReferences),
          BangkokCover,
          PrefetchHooks Function({bool albumId})
        > {
  $BangkokCoversTableManager(_$LabDatabase db, BangkokCovers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BangkokCoversFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BangkokCoversOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BangkokCoversAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> albumId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BangkokCoversCompanion(albumId: albumId, rowid: rowid),
          createCompanionCallback: ({
            required String albumId,
            Value<int> rowid = const Value.absent(),
          }) => BangkokCoversCompanion.insert(albumId: albumId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<BangkokCovers, BangkokCover>(table),
                  $BangkokCoversReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({albumId = false}) {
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
                    if (albumId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.albumId,
                        referencedTable: $BangkokCoversReferences._albumIdTable(
                          db,
                        ),
                        referencedColumn: $BangkokCoversReferences
                            ._albumIdTable(db)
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

typedef $BangkokCoversProcessedTableManager =
    ProcessedTableManager<
      _$LabDatabase,
      BangkokCovers,
      BangkokCover,
      $BangkokCoversFilterComposer,
      $BangkokCoversOrderingComposer,
      $BangkokCoversAnnotationComposer,
      $BangkokCoversCreateCompanionBuilder,
      $BangkokCoversUpdateCompanionBuilder,
      (BangkokCover, $BangkokCoversReferences),
      BangkokCover,
      PrefetchHooks Function({bool albumId})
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
  $SuppliesTableManager get supplies =>
      $SuppliesTableManager(_db, _db.supplies);
  $TransferKeysTableManager get transferKeys =>
      $TransferKeysTableManager(_db, _db.transferKeys);
  $TransfersTableManager get transfers =>
      $TransfersTableManager(_db, _db.transfers);
  $BookPagesTableManager get bookPages =>
      $BookPagesTableManager(_db, _db.bookPages);
  $BookSlotsTableManager get bookSlots =>
      $BookSlotsTableManager(_db, _db.bookSlots);
  $CameraCabinetTableManager get cameraCabinet =>
      $CameraCabinetTableManager(_db, _db.cameraCabinet);
  $BangkokRollsTableManager get bangkokRolls =>
      $BangkokRollsTableManager(_db, _db.bangkokRolls);
  $BangkokCoversTableManager get bangkokCovers =>
      $BangkokCoversTableManager(_db, _db.bangkokCovers);
}
