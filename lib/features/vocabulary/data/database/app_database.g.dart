// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DatasetMetaTable extends DatasetMeta
    with TableInfo<$DatasetMetaTable, DatasetMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DatasetMetaTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dataset_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<DatasetMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  DatasetMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DatasetMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $DatasetMetaTable createAlias(String alias) {
    return $DatasetMetaTable(attachedDatabase, alias);
  }
}

class DatasetMetaData extends DataClass implements Insertable<DatasetMetaData> {
  final String key;
  final String value;
  const DatasetMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  DatasetMetaCompanion toCompanion(bool nullToAbsent) {
    return DatasetMetaCompanion(key: Value(key), value: Value(value));
  }

  factory DatasetMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DatasetMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  DatasetMetaData copyWith({String? key, String? value}) =>
      DatasetMetaData(key: key ?? this.key, value: value ?? this.value);
  DatasetMetaData copyWithCompanion(DatasetMetaCompanion data) {
    return DatasetMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DatasetMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatasetMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class DatasetMetaCompanion extends UpdateCompanion<DatasetMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const DatasetMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DatasetMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<DatasetMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DatasetMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return DatasetMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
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
    return (StringBuffer('DatasetMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _frequencyRankMeta = const VerificationMeta(
    'frequencyRank',
  );
  @override
  late final GeneratedColumn<int> frequencyRank = GeneratedColumn<int>(
    'frequency_rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceListMeta = const VerificationMeta(
    'sourceList',
  );
  @override
  late final GeneratedColumn<String> sourceList = GeneratedColumn<String>(
    'source_list',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _curatedIdMeta = const VerificationMeta(
    'curatedId',
  );
  @override
  late final GeneratedColumn<String> curatedId = GeneratedColumn<String>(
    'curated_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _primaryCategoryMeta = const VerificationMeta(
    'primaryCategory',
  );
  @override
  late final GeneratedColumn<String> primaryCategory = GeneratedColumn<String>(
    'primary_category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _curatedLockedMeta = const VerificationMeta(
    'curatedLocked',
  );
  @override
  late final GeneratedColumn<bool> curatedLocked = GeneratedColumn<bool>(
    'curated_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("curated_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    english,
    frequencyRank,
    level,
    sourceList,
    curatedId,
    emoji,
    primaryCategory,
    curatedLocked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<Word> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('frequency_rank')) {
      context.handle(
        _frequencyRankMeta,
        frequencyRank.isAcceptableOrUnknown(
          data['frequency_rank']!,
          _frequencyRankMeta,
        ),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('source_list')) {
      context.handle(
        _sourceListMeta,
        sourceList.isAcceptableOrUnknown(data['source_list']!, _sourceListMeta),
      );
    }
    if (data.containsKey('curated_id')) {
      context.handle(
        _curatedIdMeta,
        curatedId.isAcceptableOrUnknown(data['curated_id']!, _curatedIdMeta),
      );
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('primary_category')) {
      context.handle(
        _primaryCategoryMeta,
        primaryCategory.isAcceptableOrUnknown(
          data['primary_category']!,
          _primaryCategoryMeta,
        ),
      );
    }
    if (data.containsKey('curated_locked')) {
      context.handle(
        _curatedLockedMeta,
        curatedLocked.isAcceptableOrUnknown(
          data['curated_locked']!,
          _curatedLockedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      frequencyRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frequency_rank'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      ),
      sourceList: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_list'],
      ),
      curatedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}curated_id'],
      ),
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      ),
      primaryCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_category'],
      ),
      curatedLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}curated_locked'],
      )!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  final String id;
  final String english;
  final int? frequencyRank;
  final String? level;
  final String? sourceList;
  final String? curatedId;
  final String? emoji;
  final String? primaryCategory;
  final bool curatedLocked;
  const Word({
    required this.id,
    required this.english,
    this.frequencyRank,
    this.level,
    this.sourceList,
    this.curatedId,
    this.emoji,
    this.primaryCategory,
    required this.curatedLocked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['english'] = Variable<String>(english);
    if (!nullToAbsent || frequencyRank != null) {
      map['frequency_rank'] = Variable<int>(frequencyRank);
    }
    if (!nullToAbsent || level != null) {
      map['level'] = Variable<String>(level);
    }
    if (!nullToAbsent || sourceList != null) {
      map['source_list'] = Variable<String>(sourceList);
    }
    if (!nullToAbsent || curatedId != null) {
      map['curated_id'] = Variable<String>(curatedId);
    }
    if (!nullToAbsent || emoji != null) {
      map['emoji'] = Variable<String>(emoji);
    }
    if (!nullToAbsent || primaryCategory != null) {
      map['primary_category'] = Variable<String>(primaryCategory);
    }
    map['curated_locked'] = Variable<bool>(curatedLocked);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      english: Value(english),
      frequencyRank: frequencyRank == null && nullToAbsent
          ? const Value.absent()
          : Value(frequencyRank),
      level: level == null && nullToAbsent
          ? const Value.absent()
          : Value(level),
      sourceList: sourceList == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceList),
      curatedId: curatedId == null && nullToAbsent
          ? const Value.absent()
          : Value(curatedId),
      emoji: emoji == null && nullToAbsent
          ? const Value.absent()
          : Value(emoji),
      primaryCategory: primaryCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryCategory),
      curatedLocked: Value(curatedLocked),
    );
  }

  factory Word.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      id: serializer.fromJson<String>(json['id']),
      english: serializer.fromJson<String>(json['english']),
      frequencyRank: serializer.fromJson<int?>(json['frequencyRank']),
      level: serializer.fromJson<String?>(json['level']),
      sourceList: serializer.fromJson<String?>(json['sourceList']),
      curatedId: serializer.fromJson<String?>(json['curatedId']),
      emoji: serializer.fromJson<String?>(json['emoji']),
      primaryCategory: serializer.fromJson<String?>(json['primaryCategory']),
      curatedLocked: serializer.fromJson<bool>(json['curatedLocked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'english': serializer.toJson<String>(english),
      'frequencyRank': serializer.toJson<int?>(frequencyRank),
      'level': serializer.toJson<String?>(level),
      'sourceList': serializer.toJson<String?>(sourceList),
      'curatedId': serializer.toJson<String?>(curatedId),
      'emoji': serializer.toJson<String?>(emoji),
      'primaryCategory': serializer.toJson<String?>(primaryCategory),
      'curatedLocked': serializer.toJson<bool>(curatedLocked),
    };
  }

  Word copyWith({
    String? id,
    String? english,
    Value<int?> frequencyRank = const Value.absent(),
    Value<String?> level = const Value.absent(),
    Value<String?> sourceList = const Value.absent(),
    Value<String?> curatedId = const Value.absent(),
    Value<String?> emoji = const Value.absent(),
    Value<String?> primaryCategory = const Value.absent(),
    bool? curatedLocked,
  }) => Word(
    id: id ?? this.id,
    english: english ?? this.english,
    frequencyRank: frequencyRank.present
        ? frequencyRank.value
        : this.frequencyRank,
    level: level.present ? level.value : this.level,
    sourceList: sourceList.present ? sourceList.value : this.sourceList,
    curatedId: curatedId.present ? curatedId.value : this.curatedId,
    emoji: emoji.present ? emoji.value : this.emoji,
    primaryCategory: primaryCategory.present
        ? primaryCategory.value
        : this.primaryCategory,
    curatedLocked: curatedLocked ?? this.curatedLocked,
  );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      id: data.id.present ? data.id.value : this.id,
      english: data.english.present ? data.english.value : this.english,
      frequencyRank: data.frequencyRank.present
          ? data.frequencyRank.value
          : this.frequencyRank,
      level: data.level.present ? data.level.value : this.level,
      sourceList: data.sourceList.present
          ? data.sourceList.value
          : this.sourceList,
      curatedId: data.curatedId.present ? data.curatedId.value : this.curatedId,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      primaryCategory: data.primaryCategory.present
          ? data.primaryCategory.value
          : this.primaryCategory,
      curatedLocked: data.curatedLocked.present
          ? data.curatedLocked.value
          : this.curatedLocked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('id: $id, ')
          ..write('english: $english, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('level: $level, ')
          ..write('sourceList: $sourceList, ')
          ..write('curatedId: $curatedId, ')
          ..write('emoji: $emoji, ')
          ..write('primaryCategory: $primaryCategory, ')
          ..write('curatedLocked: $curatedLocked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    english,
    frequencyRank,
    level,
    sourceList,
    curatedId,
    emoji,
    primaryCategory,
    curatedLocked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.id == this.id &&
          other.english == this.english &&
          other.frequencyRank == this.frequencyRank &&
          other.level == this.level &&
          other.sourceList == this.sourceList &&
          other.curatedId == this.curatedId &&
          other.emoji == this.emoji &&
          other.primaryCategory == this.primaryCategory &&
          other.curatedLocked == this.curatedLocked);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<String> id;
  final Value<String> english;
  final Value<int?> frequencyRank;
  final Value<String?> level;
  final Value<String?> sourceList;
  final Value<String?> curatedId;
  final Value<String?> emoji;
  final Value<String?> primaryCategory;
  final Value<bool> curatedLocked;
  final Value<int> rowid;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.english = const Value.absent(),
    this.frequencyRank = const Value.absent(),
    this.level = const Value.absent(),
    this.sourceList = const Value.absent(),
    this.curatedId = const Value.absent(),
    this.emoji = const Value.absent(),
    this.primaryCategory = const Value.absent(),
    this.curatedLocked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String id,
    required String english,
    this.frequencyRank = const Value.absent(),
    this.level = const Value.absent(),
    this.sourceList = const Value.absent(),
    this.curatedId = const Value.absent(),
    this.emoji = const Value.absent(),
    this.primaryCategory = const Value.absent(),
    this.curatedLocked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       english = Value(english);
  static Insertable<Word> custom({
    Expression<String>? id,
    Expression<String>? english,
    Expression<int>? frequencyRank,
    Expression<String>? level,
    Expression<String>? sourceList,
    Expression<String>? curatedId,
    Expression<String>? emoji,
    Expression<String>? primaryCategory,
    Expression<bool>? curatedLocked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (english != null) 'english': english,
      if (frequencyRank != null) 'frequency_rank': frequencyRank,
      if (level != null) 'level': level,
      if (sourceList != null) 'source_list': sourceList,
      if (curatedId != null) 'curated_id': curatedId,
      if (emoji != null) 'emoji': emoji,
      if (primaryCategory != null) 'primary_category': primaryCategory,
      if (curatedLocked != null) 'curated_locked': curatedLocked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsCompanion copyWith({
    Value<String>? id,
    Value<String>? english,
    Value<int?>? frequencyRank,
    Value<String?>? level,
    Value<String?>? sourceList,
    Value<String?>? curatedId,
    Value<String?>? emoji,
    Value<String?>? primaryCategory,
    Value<bool>? curatedLocked,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      english: english ?? this.english,
      frequencyRank: frequencyRank ?? this.frequencyRank,
      level: level ?? this.level,
      sourceList: sourceList ?? this.sourceList,
      curatedId: curatedId ?? this.curatedId,
      emoji: emoji ?? this.emoji,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      curatedLocked: curatedLocked ?? this.curatedLocked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (frequencyRank.present) {
      map['frequency_rank'] = Variable<int>(frequencyRank.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (sourceList.present) {
      map['source_list'] = Variable<String>(sourceList.value);
    }
    if (curatedId.present) {
      map['curated_id'] = Variable<String>(curatedId.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (primaryCategory.present) {
      map['primary_category'] = Variable<String>(primaryCategory.value);
    }
    if (curatedLocked.present) {
      map['curated_locked'] = Variable<bool>(curatedLocked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('english: $english, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('level: $level, ')
          ..write('sourceList: $sourceList, ')
          ..write('curatedId: $curatedId, ')
          ..write('emoji: $emoji, ')
          ..write('primaryCategory: $primaryCategory, ')
          ..write('curatedLocked: $curatedLocked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordSensesTable extends WordSenses
    with TableInfo<$WordSensesTable, WordSense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordSensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _partOfSpeechMeta = const VerificationMeta(
    'partOfSpeech',
  );
  @override
  late final GeneratedColumn<String> partOfSpeech = GeneratedColumn<String>(
    'part_of_speech',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senseOrderMeta = const VerificationMeta(
    'senseOrder',
  );
  @override
  late final GeneratedColumn<int> senseOrder = GeneratedColumn<int>(
    'sense_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionEnMeta = const VerificationMeta(
    'definitionEn',
  );
  @override
  late final GeneratedColumn<String> definitionEn = GeneratedColumn<String>(
    'definition_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleEnMeta = const VerificationMeta(
    'exampleEn',
  );
  @override
  late final GeneratedColumn<String> exampleEn = GeneratedColumn<String>(
    'example_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('openjam'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    partOfSpeech,
    senseOrder,
    definitionEn,
    exampleEn,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_senses';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordSense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('part_of_speech')) {
      context.handle(
        _partOfSpeechMeta,
        partOfSpeech.isAcceptableOrUnknown(
          data['part_of_speech']!,
          _partOfSpeechMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_partOfSpeechMeta);
    }
    if (data.containsKey('sense_order')) {
      context.handle(
        _senseOrderMeta,
        senseOrder.isAcceptableOrUnknown(data['sense_order']!, _senseOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_senseOrderMeta);
    }
    if (data.containsKey('definition_en')) {
      context.handle(
        _definitionEnMeta,
        definitionEn.isAcceptableOrUnknown(
          data['definition_en']!,
          _definitionEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionEnMeta);
    }
    if (data.containsKey('example_en')) {
      context.handle(
        _exampleEnMeta,
        exampleEn.isAcceptableOrUnknown(data['example_en']!, _exampleEnMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordSense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordSense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      partOfSpeech: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_of_speech'],
      )!,
      senseOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sense_order'],
      )!,
      definitionEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_en'],
      )!,
      exampleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_en'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $WordSensesTable createAlias(String alias) {
    return $WordSensesTable(attachedDatabase, alias);
  }
}

class WordSense extends DataClass implements Insertable<WordSense> {
  final String id;
  final String wordId;
  final String partOfSpeech;
  final int senseOrder;
  final String definitionEn;
  final String? exampleEn;
  final String source;
  const WordSense({
    required this.id,
    required this.wordId,
    required this.partOfSpeech,
    required this.senseOrder,
    required this.definitionEn,
    this.exampleEn,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['part_of_speech'] = Variable<String>(partOfSpeech);
    map['sense_order'] = Variable<int>(senseOrder);
    map['definition_en'] = Variable<String>(definitionEn);
    if (!nullToAbsent || exampleEn != null) {
      map['example_en'] = Variable<String>(exampleEn);
    }
    map['source'] = Variable<String>(source);
    return map;
  }

  WordSensesCompanion toCompanion(bool nullToAbsent) {
    return WordSensesCompanion(
      id: Value(id),
      wordId: Value(wordId),
      partOfSpeech: Value(partOfSpeech),
      senseOrder: Value(senseOrder),
      definitionEn: Value(definitionEn),
      exampleEn: exampleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleEn),
      source: Value(source),
    );
  }

  factory WordSense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordSense(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      partOfSpeech: serializer.fromJson<String>(json['partOfSpeech']),
      senseOrder: serializer.fromJson<int>(json['senseOrder']),
      definitionEn: serializer.fromJson<String>(json['definitionEn']),
      exampleEn: serializer.fromJson<String?>(json['exampleEn']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'partOfSpeech': serializer.toJson<String>(partOfSpeech),
      'senseOrder': serializer.toJson<int>(senseOrder),
      'definitionEn': serializer.toJson<String>(definitionEn),
      'exampleEn': serializer.toJson<String?>(exampleEn),
      'source': serializer.toJson<String>(source),
    };
  }

  WordSense copyWith({
    String? id,
    String? wordId,
    String? partOfSpeech,
    int? senseOrder,
    String? definitionEn,
    Value<String?> exampleEn = const Value.absent(),
    String? source,
  }) => WordSense(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    partOfSpeech: partOfSpeech ?? this.partOfSpeech,
    senseOrder: senseOrder ?? this.senseOrder,
    definitionEn: definitionEn ?? this.definitionEn,
    exampleEn: exampleEn.present ? exampleEn.value : this.exampleEn,
    source: source ?? this.source,
  );
  WordSense copyWithCompanion(WordSensesCompanion data) {
    return WordSense(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      partOfSpeech: data.partOfSpeech.present
          ? data.partOfSpeech.value
          : this.partOfSpeech,
      senseOrder: data.senseOrder.present
          ? data.senseOrder.value
          : this.senseOrder,
      definitionEn: data.definitionEn.present
          ? data.definitionEn.value
          : this.definitionEn,
      exampleEn: data.exampleEn.present ? data.exampleEn.value : this.exampleEn,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordSense(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('senseOrder: $senseOrder, ')
          ..write('definitionEn: $definitionEn, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wordId,
    partOfSpeech,
    senseOrder,
    definitionEn,
    exampleEn,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordSense &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.partOfSpeech == this.partOfSpeech &&
          other.senseOrder == this.senseOrder &&
          other.definitionEn == this.definitionEn &&
          other.exampleEn == this.exampleEn &&
          other.source == this.source);
}

class WordSensesCompanion extends UpdateCompanion<WordSense> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> partOfSpeech;
  final Value<int> senseOrder;
  final Value<String> definitionEn;
  final Value<String?> exampleEn;
  final Value<String> source;
  final Value<int> rowid;
  const WordSensesCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    this.senseOrder = const Value.absent(),
    this.definitionEn = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordSensesCompanion.insert({
    required String id,
    required String wordId,
    required String partOfSpeech,
    required int senseOrder,
    required String definitionEn,
    this.exampleEn = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       partOfSpeech = Value(partOfSpeech),
       senseOrder = Value(senseOrder),
       definitionEn = Value(definitionEn);
  static Insertable<WordSense> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<String>? partOfSpeech,
    Expression<int>? senseOrder,
    Expression<String>? definitionEn,
    Expression<String>? exampleEn,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (partOfSpeech != null) 'part_of_speech': partOfSpeech,
      if (senseOrder != null) 'sense_order': senseOrder,
      if (definitionEn != null) 'definition_en': definitionEn,
      if (exampleEn != null) 'example_en': exampleEn,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordSensesCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? partOfSpeech,
    Value<int>? senseOrder,
    Value<String>? definitionEn,
    Value<String?>? exampleEn,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return WordSensesCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      senseOrder: senseOrder ?? this.senseOrder,
      definitionEn: definitionEn ?? this.definitionEn,
      exampleEn: exampleEn ?? this.exampleEn,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (partOfSpeech.present) {
      map['part_of_speech'] = Variable<String>(partOfSpeech.value);
    }
    if (senseOrder.present) {
      map['sense_order'] = Variable<int>(senseOrder.value);
    }
    if (definitionEn.present) {
      map['definition_en'] = Variable<String>(definitionEn.value);
    }
    if (exampleEn.present) {
      map['example_en'] = Variable<String>(exampleEn.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordSensesCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('senseOrder: $senseOrder, ')
          ..write('definitionEn: $definitionEn, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SenseTranslationsTable extends SenseTranslations
    with TableInfo<$SenseTranslationsTable, SenseTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SenseTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senseIdMeta = const VerificationMeta(
    'senseId',
  );
  @override
  late final GeneratedColumn<String> senseId = GeneratedColumn<String>(
    'sense_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES word_senses (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleMeta = const VerificationMeta(
    'example',
  );
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
    'example',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('openjam'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    senseId,
    languageCode,
    meaning,
    example,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sense_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SenseTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sense_id')) {
      context.handle(
        _senseIdMeta,
        senseId.isAcceptableOrUnknown(data['sense_id']!, _senseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senseIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('example')) {
      context.handle(
        _exampleMeta,
        example.isAcceptableOrUnknown(data['example']!, _exampleMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SenseTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SenseTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      senseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sense_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      example: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $SenseTranslationsTable createAlias(String alias) {
    return $SenseTranslationsTable(attachedDatabase, alias);
  }
}

class SenseTranslation extends DataClass
    implements Insertable<SenseTranslation> {
  final String id;
  final String senseId;
  final String languageCode;
  final String meaning;
  final String? example;
  final String source;
  const SenseTranslation({
    required this.id,
    required this.senseId,
    required this.languageCode,
    required this.meaning,
    this.example,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sense_id'] = Variable<String>(senseId);
    map['language_code'] = Variable<String>(languageCode);
    map['meaning'] = Variable<String>(meaning);
    if (!nullToAbsent || example != null) {
      map['example'] = Variable<String>(example);
    }
    map['source'] = Variable<String>(source);
    return map;
  }

  SenseTranslationsCompanion toCompanion(bool nullToAbsent) {
    return SenseTranslationsCompanion(
      id: Value(id),
      senseId: Value(senseId),
      languageCode: Value(languageCode),
      meaning: Value(meaning),
      example: example == null && nullToAbsent
          ? const Value.absent()
          : Value(example),
      source: Value(source),
    );
  }

  factory SenseTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SenseTranslation(
      id: serializer.fromJson<String>(json['id']),
      senseId: serializer.fromJson<String>(json['senseId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      meaning: serializer.fromJson<String>(json['meaning']),
      example: serializer.fromJson<String?>(json['example']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'senseId': serializer.toJson<String>(senseId),
      'languageCode': serializer.toJson<String>(languageCode),
      'meaning': serializer.toJson<String>(meaning),
      'example': serializer.toJson<String?>(example),
      'source': serializer.toJson<String>(source),
    };
  }

  SenseTranslation copyWith({
    String? id,
    String? senseId,
    String? languageCode,
    String? meaning,
    Value<String?> example = const Value.absent(),
    String? source,
  }) => SenseTranslation(
    id: id ?? this.id,
    senseId: senseId ?? this.senseId,
    languageCode: languageCode ?? this.languageCode,
    meaning: meaning ?? this.meaning,
    example: example.present ? example.value : this.example,
    source: source ?? this.source,
  );
  SenseTranslation copyWithCompanion(SenseTranslationsCompanion data) {
    return SenseTranslation(
      id: data.id.present ? data.id.value : this.id,
      senseId: data.senseId.present ? data.senseId.value : this.senseId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      example: data.example.present ? data.example.value : this.example,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SenseTranslation(')
          ..write('id: $id, ')
          ..write('senseId: $senseId, ')
          ..write('languageCode: $languageCode, ')
          ..write('meaning: $meaning, ')
          ..write('example: $example, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, senseId, languageCode, meaning, example, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SenseTranslation &&
          other.id == this.id &&
          other.senseId == this.senseId &&
          other.languageCode == this.languageCode &&
          other.meaning == this.meaning &&
          other.example == this.example &&
          other.source == this.source);
}

class SenseTranslationsCompanion extends UpdateCompanion<SenseTranslation> {
  final Value<String> id;
  final Value<String> senseId;
  final Value<String> languageCode;
  final Value<String> meaning;
  final Value<String?> example;
  final Value<String> source;
  final Value<int> rowid;
  const SenseTranslationsCompanion({
    this.id = const Value.absent(),
    this.senseId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.meaning = const Value.absent(),
    this.example = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SenseTranslationsCompanion.insert({
    required String id,
    required String senseId,
    required String languageCode,
    required String meaning,
    this.example = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       senseId = Value(senseId),
       languageCode = Value(languageCode),
       meaning = Value(meaning);
  static Insertable<SenseTranslation> custom({
    Expression<String>? id,
    Expression<String>? senseId,
    Expression<String>? languageCode,
    Expression<String>? meaning,
    Expression<String>? example,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (senseId != null) 'sense_id': senseId,
      if (languageCode != null) 'language_code': languageCode,
      if (meaning != null) 'meaning': meaning,
      if (example != null) 'example': example,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SenseTranslationsCompanion copyWith({
    Value<String>? id,
    Value<String>? senseId,
    Value<String>? languageCode,
    Value<String>? meaning,
    Value<String?>? example,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return SenseTranslationsCompanion(
      id: id ?? this.id,
      senseId: senseId ?? this.senseId,
      languageCode: languageCode ?? this.languageCode,
      meaning: meaning ?? this.meaning,
      example: example ?? this.example,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (senseId.present) {
      map['sense_id'] = Variable<String>(senseId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SenseTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('senseId: $senseId, ')
          ..write('languageCode: $languageCode, ')
          ..write('meaning: $meaning, ')
          ..write('example: $example, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordPhoneticsTable extends WordPhonetics
    with TableInfo<$WordPhoneticsTable, WordPhonetic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordPhoneticsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _variantMeta = const VerificationMeta(
    'variant',
  );
  @override
  late final GeneratedColumn<String> variant = GeneratedColumn<String>(
    'variant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ipaMeta = const VerificationMeta('ipa');
  @override
  late final GeneratedColumn<String> ipa = GeneratedColumn<String>(
    'ipa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [wordId, variant, ipa, audioUrl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_phonetics';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordPhonetic> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('variant')) {
      context.handle(
        _variantMeta,
        variant.isAcceptableOrUnknown(data['variant']!, _variantMeta),
      );
    } else if (isInserting) {
      context.missing(_variantMeta);
    }
    if (data.containsKey('ipa')) {
      context.handle(
        _ipaMeta,
        ipa.isAcceptableOrUnknown(data['ipa']!, _ipaMeta),
      );
    }
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId, variant};
  @override
  WordPhonetic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordPhonetic(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      variant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant'],
      )!,
      ipa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ipa'],
      ),
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      ),
    );
  }

  @override
  $WordPhoneticsTable createAlias(String alias) {
    return $WordPhoneticsTable(attachedDatabase, alias);
  }
}

class WordPhonetic extends DataClass implements Insertable<WordPhonetic> {
  final String wordId;
  final String variant;
  final String? ipa;
  final String? audioUrl;
  const WordPhonetic({
    required this.wordId,
    required this.variant,
    this.ipa,
    this.audioUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['variant'] = Variable<String>(variant);
    if (!nullToAbsent || ipa != null) {
      map['ipa'] = Variable<String>(ipa);
    }
    if (!nullToAbsent || audioUrl != null) {
      map['audio_url'] = Variable<String>(audioUrl);
    }
    return map;
  }

  WordPhoneticsCompanion toCompanion(bool nullToAbsent) {
    return WordPhoneticsCompanion(
      wordId: Value(wordId),
      variant: Value(variant),
      ipa: ipa == null && nullToAbsent ? const Value.absent() : Value(ipa),
      audioUrl: audioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUrl),
    );
  }

  factory WordPhonetic.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordPhonetic(
      wordId: serializer.fromJson<String>(json['wordId']),
      variant: serializer.fromJson<String>(json['variant']),
      ipa: serializer.fromJson<String?>(json['ipa']),
      audioUrl: serializer.fromJson<String?>(json['audioUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'variant': serializer.toJson<String>(variant),
      'ipa': serializer.toJson<String?>(ipa),
      'audioUrl': serializer.toJson<String?>(audioUrl),
    };
  }

  WordPhonetic copyWith({
    String? wordId,
    String? variant,
    Value<String?> ipa = const Value.absent(),
    Value<String?> audioUrl = const Value.absent(),
  }) => WordPhonetic(
    wordId: wordId ?? this.wordId,
    variant: variant ?? this.variant,
    ipa: ipa.present ? ipa.value : this.ipa,
    audioUrl: audioUrl.present ? audioUrl.value : this.audioUrl,
  );
  WordPhonetic copyWithCompanion(WordPhoneticsCompanion data) {
    return WordPhonetic(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      variant: data.variant.present ? data.variant.value : this.variant,
      ipa: data.ipa.present ? data.ipa.value : this.ipa,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordPhonetic(')
          ..write('wordId: $wordId, ')
          ..write('variant: $variant, ')
          ..write('ipa: $ipa, ')
          ..write('audioUrl: $audioUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wordId, variant, ipa, audioUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordPhonetic &&
          other.wordId == this.wordId &&
          other.variant == this.variant &&
          other.ipa == this.ipa &&
          other.audioUrl == this.audioUrl);
}

class WordPhoneticsCompanion extends UpdateCompanion<WordPhonetic> {
  final Value<String> wordId;
  final Value<String> variant;
  final Value<String?> ipa;
  final Value<String?> audioUrl;
  final Value<int> rowid;
  const WordPhoneticsCompanion({
    this.wordId = const Value.absent(),
    this.variant = const Value.absent(),
    this.ipa = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordPhoneticsCompanion.insert({
    required String wordId,
    required String variant,
    this.ipa = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       variant = Value(variant);
  static Insertable<WordPhonetic> custom({
    Expression<String>? wordId,
    Expression<String>? variant,
    Expression<String>? ipa,
    Expression<String>? audioUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (variant != null) 'variant': variant,
      if (ipa != null) 'ipa': ipa,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordPhoneticsCompanion copyWith({
    Value<String>? wordId,
    Value<String>? variant,
    Value<String?>? ipa,
    Value<String?>? audioUrl,
    Value<int>? rowid,
  }) {
    return WordPhoneticsCompanion(
      wordId: wordId ?? this.wordId,
      variant: variant ?? this.variant,
      ipa: ipa ?? this.ipa,
      audioUrl: audioUrl ?? this.audioUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (variant.present) {
      map['variant'] = Variable<String>(variant.value);
    }
    if (ipa.present) {
      map['ipa'] = Variable<String>(ipa.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordPhoneticsCompanion(')
          ..write('wordId: $wordId, ')
          ..write('variant: $variant, ')
          ..write('ipa: $ipa, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordFormsTable extends WordForms
    with TableInfo<$WordFormsTable, WordForm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordFormsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _formTypeMeta = const VerificationMeta(
    'formType',
  );
  @override
  late final GeneratedColumn<String> formType = GeneratedColumn<String>(
    'form_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [form, wordId, formType];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_forms';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordForm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    } else if (isInserting) {
      context.missing(_formMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('form_type')) {
      context.handle(
        _formTypeMeta,
        formType.isAcceptableOrUnknown(data['form_type']!, _formTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {form, wordId};
  @override
  WordForm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordForm(
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      formType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_type'],
      ),
    );
  }

  @override
  $WordFormsTable createAlias(String alias) {
    return $WordFormsTable(attachedDatabase, alias);
  }
}

class WordForm extends DataClass implements Insertable<WordForm> {
  final String form;
  final String wordId;
  final String? formType;
  const WordForm({required this.form, required this.wordId, this.formType});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['form'] = Variable<String>(form);
    map['word_id'] = Variable<String>(wordId);
    if (!nullToAbsent || formType != null) {
      map['form_type'] = Variable<String>(formType);
    }
    return map;
  }

  WordFormsCompanion toCompanion(bool nullToAbsent) {
    return WordFormsCompanion(
      form: Value(form),
      wordId: Value(wordId),
      formType: formType == null && nullToAbsent
          ? const Value.absent()
          : Value(formType),
    );
  }

  factory WordForm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordForm(
      form: serializer.fromJson<String>(json['form']),
      wordId: serializer.fromJson<String>(json['wordId']),
      formType: serializer.fromJson<String?>(json['formType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'form': serializer.toJson<String>(form),
      'wordId': serializer.toJson<String>(wordId),
      'formType': serializer.toJson<String?>(formType),
    };
  }

  WordForm copyWith({
    String? form,
    String? wordId,
    Value<String?> formType = const Value.absent(),
  }) => WordForm(
    form: form ?? this.form,
    wordId: wordId ?? this.wordId,
    formType: formType.present ? formType.value : this.formType,
  );
  WordForm copyWithCompanion(WordFormsCompanion data) {
    return WordForm(
      form: data.form.present ? data.form.value : this.form,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      formType: data.formType.present ? data.formType.value : this.formType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordForm(')
          ..write('form: $form, ')
          ..write('wordId: $wordId, ')
          ..write('formType: $formType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(form, wordId, formType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordForm &&
          other.form == this.form &&
          other.wordId == this.wordId &&
          other.formType == this.formType);
}

class WordFormsCompanion extends UpdateCompanion<WordForm> {
  final Value<String> form;
  final Value<String> wordId;
  final Value<String?> formType;
  final Value<int> rowid;
  const WordFormsCompanion({
    this.form = const Value.absent(),
    this.wordId = const Value.absent(),
    this.formType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordFormsCompanion.insert({
    required String form,
    required String wordId,
    this.formType = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : form = Value(form),
       wordId = Value(wordId);
  static Insertable<WordForm> custom({
    Expression<String>? form,
    Expression<String>? wordId,
    Expression<String>? formType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (form != null) 'form': form,
      if (wordId != null) 'word_id': wordId,
      if (formType != null) 'form_type': formType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordFormsCompanion copyWith({
    Value<String>? form,
    Value<String>? wordId,
    Value<String?>? formType,
    Value<int>? rowid,
  }) {
    return WordFormsCompanion(
      form: form ?? this.form,
      wordId: wordId ?? this.wordId,
      formType: formType ?? this.formType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (formType.present) {
      map['form_type'] = Variable<String>(formType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordFormsCompanion(')
          ..write('form: $form, ')
          ..write('wordId: $wordId, ')
          ..write('formType: $formType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameFaMeta = const VerificationMeta('nameFa');
  @override
  late final GeneratedColumn<String> nameFa = GeneratedColumn<String>(
    'name_fa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _groupSlugMeta = const VerificationMeta(
    'groupSlug',
  );
  @override
  late final GeneratedColumn<String> groupSlug = GeneratedColumn<String>(
    'group_slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    nameEn,
    nameFa,
    parentId,
    groupSlug,
    wordCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_fa')) {
      context.handle(
        _nameFaMeta,
        nameFa.isAcceptableOrUnknown(data['name_fa']!, _nameFaMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('group_slug')) {
      context.handle(
        _groupSlugMeta,
        groupSlug.isAcceptableOrUnknown(data['group_slug']!, _groupSlugMeta),
      );
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameFa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_fa'],
      ),
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      groupSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_slug'],
      ),
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String slug;
  final String nameEn;
  final String? nameFa;
  final String? parentId;
  final String? groupSlug;
  final int? wordCount;
  const Category({
    required this.id,
    required this.slug,
    required this.nameEn,
    this.nameFa,
    this.parentId,
    this.groupSlug,
    this.wordCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['name_en'] = Variable<String>(nameEn);
    if (!nullToAbsent || nameFa != null) {
      map['name_fa'] = Variable<String>(nameFa);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    if (!nullToAbsent || groupSlug != null) {
      map['group_slug'] = Variable<String>(groupSlug);
    }
    if (!nullToAbsent || wordCount != null) {
      map['word_count'] = Variable<int>(wordCount);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      slug: Value(slug),
      nameEn: Value(nameEn),
      nameFa: nameFa == null && nullToAbsent
          ? const Value.absent()
          : Value(nameFa),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      groupSlug: groupSlug == null && nullToAbsent
          ? const Value.absent()
          : Value(groupSlug),
      wordCount: wordCount == null && nullToAbsent
          ? const Value.absent()
          : Value(wordCount),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameFa: serializer.fromJson<String?>(json['nameFa']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      groupSlug: serializer.fromJson<String?>(json['groupSlug']),
      wordCount: serializer.fromJson<int?>(json['wordCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameFa': serializer.toJson<String?>(nameFa),
      'parentId': serializer.toJson<String?>(parentId),
      'groupSlug': serializer.toJson<String?>(groupSlug),
      'wordCount': serializer.toJson<int?>(wordCount),
    };
  }

  Category copyWith({
    String? id,
    String? slug,
    String? nameEn,
    Value<String?> nameFa = const Value.absent(),
    Value<String?> parentId = const Value.absent(),
    Value<String?> groupSlug = const Value.absent(),
    Value<int?> wordCount = const Value.absent(),
  }) => Category(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    nameEn: nameEn ?? this.nameEn,
    nameFa: nameFa.present ? nameFa.value : this.nameFa,
    parentId: parentId.present ? parentId.value : this.parentId,
    groupSlug: groupSlug.present ? groupSlug.value : this.groupSlug,
    wordCount: wordCount.present ? wordCount.value : this.wordCount,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameFa: data.nameFa.present ? data.nameFa.value : this.nameFa,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      groupSlug: data.groupSlug.present ? data.groupSlug.value : this.groupSlug,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameFa: $nameFa, ')
          ..write('parentId: $parentId, ')
          ..write('groupSlug: $groupSlug, ')
          ..write('wordCount: $wordCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, slug, nameEn, nameFa, parentId, groupSlug, wordCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.nameEn == this.nameEn &&
          other.nameFa == this.nameFa &&
          other.parentId == this.parentId &&
          other.groupSlug == this.groupSlug &&
          other.wordCount == this.wordCount);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> nameEn;
  final Value<String?> nameFa;
  final Value<String?> parentId;
  final Value<String?> groupSlug;
  final Value<int?> wordCount;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameFa = const Value.absent(),
    this.parentId = const Value.absent(),
    this.groupSlug = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String slug,
    required String nameEn,
    this.nameFa = const Value.absent(),
    this.parentId = const Value.absent(),
    this.groupSlug = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       nameEn = Value(nameEn);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? nameEn,
    Expression<String>? nameFa,
    Expression<String>? parentId,
    Expression<String>? groupSlug,
    Expression<int>? wordCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (nameEn != null) 'name_en': nameEn,
      if (nameFa != null) 'name_fa': nameFa,
      if (parentId != null) 'parent_id': parentId,
      if (groupSlug != null) 'group_slug': groupSlug,
      if (wordCount != null) 'word_count': wordCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? nameEn,
    Value<String?>? nameFa,
    Value<String?>? parentId,
    Value<String?>? groupSlug,
    Value<int?>? wordCount,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      nameEn: nameEn ?? this.nameEn,
      nameFa: nameFa ?? this.nameFa,
      parentId: parentId ?? this.parentId,
      groupSlug: groupSlug ?? this.groupSlug,
      wordCount: wordCount ?? this.wordCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameFa.present) {
      map['name_fa'] = Variable<String>(nameFa.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (groupSlug.present) {
      map['group_slug'] = Variable<String>(groupSlug.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameFa: $nameFa, ')
          ..write('parentId: $parentId, ')
          ..write('groupSlug: $groupSlug, ')
          ..write('wordCount: $wordCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordCategoriesTable extends WordCategories
    with TableInfo<$WordCategoriesTable, WordCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [wordId, categoryId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId, categoryId};
  @override
  WordCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordCategory(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
    );
  }

  @override
  $WordCategoriesTable createAlias(String alias) {
    return $WordCategoriesTable(attachedDatabase, alias);
  }
}

class WordCategory extends DataClass implements Insertable<WordCategory> {
  final String wordId;
  final String categoryId;
  const WordCategory({required this.wordId, required this.categoryId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['category_id'] = Variable<String>(categoryId);
    return map;
  }

  WordCategoriesCompanion toCompanion(bool nullToAbsent) {
    return WordCategoriesCompanion(
      wordId: Value(wordId),
      categoryId: Value(categoryId),
    );
  }

  factory WordCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordCategory(
      wordId: serializer.fromJson<String>(json['wordId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'categoryId': serializer.toJson<String>(categoryId),
    };
  }

  WordCategory copyWith({String? wordId, String? categoryId}) => WordCategory(
    wordId: wordId ?? this.wordId,
    categoryId: categoryId ?? this.categoryId,
  );
  WordCategory copyWithCompanion(WordCategoriesCompanion data) {
    return WordCategory(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordCategory(')
          ..write('wordId: $wordId, ')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wordId, categoryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordCategory &&
          other.wordId == this.wordId &&
          other.categoryId == this.categoryId);
}

class WordCategoriesCompanion extends UpdateCompanion<WordCategory> {
  final Value<String> wordId;
  final Value<String> categoryId;
  final Value<int> rowid;
  const WordCategoriesCompanion({
    this.wordId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordCategoriesCompanion.insert({
    required String wordId,
    required String categoryId,
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       categoryId = Value(categoryId);
  static Insertable<WordCategory> custom({
    Expression<String>? wordId,
    Expression<String>? categoryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (categoryId != null) 'category_id': categoryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordCategoriesCompanion copyWith({
    Value<String>? wordId,
    Value<String>? categoryId,
    Value<int>? rowid,
  }) {
    return WordCategoriesCompanion(
      wordId: wordId ?? this.wordId,
      categoryId: categoryId ?? this.categoryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordCategoriesCompanion(')
          ..write('wordId: $wordId, ')
          ..write('categoryId: $categoryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpressionsTable extends Expressions
    with TableInfo<$ExpressionsTable, ExpressionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpressionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _headWordIdMeta = const VerificationMeta(
    'headWordId',
  );
  @override
  late final GeneratedColumn<String> headWordId = GeneratedColumn<String>(
    'head_word_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headEnglishMeta = const VerificationMeta(
    'headEnglish',
  );
  @override
  late final GeneratedColumn<String> headEnglish = GeneratedColumn<String>(
    'head_english',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frequencyRankMeta = const VerificationMeta(
    'frequencyRank',
  );
  @override
  late final GeneratedColumn<int> frequencyRank = GeneratedColumn<int>(
    'frequency_rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceListMeta = const VerificationMeta(
    'sourceList',
  );
  @override
  late final GeneratedColumn<String> sourceList = GeneratedColumn<String>(
    'source_list',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ipaMeta = const VerificationMeta('ipa');
  @override
  late final GeneratedColumn<String> ipa = GeneratedColumn<String>(
    'ipa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    english,
    headWordId,
    headEnglish,
    frequencyRank,
    level,
    sourceList,
    ipa,
    audioUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expressions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpressionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('head_word_id')) {
      context.handle(
        _headWordIdMeta,
        headWordId.isAcceptableOrUnknown(
          data['head_word_id']!,
          _headWordIdMeta,
        ),
      );
    }
    if (data.containsKey('head_english')) {
      context.handle(
        _headEnglishMeta,
        headEnglish.isAcceptableOrUnknown(
          data['head_english']!,
          _headEnglishMeta,
        ),
      );
    }
    if (data.containsKey('frequency_rank')) {
      context.handle(
        _frequencyRankMeta,
        frequencyRank.isAcceptableOrUnknown(
          data['frequency_rank']!,
          _frequencyRankMeta,
        ),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('source_list')) {
      context.handle(
        _sourceListMeta,
        sourceList.isAcceptableOrUnknown(data['source_list']!, _sourceListMeta),
      );
    }
    if (data.containsKey('ipa')) {
      context.handle(
        _ipaMeta,
        ipa.isAcceptableOrUnknown(data['ipa']!, _ipaMeta),
      );
    }
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpressionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpressionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      headWordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}head_word_id'],
      ),
      headEnglish: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}head_english'],
      ),
      frequencyRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frequency_rank'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      ),
      sourceList: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_list'],
      ),
      ipa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ipa'],
      ),
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      ),
    );
  }

  @override
  $ExpressionsTable createAlias(String alias) {
    return $ExpressionsTable(attachedDatabase, alias);
  }
}

class ExpressionRow extends DataClass implements Insertable<ExpressionRow> {
  final String id;
  final String english;
  final String? headWordId;
  final String? headEnglish;
  final int? frequencyRank;
  final String? level;
  final String? sourceList;
  final String? ipa;
  final String? audioUrl;
  const ExpressionRow({
    required this.id,
    required this.english,
    this.headWordId,
    this.headEnglish,
    this.frequencyRank,
    this.level,
    this.sourceList,
    this.ipa,
    this.audioUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['english'] = Variable<String>(english);
    if (!nullToAbsent || headWordId != null) {
      map['head_word_id'] = Variable<String>(headWordId);
    }
    if (!nullToAbsent || headEnglish != null) {
      map['head_english'] = Variable<String>(headEnglish);
    }
    if (!nullToAbsent || frequencyRank != null) {
      map['frequency_rank'] = Variable<int>(frequencyRank);
    }
    if (!nullToAbsent || level != null) {
      map['level'] = Variable<String>(level);
    }
    if (!nullToAbsent || sourceList != null) {
      map['source_list'] = Variable<String>(sourceList);
    }
    if (!nullToAbsent || ipa != null) {
      map['ipa'] = Variable<String>(ipa);
    }
    if (!nullToAbsent || audioUrl != null) {
      map['audio_url'] = Variable<String>(audioUrl);
    }
    return map;
  }

  ExpressionsCompanion toCompanion(bool nullToAbsent) {
    return ExpressionsCompanion(
      id: Value(id),
      english: Value(english),
      headWordId: headWordId == null && nullToAbsent
          ? const Value.absent()
          : Value(headWordId),
      headEnglish: headEnglish == null && nullToAbsent
          ? const Value.absent()
          : Value(headEnglish),
      frequencyRank: frequencyRank == null && nullToAbsent
          ? const Value.absent()
          : Value(frequencyRank),
      level: level == null && nullToAbsent
          ? const Value.absent()
          : Value(level),
      sourceList: sourceList == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceList),
      ipa: ipa == null && nullToAbsent ? const Value.absent() : Value(ipa),
      audioUrl: audioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUrl),
    );
  }

  factory ExpressionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpressionRow(
      id: serializer.fromJson<String>(json['id']),
      english: serializer.fromJson<String>(json['english']),
      headWordId: serializer.fromJson<String?>(json['headWordId']),
      headEnglish: serializer.fromJson<String?>(json['headEnglish']),
      frequencyRank: serializer.fromJson<int?>(json['frequencyRank']),
      level: serializer.fromJson<String?>(json['level']),
      sourceList: serializer.fromJson<String?>(json['sourceList']),
      ipa: serializer.fromJson<String?>(json['ipa']),
      audioUrl: serializer.fromJson<String?>(json['audioUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'english': serializer.toJson<String>(english),
      'headWordId': serializer.toJson<String?>(headWordId),
      'headEnglish': serializer.toJson<String?>(headEnglish),
      'frequencyRank': serializer.toJson<int?>(frequencyRank),
      'level': serializer.toJson<String?>(level),
      'sourceList': serializer.toJson<String?>(sourceList),
      'ipa': serializer.toJson<String?>(ipa),
      'audioUrl': serializer.toJson<String?>(audioUrl),
    };
  }

  ExpressionRow copyWith({
    String? id,
    String? english,
    Value<String?> headWordId = const Value.absent(),
    Value<String?> headEnglish = const Value.absent(),
    Value<int?> frequencyRank = const Value.absent(),
    Value<String?> level = const Value.absent(),
    Value<String?> sourceList = const Value.absent(),
    Value<String?> ipa = const Value.absent(),
    Value<String?> audioUrl = const Value.absent(),
  }) => ExpressionRow(
    id: id ?? this.id,
    english: english ?? this.english,
    headWordId: headWordId.present ? headWordId.value : this.headWordId,
    headEnglish: headEnglish.present ? headEnglish.value : this.headEnglish,
    frequencyRank: frequencyRank.present
        ? frequencyRank.value
        : this.frequencyRank,
    level: level.present ? level.value : this.level,
    sourceList: sourceList.present ? sourceList.value : this.sourceList,
    ipa: ipa.present ? ipa.value : this.ipa,
    audioUrl: audioUrl.present ? audioUrl.value : this.audioUrl,
  );
  ExpressionRow copyWithCompanion(ExpressionsCompanion data) {
    return ExpressionRow(
      id: data.id.present ? data.id.value : this.id,
      english: data.english.present ? data.english.value : this.english,
      headWordId: data.headWordId.present
          ? data.headWordId.value
          : this.headWordId,
      headEnglish: data.headEnglish.present
          ? data.headEnglish.value
          : this.headEnglish,
      frequencyRank: data.frequencyRank.present
          ? data.frequencyRank.value
          : this.frequencyRank,
      level: data.level.present ? data.level.value : this.level,
      sourceList: data.sourceList.present
          ? data.sourceList.value
          : this.sourceList,
      ipa: data.ipa.present ? data.ipa.value : this.ipa,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpressionRow(')
          ..write('id: $id, ')
          ..write('english: $english, ')
          ..write('headWordId: $headWordId, ')
          ..write('headEnglish: $headEnglish, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('level: $level, ')
          ..write('sourceList: $sourceList, ')
          ..write('ipa: $ipa, ')
          ..write('audioUrl: $audioUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    english,
    headWordId,
    headEnglish,
    frequencyRank,
    level,
    sourceList,
    ipa,
    audioUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpressionRow &&
          other.id == this.id &&
          other.english == this.english &&
          other.headWordId == this.headWordId &&
          other.headEnglish == this.headEnglish &&
          other.frequencyRank == this.frequencyRank &&
          other.level == this.level &&
          other.sourceList == this.sourceList &&
          other.ipa == this.ipa &&
          other.audioUrl == this.audioUrl);
}

class ExpressionsCompanion extends UpdateCompanion<ExpressionRow> {
  final Value<String> id;
  final Value<String> english;
  final Value<String?> headWordId;
  final Value<String?> headEnglish;
  final Value<int?> frequencyRank;
  final Value<String?> level;
  final Value<String?> sourceList;
  final Value<String?> ipa;
  final Value<String?> audioUrl;
  final Value<int> rowid;
  const ExpressionsCompanion({
    this.id = const Value.absent(),
    this.english = const Value.absent(),
    this.headWordId = const Value.absent(),
    this.headEnglish = const Value.absent(),
    this.frequencyRank = const Value.absent(),
    this.level = const Value.absent(),
    this.sourceList = const Value.absent(),
    this.ipa = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpressionsCompanion.insert({
    required String id,
    required String english,
    this.headWordId = const Value.absent(),
    this.headEnglish = const Value.absent(),
    this.frequencyRank = const Value.absent(),
    this.level = const Value.absent(),
    this.sourceList = const Value.absent(),
    this.ipa = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       english = Value(english);
  static Insertable<ExpressionRow> custom({
    Expression<String>? id,
    Expression<String>? english,
    Expression<String>? headWordId,
    Expression<String>? headEnglish,
    Expression<int>? frequencyRank,
    Expression<String>? level,
    Expression<String>? sourceList,
    Expression<String>? ipa,
    Expression<String>? audioUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (english != null) 'english': english,
      if (headWordId != null) 'head_word_id': headWordId,
      if (headEnglish != null) 'head_english': headEnglish,
      if (frequencyRank != null) 'frequency_rank': frequencyRank,
      if (level != null) 'level': level,
      if (sourceList != null) 'source_list': sourceList,
      if (ipa != null) 'ipa': ipa,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpressionsCompanion copyWith({
    Value<String>? id,
    Value<String>? english,
    Value<String?>? headWordId,
    Value<String?>? headEnglish,
    Value<int?>? frequencyRank,
    Value<String?>? level,
    Value<String?>? sourceList,
    Value<String?>? ipa,
    Value<String?>? audioUrl,
    Value<int>? rowid,
  }) {
    return ExpressionsCompanion(
      id: id ?? this.id,
      english: english ?? this.english,
      headWordId: headWordId ?? this.headWordId,
      headEnglish: headEnglish ?? this.headEnglish,
      frequencyRank: frequencyRank ?? this.frequencyRank,
      level: level ?? this.level,
      sourceList: sourceList ?? this.sourceList,
      ipa: ipa ?? this.ipa,
      audioUrl: audioUrl ?? this.audioUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (headWordId.present) {
      map['head_word_id'] = Variable<String>(headWordId.value);
    }
    if (headEnglish.present) {
      map['head_english'] = Variable<String>(headEnglish.value);
    }
    if (frequencyRank.present) {
      map['frequency_rank'] = Variable<int>(frequencyRank.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (sourceList.present) {
      map['source_list'] = Variable<String>(sourceList.value);
    }
    if (ipa.present) {
      map['ipa'] = Variable<String>(ipa.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpressionsCompanion(')
          ..write('id: $id, ')
          ..write('english: $english, ')
          ..write('headWordId: $headWordId, ')
          ..write('headEnglish: $headEnglish, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('level: $level, ')
          ..write('sourceList: $sourceList, ')
          ..write('ipa: $ipa, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpressionSensesTable extends ExpressionSenses
    with TableInfo<$ExpressionSensesTable, ExpressionSense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpressionSensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expressionIdMeta = const VerificationMeta(
    'expressionId',
  );
  @override
  late final GeneratedColumn<String> expressionId = GeneratedColumn<String>(
    'expression_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expressions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _senseOrderMeta = const VerificationMeta(
    'senseOrder',
  );
  @override
  late final GeneratedColumn<int> senseOrder = GeneratedColumn<int>(
    'sense_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionEnMeta = const VerificationMeta(
    'definitionEn',
  );
  @override
  late final GeneratedColumn<String> definitionEn = GeneratedColumn<String>(
    'definition_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleEnMeta = const VerificationMeta(
    'exampleEn',
  );
  @override
  late final GeneratedColumn<String> exampleEn = GeneratedColumn<String>(
    'example_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expressionId,
    senseOrder,
    definitionEn,
    exampleEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expression_senses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpressionSense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expression_id')) {
      context.handle(
        _expressionIdMeta,
        expressionId.isAcceptableOrUnknown(
          data['expression_id']!,
          _expressionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expressionIdMeta);
    }
    if (data.containsKey('sense_order')) {
      context.handle(
        _senseOrderMeta,
        senseOrder.isAcceptableOrUnknown(data['sense_order']!, _senseOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_senseOrderMeta);
    }
    if (data.containsKey('definition_en')) {
      context.handle(
        _definitionEnMeta,
        definitionEn.isAcceptableOrUnknown(
          data['definition_en']!,
          _definitionEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionEnMeta);
    }
    if (data.containsKey('example_en')) {
      context.handle(
        _exampleEnMeta,
        exampleEn.isAcceptableOrUnknown(data['example_en']!, _exampleEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpressionSense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpressionSense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expressionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression_id'],
      )!,
      senseOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sense_order'],
      )!,
      definitionEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_en'],
      )!,
      exampleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_en'],
      ),
    );
  }

  @override
  $ExpressionSensesTable createAlias(String alias) {
    return $ExpressionSensesTable(attachedDatabase, alias);
  }
}

class ExpressionSense extends DataClass implements Insertable<ExpressionSense> {
  final String id;
  final String expressionId;
  final int senseOrder;
  final String definitionEn;
  final String? exampleEn;
  const ExpressionSense({
    required this.id,
    required this.expressionId,
    required this.senseOrder,
    required this.definitionEn,
    this.exampleEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expression_id'] = Variable<String>(expressionId);
    map['sense_order'] = Variable<int>(senseOrder);
    map['definition_en'] = Variable<String>(definitionEn);
    if (!nullToAbsent || exampleEn != null) {
      map['example_en'] = Variable<String>(exampleEn);
    }
    return map;
  }

  ExpressionSensesCompanion toCompanion(bool nullToAbsent) {
    return ExpressionSensesCompanion(
      id: Value(id),
      expressionId: Value(expressionId),
      senseOrder: Value(senseOrder),
      definitionEn: Value(definitionEn),
      exampleEn: exampleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleEn),
    );
  }

  factory ExpressionSense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpressionSense(
      id: serializer.fromJson<String>(json['id']),
      expressionId: serializer.fromJson<String>(json['expressionId']),
      senseOrder: serializer.fromJson<int>(json['senseOrder']),
      definitionEn: serializer.fromJson<String>(json['definitionEn']),
      exampleEn: serializer.fromJson<String?>(json['exampleEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expressionId': serializer.toJson<String>(expressionId),
      'senseOrder': serializer.toJson<int>(senseOrder),
      'definitionEn': serializer.toJson<String>(definitionEn),
      'exampleEn': serializer.toJson<String?>(exampleEn),
    };
  }

  ExpressionSense copyWith({
    String? id,
    String? expressionId,
    int? senseOrder,
    String? definitionEn,
    Value<String?> exampleEn = const Value.absent(),
  }) => ExpressionSense(
    id: id ?? this.id,
    expressionId: expressionId ?? this.expressionId,
    senseOrder: senseOrder ?? this.senseOrder,
    definitionEn: definitionEn ?? this.definitionEn,
    exampleEn: exampleEn.present ? exampleEn.value : this.exampleEn,
  );
  ExpressionSense copyWithCompanion(ExpressionSensesCompanion data) {
    return ExpressionSense(
      id: data.id.present ? data.id.value : this.id,
      expressionId: data.expressionId.present
          ? data.expressionId.value
          : this.expressionId,
      senseOrder: data.senseOrder.present
          ? data.senseOrder.value
          : this.senseOrder,
      definitionEn: data.definitionEn.present
          ? data.definitionEn.value
          : this.definitionEn,
      exampleEn: data.exampleEn.present ? data.exampleEn.value : this.exampleEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpressionSense(')
          ..write('id: $id, ')
          ..write('expressionId: $expressionId, ')
          ..write('senseOrder: $senseOrder, ')
          ..write('definitionEn: $definitionEn, ')
          ..write('exampleEn: $exampleEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, expressionId, senseOrder, definitionEn, exampleEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpressionSense &&
          other.id == this.id &&
          other.expressionId == this.expressionId &&
          other.senseOrder == this.senseOrder &&
          other.definitionEn == this.definitionEn &&
          other.exampleEn == this.exampleEn);
}

class ExpressionSensesCompanion extends UpdateCompanion<ExpressionSense> {
  final Value<String> id;
  final Value<String> expressionId;
  final Value<int> senseOrder;
  final Value<String> definitionEn;
  final Value<String?> exampleEn;
  final Value<int> rowid;
  const ExpressionSensesCompanion({
    this.id = const Value.absent(),
    this.expressionId = const Value.absent(),
    this.senseOrder = const Value.absent(),
    this.definitionEn = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpressionSensesCompanion.insert({
    required String id,
    required String expressionId,
    required int senseOrder,
    required String definitionEn,
    this.exampleEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expressionId = Value(expressionId),
       senseOrder = Value(senseOrder),
       definitionEn = Value(definitionEn);
  static Insertable<ExpressionSense> custom({
    Expression<String>? id,
    Expression<String>? expressionId,
    Expression<int>? senseOrder,
    Expression<String>? definitionEn,
    Expression<String>? exampleEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expressionId != null) 'expression_id': expressionId,
      if (senseOrder != null) 'sense_order': senseOrder,
      if (definitionEn != null) 'definition_en': definitionEn,
      if (exampleEn != null) 'example_en': exampleEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpressionSensesCompanion copyWith({
    Value<String>? id,
    Value<String>? expressionId,
    Value<int>? senseOrder,
    Value<String>? definitionEn,
    Value<String?>? exampleEn,
    Value<int>? rowid,
  }) {
    return ExpressionSensesCompanion(
      id: id ?? this.id,
      expressionId: expressionId ?? this.expressionId,
      senseOrder: senseOrder ?? this.senseOrder,
      definitionEn: definitionEn ?? this.definitionEn,
      exampleEn: exampleEn ?? this.exampleEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expressionId.present) {
      map['expression_id'] = Variable<String>(expressionId.value);
    }
    if (senseOrder.present) {
      map['sense_order'] = Variable<int>(senseOrder.value);
    }
    if (definitionEn.present) {
      map['definition_en'] = Variable<String>(definitionEn.value);
    }
    if (exampleEn.present) {
      map['example_en'] = Variable<String>(exampleEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpressionSensesCompanion(')
          ..write('id: $id, ')
          ..write('expressionId: $expressionId, ')
          ..write('senseOrder: $senseOrder, ')
          ..write('definitionEn: $definitionEn, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpressionTranslationsTable extends ExpressionTranslations
    with TableInfo<$ExpressionTranslationsTable, ExpressionTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpressionTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expressionSenseIdMeta = const VerificationMeta(
    'expressionSenseId',
  );
  @override
  late final GeneratedColumn<String> expressionSenseId =
      GeneratedColumn<String>(
        'expression_sense_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES expression_senses (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleMeta = const VerificationMeta(
    'example',
  );
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
    'example',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expressionSenseId,
    languageCode,
    meaning,
    example,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expression_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpressionTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expression_sense_id')) {
      context.handle(
        _expressionSenseIdMeta,
        expressionSenseId.isAcceptableOrUnknown(
          data['expression_sense_id']!,
          _expressionSenseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expressionSenseIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('example')) {
      context.handle(
        _exampleMeta,
        example.isAcceptableOrUnknown(data['example']!, _exampleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpressionTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpressionTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expressionSenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression_sense_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      example: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example'],
      ),
    );
  }

  @override
  $ExpressionTranslationsTable createAlias(String alias) {
    return $ExpressionTranslationsTable(attachedDatabase, alias);
  }
}

class ExpressionTranslation extends DataClass
    implements Insertable<ExpressionTranslation> {
  final String id;
  final String expressionSenseId;
  final String languageCode;
  final String meaning;
  final String? example;
  const ExpressionTranslation({
    required this.id,
    required this.expressionSenseId,
    required this.languageCode,
    required this.meaning,
    this.example,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expression_sense_id'] = Variable<String>(expressionSenseId);
    map['language_code'] = Variable<String>(languageCode);
    map['meaning'] = Variable<String>(meaning);
    if (!nullToAbsent || example != null) {
      map['example'] = Variable<String>(example);
    }
    return map;
  }

  ExpressionTranslationsCompanion toCompanion(bool nullToAbsent) {
    return ExpressionTranslationsCompanion(
      id: Value(id),
      expressionSenseId: Value(expressionSenseId),
      languageCode: Value(languageCode),
      meaning: Value(meaning),
      example: example == null && nullToAbsent
          ? const Value.absent()
          : Value(example),
    );
  }

  factory ExpressionTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpressionTranslation(
      id: serializer.fromJson<String>(json['id']),
      expressionSenseId: serializer.fromJson<String>(json['expressionSenseId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      meaning: serializer.fromJson<String>(json['meaning']),
      example: serializer.fromJson<String?>(json['example']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expressionSenseId': serializer.toJson<String>(expressionSenseId),
      'languageCode': serializer.toJson<String>(languageCode),
      'meaning': serializer.toJson<String>(meaning),
      'example': serializer.toJson<String?>(example),
    };
  }

  ExpressionTranslation copyWith({
    String? id,
    String? expressionSenseId,
    String? languageCode,
    String? meaning,
    Value<String?> example = const Value.absent(),
  }) => ExpressionTranslation(
    id: id ?? this.id,
    expressionSenseId: expressionSenseId ?? this.expressionSenseId,
    languageCode: languageCode ?? this.languageCode,
    meaning: meaning ?? this.meaning,
    example: example.present ? example.value : this.example,
  );
  ExpressionTranslation copyWithCompanion(
    ExpressionTranslationsCompanion data,
  ) {
    return ExpressionTranslation(
      id: data.id.present ? data.id.value : this.id,
      expressionSenseId: data.expressionSenseId.present
          ? data.expressionSenseId.value
          : this.expressionSenseId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      example: data.example.present ? data.example.value : this.example,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpressionTranslation(')
          ..write('id: $id, ')
          ..write('expressionSenseId: $expressionSenseId, ')
          ..write('languageCode: $languageCode, ')
          ..write('meaning: $meaning, ')
          ..write('example: $example')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, expressionSenseId, languageCode, meaning, example);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpressionTranslation &&
          other.id == this.id &&
          other.expressionSenseId == this.expressionSenseId &&
          other.languageCode == this.languageCode &&
          other.meaning == this.meaning &&
          other.example == this.example);
}

class ExpressionTranslationsCompanion
    extends UpdateCompanion<ExpressionTranslation> {
  final Value<String> id;
  final Value<String> expressionSenseId;
  final Value<String> languageCode;
  final Value<String> meaning;
  final Value<String?> example;
  final Value<int> rowid;
  const ExpressionTranslationsCompanion({
    this.id = const Value.absent(),
    this.expressionSenseId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.meaning = const Value.absent(),
    this.example = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpressionTranslationsCompanion.insert({
    required String id,
    required String expressionSenseId,
    required String languageCode,
    required String meaning,
    this.example = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expressionSenseId = Value(expressionSenseId),
       languageCode = Value(languageCode),
       meaning = Value(meaning);
  static Insertable<ExpressionTranslation> custom({
    Expression<String>? id,
    Expression<String>? expressionSenseId,
    Expression<String>? languageCode,
    Expression<String>? meaning,
    Expression<String>? example,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expressionSenseId != null) 'expression_sense_id': expressionSenseId,
      if (languageCode != null) 'language_code': languageCode,
      if (meaning != null) 'meaning': meaning,
      if (example != null) 'example': example,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpressionTranslationsCompanion copyWith({
    Value<String>? id,
    Value<String>? expressionSenseId,
    Value<String>? languageCode,
    Value<String>? meaning,
    Value<String?>? example,
    Value<int>? rowid,
  }) {
    return ExpressionTranslationsCompanion(
      id: id ?? this.id,
      expressionSenseId: expressionSenseId ?? this.expressionSenseId,
      languageCode: languageCode ?? this.languageCode,
      meaning: meaning ?? this.meaning,
      example: example ?? this.example,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expressionSenseId.present) {
      map['expression_sense_id'] = Variable<String>(expressionSenseId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpressionTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('expressionSenseId: $expressionSenseId, ')
          ..write('languageCode: $languageCode, ')
          ..write('meaning: $meaning, ')
          ..write('example: $example, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CuratedWordsTable extends CuratedWords
    with TableInfo<$CuratedWordsTable, CuratedWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CuratedWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _phoneticMeta = const VerificationMeta(
    'phonetic',
  );
  @override
  late final GeneratedColumn<String> phonetic = GeneratedColumn<String>(
    'phonetic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _posMeta = const VerificationMeta('pos');
  @override
  late final GeneratedColumn<String> pos = GeneratedColumn<String>(
    'pos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('A1'),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _definitionEnMeta = const VerificationMeta(
    'definitionEn',
  );
  @override
  late final GeneratedColumn<String> definitionEn = GeneratedColumn<String>(
    'definition_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationFaMeta = const VerificationMeta(
    'translationFa',
  );
  @override
  late final GeneratedColumn<String> translationFa = GeneratedColumn<String>(
    'translation_fa',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleEnMeta = const VerificationMeta(
    'exampleEn',
  );
  @override
  late final GeneratedColumn<String> exampleEn = GeneratedColumn<String>(
    'example_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _exampleFaMeta = const VerificationMeta(
    'exampleFa',
  );
  @override
  late final GeneratedColumn<String> exampleFa = GeneratedColumn<String>(
    'example_fa',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _synonymsMeta = const VerificationMeta(
    'synonyms',
  );
  @override
  late final GeneratedColumn<String> synonyms = GeneratedColumn<String>(
    'synonyms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _antonymsMeta = const VerificationMeta(
    'antonyms',
  );
  @override
  late final GeneratedColumn<String> antonyms = GeneratedColumn<String>(
    'antonyms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _collocationsMeta = const VerificationMeta(
    'collocations',
  );
  @override
  late final GeneratedColumn<String> collocations = GeneratedColumn<String>(
    'collocations',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _openjamWordIdMeta = const VerificationMeta(
    'openjamWordId',
  );
  @override
  late final GeneratedColumn<String> openjamWordId = GeneratedColumn<String>(
    'openjam_word_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    word,
    phonetic,
    pos,
    level,
    category,
    emoji,
    definitionEn,
    translationFa,
    exampleEn,
    exampleFa,
    synonyms,
    antonyms,
    collocations,
    openjamWordId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'curated_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<CuratedWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('phonetic')) {
      context.handle(
        _phoneticMeta,
        phonetic.isAcceptableOrUnknown(data['phonetic']!, _phoneticMeta),
      );
    }
    if (data.containsKey('pos')) {
      context.handle(
        _posMeta,
        pos.isAcceptableOrUnknown(data['pos']!, _posMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('definition_en')) {
      context.handle(
        _definitionEnMeta,
        definitionEn.isAcceptableOrUnknown(
          data['definition_en']!,
          _definitionEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionEnMeta);
    }
    if (data.containsKey('translation_fa')) {
      context.handle(
        _translationFaMeta,
        translationFa.isAcceptableOrUnknown(
          data['translation_fa']!,
          _translationFaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationFaMeta);
    }
    if (data.containsKey('example_en')) {
      context.handle(
        _exampleEnMeta,
        exampleEn.isAcceptableOrUnknown(data['example_en']!, _exampleEnMeta),
      );
    }
    if (data.containsKey('example_fa')) {
      context.handle(
        _exampleFaMeta,
        exampleFa.isAcceptableOrUnknown(data['example_fa']!, _exampleFaMeta),
      );
    }
    if (data.containsKey('synonyms')) {
      context.handle(
        _synonymsMeta,
        synonyms.isAcceptableOrUnknown(data['synonyms']!, _synonymsMeta),
      );
    }
    if (data.containsKey('antonyms')) {
      context.handle(
        _antonymsMeta,
        antonyms.isAcceptableOrUnknown(data['antonyms']!, _antonymsMeta),
      );
    }
    if (data.containsKey('collocations')) {
      context.handle(
        _collocationsMeta,
        collocations.isAcceptableOrUnknown(
          data['collocations']!,
          _collocationsMeta,
        ),
      );
    }
    if (data.containsKey('openjam_word_id')) {
      context.handle(
        _openjamWordIdMeta,
        openjamWordId.isAcceptableOrUnknown(
          data['openjam_word_id']!,
          _openjamWordIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CuratedWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CuratedWord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      phonetic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic'],
      )!,
      pos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pos'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      definitionEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_en'],
      )!,
      translationFa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_fa'],
      )!,
      exampleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_en'],
      )!,
      exampleFa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_fa'],
      )!,
      synonyms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synonyms'],
      )!,
      antonyms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}antonyms'],
      )!,
      collocations: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collocations'],
      )!,
      openjamWordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}openjam_word_id'],
      ),
    );
  }

  @override
  $CuratedWordsTable createAlias(String alias) {
    return $CuratedWordsTable(attachedDatabase, alias);
  }
}

class CuratedWord extends DataClass implements Insertable<CuratedWord> {
  final String id;
  final String word;
  final String phonetic;
  final String pos;
  final String level;
  final String category;
  final String emoji;
  final String definitionEn;
  final String translationFa;
  final String exampleEn;
  final String exampleFa;
  final String synonyms;
  final String antonyms;
  final String collocations;
  final String? openjamWordId;
  const CuratedWord({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.pos,
    required this.level,
    required this.category,
    required this.emoji,
    required this.definitionEn,
    required this.translationFa,
    required this.exampleEn,
    required this.exampleFa,
    required this.synonyms,
    required this.antonyms,
    required this.collocations,
    this.openjamWordId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word'] = Variable<String>(word);
    map['phonetic'] = Variable<String>(phonetic);
    map['pos'] = Variable<String>(pos);
    map['level'] = Variable<String>(level);
    map['category'] = Variable<String>(category);
    map['emoji'] = Variable<String>(emoji);
    map['definition_en'] = Variable<String>(definitionEn);
    map['translation_fa'] = Variable<String>(translationFa);
    map['example_en'] = Variable<String>(exampleEn);
    map['example_fa'] = Variable<String>(exampleFa);
    map['synonyms'] = Variable<String>(synonyms);
    map['antonyms'] = Variable<String>(antonyms);
    map['collocations'] = Variable<String>(collocations);
    if (!nullToAbsent || openjamWordId != null) {
      map['openjam_word_id'] = Variable<String>(openjamWordId);
    }
    return map;
  }

  CuratedWordsCompanion toCompanion(bool nullToAbsent) {
    return CuratedWordsCompanion(
      id: Value(id),
      word: Value(word),
      phonetic: Value(phonetic),
      pos: Value(pos),
      level: Value(level),
      category: Value(category),
      emoji: Value(emoji),
      definitionEn: Value(definitionEn),
      translationFa: Value(translationFa),
      exampleEn: Value(exampleEn),
      exampleFa: Value(exampleFa),
      synonyms: Value(synonyms),
      antonyms: Value(antonyms),
      collocations: Value(collocations),
      openjamWordId: openjamWordId == null && nullToAbsent
          ? const Value.absent()
          : Value(openjamWordId),
    );
  }

  factory CuratedWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CuratedWord(
      id: serializer.fromJson<String>(json['id']),
      word: serializer.fromJson<String>(json['word']),
      phonetic: serializer.fromJson<String>(json['phonetic']),
      pos: serializer.fromJson<String>(json['pos']),
      level: serializer.fromJson<String>(json['level']),
      category: serializer.fromJson<String>(json['category']),
      emoji: serializer.fromJson<String>(json['emoji']),
      definitionEn: serializer.fromJson<String>(json['definitionEn']),
      translationFa: serializer.fromJson<String>(json['translationFa']),
      exampleEn: serializer.fromJson<String>(json['exampleEn']),
      exampleFa: serializer.fromJson<String>(json['exampleFa']),
      synonyms: serializer.fromJson<String>(json['synonyms']),
      antonyms: serializer.fromJson<String>(json['antonyms']),
      collocations: serializer.fromJson<String>(json['collocations']),
      openjamWordId: serializer.fromJson<String?>(json['openjamWordId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'word': serializer.toJson<String>(word),
      'phonetic': serializer.toJson<String>(phonetic),
      'pos': serializer.toJson<String>(pos),
      'level': serializer.toJson<String>(level),
      'category': serializer.toJson<String>(category),
      'emoji': serializer.toJson<String>(emoji),
      'definitionEn': serializer.toJson<String>(definitionEn),
      'translationFa': serializer.toJson<String>(translationFa),
      'exampleEn': serializer.toJson<String>(exampleEn),
      'exampleFa': serializer.toJson<String>(exampleFa),
      'synonyms': serializer.toJson<String>(synonyms),
      'antonyms': serializer.toJson<String>(antonyms),
      'collocations': serializer.toJson<String>(collocations),
      'openjamWordId': serializer.toJson<String?>(openjamWordId),
    };
  }

  CuratedWord copyWith({
    String? id,
    String? word,
    String? phonetic,
    String? pos,
    String? level,
    String? category,
    String? emoji,
    String? definitionEn,
    String? translationFa,
    String? exampleEn,
    String? exampleFa,
    String? synonyms,
    String? antonyms,
    String? collocations,
    Value<String?> openjamWordId = const Value.absent(),
  }) => CuratedWord(
    id: id ?? this.id,
    word: word ?? this.word,
    phonetic: phonetic ?? this.phonetic,
    pos: pos ?? this.pos,
    level: level ?? this.level,
    category: category ?? this.category,
    emoji: emoji ?? this.emoji,
    definitionEn: definitionEn ?? this.definitionEn,
    translationFa: translationFa ?? this.translationFa,
    exampleEn: exampleEn ?? this.exampleEn,
    exampleFa: exampleFa ?? this.exampleFa,
    synonyms: synonyms ?? this.synonyms,
    antonyms: antonyms ?? this.antonyms,
    collocations: collocations ?? this.collocations,
    openjamWordId: openjamWordId.present
        ? openjamWordId.value
        : this.openjamWordId,
  );
  CuratedWord copyWithCompanion(CuratedWordsCompanion data) {
    return CuratedWord(
      id: data.id.present ? data.id.value : this.id,
      word: data.word.present ? data.word.value : this.word,
      phonetic: data.phonetic.present ? data.phonetic.value : this.phonetic,
      pos: data.pos.present ? data.pos.value : this.pos,
      level: data.level.present ? data.level.value : this.level,
      category: data.category.present ? data.category.value : this.category,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      definitionEn: data.definitionEn.present
          ? data.definitionEn.value
          : this.definitionEn,
      translationFa: data.translationFa.present
          ? data.translationFa.value
          : this.translationFa,
      exampleEn: data.exampleEn.present ? data.exampleEn.value : this.exampleEn,
      exampleFa: data.exampleFa.present ? data.exampleFa.value : this.exampleFa,
      synonyms: data.synonyms.present ? data.synonyms.value : this.synonyms,
      antonyms: data.antonyms.present ? data.antonyms.value : this.antonyms,
      collocations: data.collocations.present
          ? data.collocations.value
          : this.collocations,
      openjamWordId: data.openjamWordId.present
          ? data.openjamWordId.value
          : this.openjamWordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CuratedWord(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('phonetic: $phonetic, ')
          ..write('pos: $pos, ')
          ..write('level: $level, ')
          ..write('category: $category, ')
          ..write('emoji: $emoji, ')
          ..write('definitionEn: $definitionEn, ')
          ..write('translationFa: $translationFa, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleFa: $exampleFa, ')
          ..write('synonyms: $synonyms, ')
          ..write('antonyms: $antonyms, ')
          ..write('collocations: $collocations, ')
          ..write('openjamWordId: $openjamWordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    word,
    phonetic,
    pos,
    level,
    category,
    emoji,
    definitionEn,
    translationFa,
    exampleEn,
    exampleFa,
    synonyms,
    antonyms,
    collocations,
    openjamWordId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CuratedWord &&
          other.id == this.id &&
          other.word == this.word &&
          other.phonetic == this.phonetic &&
          other.pos == this.pos &&
          other.level == this.level &&
          other.category == this.category &&
          other.emoji == this.emoji &&
          other.definitionEn == this.definitionEn &&
          other.translationFa == this.translationFa &&
          other.exampleEn == this.exampleEn &&
          other.exampleFa == this.exampleFa &&
          other.synonyms == this.synonyms &&
          other.antonyms == this.antonyms &&
          other.collocations == this.collocations &&
          other.openjamWordId == this.openjamWordId);
}

class CuratedWordsCompanion extends UpdateCompanion<CuratedWord> {
  final Value<String> id;
  final Value<String> word;
  final Value<String> phonetic;
  final Value<String> pos;
  final Value<String> level;
  final Value<String> category;
  final Value<String> emoji;
  final Value<String> definitionEn;
  final Value<String> translationFa;
  final Value<String> exampleEn;
  final Value<String> exampleFa;
  final Value<String> synonyms;
  final Value<String> antonyms;
  final Value<String> collocations;
  final Value<String?> openjamWordId;
  final Value<int> rowid;
  const CuratedWordsCompanion({
    this.id = const Value.absent(),
    this.word = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.pos = const Value.absent(),
    this.level = const Value.absent(),
    this.category = const Value.absent(),
    this.emoji = const Value.absent(),
    this.definitionEn = const Value.absent(),
    this.translationFa = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.exampleFa = const Value.absent(),
    this.synonyms = const Value.absent(),
    this.antonyms = const Value.absent(),
    this.collocations = const Value.absent(),
    this.openjamWordId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CuratedWordsCompanion.insert({
    required String id,
    required String word,
    this.phonetic = const Value.absent(),
    this.pos = const Value.absent(),
    this.level = const Value.absent(),
    this.category = const Value.absent(),
    this.emoji = const Value.absent(),
    required String definitionEn,
    required String translationFa,
    this.exampleEn = const Value.absent(),
    this.exampleFa = const Value.absent(),
    this.synonyms = const Value.absent(),
    this.antonyms = const Value.absent(),
    this.collocations = const Value.absent(),
    this.openjamWordId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       word = Value(word),
       definitionEn = Value(definitionEn),
       translationFa = Value(translationFa);
  static Insertable<CuratedWord> custom({
    Expression<String>? id,
    Expression<String>? word,
    Expression<String>? phonetic,
    Expression<String>? pos,
    Expression<String>? level,
    Expression<String>? category,
    Expression<String>? emoji,
    Expression<String>? definitionEn,
    Expression<String>? translationFa,
    Expression<String>? exampleEn,
    Expression<String>? exampleFa,
    Expression<String>? synonyms,
    Expression<String>? antonyms,
    Expression<String>? collocations,
    Expression<String>? openjamWordId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (word != null) 'word': word,
      if (phonetic != null) 'phonetic': phonetic,
      if (pos != null) 'pos': pos,
      if (level != null) 'level': level,
      if (category != null) 'category': category,
      if (emoji != null) 'emoji': emoji,
      if (definitionEn != null) 'definition_en': definitionEn,
      if (translationFa != null) 'translation_fa': translationFa,
      if (exampleEn != null) 'example_en': exampleEn,
      if (exampleFa != null) 'example_fa': exampleFa,
      if (synonyms != null) 'synonyms': synonyms,
      if (antonyms != null) 'antonyms': antonyms,
      if (collocations != null) 'collocations': collocations,
      if (openjamWordId != null) 'openjam_word_id': openjamWordId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CuratedWordsCompanion copyWith({
    Value<String>? id,
    Value<String>? word,
    Value<String>? phonetic,
    Value<String>? pos,
    Value<String>? level,
    Value<String>? category,
    Value<String>? emoji,
    Value<String>? definitionEn,
    Value<String>? translationFa,
    Value<String>? exampleEn,
    Value<String>? exampleFa,
    Value<String>? synonyms,
    Value<String>? antonyms,
    Value<String>? collocations,
    Value<String?>? openjamWordId,
    Value<int>? rowid,
  }) {
    return CuratedWordsCompanion(
      id: id ?? this.id,
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      pos: pos ?? this.pos,
      level: level ?? this.level,
      category: category ?? this.category,
      emoji: emoji ?? this.emoji,
      definitionEn: definitionEn ?? this.definitionEn,
      translationFa: translationFa ?? this.translationFa,
      exampleEn: exampleEn ?? this.exampleEn,
      exampleFa: exampleFa ?? this.exampleFa,
      synonyms: synonyms ?? this.synonyms,
      antonyms: antonyms ?? this.antonyms,
      collocations: collocations ?? this.collocations,
      openjamWordId: openjamWordId ?? this.openjamWordId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (phonetic.present) {
      map['phonetic'] = Variable<String>(phonetic.value);
    }
    if (pos.present) {
      map['pos'] = Variable<String>(pos.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (definitionEn.present) {
      map['definition_en'] = Variable<String>(definitionEn.value);
    }
    if (translationFa.present) {
      map['translation_fa'] = Variable<String>(translationFa.value);
    }
    if (exampleEn.present) {
      map['example_en'] = Variable<String>(exampleEn.value);
    }
    if (exampleFa.present) {
      map['example_fa'] = Variable<String>(exampleFa.value);
    }
    if (synonyms.present) {
      map['synonyms'] = Variable<String>(synonyms.value);
    }
    if (antonyms.present) {
      map['antonyms'] = Variable<String>(antonyms.value);
    }
    if (collocations.present) {
      map['collocations'] = Variable<String>(collocations.value);
    }
    if (openjamWordId.present) {
      map['openjam_word_id'] = Variable<String>(openjamWordId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuratedWordsCompanion(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('phonetic: $phonetic, ')
          ..write('pos: $pos, ')
          ..write('level: $level, ')
          ..write('category: $category, ')
          ..write('emoji: $emoji, ')
          ..write('definitionEn: $definitionEn, ')
          ..write('translationFa: $translationFa, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleFa: $exampleFa, ')
          ..write('synonyms: $synonyms, ')
          ..write('antonyms: $antonyms, ')
          ..write('collocations: $collocations, ')
          ..write('openjamWordId: $openjamWordId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String key;
  final String value;
  const AppMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaData copyWith({String? key, String? value}) =>
      AppMetaData(key: key ?? this.key, value: value ?? this.value);
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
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
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlayerVocabularyTable extends PlayerVocabulary
    with TableInfo<$PlayerVocabularyTable, PlayerVocabularyData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerVocabularyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedMeta = const VerificationMeta('saved');
  @override
  late final GeneratedColumn<bool> saved = GeneratedColumn<bool>(
    'saved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("saved" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    saved,
    favorite,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_vocabulary';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerVocabularyData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('saved')) {
      context.handle(
        _savedMeta,
        saved.isAcceptableOrUnknown(data['saved']!, _savedMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  PlayerVocabularyData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerVocabularyData(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      saved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}saved'],
      )!,
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlayerVocabularyTable createAlias(String alias) {
    return $PlayerVocabularyTable(attachedDatabase, alias);
  }
}

class PlayerVocabularyData extends DataClass
    implements Insertable<PlayerVocabularyData> {
  final String wordId;
  final bool saved;
  final bool favorite;
  final String? note;
  final int createdAt;
  final int updatedAt;
  const PlayerVocabularyData({
    required this.wordId,
    required this.saved,
    required this.favorite,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['saved'] = Variable<bool>(saved);
    map['favorite'] = Variable<bool>(favorite);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PlayerVocabularyCompanion toCompanion(bool nullToAbsent) {
    return PlayerVocabularyCompanion(
      wordId: Value(wordId),
      saved: Value(saved),
      favorite: Value(favorite),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlayerVocabularyData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerVocabularyData(
      wordId: serializer.fromJson<String>(json['wordId']),
      saved: serializer.fromJson<bool>(json['saved']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'saved': serializer.toJson<bool>(saved),
      'favorite': serializer.toJson<bool>(favorite),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PlayerVocabularyData copyWith({
    String? wordId,
    bool? saved,
    bool? favorite,
    Value<String?> note = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => PlayerVocabularyData(
    wordId: wordId ?? this.wordId,
    saved: saved ?? this.saved,
    favorite: favorite ?? this.favorite,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlayerVocabularyData copyWithCompanion(PlayerVocabularyCompanion data) {
    return PlayerVocabularyData(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      saved: data.saved.present ? data.saved.value : this.saved,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerVocabularyData(')
          ..write('wordId: $wordId, ')
          ..write('saved: $saved, ')
          ..write('favorite: $favorite, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(wordId, saved, favorite, note, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerVocabularyData &&
          other.wordId == this.wordId &&
          other.saved == this.saved &&
          other.favorite == this.favorite &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlayerVocabularyCompanion extends UpdateCompanion<PlayerVocabularyData> {
  final Value<String> wordId;
  final Value<bool> saved;
  final Value<bool> favorite;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PlayerVocabularyCompanion({
    this.wordId = const Value.absent(),
    this.saved = const Value.absent(),
    this.favorite = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayerVocabularyCompanion.insert({
    required String wordId,
    this.saved = const Value.absent(),
    this.favorite = const Value.absent(),
    this.note = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlayerVocabularyData> custom({
    Expression<String>? wordId,
    Expression<bool>? saved,
    Expression<bool>? favorite,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (saved != null) 'saved': saved,
      if (favorite != null) 'favorite': favorite,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayerVocabularyCompanion copyWith({
    Value<String>? wordId,
    Value<bool>? saved,
    Value<bool>? favorite,
    Value<String?>? note,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlayerVocabularyCompanion(
      wordId: wordId ?? this.wordId,
      saved: saved ?? this.saved,
      favorite: favorite ?? this.favorite,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (saved.present) {
      map['saved'] = Variable<bool>(saved.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerVocabularyCompanion(')
          ..write('wordId: $wordId, ')
          ..write('saved: $saved, ')
          ..write('favorite: $favorite, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearningProgressTable extends LearningProgress
    with TableInfo<$LearningProgressTable, LearningProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearningProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encountersMeta = const VerificationMeta(
    'encounters',
  );
  @override
  late final GeneratedColumn<int> encounters = GeneratedColumn<int>(
    'encounters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _incorrectCountMeta = const VerificationMeta(
    'incorrectCount',
  );
  @override
  late final GeneratedColumn<int> incorrectCount = GeneratedColumn<int>(
    'incorrect_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _masteryMeta = const VerificationMeta(
    'mastery',
  );
  @override
  late final GeneratedColumn<double> mastery = GeneratedColumn<double>(
    'mastery',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _easeFactorMeta = const VerificationMeta(
    'easeFactor',
  );
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
    'ease_factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _lastPlayedAtMeta = const VerificationMeta(
    'lastPlayedAt',
  );
  @override
  late final GeneratedColumn<int> lastPlayedAt = GeneratedColumn<int>(
    'last_played_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCorrectAtMeta = const VerificationMeta(
    'lastCorrectAt',
  );
  @override
  late final GeneratedColumn<int> lastCorrectAt = GeneratedColumn<int>(
    'last_correct_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewDueAtMeta = const VerificationMeta(
    'reviewDueAt',
  );
  @override
  late final GeneratedColumn<int> reviewDueAt = GeneratedColumn<int>(
    'review_due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    encounters,
    attempts,
    correctCount,
    incorrectCount,
    mastery,
    repetitions,
    intervalDays,
    easeFactor,
    lastPlayedAt,
    lastCorrectAt,
    reviewDueAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learning_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearningProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('encounters')) {
      context.handle(
        _encountersMeta,
        encounters.isAcceptableOrUnknown(data['encounters']!, _encountersMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    }
    if (data.containsKey('incorrect_count')) {
      context.handle(
        _incorrectCountMeta,
        incorrectCount.isAcceptableOrUnknown(
          data['incorrect_count']!,
          _incorrectCountMeta,
        ),
      );
    }
    if (data.containsKey('mastery')) {
      context.handle(
        _masteryMeta,
        mastery.isAcceptableOrUnknown(data['mastery']!, _masteryMeta),
      );
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
        _easeFactorMeta,
        easeFactor.isAcceptableOrUnknown(data['ease_factor']!, _easeFactorMeta),
      );
    }
    if (data.containsKey('last_played_at')) {
      context.handle(
        _lastPlayedAtMeta,
        lastPlayedAt.isAcceptableOrUnknown(
          data['last_played_at']!,
          _lastPlayedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_correct_at')) {
      context.handle(
        _lastCorrectAtMeta,
        lastCorrectAt.isAcceptableOrUnknown(
          data['last_correct_at']!,
          _lastCorrectAtMeta,
        ),
      );
    }
    if (data.containsKey('review_due_at')) {
      context.handle(
        _reviewDueAtMeta,
        reviewDueAt.isAcceptableOrUnknown(
          data['review_due_at']!,
          _reviewDueAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  LearningProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearningProgressData(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      encounters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}encounters'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      incorrectCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_count'],
      )!,
      mastery: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mastery'],
      )!,
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      easeFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease_factor'],
      )!,
      lastPlayedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_played_at'],
      ),
      lastCorrectAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_correct_at'],
      ),
      reviewDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_due_at'],
      ),
    );
  }

  @override
  $LearningProgressTable createAlias(String alias) {
    return $LearningProgressTable(attachedDatabase, alias);
  }
}

class LearningProgressData extends DataClass
    implements Insertable<LearningProgressData> {
  final String wordId;
  final int encounters;
  final int attempts;
  final int correctCount;
  final int incorrectCount;
  final double mastery;
  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final int? lastPlayedAt;
  final int? lastCorrectAt;
  final int? reviewDueAt;
  const LearningProgressData({
    required this.wordId,
    required this.encounters,
    required this.attempts,
    required this.correctCount,
    required this.incorrectCount,
    required this.mastery,
    required this.repetitions,
    required this.intervalDays,
    required this.easeFactor,
    this.lastPlayedAt,
    this.lastCorrectAt,
    this.reviewDueAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['encounters'] = Variable<int>(encounters);
    map['attempts'] = Variable<int>(attempts);
    map['correct_count'] = Variable<int>(correctCount);
    map['incorrect_count'] = Variable<int>(incorrectCount);
    map['mastery'] = Variable<double>(mastery);
    map['repetitions'] = Variable<int>(repetitions);
    map['interval_days'] = Variable<int>(intervalDays);
    map['ease_factor'] = Variable<double>(easeFactor);
    if (!nullToAbsent || lastPlayedAt != null) {
      map['last_played_at'] = Variable<int>(lastPlayedAt);
    }
    if (!nullToAbsent || lastCorrectAt != null) {
      map['last_correct_at'] = Variable<int>(lastCorrectAt);
    }
    if (!nullToAbsent || reviewDueAt != null) {
      map['review_due_at'] = Variable<int>(reviewDueAt);
    }
    return map;
  }

  LearningProgressCompanion toCompanion(bool nullToAbsent) {
    return LearningProgressCompanion(
      wordId: Value(wordId),
      encounters: Value(encounters),
      attempts: Value(attempts),
      correctCount: Value(correctCount),
      incorrectCount: Value(incorrectCount),
      mastery: Value(mastery),
      repetitions: Value(repetitions),
      intervalDays: Value(intervalDays),
      easeFactor: Value(easeFactor),
      lastPlayedAt: lastPlayedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedAt),
      lastCorrectAt: lastCorrectAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCorrectAt),
      reviewDueAt: reviewDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewDueAt),
    );
  }

  factory LearningProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearningProgressData(
      wordId: serializer.fromJson<String>(json['wordId']),
      encounters: serializer.fromJson<int>(json['encounters']),
      attempts: serializer.fromJson<int>(json['attempts']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      incorrectCount: serializer.fromJson<int>(json['incorrectCount']),
      mastery: serializer.fromJson<double>(json['mastery']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      lastPlayedAt: serializer.fromJson<int?>(json['lastPlayedAt']),
      lastCorrectAt: serializer.fromJson<int?>(json['lastCorrectAt']),
      reviewDueAt: serializer.fromJson<int?>(json['reviewDueAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'encounters': serializer.toJson<int>(encounters),
      'attempts': serializer.toJson<int>(attempts),
      'correctCount': serializer.toJson<int>(correctCount),
      'incorrectCount': serializer.toJson<int>(incorrectCount),
      'mastery': serializer.toJson<double>(mastery),
      'repetitions': serializer.toJson<int>(repetitions),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'lastPlayedAt': serializer.toJson<int?>(lastPlayedAt),
      'lastCorrectAt': serializer.toJson<int?>(lastCorrectAt),
      'reviewDueAt': serializer.toJson<int?>(reviewDueAt),
    };
  }

  LearningProgressData copyWith({
    String? wordId,
    int? encounters,
    int? attempts,
    int? correctCount,
    int? incorrectCount,
    double? mastery,
    int? repetitions,
    int? intervalDays,
    double? easeFactor,
    Value<int?> lastPlayedAt = const Value.absent(),
    Value<int?> lastCorrectAt = const Value.absent(),
    Value<int?> reviewDueAt = const Value.absent(),
  }) => LearningProgressData(
    wordId: wordId ?? this.wordId,
    encounters: encounters ?? this.encounters,
    attempts: attempts ?? this.attempts,
    correctCount: correctCount ?? this.correctCount,
    incorrectCount: incorrectCount ?? this.incorrectCount,
    mastery: mastery ?? this.mastery,
    repetitions: repetitions ?? this.repetitions,
    intervalDays: intervalDays ?? this.intervalDays,
    easeFactor: easeFactor ?? this.easeFactor,
    lastPlayedAt: lastPlayedAt.present ? lastPlayedAt.value : this.lastPlayedAt,
    lastCorrectAt: lastCorrectAt.present
        ? lastCorrectAt.value
        : this.lastCorrectAt,
    reviewDueAt: reviewDueAt.present ? reviewDueAt.value : this.reviewDueAt,
  );
  LearningProgressData copyWithCompanion(LearningProgressCompanion data) {
    return LearningProgressData(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      encounters: data.encounters.present
          ? data.encounters.value
          : this.encounters,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      incorrectCount: data.incorrectCount.present
          ? data.incorrectCount.value
          : this.incorrectCount,
      mastery: data.mastery.present ? data.mastery.value : this.mastery,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      easeFactor: data.easeFactor.present
          ? data.easeFactor.value
          : this.easeFactor,
      lastPlayedAt: data.lastPlayedAt.present
          ? data.lastPlayedAt.value
          : this.lastPlayedAt,
      lastCorrectAt: data.lastCorrectAt.present
          ? data.lastCorrectAt.value
          : this.lastCorrectAt,
      reviewDueAt: data.reviewDueAt.present
          ? data.reviewDueAt.value
          : this.reviewDueAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearningProgressData(')
          ..write('wordId: $wordId, ')
          ..write('encounters: $encounters, ')
          ..write('attempts: $attempts, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount, ')
          ..write('mastery: $mastery, ')
          ..write('repetitions: $repetitions, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('lastCorrectAt: $lastCorrectAt, ')
          ..write('reviewDueAt: $reviewDueAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    wordId,
    encounters,
    attempts,
    correctCount,
    incorrectCount,
    mastery,
    repetitions,
    intervalDays,
    easeFactor,
    lastPlayedAt,
    lastCorrectAt,
    reviewDueAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearningProgressData &&
          other.wordId == this.wordId &&
          other.encounters == this.encounters &&
          other.attempts == this.attempts &&
          other.correctCount == this.correctCount &&
          other.incorrectCount == this.incorrectCount &&
          other.mastery == this.mastery &&
          other.repetitions == this.repetitions &&
          other.intervalDays == this.intervalDays &&
          other.easeFactor == this.easeFactor &&
          other.lastPlayedAt == this.lastPlayedAt &&
          other.lastCorrectAt == this.lastCorrectAt &&
          other.reviewDueAt == this.reviewDueAt);
}

class LearningProgressCompanion extends UpdateCompanion<LearningProgressData> {
  final Value<String> wordId;
  final Value<int> encounters;
  final Value<int> attempts;
  final Value<int> correctCount;
  final Value<int> incorrectCount;
  final Value<double> mastery;
  final Value<int> repetitions;
  final Value<int> intervalDays;
  final Value<double> easeFactor;
  final Value<int?> lastPlayedAt;
  final Value<int?> lastCorrectAt;
  final Value<int?> reviewDueAt;
  final Value<int> rowid;
  const LearningProgressCompanion({
    this.wordId = const Value.absent(),
    this.encounters = const Value.absent(),
    this.attempts = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.incorrectCount = const Value.absent(),
    this.mastery = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.lastCorrectAt = const Value.absent(),
    this.reviewDueAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearningProgressCompanion.insert({
    required String wordId,
    this.encounters = const Value.absent(),
    this.attempts = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.incorrectCount = const Value.absent(),
    this.mastery = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.lastCorrectAt = const Value.absent(),
    this.reviewDueAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId);
  static Insertable<LearningProgressData> custom({
    Expression<String>? wordId,
    Expression<int>? encounters,
    Expression<int>? attempts,
    Expression<int>? correctCount,
    Expression<int>? incorrectCount,
    Expression<double>? mastery,
    Expression<int>? repetitions,
    Expression<int>? intervalDays,
    Expression<double>? easeFactor,
    Expression<int>? lastPlayedAt,
    Expression<int>? lastCorrectAt,
    Expression<int>? reviewDueAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (encounters != null) 'encounters': encounters,
      if (attempts != null) 'attempts': attempts,
      if (correctCount != null) 'correct_count': correctCount,
      if (incorrectCount != null) 'incorrect_count': incorrectCount,
      if (mastery != null) 'mastery': mastery,
      if (repetitions != null) 'repetitions': repetitions,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (lastPlayedAt != null) 'last_played_at': lastPlayedAt,
      if (lastCorrectAt != null) 'last_correct_at': lastCorrectAt,
      if (reviewDueAt != null) 'review_due_at': reviewDueAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearningProgressCompanion copyWith({
    Value<String>? wordId,
    Value<int>? encounters,
    Value<int>? attempts,
    Value<int>? correctCount,
    Value<int>? incorrectCount,
    Value<double>? mastery,
    Value<int>? repetitions,
    Value<int>? intervalDays,
    Value<double>? easeFactor,
    Value<int?>? lastPlayedAt,
    Value<int?>? lastCorrectAt,
    Value<int?>? reviewDueAt,
    Value<int>? rowid,
  }) {
    return LearningProgressCompanion(
      wordId: wordId ?? this.wordId,
      encounters: encounters ?? this.encounters,
      attempts: attempts ?? this.attempts,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
      mastery: mastery ?? this.mastery,
      repetitions: repetitions ?? this.repetitions,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      lastCorrectAt: lastCorrectAt ?? this.lastCorrectAt,
      reviewDueAt: reviewDueAt ?? this.reviewDueAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (encounters.present) {
      map['encounters'] = Variable<int>(encounters.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (incorrectCount.present) {
      map['incorrect_count'] = Variable<int>(incorrectCount.value);
    }
    if (mastery.present) {
      map['mastery'] = Variable<double>(mastery.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (lastPlayedAt.present) {
      map['last_played_at'] = Variable<int>(lastPlayedAt.value);
    }
    if (lastCorrectAt.present) {
      map['last_correct_at'] = Variable<int>(lastCorrectAt.value);
    }
    if (reviewDueAt.present) {
      map['review_due_at'] = Variable<int>(reviewDueAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearningProgressCompanion(')
          ..write('wordId: $wordId, ')
          ..write('encounters: $encounters, ')
          ..write('attempts: $attempts, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount, ')
          ..write('mastery: $mastery, ')
          ..write('repetitions: $repetitions, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('lastCorrectAt: $lastCorrectAt, ')
          ..write('reviewDueAt: $reviewDueAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GameSessionsTable extends GameSessions
    with TableInfo<$GameSessionsTable, GameSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameTypeMeta = const VerificationMeta(
    'gameType',
  );
  @override
  late final GeneratedColumn<String> gameType = GeneratedColumn<String>(
    'game_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageIdMeta = const VerificationMeta(
    'stageId',
  );
  @override
  late final GeneratedColumn<String> stageId = GeneratedColumn<String>(
    'stage_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _questionsAnsweredMeta = const VerificationMeta(
    'questionsAnswered',
  );
  @override
  late final GeneratedColumn<int> questionsAnswered = GeneratedColumn<int>(
    'questions_answered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctAnswersMeta = const VerificationMeta(
    'correctAnswers',
  );
  @override
  late final GeneratedColumn<int> correctAnswers = GeneratedColumn<int>(
    'correct_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _incorrectAnswersMeta = const VerificationMeta(
    'incorrectAnswers',
  );
  @override
  late final GeneratedColumn<int> incorrectAnswers = GeneratedColumn<int>(
    'incorrect_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _victoryMeta = const VerificationMeta(
    'victory',
  );
  @override
  late final GeneratedColumn<bool> victory = GeneratedColumn<bool>(
    'victory',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("victory" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameType,
    stageId,
    startedAt,
    endedAt,
    durationMs,
    score,
    questionsAnswered,
    correctAnswers,
    incorrectAnswers,
    victory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('game_type')) {
      context.handle(
        _gameTypeMeta,
        gameType.isAcceptableOrUnknown(data['game_type']!, _gameTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_gameTypeMeta);
    }
    if (data.containsKey('stage_id')) {
      context.handle(
        _stageIdMeta,
        stageId.isAcceptableOrUnknown(data['stage_id']!, _stageIdMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('questions_answered')) {
      context.handle(
        _questionsAnsweredMeta,
        questionsAnswered.isAcceptableOrUnknown(
          data['questions_answered']!,
          _questionsAnsweredMeta,
        ),
      );
    }
    if (data.containsKey('correct_answers')) {
      context.handle(
        _correctAnswersMeta,
        correctAnswers.isAcceptableOrUnknown(
          data['correct_answers']!,
          _correctAnswersMeta,
        ),
      );
    }
    if (data.containsKey('incorrect_answers')) {
      context.handle(
        _incorrectAnswersMeta,
        incorrectAnswers.isAcceptableOrUnknown(
          data['incorrect_answers']!,
          _incorrectAnswersMeta,
        ),
      );
    }
    if (data.containsKey('victory')) {
      context.handle(
        _victoryMeta,
        victory.isAcceptableOrUnknown(data['victory']!, _victoryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      gameType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_type'],
      )!,
      stageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage_id'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      questionsAnswered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}questions_answered'],
      )!,
      correctAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_answers'],
      )!,
      incorrectAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_answers'],
      )!,
      victory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}victory'],
      )!,
    );
  }

  @override
  $GameSessionsTable createAlias(String alias) {
    return $GameSessionsTable(attachedDatabase, alias);
  }
}

class GameSession extends DataClass implements Insertable<GameSession> {
  final String id;
  final String gameType;
  final String? stageId;
  final int startedAt;
  final int? endedAt;
  final int? durationMs;
  final int score;
  final int questionsAnswered;
  final int correctAnswers;
  final int incorrectAnswers;
  final bool victory;
  const GameSession({
    required this.id,
    required this.gameType,
    this.stageId,
    required this.startedAt,
    this.endedAt,
    this.durationMs,
    required this.score,
    required this.questionsAnswered,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.victory,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['game_type'] = Variable<String>(gameType);
    if (!nullToAbsent || stageId != null) {
      map['stage_id'] = Variable<String>(stageId);
    }
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['score'] = Variable<int>(score);
    map['questions_answered'] = Variable<int>(questionsAnswered);
    map['correct_answers'] = Variable<int>(correctAnswers);
    map['incorrect_answers'] = Variable<int>(incorrectAnswers);
    map['victory'] = Variable<bool>(victory);
    return map;
  }

  GameSessionsCompanion toCompanion(bool nullToAbsent) {
    return GameSessionsCompanion(
      id: Value(id),
      gameType: Value(gameType),
      stageId: stageId == null && nullToAbsent
          ? const Value.absent()
          : Value(stageId),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      score: Value(score),
      questionsAnswered: Value(questionsAnswered),
      correctAnswers: Value(correctAnswers),
      incorrectAnswers: Value(incorrectAnswers),
      victory: Value(victory),
    );
  }

  factory GameSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameSession(
      id: serializer.fromJson<String>(json['id']),
      gameType: serializer.fromJson<String>(json['gameType']),
      stageId: serializer.fromJson<String?>(json['stageId']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int?>(json['endedAt']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      score: serializer.fromJson<int>(json['score']),
      questionsAnswered: serializer.fromJson<int>(json['questionsAnswered']),
      correctAnswers: serializer.fromJson<int>(json['correctAnswers']),
      incorrectAnswers: serializer.fromJson<int>(json['incorrectAnswers']),
      victory: serializer.fromJson<bool>(json['victory']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gameType': serializer.toJson<String>(gameType),
      'stageId': serializer.toJson<String?>(stageId),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int?>(endedAt),
      'durationMs': serializer.toJson<int?>(durationMs),
      'score': serializer.toJson<int>(score),
      'questionsAnswered': serializer.toJson<int>(questionsAnswered),
      'correctAnswers': serializer.toJson<int>(correctAnswers),
      'incorrectAnswers': serializer.toJson<int>(incorrectAnswers),
      'victory': serializer.toJson<bool>(victory),
    };
  }

  GameSession copyWith({
    String? id,
    String? gameType,
    Value<String?> stageId = const Value.absent(),
    int? startedAt,
    Value<int?> endedAt = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    int? score,
    int? questionsAnswered,
    int? correctAnswers,
    int? incorrectAnswers,
    bool? victory,
  }) => GameSession(
    id: id ?? this.id,
    gameType: gameType ?? this.gameType,
    stageId: stageId.present ? stageId.value : this.stageId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    score: score ?? this.score,
    questionsAnswered: questionsAnswered ?? this.questionsAnswered,
    correctAnswers: correctAnswers ?? this.correctAnswers,
    incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
    victory: victory ?? this.victory,
  );
  GameSession copyWithCompanion(GameSessionsCompanion data) {
    return GameSession(
      id: data.id.present ? data.id.value : this.id,
      gameType: data.gameType.present ? data.gameType.value : this.gameType,
      stageId: data.stageId.present ? data.stageId.value : this.stageId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      score: data.score.present ? data.score.value : this.score,
      questionsAnswered: data.questionsAnswered.present
          ? data.questionsAnswered.value
          : this.questionsAnswered,
      correctAnswers: data.correctAnswers.present
          ? data.correctAnswers.value
          : this.correctAnswers,
      incorrectAnswers: data.incorrectAnswers.present
          ? data.incorrectAnswers.value
          : this.incorrectAnswers,
      victory: data.victory.present ? data.victory.value : this.victory,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameSession(')
          ..write('id: $id, ')
          ..write('gameType: $gameType, ')
          ..write('stageId: $stageId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('score: $score, ')
          ..write('questionsAnswered: $questionsAnswered, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('incorrectAnswers: $incorrectAnswers, ')
          ..write('victory: $victory')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gameType,
    stageId,
    startedAt,
    endedAt,
    durationMs,
    score,
    questionsAnswered,
    correctAnswers,
    incorrectAnswers,
    victory,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameSession &&
          other.id == this.id &&
          other.gameType == this.gameType &&
          other.stageId == this.stageId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.durationMs == this.durationMs &&
          other.score == this.score &&
          other.questionsAnswered == this.questionsAnswered &&
          other.correctAnswers == this.correctAnswers &&
          other.incorrectAnswers == this.incorrectAnswers &&
          other.victory == this.victory);
}

class GameSessionsCompanion extends UpdateCompanion<GameSession> {
  final Value<String> id;
  final Value<String> gameType;
  final Value<String?> stageId;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<int?> durationMs;
  final Value<int> score;
  final Value<int> questionsAnswered;
  final Value<int> correctAnswers;
  final Value<int> incorrectAnswers;
  final Value<bool> victory;
  final Value<int> rowid;
  const GameSessionsCompanion({
    this.id = const Value.absent(),
    this.gameType = const Value.absent(),
    this.stageId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.score = const Value.absent(),
    this.questionsAnswered = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.incorrectAnswers = const Value.absent(),
    this.victory = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameSessionsCompanion.insert({
    required String id,
    required String gameType,
    this.stageId = const Value.absent(),
    required int startedAt,
    this.endedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.score = const Value.absent(),
    this.questionsAnswered = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.incorrectAnswers = const Value.absent(),
    this.victory = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       gameType = Value(gameType),
       startedAt = Value(startedAt);
  static Insertable<GameSession> custom({
    Expression<String>? id,
    Expression<String>? gameType,
    Expression<String>? stageId,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? durationMs,
    Expression<int>? score,
    Expression<int>? questionsAnswered,
    Expression<int>? correctAnswers,
    Expression<int>? incorrectAnswers,
    Expression<bool>? victory,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameType != null) 'game_type': gameType,
      if (stageId != null) 'stage_id': stageId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (score != null) 'score': score,
      if (questionsAnswered != null) 'questions_answered': questionsAnswered,
      if (correctAnswers != null) 'correct_answers': correctAnswers,
      if (incorrectAnswers != null) 'incorrect_answers': incorrectAnswers,
      if (victory != null) 'victory': victory,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? gameType,
    Value<String?>? stageId,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<int?>? durationMs,
    Value<int>? score,
    Value<int>? questionsAnswered,
    Value<int>? correctAnswers,
    Value<int>? incorrectAnswers,
    Value<bool>? victory,
    Value<int>? rowid,
  }) {
    return GameSessionsCompanion(
      id: id ?? this.id,
      gameType: gameType ?? this.gameType,
      stageId: stageId ?? this.stageId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationMs: durationMs ?? this.durationMs,
      score: score ?? this.score,
      questionsAnswered: questionsAnswered ?? this.questionsAnswered,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
      victory: victory ?? this.victory,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gameType.present) {
      map['game_type'] = Variable<String>(gameType.value);
    }
    if (stageId.present) {
      map['stage_id'] = Variable<String>(stageId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (questionsAnswered.present) {
      map['questions_answered'] = Variable<int>(questionsAnswered.value);
    }
    if (correctAnswers.present) {
      map['correct_answers'] = Variable<int>(correctAnswers.value);
    }
    if (incorrectAnswers.present) {
      map['incorrect_answers'] = Variable<int>(incorrectAnswers.value);
    }
    if (victory.present) {
      map['victory'] = Variable<bool>(victory.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameSessionsCompanion(')
          ..write('id: $id, ')
          ..write('gameType: $gameType, ')
          ..write('stageId: $stageId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('score: $score, ')
          ..write('questionsAnswered: $questionsAnswered, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('incorrectAnswers: $incorrectAnswers, ')
          ..write('victory: $victory, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnswerHistoryTable extends AnswerHistory
    with TableInfo<$AnswerHistoryTable, AnswerHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnswerHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES game_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senseIdMeta = const VerificationMeta(
    'senseId',
  );
  @override
  late final GeneratedColumn<String> senseId = GeneratedColumn<String>(
    'sense_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _selectedAnswerMeta = const VerificationMeta(
    'selectedAnswer',
  );
  @override
  late final GeneratedColumn<String> selectedAnswer = GeneratedColumn<String>(
    'selected_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctAnswerMeta = const VerificationMeta(
    'correctAnswer',
  );
  @override
  late final GeneratedColumn<String> correctAnswer = GeneratedColumn<String>(
    'correct_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _responseTimeMsMeta = const VerificationMeta(
    'responseTimeMs',
  );
  @override
  late final GeneratedColumn<int> responseTimeMs = GeneratedColumn<int>(
    'response_time_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<int> answeredAt = GeneratedColumn<int>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    wordId,
    senseId,
    selectedAnswer,
    correctAnswer,
    isCorrect,
    responseTimeMs,
    answeredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'answer_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnswerHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    }
    if (data.containsKey('sense_id')) {
      context.handle(
        _senseIdMeta,
        senseId.isAcceptableOrUnknown(data['sense_id']!, _senseIdMeta),
      );
    }
    if (data.containsKey('selected_answer')) {
      context.handle(
        _selectedAnswerMeta,
        selectedAnswer.isAcceptableOrUnknown(
          data['selected_answer']!,
          _selectedAnswerMeta,
        ),
      );
    }
    if (data.containsKey('correct_answer')) {
      context.handle(
        _correctAnswerMeta,
        correctAnswer.isAcceptableOrUnknown(
          data['correct_answer']!,
          _correctAnswerMeta,
        ),
      );
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('response_time_ms')) {
      context.handle(
        _responseTimeMsMeta,
        responseTimeMs.isAcceptableOrUnknown(
          data['response_time_ms']!,
          _responseTimeMsMeta,
        ),
      );
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnswerHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnswerHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      ),
      senseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sense_id'],
      ),
      selectedAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_answer'],
      ),
      correctAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_answer'],
      ),
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      responseTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}response_time_ms'],
      ),
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answered_at'],
      )!,
    );
  }

  @override
  $AnswerHistoryTable createAlias(String alias) {
    return $AnswerHistoryTable(attachedDatabase, alias);
  }
}

class AnswerHistoryData extends DataClass
    implements Insertable<AnswerHistoryData> {
  final int id;
  final String sessionId;
  final String? wordId;
  final String? senseId;
  final String? selectedAnswer;
  final String? correctAnswer;
  final bool isCorrect;
  final int? responseTimeMs;
  final int answeredAt;
  const AnswerHistoryData({
    required this.id,
    required this.sessionId,
    this.wordId,
    this.senseId,
    this.selectedAnswer,
    this.correctAnswer,
    required this.isCorrect,
    this.responseTimeMs,
    required this.answeredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    if (!nullToAbsent || wordId != null) {
      map['word_id'] = Variable<String>(wordId);
    }
    if (!nullToAbsent || senseId != null) {
      map['sense_id'] = Variable<String>(senseId);
    }
    if (!nullToAbsent || selectedAnswer != null) {
      map['selected_answer'] = Variable<String>(selectedAnswer);
    }
    if (!nullToAbsent || correctAnswer != null) {
      map['correct_answer'] = Variable<String>(correctAnswer);
    }
    map['is_correct'] = Variable<bool>(isCorrect);
    if (!nullToAbsent || responseTimeMs != null) {
      map['response_time_ms'] = Variable<int>(responseTimeMs);
    }
    map['answered_at'] = Variable<int>(answeredAt);
    return map;
  }

  AnswerHistoryCompanion toCompanion(bool nullToAbsent) {
    return AnswerHistoryCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      wordId: wordId == null && nullToAbsent
          ? const Value.absent()
          : Value(wordId),
      senseId: senseId == null && nullToAbsent
          ? const Value.absent()
          : Value(senseId),
      selectedAnswer: selectedAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedAnswer),
      correctAnswer: correctAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(correctAnswer),
      isCorrect: Value(isCorrect),
      responseTimeMs: responseTimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(responseTimeMs),
      answeredAt: Value(answeredAt),
    );
  }

  factory AnswerHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnswerHistoryData(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      wordId: serializer.fromJson<String?>(json['wordId']),
      senseId: serializer.fromJson<String?>(json['senseId']),
      selectedAnswer: serializer.fromJson<String?>(json['selectedAnswer']),
      correctAnswer: serializer.fromJson<String?>(json['correctAnswer']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      responseTimeMs: serializer.fromJson<int?>(json['responseTimeMs']),
      answeredAt: serializer.fromJson<int>(json['answeredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'wordId': serializer.toJson<String?>(wordId),
      'senseId': serializer.toJson<String?>(senseId),
      'selectedAnswer': serializer.toJson<String?>(selectedAnswer),
      'correctAnswer': serializer.toJson<String?>(correctAnswer),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'responseTimeMs': serializer.toJson<int?>(responseTimeMs),
      'answeredAt': serializer.toJson<int>(answeredAt),
    };
  }

  AnswerHistoryData copyWith({
    int? id,
    String? sessionId,
    Value<String?> wordId = const Value.absent(),
    Value<String?> senseId = const Value.absent(),
    Value<String?> selectedAnswer = const Value.absent(),
    Value<String?> correctAnswer = const Value.absent(),
    bool? isCorrect,
    Value<int?> responseTimeMs = const Value.absent(),
    int? answeredAt,
  }) => AnswerHistoryData(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    wordId: wordId.present ? wordId.value : this.wordId,
    senseId: senseId.present ? senseId.value : this.senseId,
    selectedAnswer: selectedAnswer.present
        ? selectedAnswer.value
        : this.selectedAnswer,
    correctAnswer: correctAnswer.present
        ? correctAnswer.value
        : this.correctAnswer,
    isCorrect: isCorrect ?? this.isCorrect,
    responseTimeMs: responseTimeMs.present
        ? responseTimeMs.value
        : this.responseTimeMs,
    answeredAt: answeredAt ?? this.answeredAt,
  );
  AnswerHistoryData copyWithCompanion(AnswerHistoryCompanion data) {
    return AnswerHistoryData(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      senseId: data.senseId.present ? data.senseId.value : this.senseId,
      selectedAnswer: data.selectedAnswer.present
          ? data.selectedAnswer.value
          : this.selectedAnswer,
      correctAnswer: data.correctAnswer.present
          ? data.correctAnswer.value
          : this.correctAnswer,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      responseTimeMs: data.responseTimeMs.present
          ? data.responseTimeMs.value
          : this.responseTimeMs,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnswerHistoryData(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('wordId: $wordId, ')
          ..write('senseId: $senseId, ')
          ..write('selectedAnswer: $selectedAnswer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    wordId,
    senseId,
    selectedAnswer,
    correctAnswer,
    isCorrect,
    responseTimeMs,
    answeredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnswerHistoryData &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.wordId == this.wordId &&
          other.senseId == this.senseId &&
          other.selectedAnswer == this.selectedAnswer &&
          other.correctAnswer == this.correctAnswer &&
          other.isCorrect == this.isCorrect &&
          other.responseTimeMs == this.responseTimeMs &&
          other.answeredAt == this.answeredAt);
}

class AnswerHistoryCompanion extends UpdateCompanion<AnswerHistoryData> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<String?> wordId;
  final Value<String?> senseId;
  final Value<String?> selectedAnswer;
  final Value<String?> correctAnswer;
  final Value<bool> isCorrect;
  final Value<int?> responseTimeMs;
  final Value<int> answeredAt;
  const AnswerHistoryCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.wordId = const Value.absent(),
    this.senseId = const Value.absent(),
    this.selectedAnswer = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.responseTimeMs = const Value.absent(),
    this.answeredAt = const Value.absent(),
  });
  AnswerHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    this.wordId = const Value.absent(),
    this.senseId = const Value.absent(),
    this.selectedAnswer = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    required bool isCorrect,
    this.responseTimeMs = const Value.absent(),
    required int answeredAt,
  }) : sessionId = Value(sessionId),
       isCorrect = Value(isCorrect),
       answeredAt = Value(answeredAt);
  static Insertable<AnswerHistoryData> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<String>? wordId,
    Expression<String>? senseId,
    Expression<String>? selectedAnswer,
    Expression<String>? correctAnswer,
    Expression<bool>? isCorrect,
    Expression<int>? responseTimeMs,
    Expression<int>? answeredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (wordId != null) 'word_id': wordId,
      if (senseId != null) 'sense_id': senseId,
      if (selectedAnswer != null) 'selected_answer': selectedAnswer,
      if (correctAnswer != null) 'correct_answer': correctAnswer,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (responseTimeMs != null) 'response_time_ms': responseTimeMs,
      if (answeredAt != null) 'answered_at': answeredAt,
    });
  }

  AnswerHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? sessionId,
    Value<String?>? wordId,
    Value<String?>? senseId,
    Value<String?>? selectedAnswer,
    Value<String?>? correctAnswer,
    Value<bool>? isCorrect,
    Value<int?>? responseTimeMs,
    Value<int>? answeredAt,
  }) {
    return AnswerHistoryCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      wordId: wordId ?? this.wordId,
      senseId: senseId ?? this.senseId,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
      responseTimeMs: responseTimeMs ?? this.responseTimeMs,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (senseId.present) {
      map['sense_id'] = Variable<String>(senseId.value);
    }
    if (selectedAnswer.present) {
      map['selected_answer'] = Variable<String>(selectedAnswer.value);
    }
    if (correctAnswer.present) {
      map['correct_answer'] = Variable<String>(correctAnswer.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (responseTimeMs.present) {
      map['response_time_ms'] = Variable<int>(responseTimeMs.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<int>(answeredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswerHistoryCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('wordId: $wordId, ')
          ..write('senseId: $senseId, ')
          ..write('selectedAnswer: $selectedAnswer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }
}

class $TranslationReportsTable extends TranslationReports
    with TableInfo<$TranslationReportsTable, TranslationReport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _senseIdMeta = const VerificationMeta(
    'senseId',
  );
  @override
  late final GeneratedColumn<String> senseId = GeneratedColumn<String>(
    'sense_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    senseId,
    meaning,
    comment,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translation_reports';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranslationReport> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sense_id')) {
      context.handle(
        _senseIdMeta,
        senseId.isAcceptableOrUnknown(data['sense_id']!, _senseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senseIdMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TranslationReport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranslationReport(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      senseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sense_id'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TranslationReportsTable createAlias(String alias) {
    return $TranslationReportsTable(attachedDatabase, alias);
  }
}

class TranslationReport extends DataClass
    implements Insertable<TranslationReport> {
  final int id;
  final String senseId;
  final String? meaning;
  final String? comment;
  final int createdAt;
  const TranslationReport({
    required this.id,
    required this.senseId,
    this.meaning,
    this.comment,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sense_id'] = Variable<String>(senseId);
    if (!nullToAbsent || meaning != null) {
      map['meaning'] = Variable<String>(meaning);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TranslationReportsCompanion toCompanion(bool nullToAbsent) {
    return TranslationReportsCompanion(
      id: Value(id),
      senseId: Value(senseId),
      meaning: meaning == null && nullToAbsent
          ? const Value.absent()
          : Value(meaning),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      createdAt: Value(createdAt),
    );
  }

  factory TranslationReport.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranslationReport(
      id: serializer.fromJson<int>(json['id']),
      senseId: serializer.fromJson<String>(json['senseId']),
      meaning: serializer.fromJson<String?>(json['meaning']),
      comment: serializer.fromJson<String?>(json['comment']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'senseId': serializer.toJson<String>(senseId),
      'meaning': serializer.toJson<String?>(meaning),
      'comment': serializer.toJson<String?>(comment),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TranslationReport copyWith({
    int? id,
    String? senseId,
    Value<String?> meaning = const Value.absent(),
    Value<String?> comment = const Value.absent(),
    int? createdAt,
  }) => TranslationReport(
    id: id ?? this.id,
    senseId: senseId ?? this.senseId,
    meaning: meaning.present ? meaning.value : this.meaning,
    comment: comment.present ? comment.value : this.comment,
    createdAt: createdAt ?? this.createdAt,
  );
  TranslationReport copyWithCompanion(TranslationReportsCompanion data) {
    return TranslationReport(
      id: data.id.present ? data.id.value : this.id,
      senseId: data.senseId.present ? data.senseId.value : this.senseId,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      comment: data.comment.present ? data.comment.value : this.comment,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationReport(')
          ..write('id: $id, ')
          ..write('senseId: $senseId, ')
          ..write('meaning: $meaning, ')
          ..write('comment: $comment, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, senseId, meaning, comment, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranslationReport &&
          other.id == this.id &&
          other.senseId == this.senseId &&
          other.meaning == this.meaning &&
          other.comment == this.comment &&
          other.createdAt == this.createdAt);
}

class TranslationReportsCompanion extends UpdateCompanion<TranslationReport> {
  final Value<int> id;
  final Value<String> senseId;
  final Value<String?> meaning;
  final Value<String?> comment;
  final Value<int> createdAt;
  const TranslationReportsCompanion({
    this.id = const Value.absent(),
    this.senseId = const Value.absent(),
    this.meaning = const Value.absent(),
    this.comment = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TranslationReportsCompanion.insert({
    this.id = const Value.absent(),
    required String senseId,
    this.meaning = const Value.absent(),
    this.comment = const Value.absent(),
    required int createdAt,
  }) : senseId = Value(senseId),
       createdAt = Value(createdAt);
  static Insertable<TranslationReport> custom({
    Expression<int>? id,
    Expression<String>? senseId,
    Expression<String>? meaning,
    Expression<String>? comment,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (senseId != null) 'sense_id': senseId,
      if (meaning != null) 'meaning': meaning,
      if (comment != null) 'comment': comment,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TranslationReportsCompanion copyWith({
    Value<int>? id,
    Value<String>? senseId,
    Value<String?>? meaning,
    Value<String?>? comment,
    Value<int>? createdAt,
  }) {
    return TranslationReportsCompanion(
      id: id ?? this.id,
      senseId: senseId ?? this.senseId,
      meaning: meaning ?? this.meaning,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (senseId.present) {
      map['sense_id'] = Variable<String>(senseId.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationReportsCompanion(')
          ..write('id: $id, ')
          ..write('senseId: $senseId, ')
          ..write('meaning: $meaning, ')
          ..write('comment: $comment, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DatasetMetaTable datasetMeta = $DatasetMetaTable(this);
  late final $WordsTable words = $WordsTable(this);
  late final $WordSensesTable wordSenses = $WordSensesTable(this);
  late final $SenseTranslationsTable senseTranslations =
      $SenseTranslationsTable(this);
  late final $WordPhoneticsTable wordPhonetics = $WordPhoneticsTable(this);
  late final $WordFormsTable wordForms = $WordFormsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $WordCategoriesTable wordCategories = $WordCategoriesTable(this);
  late final $ExpressionsTable expressions = $ExpressionsTable(this);
  late final $ExpressionSensesTable expressionSenses = $ExpressionSensesTable(
    this,
  );
  late final $ExpressionTranslationsTable expressionTranslations =
      $ExpressionTranslationsTable(this);
  late final $CuratedWordsTable curatedWords = $CuratedWordsTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $PlayerVocabularyTable playerVocabulary = $PlayerVocabularyTable(
    this,
  );
  late final $LearningProgressTable learningProgress = $LearningProgressTable(
    this,
  );
  late final $GameSessionsTable gameSessions = $GameSessionsTable(this);
  late final $AnswerHistoryTable answerHistory = $AnswerHistoryTable(this);
  late final $TranslationReportsTable translationReports =
      $TranslationReportsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    datasetMeta,
    words,
    wordSenses,
    senseTranslations,
    wordPhonetics,
    wordForms,
    categories,
    wordCategories,
    expressions,
    expressionSenses,
    expressionTranslations,
    curatedWords,
    appMeta,
    playerVocabulary,
    learningProgress,
    gameSessions,
    answerHistory,
    translationReports,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_senses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'word_senses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sense_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_phonetics', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_forms', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('categories', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expressions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expression_senses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expression_senses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expression_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'game_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('answer_history', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DatasetMetaTableCreateCompanionBuilder =
    DatasetMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$DatasetMetaTableUpdateCompanionBuilder =
    DatasetMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$DatasetMetaTableFilterComposer
    extends Composer<_$AppDatabase, $DatasetMetaTable> {
  $$DatasetMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DatasetMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $DatasetMetaTable> {
  $$DatasetMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DatasetMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $DatasetMetaTable> {
  $$DatasetMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$DatasetMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DatasetMetaTable,
          DatasetMetaData,
          $$DatasetMetaTableFilterComposer,
          $$DatasetMetaTableOrderingComposer,
          $$DatasetMetaTableAnnotationComposer,
          $$DatasetMetaTableCreateCompanionBuilder,
          $$DatasetMetaTableUpdateCompanionBuilder,
          (
            DatasetMetaData,
            BaseReferences<_$AppDatabase, $DatasetMetaTable, DatasetMetaData>,
          ),
          DatasetMetaData,
          PrefetchHooks Function()
        > {
  $$DatasetMetaTableTableManager(_$AppDatabase db, $DatasetMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DatasetMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DatasetMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DatasetMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => DatasetMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => DatasetMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DatasetMetaTable, DatasetMetaData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DatasetMetaTable,
                    DatasetMetaData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DatasetMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DatasetMetaTable,
      DatasetMetaData,
      $$DatasetMetaTableFilterComposer,
      $$DatasetMetaTableOrderingComposer,
      $$DatasetMetaTableAnnotationComposer,
      $$DatasetMetaTableCreateCompanionBuilder,
      $$DatasetMetaTableUpdateCompanionBuilder,
      (
        DatasetMetaData,
        BaseReferences<_$AppDatabase, $DatasetMetaTable, DatasetMetaData>,
      ),
      DatasetMetaData,
      PrefetchHooks Function()
    >;
typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  required String id,
  required String english,
  Value<int?> frequencyRank,
  Value<String?> level,
  Value<String?> sourceList,
  Value<String?> curatedId,
  Value<String?> emoji,
  Value<String?> primaryCategory,
  Value<bool> curatedLocked,
  Value<int> rowid,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<String> id,
  Value<String> english,
  Value<int?> frequencyRank,
  Value<String?> level,
  Value<String?> sourceList,
  Value<String?> curatedId,
  Value<String?> emoji,
  Value<String?> primaryCategory,
  Value<bool> curatedLocked,
  Value<int> rowid,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, Word> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordSensesTable, List<WordSense>>
  _wordSensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordSenses,
    aliasName: 'words__id__word_senses__word_id',
  );

  $$WordSensesTableProcessedTableManager get wordSensesRefs {
    final manager = $$WordSensesTableTableManager(
      $_db,
      $_db.wordSenses,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordSensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WordPhoneticsTable, List<WordPhonetic>>
  _wordPhoneticsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordPhonetics,
    aliasName: 'words__id__word_phonetics__word_id',
  );

  $$WordPhoneticsTableProcessedTableManager get wordPhoneticsRefs {
    final manager = $$WordPhoneticsTableTableManager(
      $_db,
      $_db.wordPhonetics,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordPhoneticsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WordFormsTable, List<WordForm>>
  _wordFormsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordForms,
    aliasName: 'words__id__word_forms__word_id',
  );

  $$WordFormsTableProcessedTableManager get wordFormsRefs {
    final manager = $$WordFormsTableTableManager(
      $_db,
      $_db.wordForms,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordFormsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WordCategoriesTable, List<WordCategory>>
  _wordCategoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordCategories,
    aliasName: 'words__id__word_categories__word_id',
  );

  $$WordCategoriesTableProcessedTableManager get wordCategoriesRefs {
    final manager = $$WordCategoriesTableTableManager(
      $_db,
      $_db.wordCategories,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordCategoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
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

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceList => $composableBuilder(
    column: $table.sourceList,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get curatedId => $composableBuilder(
    column: $table.curatedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get curatedLocked => $composableBuilder(
    column: $table.curatedLocked,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wordSensesRefs(
    Expression<bool> Function($$WordSensesTableFilterComposer f) f,
  ) {
    final $$WordSensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordSenses,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordSensesTableFilterComposer(
            $db: $db,
            $table: $db.wordSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wordPhoneticsRefs(
    Expression<bool> Function($$WordPhoneticsTableFilterComposer f) f,
  ) {
    final $$WordPhoneticsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordPhonetics,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPhoneticsTableFilterComposer(
            $db: $db,
            $table: $db.wordPhonetics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wordFormsRefs(
    Expression<bool> Function($$WordFormsTableFilterComposer f) f,
  ) {
    final $$WordFormsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordForms,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordFormsTableFilterComposer(
            $db: $db,
            $table: $db.wordForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wordCategoriesRefs(
    Expression<bool> Function($$WordCategoriesTableFilterComposer f) f,
  ) {
    final $$WordCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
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

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceList => $composableBuilder(
    column: $table.sourceList,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get curatedId => $composableBuilder(
    column: $table.curatedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get curatedLocked => $composableBuilder(
    column: $table.curatedLocked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get sourceList => $composableBuilder(
    column: $table.sourceList,
    builder: (column) => column,
  );

  GeneratedColumn<String> get curatedId =>
      $composableBuilder(column: $table.curatedId, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get curatedLocked => $composableBuilder(
    column: $table.curatedLocked,
    builder: (column) => column,
  );

  Expression<T> wordSensesRefs<T extends Object>(
    Expression<T> Function($$WordSensesTableAnnotationComposer a) f,
  ) {
    final $$WordSensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordSenses,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordSensesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wordPhoneticsRefs<T extends Object>(
    Expression<T> Function($$WordPhoneticsTableAnnotationComposer a) f,
  ) {
    final $$WordPhoneticsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordPhonetics,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPhoneticsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordPhonetics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wordFormsRefs<T extends Object>(
    Expression<T> Function($$WordFormsTableAnnotationComposer a) f,
  ) {
    final $$WordFormsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordForms,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordFormsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wordCategoriesRefs<T extends Object>(
    Expression<T> Function($$WordCategoriesTableAnnotationComposer a) f,
  ) {
    final $$WordCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordsTable,
          Word,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (Word, $$WordsTableReferences),
          Word,
          PrefetchHooks Function({
            bool wordSensesRefs,
            bool wordPhoneticsRefs,
            bool wordFormsRefs,
            bool wordCategoriesRefs,
          })
        > {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<int?> frequencyRank = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> sourceList = const Value.absent(),
                Value<String?> curatedId = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String?> primaryCategory = const Value.absent(),
                Value<bool> curatedLocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                english: english,
                frequencyRank: frequencyRank,
                level: level,
                sourceList: sourceList,
                curatedId: curatedId,
                emoji: emoji,
                primaryCategory: primaryCategory,
                curatedLocked: curatedLocked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String english,
                Value<int?> frequencyRank = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> sourceList = const Value.absent(),
                Value<String?> curatedId = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String?> primaryCategory = const Value.absent(),
                Value<bool> curatedLocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                english: english,
                frequencyRank: frequencyRank,
                level: level,
                sourceList: sourceList,
                curatedId: curatedId,
                emoji: emoji,
                primaryCategory: primaryCategory,
                curatedLocked: curatedLocked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, Word>(table),
                  $$WordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                wordSensesRefs = false,
                wordPhoneticsRefs = false,
                wordFormsRefs = false,
                wordCategoriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wordSensesRefs) db.wordSenses,
                    if (wordPhoneticsRefs) db.wordPhonetics,
                    if (wordFormsRefs) db.wordForms,
                    if (wordCategoriesRefs) db.wordCategories,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wordSensesRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          WordSense,
                          $WordSensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordSensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordSensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (wordPhoneticsRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          WordPhonetic,
                          $WordPhoneticsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordPhoneticsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordPhoneticsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (wordFormsRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          WordForm,
                          $WordFormsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordFormsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordFormsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (wordCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          WordCategory,
                          $WordCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordCategoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordsTable,
      Word,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (Word, $$WordsTableReferences),
      Word,
      PrefetchHooks Function({
        bool wordSensesRefs,
        bool wordPhoneticsRefs,
        bool wordFormsRefs,
        bool wordCategoriesRefs,
      })
    >;
typedef $$WordSensesTableCreateCompanionBuilder = WordSensesCompanion Function({
  required String id,
  required String wordId,
  required String partOfSpeech,
  required int senseOrder,
  required String definitionEn,
  Value<String?> exampleEn,
  Value<String> source,
  Value<int> rowid,
});
typedef $$WordSensesTableUpdateCompanionBuilder = WordSensesCompanion Function({
  Value<String> id,
  Value<String> wordId,
  Value<String> partOfSpeech,
  Value<int> senseOrder,
  Value<String> definitionEn,
  Value<String?> exampleEn,
  Value<String> source,
  Value<int> rowid,
});

final class $$WordSensesTableReferences
    extends BaseReferences<_$AppDatabase, $WordSensesTable, WordSense> {
  $$WordSensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_senses__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SenseTranslationsTable, List<SenseTranslation>>
  _senseTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.senseTranslations,
        aliasName: 'word_senses__id__sense_translations__sense_id',
      );

  $$SenseTranslationsTableProcessedTableManager get senseTranslationsRefs {
    final manager = $$SenseTranslationsTableTableManager(
      $_db,
      $_db.senseTranslations,
    ).filter((f) => f.senseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _senseTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WordSensesTableFilterComposer
    extends Composer<_$AppDatabase, $WordSensesTable> {
  $$WordSensesTableFilterComposer({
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

  ColumnFilters<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get senseOrder => $composableBuilder(
    column: $table.senseOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> senseTranslationsRefs(
    Expression<bool> Function($$SenseTranslationsTableFilterComposer f) f,
  ) {
    final $$SenseTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.senseTranslations,
      getReferencedColumn: (t) => t.senseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SenseTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.senseTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordSensesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordSensesTable> {
  $$WordSensesTableOrderingComposer({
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

  ColumnOrderings<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get senseOrder => $composableBuilder(
    column: $table.senseOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordSensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordSensesTable> {
  $$WordSensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => column,
  );

  GeneratedColumn<int> get senseOrder => $composableBuilder(
    column: $table.senseOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleEn =>
      $composableBuilder(column: $table.exampleEn, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> senseTranslationsRefs<T extends Object>(
    Expression<T> Function($$SenseTranslationsTableAnnotationComposer a) f,
  ) {
    final $$SenseTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.senseTranslations,
          getReferencedColumn: (t) => t.senseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SenseTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.senseTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WordSensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordSensesTable,
          WordSense,
          $$WordSensesTableFilterComposer,
          $$WordSensesTableOrderingComposer,
          $$WordSensesTableAnnotationComposer,
          $$WordSensesTableCreateCompanionBuilder,
          $$WordSensesTableUpdateCompanionBuilder,
          (WordSense, $$WordSensesTableReferences),
          WordSense,
          PrefetchHooks Function({bool wordId, bool senseTranslationsRefs})
        > {
  $$WordSensesTableTableManager(_$AppDatabase db, $WordSensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordSensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordSensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordSensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String> partOfSpeech = const Value.absent(),
                Value<int> senseOrder = const Value.absent(),
                Value<String> definitionEn = const Value.absent(),
                Value<String?> exampleEn = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordSensesCompanion(
                id: id,
                wordId: wordId,
                partOfSpeech: partOfSpeech,
                senseOrder: senseOrder,
                definitionEn: definitionEn,
                exampleEn: exampleEn,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required String partOfSpeech,
                required int senseOrder,
                required String definitionEn,
                Value<String?> exampleEn = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordSensesCompanion.insert(
                id: id,
                wordId: wordId,
                partOfSpeech: partOfSpeech,
                senseOrder: senseOrder,
                definitionEn: definitionEn,
                exampleEn: exampleEn,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordSensesTable, WordSense>(table),
                  $$WordSensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({wordId = false, senseTranslationsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (senseTranslationsRefs) db.senseTranslations,
                  ],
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
                        if (wordId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.wordId,
                            referencedTable: $$WordSensesTableReferences
                                ._wordIdTable(db),
                            referencedColumn: $$WordSensesTableReferences
                                ._wordIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (senseTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          WordSense,
                          $WordSensesTable,
                          SenseTranslation,
                          $SenseTranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordSensesTableReferences
                              ._senseTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordSensesTableReferences(
                                db,
                                table,
                                p0,
                              ).senseTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sense_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WordSensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordSensesTable,
      WordSense,
      $$WordSensesTableFilterComposer,
      $$WordSensesTableOrderingComposer,
      $$WordSensesTableAnnotationComposer,
      $$WordSensesTableCreateCompanionBuilder,
      $$WordSensesTableUpdateCompanionBuilder,
      (WordSense, $$WordSensesTableReferences),
      WordSense,
      PrefetchHooks Function({bool wordId, bool senseTranslationsRefs})
    >;
typedef $$SenseTranslationsTableCreateCompanionBuilder =
    SenseTranslationsCompanion Function({
      required String id,
      required String senseId,
      required String languageCode,
      required String meaning,
      Value<String?> example,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$SenseTranslationsTableUpdateCompanionBuilder =
    SenseTranslationsCompanion Function({
      Value<String> id,
      Value<String> senseId,
      Value<String> languageCode,
      Value<String> meaning,
      Value<String?> example,
      Value<String> source,
      Value<int> rowid,
    });

final class $$SenseTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SenseTranslationsTable,
          SenseTranslation
        > {
  $$SenseTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordSensesTable _senseIdTable(_$AppDatabase db) => db.wordSenses
      .createAlias('sense_translations__sense_id__word_senses__id');

  $$WordSensesTableProcessedTableManager get senseId {
    final $_column = $_itemColumn<String>('sense_id')!;

    final manager = $$WordSensesTableTableManager(
      $_db,
      $_db.wordSenses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_senseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SenseTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $SenseTranslationsTable> {
  $$SenseTranslationsTableFilterComposer({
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

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$WordSensesTableFilterComposer get senseId {
    final $$WordSensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.senseId,
      referencedTable: $db.wordSenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordSensesTableFilterComposer(
            $db: $db,
            $table: $db.wordSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SenseTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SenseTranslationsTable> {
  $$SenseTranslationsTableOrderingComposer({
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

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordSensesTableOrderingComposer get senseId {
    final $$WordSensesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.senseId,
      referencedTable: $db.wordSenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordSensesTableOrderingComposer(
            $db: $db,
            $table: $db.wordSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SenseTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SenseTranslationsTable> {
  $$SenseTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$WordSensesTableAnnotationComposer get senseId {
    final $$WordSensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.senseId,
      referencedTable: $db.wordSenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordSensesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SenseTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SenseTranslationsTable,
          SenseTranslation,
          $$SenseTranslationsTableFilterComposer,
          $$SenseTranslationsTableOrderingComposer,
          $$SenseTranslationsTableAnnotationComposer,
          $$SenseTranslationsTableCreateCompanionBuilder,
          $$SenseTranslationsTableUpdateCompanionBuilder,
          (SenseTranslation, $$SenseTranslationsTableReferences),
          SenseTranslation,
          PrefetchHooks Function({bool senseId})
        > {
  $$SenseTranslationsTableTableManager(
    _$AppDatabase db,
    $SenseTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SenseTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SenseTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SenseTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> senseId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String?> example = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SenseTranslationsCompanion(
                id: id,
                senseId: senseId,
                languageCode: languageCode,
                meaning: meaning,
                example: example,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String senseId,
                required String languageCode,
                required String meaning,
                Value<String?> example = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SenseTranslationsCompanion.insert(
                id: id,
                senseId: senseId,
                languageCode: languageCode,
                meaning: meaning,
                example: example,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SenseTranslationsTable, SenseTranslation>(table),
                  $$SenseTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({senseId = false}) {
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
                    if (senseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.senseId,
                        referencedTable: $$SenseTranslationsTableReferences
                            ._senseIdTable(db),
                        referencedColumn: $$SenseTranslationsTableReferences
                            ._senseIdTable(db)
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

typedef $$SenseTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SenseTranslationsTable,
      SenseTranslation,
      $$SenseTranslationsTableFilterComposer,
      $$SenseTranslationsTableOrderingComposer,
      $$SenseTranslationsTableAnnotationComposer,
      $$SenseTranslationsTableCreateCompanionBuilder,
      $$SenseTranslationsTableUpdateCompanionBuilder,
      (SenseTranslation, $$SenseTranslationsTableReferences),
      SenseTranslation,
      PrefetchHooks Function({bool senseId})
    >;
typedef $$WordPhoneticsTableCreateCompanionBuilder =
    WordPhoneticsCompanion Function({
      required String wordId,
      required String variant,
      Value<String?> ipa,
      Value<String?> audioUrl,
      Value<int> rowid,
    });
typedef $$WordPhoneticsTableUpdateCompanionBuilder =
    WordPhoneticsCompanion Function({
      Value<String> wordId,
      Value<String> variant,
      Value<String?> ipa,
      Value<String?> audioUrl,
      Value<int> rowid,
    });

final class $$WordPhoneticsTableReferences
    extends BaseReferences<_$AppDatabase, $WordPhoneticsTable, WordPhonetic> {
  $$WordPhoneticsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_phonetics__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordPhoneticsTableFilterComposer
    extends Composer<_$AppDatabase, $WordPhoneticsTable> {
  $$WordPhoneticsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ipa => $composableBuilder(
    column: $table.ipa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordPhoneticsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordPhoneticsTable> {
  $$WordPhoneticsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ipa => $composableBuilder(
    column: $table.ipa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordPhoneticsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordPhoneticsTable> {
  $$WordPhoneticsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get variant =>
      $composableBuilder(column: $table.variant, builder: (column) => column);

  GeneratedColumn<String> get ipa =>
      $composableBuilder(column: $table.ipa, builder: (column) => column);

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordPhoneticsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordPhoneticsTable,
          WordPhonetic,
          $$WordPhoneticsTableFilterComposer,
          $$WordPhoneticsTableOrderingComposer,
          $$WordPhoneticsTableAnnotationComposer,
          $$WordPhoneticsTableCreateCompanionBuilder,
          $$WordPhoneticsTableUpdateCompanionBuilder,
          (WordPhonetic, $$WordPhoneticsTableReferences),
          WordPhonetic,
          PrefetchHooks Function({bool wordId})
        > {
  $$WordPhoneticsTableTableManager(_$AppDatabase db, $WordPhoneticsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordPhoneticsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordPhoneticsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordPhoneticsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<String> variant = const Value.absent(),
                Value<String?> ipa = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordPhoneticsCompanion(
                wordId: wordId,
                variant: variant,
                ipa: ipa,
                audioUrl: audioUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                required String variant,
                Value<String?> ipa = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordPhoneticsCompanion.insert(
                wordId: wordId,
                variant: variant,
                ipa: ipa,
                audioUrl: audioUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordPhoneticsTable, WordPhonetic>(table),
                  $$WordPhoneticsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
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
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordPhoneticsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordPhoneticsTableReferences
                            ._wordIdTable(db)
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

typedef $$WordPhoneticsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordPhoneticsTable,
      WordPhonetic,
      $$WordPhoneticsTableFilterComposer,
      $$WordPhoneticsTableOrderingComposer,
      $$WordPhoneticsTableAnnotationComposer,
      $$WordPhoneticsTableCreateCompanionBuilder,
      $$WordPhoneticsTableUpdateCompanionBuilder,
      (WordPhonetic, $$WordPhoneticsTableReferences),
      WordPhonetic,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$WordFormsTableCreateCompanionBuilder = WordFormsCompanion Function({
  required String form,
  required String wordId,
  Value<String?> formType,
  Value<int> rowid,
});
typedef $$WordFormsTableUpdateCompanionBuilder = WordFormsCompanion Function({
  Value<String> form,
  Value<String> wordId,
  Value<String?> formType,
  Value<int> rowid,
});

final class $$WordFormsTableReferences
    extends BaseReferences<_$AppDatabase, $WordFormsTable, WordForm> {
  $$WordFormsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_forms__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordFormsTableFilterComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formType => $composableBuilder(
    column: $table.formType,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordFormsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formType => $composableBuilder(
    column: $table.formType,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordFormsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<String> get formType =>
      $composableBuilder(column: $table.formType, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordFormsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordFormsTable,
          WordForm,
          $$WordFormsTableFilterComposer,
          $$WordFormsTableOrderingComposer,
          $$WordFormsTableAnnotationComposer,
          $$WordFormsTableCreateCompanionBuilder,
          $$WordFormsTableUpdateCompanionBuilder,
          (WordForm, $$WordFormsTableReferences),
          WordForm,
          PrefetchHooks Function({bool wordId})
        > {
  $$WordFormsTableTableManager(_$AppDatabase db, $WordFormsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordFormsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordFormsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordFormsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> form = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String?> formType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordFormsCompanion(
                form: form,
                wordId: wordId,
                formType: formType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String form,
                required String wordId,
                Value<String?> formType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordFormsCompanion.insert(
                form: form,
                wordId: wordId,
                formType: formType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordFormsTable, WordForm>(table),
                  $$WordFormsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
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
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordFormsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordFormsTableReferences
                            ._wordIdTable(db)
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

typedef $$WordFormsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordFormsTable,
      WordForm,
      $$WordFormsTableFilterComposer,
      $$WordFormsTableOrderingComposer,
      $$WordFormsTableAnnotationComposer,
      $$WordFormsTableCreateCompanionBuilder,
      $$WordFormsTableUpdateCompanionBuilder,
      (WordForm, $$WordFormsTableReferences),
      WordForm,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String slug,
  required String nameEn,
  Value<String?> nameFa,
  Value<String?> parentId,
  Value<String?> groupSlug,
  Value<int?> wordCount,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> slug,
  Value<String> nameEn,
  Value<String?> nameFa,
  Value<String?> parentId,
  Value<String?> groupSlug,
  Value<int?> wordCount,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _parentIdTable(_$AppDatabase db) =>
      db.categories.createAlias('categories__parent_id__categories__id');

  $$CategoriesTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$WordCategoriesTable, List<WordCategory>>
  _wordCategoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordCategories,
    aliasName: 'categories__id__word_categories__category_id',
  );

  $$WordCategoriesTableProcessedTableManager get wordCategoriesRefs {
    final manager = $$WordCategoriesTableTableManager(
      $_db,
      $_db.wordCategories,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordCategoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameFa => $composableBuilder(
    column: $table.nameFa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupSlug => $composableBuilder(
    column: $table.groupSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get parentId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> wordCategoriesRefs(
    Expression<bool> Function($$WordCategoriesTableFilterComposer f) f,
  ) {
    final $$WordCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameFa => $composableBuilder(
    column: $table.nameFa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupSlug => $composableBuilder(
    column: $table.groupSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get parentId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameFa =>
      $composableBuilder(column: $table.nameFa, builder: (column) => column);

  GeneratedColumn<String> get groupSlug =>
      $composableBuilder(column: $table.groupSlug, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get parentId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> wordCategoriesRefs<T extends Object>(
    Expression<T> Function($$WordCategoriesTableAnnotationComposer a) f,
  ) {
    final $$WordCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({bool parentId, bool wordCategoriesRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String?> nameFa = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String?> groupSlug = const Value.absent(),
                Value<int?> wordCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                slug: slug,
                nameEn: nameEn,
                nameFa: nameFa,
                parentId: parentId,
                groupSlug: groupSlug,
                wordCount: wordCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String nameEn,
                Value<String?> nameFa = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String?> groupSlug = const Value.absent(),
                Value<int?> wordCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                slug: slug,
                nameEn: nameEn,
                nameFa: nameFa,
                parentId: parentId,
                groupSlug: groupSlug,
                wordCount: wordCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({parentId = false, wordCategoriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wordCategoriesRefs) db.wordCategories,
                  ],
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
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$CategoriesTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$CategoriesTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wordCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoriesTable,
                          WordCategory,
                          $WordCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._wordCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).wordCategoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({bool parentId, bool wordCategoriesRefs})
    >;
typedef $$WordCategoriesTableCreateCompanionBuilder =
    WordCategoriesCompanion Function({
      required String wordId,
      required String categoryId,
      Value<int> rowid,
    });
typedef $$WordCategoriesTableUpdateCompanionBuilder =
    WordCategoriesCompanion Function({
      Value<String> wordId,
      Value<String> categoryId,
      Value<int> rowid,
    });

final class $$WordCategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $WordCategoriesTable, WordCategory> {
  $$WordCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_categories__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('word_categories__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $WordCategoriesTable> {
  $$WordCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordCategoriesTable> {
  $$WordCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordCategoriesTable> {
  $$WordCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordCategoriesTable,
          WordCategory,
          $$WordCategoriesTableFilterComposer,
          $$WordCategoriesTableOrderingComposer,
          $$WordCategoriesTableAnnotationComposer,
          $$WordCategoriesTableCreateCompanionBuilder,
          $$WordCategoriesTableUpdateCompanionBuilder,
          (WordCategory, $$WordCategoriesTableReferences),
          WordCategory,
          PrefetchHooks Function({bool wordId, bool categoryId})
        > {
  $$WordCategoriesTableTableManager(
    _$AppDatabase db,
    $WordCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordCategoriesCompanion(
                wordId: wordId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                required String categoryId,
                Value<int> rowid = const Value.absent(),
              }) => WordCategoriesCompanion.insert(
                wordId: wordId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordCategoriesTable, WordCategory>(table),
                  $$WordCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false, categoryId = false}) {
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
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordCategoriesTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordCategoriesTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$WordCategoriesTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$WordCategoriesTableReferences
                            ._categoryIdTable(db)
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

typedef $$WordCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordCategoriesTable,
      WordCategory,
      $$WordCategoriesTableFilterComposer,
      $$WordCategoriesTableOrderingComposer,
      $$WordCategoriesTableAnnotationComposer,
      $$WordCategoriesTableCreateCompanionBuilder,
      $$WordCategoriesTableUpdateCompanionBuilder,
      (WordCategory, $$WordCategoriesTableReferences),
      WordCategory,
      PrefetchHooks Function({bool wordId, bool categoryId})
    >;
typedef $$ExpressionsTableCreateCompanionBuilder =
    ExpressionsCompanion Function({
      required String id,
      required String english,
      Value<String?> headWordId,
      Value<String?> headEnglish,
      Value<int?> frequencyRank,
      Value<String?> level,
      Value<String?> sourceList,
      Value<String?> ipa,
      Value<String?> audioUrl,
      Value<int> rowid,
    });
typedef $$ExpressionsTableUpdateCompanionBuilder =
    ExpressionsCompanion Function({
      Value<String> id,
      Value<String> english,
      Value<String?> headWordId,
      Value<String?> headEnglish,
      Value<int?> frequencyRank,
      Value<String?> level,
      Value<String?> sourceList,
      Value<String?> ipa,
      Value<String?> audioUrl,
      Value<int> rowid,
    });

final class $$ExpressionsTableReferences
    extends BaseReferences<_$AppDatabase, $ExpressionsTable, ExpressionRow> {
  $$ExpressionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExpressionSensesTable, List<ExpressionSense>>
  _expressionSensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expressionSenses,
    aliasName: 'expressions__id__expression_senses__expression_id',
  );

  $$ExpressionSensesTableProcessedTableManager get expressionSensesRefs {
    final manager = $$ExpressionSensesTableTableManager(
      $_db,
      $_db.expressionSenses,
    ).filter((f) => f.expressionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _expressionSensesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpressionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpressionsTable> {
  $$ExpressionsTableFilterComposer({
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

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headWordId => $composableBuilder(
    column: $table.headWordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headEnglish => $composableBuilder(
    column: $table.headEnglish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceList => $composableBuilder(
    column: $table.sourceList,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ipa => $composableBuilder(
    column: $table.ipa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> expressionSensesRefs(
    Expression<bool> Function($$ExpressionSensesTableFilterComposer f) f,
  ) {
    final $$ExpressionSensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expressionSenses,
      getReferencedColumn: (t) => t.expressionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionSensesTableFilterComposer(
            $db: $db,
            $table: $db.expressionSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpressionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpressionsTable> {
  $$ExpressionsTableOrderingComposer({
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

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headWordId => $composableBuilder(
    column: $table.headWordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headEnglish => $composableBuilder(
    column: $table.headEnglish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceList => $composableBuilder(
    column: $table.sourceList,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ipa => $composableBuilder(
    column: $table.ipa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpressionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpressionsTable> {
  $$ExpressionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<String> get headWordId => $composableBuilder(
    column: $table.headWordId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get headEnglish => $composableBuilder(
    column: $table.headEnglish,
    builder: (column) => column,
  );

  GeneratedColumn<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get sourceList => $composableBuilder(
    column: $table.sourceList,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ipa =>
      $composableBuilder(column: $table.ipa, builder: (column) => column);

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  Expression<T> expressionSensesRefs<T extends Object>(
    Expression<T> Function($$ExpressionSensesTableAnnotationComposer a) f,
  ) {
    final $$ExpressionSensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expressionSenses,
      getReferencedColumn: (t) => t.expressionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionSensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expressionSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpressionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpressionsTable,
          ExpressionRow,
          $$ExpressionsTableFilterComposer,
          $$ExpressionsTableOrderingComposer,
          $$ExpressionsTableAnnotationComposer,
          $$ExpressionsTableCreateCompanionBuilder,
          $$ExpressionsTableUpdateCompanionBuilder,
          (ExpressionRow, $$ExpressionsTableReferences),
          ExpressionRow,
          PrefetchHooks Function({bool expressionSensesRefs})
        > {
  $$ExpressionsTableTableManager(_$AppDatabase db, $ExpressionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpressionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpressionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpressionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<String?> headWordId = const Value.absent(),
                Value<String?> headEnglish = const Value.absent(),
                Value<int?> frequencyRank = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> sourceList = const Value.absent(),
                Value<String?> ipa = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpressionsCompanion(
                id: id,
                english: english,
                headWordId: headWordId,
                headEnglish: headEnglish,
                frequencyRank: frequencyRank,
                level: level,
                sourceList: sourceList,
                ipa: ipa,
                audioUrl: audioUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String english,
                Value<String?> headWordId = const Value.absent(),
                Value<String?> headEnglish = const Value.absent(),
                Value<int?> frequencyRank = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> sourceList = const Value.absent(),
                Value<String?> ipa = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpressionsCompanion.insert(
                id: id,
                english: english,
                headWordId: headWordId,
                headEnglish: headEnglish,
                frequencyRank: frequencyRank,
                level: level,
                sourceList: sourceList,
                ipa: ipa,
                audioUrl: audioUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpressionsTable, ExpressionRow>(table),
                  $$ExpressionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({expressionSensesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (expressionSensesRefs) db.expressionSenses,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (expressionSensesRefs)
                    await $_getPrefetchedDataByColumns<
                      ExpressionRow,
                      $ExpressionsTable,
                      ExpressionSense,
                      $ExpressionSensesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExpressionsTableReferences
                          ._expressionSensesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExpressionsTableReferences(
                            db,
                            table,
                            p0,
                          ).expressionSensesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'expression_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExpressionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpressionsTable,
      ExpressionRow,
      $$ExpressionsTableFilterComposer,
      $$ExpressionsTableOrderingComposer,
      $$ExpressionsTableAnnotationComposer,
      $$ExpressionsTableCreateCompanionBuilder,
      $$ExpressionsTableUpdateCompanionBuilder,
      (ExpressionRow, $$ExpressionsTableReferences),
      ExpressionRow,
      PrefetchHooks Function({bool expressionSensesRefs})
    >;
typedef $$ExpressionSensesTableCreateCompanionBuilder =
    ExpressionSensesCompanion Function({
      required String id,
      required String expressionId,
      required int senseOrder,
      required String definitionEn,
      Value<String?> exampleEn,
      Value<int> rowid,
    });
typedef $$ExpressionSensesTableUpdateCompanionBuilder =
    ExpressionSensesCompanion Function({
      Value<String> id,
      Value<String> expressionId,
      Value<int> senseOrder,
      Value<String> definitionEn,
      Value<String?> exampleEn,
      Value<int> rowid,
    });

final class $$ExpressionSensesTableReferences
    extends
        BaseReferences<_$AppDatabase, $ExpressionSensesTable, ExpressionSense> {
  $$ExpressionSensesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExpressionsTable _expressionIdTable(_$AppDatabase db) => db
      .expressions
      .createAlias('expression_senses__expression_id__expressions__id');

  $$ExpressionsTableProcessedTableManager get expressionId {
    final $_column = $_itemColumn<String>('expression_id')!;

    final manager = $$ExpressionsTableTableManager(
      $_db,
      $_db.expressions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_expressionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ExpressionTranslationsTable,
    List<ExpressionTranslation>
  >
  _expressionTranslationsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expressionTranslations,
    aliasName:
        'expression_senses__id__expression_translations__expression_sense_id',
  );

  $$ExpressionTranslationsTableProcessedTableManager
  get expressionTranslationsRefs {
    final manager =
        $$ExpressionTranslationsTableTableManager(
          $_db,
          $_db.expressionTranslations,
        ).filter(
          (f) => f.expressionSenseId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _expressionTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpressionSensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpressionSensesTable> {
  $$ExpressionSensesTableFilterComposer({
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

  ColumnFilters<int> get senseOrder => $composableBuilder(
    column: $table.senseOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpressionsTableFilterComposer get expressionId {
    final $$ExpressionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expressionId,
      referencedTable: $db.expressions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionsTableFilterComposer(
            $db: $db,
            $table: $db.expressions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> expressionTranslationsRefs(
    Expression<bool> Function($$ExpressionTranslationsTableFilterComposer f) f,
  ) {
    final $$ExpressionTranslationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.expressionTranslations,
          getReferencedColumn: (t) => t.expressionSenseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpressionTranslationsTableFilterComposer(
                $db: $db,
                $table: $db.expressionTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExpressionSensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpressionSensesTable> {
  $$ExpressionSensesTableOrderingComposer({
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

  ColumnOrderings<int> get senseOrder => $composableBuilder(
    column: $table.senseOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpressionsTableOrderingComposer get expressionId {
    final $$ExpressionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expressionId,
      referencedTable: $db.expressions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionsTableOrderingComposer(
            $db: $db,
            $table: $db.expressions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpressionSensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpressionSensesTable> {
  $$ExpressionSensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get senseOrder => $composableBuilder(
    column: $table.senseOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleEn =>
      $composableBuilder(column: $table.exampleEn, builder: (column) => column);

  $$ExpressionsTableAnnotationComposer get expressionId {
    final $$ExpressionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expressionId,
      referencedTable: $db.expressions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionsTableAnnotationComposer(
            $db: $db,
            $table: $db.expressions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> expressionTranslationsRefs<T extends Object>(
    Expression<T> Function($$ExpressionTranslationsTableAnnotationComposer a) f,
  ) {
    final $$ExpressionTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.expressionTranslations,
          getReferencedColumn: (t) => t.expressionSenseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpressionTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.expressionTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExpressionSensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpressionSensesTable,
          ExpressionSense,
          $$ExpressionSensesTableFilterComposer,
          $$ExpressionSensesTableOrderingComposer,
          $$ExpressionSensesTableAnnotationComposer,
          $$ExpressionSensesTableCreateCompanionBuilder,
          $$ExpressionSensesTableUpdateCompanionBuilder,
          (ExpressionSense, $$ExpressionSensesTableReferences),
          ExpressionSense,
          PrefetchHooks Function({
            bool expressionId,
            bool expressionTranslationsRefs,
          })
        > {
  $$ExpressionSensesTableTableManager(
    _$AppDatabase db,
    $ExpressionSensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpressionSensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpressionSensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpressionSensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> expressionId = const Value.absent(),
                Value<int> senseOrder = const Value.absent(),
                Value<String> definitionEn = const Value.absent(),
                Value<String?> exampleEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpressionSensesCompanion(
                id: id,
                expressionId: expressionId,
                senseOrder: senseOrder,
                definitionEn: definitionEn,
                exampleEn: exampleEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String expressionId,
                required int senseOrder,
                required String definitionEn,
                Value<String?> exampleEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpressionSensesCompanion.insert(
                id: id,
                expressionId: expressionId,
                senseOrder: senseOrder,
                definitionEn: definitionEn,
                exampleEn: exampleEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpressionSensesTable, ExpressionSense>(table),
                  $$ExpressionSensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({expressionId = false, expressionTranslationsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (expressionTranslationsRefs) db.expressionTranslations,
                  ],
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
                        if (expressionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.expressionId,
                            referencedTable: $$ExpressionSensesTableReferences
                                ._expressionIdTable(db),
                            referencedColumn: $$ExpressionSensesTableReferences
                                ._expressionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expressionTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpressionSense,
                          $ExpressionSensesTable,
                          ExpressionTranslation,
                          $ExpressionTranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpressionSensesTableReferences
                              ._expressionTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpressionSensesTableReferences(
                                db,
                                table,
                                p0,
                              ).expressionTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'expression_sense_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExpressionSensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpressionSensesTable,
      ExpressionSense,
      $$ExpressionSensesTableFilterComposer,
      $$ExpressionSensesTableOrderingComposer,
      $$ExpressionSensesTableAnnotationComposer,
      $$ExpressionSensesTableCreateCompanionBuilder,
      $$ExpressionSensesTableUpdateCompanionBuilder,
      (ExpressionSense, $$ExpressionSensesTableReferences),
      ExpressionSense,
      PrefetchHooks Function({
        bool expressionId,
        bool expressionTranslationsRefs,
      })
    >;
typedef $$ExpressionTranslationsTableCreateCompanionBuilder =
    ExpressionTranslationsCompanion Function({
      required String id,
      required String expressionSenseId,
      required String languageCode,
      required String meaning,
      Value<String?> example,
      Value<int> rowid,
    });
typedef $$ExpressionTranslationsTableUpdateCompanionBuilder =
    ExpressionTranslationsCompanion Function({
      Value<String> id,
      Value<String> expressionSenseId,
      Value<String> languageCode,
      Value<String> meaning,
      Value<String?> example,
      Value<int> rowid,
    });

final class $$ExpressionTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpressionTranslationsTable,
          ExpressionTranslation
        > {
  $$ExpressionTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExpressionSensesTable _expressionSenseIdTable(_$AppDatabase db) =>
      db.expressionSenses.createAlias(
        'expression_translations__expression_sense_id__expression_senses__id',
      );

  $$ExpressionSensesTableProcessedTableManager get expressionSenseId {
    final $_column = $_itemColumn<String>('expression_sense_id')!;

    final manager = $$ExpressionSensesTableTableManager(
      $_db,
      $_db.expressionSenses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_expressionSenseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpressionTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpressionTranslationsTable> {
  $$ExpressionTranslationsTableFilterComposer({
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

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpressionSensesTableFilterComposer get expressionSenseId {
    final $$ExpressionSensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expressionSenseId,
      referencedTable: $db.expressionSenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionSensesTableFilterComposer(
            $db: $db,
            $table: $db.expressionSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpressionTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpressionTranslationsTable> {
  $$ExpressionTranslationsTableOrderingComposer({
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

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpressionSensesTableOrderingComposer get expressionSenseId {
    final $$ExpressionSensesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expressionSenseId,
      referencedTable: $db.expressionSenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionSensesTableOrderingComposer(
            $db: $db,
            $table: $db.expressionSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpressionTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpressionTranslationsTable> {
  $$ExpressionTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  $$ExpressionSensesTableAnnotationComposer get expressionSenseId {
    final $$ExpressionSensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expressionSenseId,
      referencedTable: $db.expressionSenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpressionSensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expressionSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpressionTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpressionTranslationsTable,
          ExpressionTranslation,
          $$ExpressionTranslationsTableFilterComposer,
          $$ExpressionTranslationsTableOrderingComposer,
          $$ExpressionTranslationsTableAnnotationComposer,
          $$ExpressionTranslationsTableCreateCompanionBuilder,
          $$ExpressionTranslationsTableUpdateCompanionBuilder,
          (ExpressionTranslation, $$ExpressionTranslationsTableReferences),
          ExpressionTranslation,
          PrefetchHooks Function({bool expressionSenseId})
        > {
  $$ExpressionTranslationsTableTableManager(
    _$AppDatabase db,
    $ExpressionTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpressionTranslationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExpressionTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExpressionTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> expressionSenseId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String?> example = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpressionTranslationsCompanion(
                id: id,
                expressionSenseId: expressionSenseId,
                languageCode: languageCode,
                meaning: meaning,
                example: example,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String expressionSenseId,
                required String languageCode,
                required String meaning,
                Value<String?> example = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpressionTranslationsCompanion.insert(
                id: id,
                expressionSenseId: expressionSenseId,
                languageCode: languageCode,
                meaning: meaning,
                example: example,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ExpressionTranslationsTable,
                    ExpressionTranslation
                  >(table),
                  $$ExpressionTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({expressionSenseId = false}) {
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
                    if (expressionSenseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.expressionSenseId,
                        referencedTable: $$ExpressionTranslationsTableReferences
                            ._expressionSenseIdTable(db),
                        referencedColumn:
                            $$ExpressionTranslationsTableReferences
                                ._expressionSenseIdTable(db)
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

typedef $$ExpressionTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpressionTranslationsTable,
      ExpressionTranslation,
      $$ExpressionTranslationsTableFilterComposer,
      $$ExpressionTranslationsTableOrderingComposer,
      $$ExpressionTranslationsTableAnnotationComposer,
      $$ExpressionTranslationsTableCreateCompanionBuilder,
      $$ExpressionTranslationsTableUpdateCompanionBuilder,
      (ExpressionTranslation, $$ExpressionTranslationsTableReferences),
      ExpressionTranslation,
      PrefetchHooks Function({bool expressionSenseId})
    >;
typedef $$CuratedWordsTableCreateCompanionBuilder =
    CuratedWordsCompanion Function({
      required String id,
      required String word,
      Value<String> phonetic,
      Value<String> pos,
      Value<String> level,
      Value<String> category,
      Value<String> emoji,
      required String definitionEn,
      required String translationFa,
      Value<String> exampleEn,
      Value<String> exampleFa,
      Value<String> synonyms,
      Value<String> antonyms,
      Value<String> collocations,
      Value<String?> openjamWordId,
      Value<int> rowid,
    });
typedef $$CuratedWordsTableUpdateCompanionBuilder =
    CuratedWordsCompanion Function({
      Value<String> id,
      Value<String> word,
      Value<String> phonetic,
      Value<String> pos,
      Value<String> level,
      Value<String> category,
      Value<String> emoji,
      Value<String> definitionEn,
      Value<String> translationFa,
      Value<String> exampleEn,
      Value<String> exampleFa,
      Value<String> synonyms,
      Value<String> antonyms,
      Value<String> collocations,
      Value<String?> openjamWordId,
      Value<int> rowid,
    });

class $$CuratedWordsTableFilterComposer
    extends Composer<_$AppDatabase, $CuratedWordsTable> {
  $$CuratedWordsTableFilterComposer({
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

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationFa => $composableBuilder(
    column: $table.translationFa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleFa => $composableBuilder(
    column: $table.exampleFa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get antonyms => $composableBuilder(
    column: $table.antonyms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collocations => $composableBuilder(
    column: $table.collocations,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openjamWordId => $composableBuilder(
    column: $table.openjamWordId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CuratedWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CuratedWordsTable> {
  $$CuratedWordsTableOrderingComposer({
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

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationFa => $composableBuilder(
    column: $table.translationFa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleFa => $composableBuilder(
    column: $table.exampleFa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get antonyms => $composableBuilder(
    column: $table.antonyms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collocations => $composableBuilder(
    column: $table.collocations,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openjamWordId => $composableBuilder(
    column: $table.openjamWordId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CuratedWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CuratedWordsTable> {
  $$CuratedWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get phonetic =>
      $composableBuilder(column: $table.phonetic, builder: (column) => column);

  GeneratedColumn<String> get pos =>
      $composableBuilder(column: $table.pos, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get definitionEn => $composableBuilder(
    column: $table.definitionEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translationFa => $composableBuilder(
    column: $table.translationFa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleEn =>
      $composableBuilder(column: $table.exampleEn, builder: (column) => column);

  GeneratedColumn<String> get exampleFa =>
      $composableBuilder(column: $table.exampleFa, builder: (column) => column);

  GeneratedColumn<String> get synonyms =>
      $composableBuilder(column: $table.synonyms, builder: (column) => column);

  GeneratedColumn<String> get antonyms =>
      $composableBuilder(column: $table.antonyms, builder: (column) => column);

  GeneratedColumn<String> get collocations => $composableBuilder(
    column: $table.collocations,
    builder: (column) => column,
  );

  GeneratedColumn<String> get openjamWordId => $composableBuilder(
    column: $table.openjamWordId,
    builder: (column) => column,
  );
}

class $$CuratedWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CuratedWordsTable,
          CuratedWord,
          $$CuratedWordsTableFilterComposer,
          $$CuratedWordsTableOrderingComposer,
          $$CuratedWordsTableAnnotationComposer,
          $$CuratedWordsTableCreateCompanionBuilder,
          $$CuratedWordsTableUpdateCompanionBuilder,
          (
            CuratedWord,
            BaseReferences<_$AppDatabase, $CuratedWordsTable, CuratedWord>,
          ),
          CuratedWord,
          PrefetchHooks Function()
        > {
  $$CuratedWordsTableTableManager(_$AppDatabase db, $CuratedWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CuratedWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CuratedWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CuratedWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> phonetic = const Value.absent(),
                Value<String> pos = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<String> definitionEn = const Value.absent(),
                Value<String> translationFa = const Value.absent(),
                Value<String> exampleEn = const Value.absent(),
                Value<String> exampleFa = const Value.absent(),
                Value<String> synonyms = const Value.absent(),
                Value<String> antonyms = const Value.absent(),
                Value<String> collocations = const Value.absent(),
                Value<String?> openjamWordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuratedWordsCompanion(
                id: id,
                word: word,
                phonetic: phonetic,
                pos: pos,
                level: level,
                category: category,
                emoji: emoji,
                definitionEn: definitionEn,
                translationFa: translationFa,
                exampleEn: exampleEn,
                exampleFa: exampleFa,
                synonyms: synonyms,
                antonyms: antonyms,
                collocations: collocations,
                openjamWordId: openjamWordId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String word,
                Value<String> phonetic = const Value.absent(),
                Value<String> pos = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                required String definitionEn,
                required String translationFa,
                Value<String> exampleEn = const Value.absent(),
                Value<String> exampleFa = const Value.absent(),
                Value<String> synonyms = const Value.absent(),
                Value<String> antonyms = const Value.absent(),
                Value<String> collocations = const Value.absent(),
                Value<String?> openjamWordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuratedWordsCompanion.insert(
                id: id,
                word: word,
                phonetic: phonetic,
                pos: pos,
                level: level,
                category: category,
                emoji: emoji,
                definitionEn: definitionEn,
                translationFa: translationFa,
                exampleEn: exampleEn,
                exampleFa: exampleFa,
                synonyms: synonyms,
                antonyms: antonyms,
                collocations: collocations,
                openjamWordId: openjamWordId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CuratedWordsTable, CuratedWord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CuratedWordsTable,
                    CuratedWord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CuratedWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CuratedWordsTable,
      CuratedWord,
      $$CuratedWordsTableFilterComposer,
      $$CuratedWordsTableOrderingComposer,
      $$CuratedWordsTableAnnotationComposer,
      $$CuratedWordsTableCreateCompanionBuilder,
      $$CuratedWordsTableUpdateCompanionBuilder,
      (
        CuratedWord,
        BaseReferences<_$AppDatabase, $CuratedWordsTable, CuratedWord>,
      ),
      CuratedWord,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder = AppMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppMetaTableUpdateCompanionBuilder = AppMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppMetaTable, AppMetaData>(table),
                  BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>(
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

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$PlayerVocabularyTableCreateCompanionBuilder =
    PlayerVocabularyCompanion Function({
      required String wordId,
      Value<bool> saved,
      Value<bool> favorite,
      Value<String?> note,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$PlayerVocabularyTableUpdateCompanionBuilder =
    PlayerVocabularyCompanion Function({
      Value<String> wordId,
      Value<bool> saved,
      Value<bool> favorite,
      Value<String?> note,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$PlayerVocabularyTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerVocabularyTable> {
  $$PlayerVocabularyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get saved => $composableBuilder(
    column: $table.saved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerVocabularyTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerVocabularyTable> {
  $$PlayerVocabularyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get saved => $composableBuilder(
    column: $table.saved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerVocabularyTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerVocabularyTable> {
  $$PlayerVocabularyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<bool> get saved =>
      $composableBuilder(column: $table.saved, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlayerVocabularyTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerVocabularyTable,
          PlayerVocabularyData,
          $$PlayerVocabularyTableFilterComposer,
          $$PlayerVocabularyTableOrderingComposer,
          $$PlayerVocabularyTableAnnotationComposer,
          $$PlayerVocabularyTableCreateCompanionBuilder,
          $$PlayerVocabularyTableUpdateCompanionBuilder,
          (
            PlayerVocabularyData,
            BaseReferences<
              _$AppDatabase,
              $PlayerVocabularyTable,
              PlayerVocabularyData
            >,
          ),
          PlayerVocabularyData,
          PrefetchHooks Function()
        > {
  $$PlayerVocabularyTableTableManager(
    _$AppDatabase db,
    $PlayerVocabularyTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerVocabularyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerVocabularyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerVocabularyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<bool> saved = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerVocabularyCompanion(
                wordId: wordId,
                saved: saved,
                favorite: favorite,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                Value<bool> saved = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlayerVocabularyCompanion.insert(
                wordId: wordId,
                saved: saved,
                favorite: favorite,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerVocabularyTable, PlayerVocabularyData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PlayerVocabularyTable,
                    PlayerVocabularyData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerVocabularyTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerVocabularyTable,
      PlayerVocabularyData,
      $$PlayerVocabularyTableFilterComposer,
      $$PlayerVocabularyTableOrderingComposer,
      $$PlayerVocabularyTableAnnotationComposer,
      $$PlayerVocabularyTableCreateCompanionBuilder,
      $$PlayerVocabularyTableUpdateCompanionBuilder,
      (
        PlayerVocabularyData,
        BaseReferences<
          _$AppDatabase,
          $PlayerVocabularyTable,
          PlayerVocabularyData
        >,
      ),
      PlayerVocabularyData,
      PrefetchHooks Function()
    >;
typedef $$LearningProgressTableCreateCompanionBuilder =
    LearningProgressCompanion Function({
      required String wordId,
      Value<int> encounters,
      Value<int> attempts,
      Value<int> correctCount,
      Value<int> incorrectCount,
      Value<double> mastery,
      Value<int> repetitions,
      Value<int> intervalDays,
      Value<double> easeFactor,
      Value<int?> lastPlayedAt,
      Value<int?> lastCorrectAt,
      Value<int?> reviewDueAt,
      Value<int> rowid,
    });
typedef $$LearningProgressTableUpdateCompanionBuilder =
    LearningProgressCompanion Function({
      Value<String> wordId,
      Value<int> encounters,
      Value<int> attempts,
      Value<int> correctCount,
      Value<int> incorrectCount,
      Value<double> mastery,
      Value<int> repetitions,
      Value<int> intervalDays,
      Value<double> easeFactor,
      Value<int?> lastPlayedAt,
      Value<int?> lastCorrectAt,
      Value<int?> reviewDueAt,
      Value<int> rowid,
    });

class $$LearningProgressTableFilterComposer
    extends Composer<_$AppDatabase, $LearningProgressTable> {
  $$LearningProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get encounters => $composableBuilder(
    column: $table.encounters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCorrectAt => $composableBuilder(
    column: $table.lastCorrectAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewDueAt => $composableBuilder(
    column: $table.reviewDueAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearningProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $LearningProgressTable> {
  $$LearningProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get encounters => $composableBuilder(
    column: $table.encounters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCorrectAt => $composableBuilder(
    column: $table.lastCorrectAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewDueAt => $composableBuilder(
    column: $table.reviewDueAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearningProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $LearningProgressTable> {
  $$LearningProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get encounters => $composableBuilder(
    column: $table.encounters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get mastery =>
      $composableBuilder(column: $table.mastery, builder: (column) => column);

  GeneratedColumn<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCorrectAt => $composableBuilder(
    column: $table.lastCorrectAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewDueAt => $composableBuilder(
    column: $table.reviewDueAt,
    builder: (column) => column,
  );
}

class $$LearningProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LearningProgressTable,
          LearningProgressData,
          $$LearningProgressTableFilterComposer,
          $$LearningProgressTableOrderingComposer,
          $$LearningProgressTableAnnotationComposer,
          $$LearningProgressTableCreateCompanionBuilder,
          $$LearningProgressTableUpdateCompanionBuilder,
          (
            LearningProgressData,
            BaseReferences<
              _$AppDatabase,
              $LearningProgressTable,
              LearningProgressData
            >,
          ),
          LearningProgressData,
          PrefetchHooks Function()
        > {
  $$LearningProgressTableTableManager(
    _$AppDatabase db,
    $LearningProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearningProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearningProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearningProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<int> encounters = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> incorrectCount = const Value.absent(),
                Value<double> mastery = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int?> lastPlayedAt = const Value.absent(),
                Value<int?> lastCorrectAt = const Value.absent(),
                Value<int?> reviewDueAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearningProgressCompanion(
                wordId: wordId,
                encounters: encounters,
                attempts: attempts,
                correctCount: correctCount,
                incorrectCount: incorrectCount,
                mastery: mastery,
                repetitions: repetitions,
                intervalDays: intervalDays,
                easeFactor: easeFactor,
                lastPlayedAt: lastPlayedAt,
                lastCorrectAt: lastCorrectAt,
                reviewDueAt: reviewDueAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                Value<int> encounters = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> incorrectCount = const Value.absent(),
                Value<double> mastery = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int?> lastPlayedAt = const Value.absent(),
                Value<int?> lastCorrectAt = const Value.absent(),
                Value<int?> reviewDueAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearningProgressCompanion.insert(
                wordId: wordId,
                encounters: encounters,
                attempts: attempts,
                correctCount: correctCount,
                incorrectCount: incorrectCount,
                mastery: mastery,
                repetitions: repetitions,
                intervalDays: intervalDays,
                easeFactor: easeFactor,
                lastPlayedAt: lastPlayedAt,
                lastCorrectAt: lastCorrectAt,
                reviewDueAt: reviewDueAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearningProgressTable, LearningProgressData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LearningProgressTable,
                    LearningProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearningProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LearningProgressTable,
      LearningProgressData,
      $$LearningProgressTableFilterComposer,
      $$LearningProgressTableOrderingComposer,
      $$LearningProgressTableAnnotationComposer,
      $$LearningProgressTableCreateCompanionBuilder,
      $$LearningProgressTableUpdateCompanionBuilder,
      (
        LearningProgressData,
        BaseReferences<
          _$AppDatabase,
          $LearningProgressTable,
          LearningProgressData
        >,
      ),
      LearningProgressData,
      PrefetchHooks Function()
    >;
typedef $$GameSessionsTableCreateCompanionBuilder =
    GameSessionsCompanion Function({
      required String id,
      required String gameType,
      Value<String?> stageId,
      required int startedAt,
      Value<int?> endedAt,
      Value<int?> durationMs,
      Value<int> score,
      Value<int> questionsAnswered,
      Value<int> correctAnswers,
      Value<int> incorrectAnswers,
      Value<bool> victory,
      Value<int> rowid,
    });
typedef $$GameSessionsTableUpdateCompanionBuilder =
    GameSessionsCompanion Function({
      Value<String> id,
      Value<String> gameType,
      Value<String?> stageId,
      Value<int> startedAt,
      Value<int?> endedAt,
      Value<int?> durationMs,
      Value<int> score,
      Value<int> questionsAnswered,
      Value<int> correctAnswers,
      Value<int> incorrectAnswers,
      Value<bool> victory,
      Value<int> rowid,
    });

final class $$GameSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $GameSessionsTable, GameSession> {
  $$GameSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AnswerHistoryTable, List<AnswerHistoryData>>
  _answerHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.answerHistory,
    aliasName: 'game_sessions__id__answer_history__session_id',
  );

  $$AnswerHistoryTableProcessedTableManager get answerHistoryRefs {
    final manager = $$AnswerHistoryTableTableManager(
      $_db,
      $_db.answerHistory,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_answerHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GameSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableFilterComposer({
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

  ColumnFilters<String> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stageId => $composableBuilder(
    column: $table.stageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionsAnswered => $composableBuilder(
    column: $table.questionsAnswered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectAnswers => $composableBuilder(
    column: $table.incorrectAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get victory => $composableBuilder(
    column: $table.victory,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> answerHistoryRefs(
    Expression<bool> Function($$AnswerHistoryTableFilterComposer f) f,
  ) {
    final $$AnswerHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerHistory,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerHistoryTableFilterComposer(
            $db: $db,
            $table: $db.answerHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GameSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stageId => $composableBuilder(
    column: $table.stageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionsAnswered => $composableBuilder(
    column: $table.questionsAnswered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectAnswers => $composableBuilder(
    column: $table.incorrectAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get victory => $composableBuilder(
    column: $table.victory,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gameType =>
      $composableBuilder(column: $table.gameType, builder: (column) => column);

  GeneratedColumn<String> get stageId =>
      $composableBuilder(column: $table.stageId, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get questionsAnswered => $composableBuilder(
    column: $table.questionsAnswered,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectAnswers => $composableBuilder(
    column: $table.incorrectAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get victory =>
      $composableBuilder(column: $table.victory, builder: (column) => column);

  Expression<T> answerHistoryRefs<T extends Object>(
    Expression<T> Function($$AnswerHistoryTableAnnotationComposer a) f,
  ) {
    final $$AnswerHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerHistory,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.answerHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GameSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameSessionsTable,
          GameSession,
          $$GameSessionsTableFilterComposer,
          $$GameSessionsTableOrderingComposer,
          $$GameSessionsTableAnnotationComposer,
          $$GameSessionsTableCreateCompanionBuilder,
          $$GameSessionsTableUpdateCompanionBuilder,
          (GameSession, $$GameSessionsTableReferences),
          GameSession,
          PrefetchHooks Function({bool answerHistoryRefs})
        > {
  $$GameSessionsTableTableManager(_$AppDatabase db, $GameSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> gameType = const Value.absent(),
                Value<String?> stageId = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> questionsAnswered = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> incorrectAnswers = const Value.absent(),
                Value<bool> victory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameSessionsCompanion(
                id: id,
                gameType: gameType,
                stageId: stageId,
                startedAt: startedAt,
                endedAt: endedAt,
                durationMs: durationMs,
                score: score,
                questionsAnswered: questionsAnswered,
                correctAnswers: correctAnswers,
                incorrectAnswers: incorrectAnswers,
                victory: victory,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String gameType,
                Value<String?> stageId = const Value.absent(),
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> questionsAnswered = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> incorrectAnswers = const Value.absent(),
                Value<bool> victory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameSessionsCompanion.insert(
                id: id,
                gameType: gameType,
                stageId: stageId,
                startedAt: startedAt,
                endedAt: endedAt,
                durationMs: durationMs,
                score: score,
                questionsAnswered: questionsAnswered,
                correctAnswers: correctAnswers,
                incorrectAnswers: incorrectAnswers,
                victory: victory,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameSessionsTable, GameSession>(table),
                  $$GameSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({answerHistoryRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (answerHistoryRefs) db.answerHistory,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (answerHistoryRefs)
                    await $_getPrefetchedDataByColumns<
                      GameSession,
                      $GameSessionsTable,
                      AnswerHistoryData,
                      $AnswerHistoryTable
                    >(
                      currentTable: table,
                      referencedTable: $$GameSessionsTableReferences
                          ._answerHistoryRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$GameSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).answerHistoryRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GameSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameSessionsTable,
      GameSession,
      $$GameSessionsTableFilterComposer,
      $$GameSessionsTableOrderingComposer,
      $$GameSessionsTableAnnotationComposer,
      $$GameSessionsTableCreateCompanionBuilder,
      $$GameSessionsTableUpdateCompanionBuilder,
      (GameSession, $$GameSessionsTableReferences),
      GameSession,
      PrefetchHooks Function({bool answerHistoryRefs})
    >;
typedef $$AnswerHistoryTableCreateCompanionBuilder =
    AnswerHistoryCompanion Function({
      Value<int> id,
      required String sessionId,
      Value<String?> wordId,
      Value<String?> senseId,
      Value<String?> selectedAnswer,
      Value<String?> correctAnswer,
      required bool isCorrect,
      Value<int?> responseTimeMs,
      required int answeredAt,
    });
typedef $$AnswerHistoryTableUpdateCompanionBuilder =
    AnswerHistoryCompanion Function({
      Value<int> id,
      Value<String> sessionId,
      Value<String?> wordId,
      Value<String?> senseId,
      Value<String?> selectedAnswer,
      Value<String?> correctAnswer,
      Value<bool> isCorrect,
      Value<int?> responseTimeMs,
      Value<int> answeredAt,
    });

final class $$AnswerHistoryTableReferences
    extends
        BaseReferences<_$AppDatabase, $AnswerHistoryTable, AnswerHistoryData> {
  $$AnswerHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GameSessionsTable _sessionIdTable(_$AppDatabase db) => db.gameSessions
      .createAlias('answer_history__session_id__game_sessions__id');

  $$GameSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$GameSessionsTableTableManager(
      $_db,
      $_db.gameSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnswerHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $AnswerHistoryTable> {
  $$AnswerHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senseId => $composableBuilder(
    column: $table.senseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedAnswer => $composableBuilder(
    column: $table.selectedAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GameSessionsTableFilterComposer get sessionId {
    final $$GameSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.gameSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GameSessionsTableFilterComposer(
            $db: $db,
            $table: $db.gameSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswerHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $AnswerHistoryTable> {
  $$AnswerHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senseId => $composableBuilder(
    column: $table.senseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedAnswer => $composableBuilder(
    column: $table.selectedAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GameSessionsTableOrderingComposer get sessionId {
    final $$GameSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.gameSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GameSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.gameSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswerHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnswerHistoryTable> {
  $$AnswerHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<String> get senseId =>
      $composableBuilder(column: $table.senseId, builder: (column) => column);

  GeneratedColumn<String> get selectedAnswer => $composableBuilder(
    column: $table.selectedAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  $$GameSessionsTableAnnotationComposer get sessionId {
    final $$GameSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.gameSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GameSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.gameSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswerHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnswerHistoryTable,
          AnswerHistoryData,
          $$AnswerHistoryTableFilterComposer,
          $$AnswerHistoryTableOrderingComposer,
          $$AnswerHistoryTableAnnotationComposer,
          $$AnswerHistoryTableCreateCompanionBuilder,
          $$AnswerHistoryTableUpdateCompanionBuilder,
          (AnswerHistoryData, $$AnswerHistoryTableReferences),
          AnswerHistoryData,
          PrefetchHooks Function({bool sessionId})
        > {
  $$AnswerHistoryTableTableManager(_$AppDatabase db, $AnswerHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnswerHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnswerHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnswerHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String?> wordId = const Value.absent(),
                Value<String?> senseId = const Value.absent(),
                Value<String?> selectedAnswer = const Value.absent(),
                Value<String?> correctAnswer = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int?> responseTimeMs = const Value.absent(),
                Value<int> answeredAt = const Value.absent(),
              }) => AnswerHistoryCompanion(
                id: id,
                sessionId: sessionId,
                wordId: wordId,
                senseId: senseId,
                selectedAnswer: selectedAnswer,
                correctAnswer: correctAnswer,
                isCorrect: isCorrect,
                responseTimeMs: responseTimeMs,
                answeredAt: answeredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sessionId,
                Value<String?> wordId = const Value.absent(),
                Value<String?> senseId = const Value.absent(),
                Value<String?> selectedAnswer = const Value.absent(),
                Value<String?> correctAnswer = const Value.absent(),
                required bool isCorrect,
                Value<int?> responseTimeMs = const Value.absent(),
                required int answeredAt,
              }) => AnswerHistoryCompanion.insert(
                id: id,
                sessionId: sessionId,
                wordId: wordId,
                senseId: senseId,
                selectedAnswer: selectedAnswer,
                correctAnswer: correctAnswer,
                isCorrect: isCorrect,
                responseTimeMs: responseTimeMs,
                answeredAt: answeredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnswerHistoryTable, AnswerHistoryData>(table),
                  $$AnswerHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$AnswerHistoryTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$AnswerHistoryTableReferences
                            ._sessionIdTable(db)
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

typedef $$AnswerHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnswerHistoryTable,
      AnswerHistoryData,
      $$AnswerHistoryTableFilterComposer,
      $$AnswerHistoryTableOrderingComposer,
      $$AnswerHistoryTableAnnotationComposer,
      $$AnswerHistoryTableCreateCompanionBuilder,
      $$AnswerHistoryTableUpdateCompanionBuilder,
      (AnswerHistoryData, $$AnswerHistoryTableReferences),
      AnswerHistoryData,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$TranslationReportsTableCreateCompanionBuilder =
    TranslationReportsCompanion Function({
      Value<int> id,
      required String senseId,
      Value<String?> meaning,
      Value<String?> comment,
      required int createdAt,
    });
typedef $$TranslationReportsTableUpdateCompanionBuilder =
    TranslationReportsCompanion Function({
      Value<int> id,
      Value<String> senseId,
      Value<String?> meaning,
      Value<String?> comment,
      Value<int> createdAt,
    });

class $$TranslationReportsTableFilterComposer
    extends Composer<_$AppDatabase, $TranslationReportsTable> {
  $$TranslationReportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senseId => $composableBuilder(
    column: $table.senseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationReportsTableOrderingComposer
    extends Composer<_$AppDatabase, $TranslationReportsTable> {
  $$TranslationReportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senseId => $composableBuilder(
    column: $table.senseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationReportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranslationReportsTable> {
  $$TranslationReportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get senseId =>
      $composableBuilder(column: $table.senseId, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TranslationReportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranslationReportsTable,
          TranslationReport,
          $$TranslationReportsTableFilterComposer,
          $$TranslationReportsTableOrderingComposer,
          $$TranslationReportsTableAnnotationComposer,
          $$TranslationReportsTableCreateCompanionBuilder,
          $$TranslationReportsTableUpdateCompanionBuilder,
          (
            TranslationReport,
            BaseReferences<
              _$AppDatabase,
              $TranslationReportsTable,
              TranslationReport
            >,
          ),
          TranslationReport,
          PrefetchHooks Function()
        > {
  $$TranslationReportsTableTableManager(
    _$AppDatabase db,
    $TranslationReportsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationReportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationReportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationReportsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> senseId = const Value.absent(),
                Value<String?> meaning = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => TranslationReportsCompanion(
                id: id,
                senseId: senseId,
                meaning: meaning,
                comment: comment,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String senseId,
                Value<String?> meaning = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                required int createdAt,
              }) => TranslationReportsCompanion.insert(
                id: id,
                senseId: senseId,
                meaning: meaning,
                comment: comment,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TranslationReportsTable, TranslationReport>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $TranslationReportsTable,
                    TranslationReport
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationReportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranslationReportsTable,
      TranslationReport,
      $$TranslationReportsTableFilterComposer,
      $$TranslationReportsTableOrderingComposer,
      $$TranslationReportsTableAnnotationComposer,
      $$TranslationReportsTableCreateCompanionBuilder,
      $$TranslationReportsTableUpdateCompanionBuilder,
      (
        TranslationReport,
        BaseReferences<
          _$AppDatabase,
          $TranslationReportsTable,
          TranslationReport
        >,
      ),
      TranslationReport,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DatasetMetaTableTableManager get datasetMeta =>
      $$DatasetMetaTableTableManager(_db, _db.datasetMeta);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$WordSensesTableTableManager get wordSenses =>
      $$WordSensesTableTableManager(_db, _db.wordSenses);
  $$SenseTranslationsTableTableManager get senseTranslations =>
      $$SenseTranslationsTableTableManager(_db, _db.senseTranslations);
  $$WordPhoneticsTableTableManager get wordPhonetics =>
      $$WordPhoneticsTableTableManager(_db, _db.wordPhonetics);
  $$WordFormsTableTableManager get wordForms =>
      $$WordFormsTableTableManager(_db, _db.wordForms);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$WordCategoriesTableTableManager get wordCategories =>
      $$WordCategoriesTableTableManager(_db, _db.wordCategories);
  $$ExpressionsTableTableManager get expressions =>
      $$ExpressionsTableTableManager(_db, _db.expressions);
  $$ExpressionSensesTableTableManager get expressionSenses =>
      $$ExpressionSensesTableTableManager(_db, _db.expressionSenses);
  $$ExpressionTranslationsTableTableManager get expressionTranslations =>
      $$ExpressionTranslationsTableTableManager(
        _db,
        _db.expressionTranslations,
      );
  $$CuratedWordsTableTableManager get curatedWords =>
      $$CuratedWordsTableTableManager(_db, _db.curatedWords);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$PlayerVocabularyTableTableManager get playerVocabulary =>
      $$PlayerVocabularyTableTableManager(_db, _db.playerVocabulary);
  $$LearningProgressTableTableManager get learningProgress =>
      $$LearningProgressTableTableManager(_db, _db.learningProgress);
  $$GameSessionsTableTableManager get gameSessions =>
      $$GameSessionsTableTableManager(_db, _db.gameSessions);
  $$AnswerHistoryTableTableManager get answerHistory =>
      $$AnswerHistoryTableTableManager(_db, _db.answerHistory);
  $$TranslationReportsTableTableManager get translationReports =>
      $$TranslationReportsTableTableManager(_db, _db.translationReports);
}
