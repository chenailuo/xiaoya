// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paceTierMeta = const VerificationMeta(
    'paceTier',
  );
  @override
  late final GeneratedColumn<String> paceTier = GeneratedColumn<String>(
    'pace_tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _dailyMinuteLimitMeta = const VerificationMeta(
    'dailyMinuteLimit',
  );
  @override
  late final GeneratedColumn<int> dailyMinuteLimit = GeneratedColumn<int>(
    'daily_minute_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(15),
  );
  static const VerificationMeta _dailySoftCapMinutesMeta =
      const VerificationMeta('dailySoftCapMinutes');
  @override
  late final GeneratedColumn<int> dailySoftCapMinutes = GeneratedColumn<int>(
    'daily_soft_cap_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  static const VerificationMeta _readAloudEnabledMeta = const VerificationMeta(
    'readAloudEnabled',
  );
  @override
  late final GeneratedColumn<bool> readAloudEnabled = GeneratedColumn<bool>(
    'read_aloud_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read_aloud_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _readAloudSensitivityMeta =
      const VerificationMeta('readAloudSensitivity');
  @override
  late final GeneratedColumn<String> readAloudSensitivity =
      GeneratedColumn<String>(
        'read_aloud_sensitivity',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('normal'),
      );
  static const VerificationMeta _localVideoEnabledMeta = const VerificationMeta(
    'localVideoEnabled',
  );
  @override
  late final GeneratedColumn<bool> localVideoEnabled = GeneratedColumn<bool>(
    'local_video_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("local_video_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _externalVideoEnabledMeta =
      const VerificationMeta('externalVideoEnabled');
  @override
  late final GeneratedColumn<bool> externalVideoEnabled = GeneratedColumn<bool>(
    'external_video_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("external_video_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _childTextLabelsMeta = const VerificationMeta(
    'childTextLabels',
  );
  @override
  late final GeneratedColumn<bool> childTextLabels = GeneratedColumn<bool>(
    'child_text_labels',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("child_text_labels" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    paceTier,
    dailyMinuteLimit,
    dailySoftCapMinutes,
    readAloudEnabled,
    readAloudSensitivity,
    localVideoEnabled,
    externalVideoEnabled,
    childTextLabels,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('pace_tier')) {
      context.handle(
        _paceTierMeta,
        paceTier.isAcceptableOrUnknown(data['pace_tier']!, _paceTierMeta),
      );
    }
    if (data.containsKey('daily_minute_limit')) {
      context.handle(
        _dailyMinuteLimitMeta,
        dailyMinuteLimit.isAcceptableOrUnknown(
          data['daily_minute_limit']!,
          _dailyMinuteLimitMeta,
        ),
      );
    }
    if (data.containsKey('daily_soft_cap_minutes')) {
      context.handle(
        _dailySoftCapMinutesMeta,
        dailySoftCapMinutes.isAcceptableOrUnknown(
          data['daily_soft_cap_minutes']!,
          _dailySoftCapMinutesMeta,
        ),
      );
    }
    if (data.containsKey('read_aloud_enabled')) {
      context.handle(
        _readAloudEnabledMeta,
        readAloudEnabled.isAcceptableOrUnknown(
          data['read_aloud_enabled']!,
          _readAloudEnabledMeta,
        ),
      );
    }
    if (data.containsKey('read_aloud_sensitivity')) {
      context.handle(
        _readAloudSensitivityMeta,
        readAloudSensitivity.isAcceptableOrUnknown(
          data['read_aloud_sensitivity']!,
          _readAloudSensitivityMeta,
        ),
      );
    }
    if (data.containsKey('local_video_enabled')) {
      context.handle(
        _localVideoEnabledMeta,
        localVideoEnabled.isAcceptableOrUnknown(
          data['local_video_enabled']!,
          _localVideoEnabledMeta,
        ),
      );
    }
    if (data.containsKey('external_video_enabled')) {
      context.handle(
        _externalVideoEnabledMeta,
        externalVideoEnabled.isAcceptableOrUnknown(
          data['external_video_enabled']!,
          _externalVideoEnabledMeta,
        ),
      );
    }
    if (data.containsKey('child_text_labels')) {
      context.handle(
        _childTextLabelsMeta,
        childTextLabels.isAcceptableOrUnknown(
          data['child_text_labels']!,
          _childTextLabelsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      paceTier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pace_tier'],
      )!,
      dailyMinuteLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_minute_limit'],
      )!,
      dailySoftCapMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_soft_cap_minutes'],
      )!,
      readAloudEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read_aloud_enabled'],
      )!,
      readAloudSensitivity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}read_aloud_sensitivity'],
      )!,
      localVideoEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}local_video_enabled'],
      )!,
      externalVideoEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}external_video_enabled'],
      )!,
      childTextLabels: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}child_text_labels'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final int id;
  final String? displayName;
  final String paceTier;
  final int dailyMinuteLimit;
  final int dailySoftCapMinutes;
  final bool readAloudEnabled;
  final String readAloudSensitivity;
  final bool localVideoEnabled;
  final bool externalVideoEnabled;
  final bool childTextLabels;
  const Profile({
    required this.id,
    this.displayName,
    required this.paceTier,
    required this.dailyMinuteLimit,
    required this.dailySoftCapMinutes,
    required this.readAloudEnabled,
    required this.readAloudSensitivity,
    required this.localVideoEnabled,
    required this.externalVideoEnabled,
    required this.childTextLabels,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['pace_tier'] = Variable<String>(paceTier);
    map['daily_minute_limit'] = Variable<int>(dailyMinuteLimit);
    map['daily_soft_cap_minutes'] = Variable<int>(dailySoftCapMinutes);
    map['read_aloud_enabled'] = Variable<bool>(readAloudEnabled);
    map['read_aloud_sensitivity'] = Variable<String>(readAloudSensitivity);
    map['local_video_enabled'] = Variable<bool>(localVideoEnabled);
    map['external_video_enabled'] = Variable<bool>(externalVideoEnabled);
    map['child_text_labels'] = Variable<bool>(childTextLabels);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      paceTier: Value(paceTier),
      dailyMinuteLimit: Value(dailyMinuteLimit),
      dailySoftCapMinutes: Value(dailySoftCapMinutes),
      readAloudEnabled: Value(readAloudEnabled),
      readAloudSensitivity: Value(readAloudSensitivity),
      localVideoEnabled: Value(localVideoEnabled),
      externalVideoEnabled: Value(externalVideoEnabled),
      childTextLabels: Value(childTextLabels),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      paceTier: serializer.fromJson<String>(json['paceTier']),
      dailyMinuteLimit: serializer.fromJson<int>(json['dailyMinuteLimit']),
      dailySoftCapMinutes: serializer.fromJson<int>(
        json['dailySoftCapMinutes'],
      ),
      readAloudEnabled: serializer.fromJson<bool>(json['readAloudEnabled']),
      readAloudSensitivity: serializer.fromJson<String>(
        json['readAloudSensitivity'],
      ),
      localVideoEnabled: serializer.fromJson<bool>(json['localVideoEnabled']),
      externalVideoEnabled: serializer.fromJson<bool>(
        json['externalVideoEnabled'],
      ),
      childTextLabels: serializer.fromJson<bool>(json['childTextLabels']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String?>(displayName),
      'paceTier': serializer.toJson<String>(paceTier),
      'dailyMinuteLimit': serializer.toJson<int>(dailyMinuteLimit),
      'dailySoftCapMinutes': serializer.toJson<int>(dailySoftCapMinutes),
      'readAloudEnabled': serializer.toJson<bool>(readAloudEnabled),
      'readAloudSensitivity': serializer.toJson<String>(readAloudSensitivity),
      'localVideoEnabled': serializer.toJson<bool>(localVideoEnabled),
      'externalVideoEnabled': serializer.toJson<bool>(externalVideoEnabled),
      'childTextLabels': serializer.toJson<bool>(childTextLabels),
    };
  }

  Profile copyWith({
    int? id,
    Value<String?> displayName = const Value.absent(),
    String? paceTier,
    int? dailyMinuteLimit,
    int? dailySoftCapMinutes,
    bool? readAloudEnabled,
    String? readAloudSensitivity,
    bool? localVideoEnabled,
    bool? externalVideoEnabled,
    bool? childTextLabels,
  }) => Profile(
    id: id ?? this.id,
    displayName: displayName.present ? displayName.value : this.displayName,
    paceTier: paceTier ?? this.paceTier,
    dailyMinuteLimit: dailyMinuteLimit ?? this.dailyMinuteLimit,
    dailySoftCapMinutes: dailySoftCapMinutes ?? this.dailySoftCapMinutes,
    readAloudEnabled: readAloudEnabled ?? this.readAloudEnabled,
    readAloudSensitivity: readAloudSensitivity ?? this.readAloudSensitivity,
    localVideoEnabled: localVideoEnabled ?? this.localVideoEnabled,
    externalVideoEnabled: externalVideoEnabled ?? this.externalVideoEnabled,
    childTextLabels: childTextLabels ?? this.childTextLabels,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      paceTier: data.paceTier.present ? data.paceTier.value : this.paceTier,
      dailyMinuteLimit: data.dailyMinuteLimit.present
          ? data.dailyMinuteLimit.value
          : this.dailyMinuteLimit,
      dailySoftCapMinutes: data.dailySoftCapMinutes.present
          ? data.dailySoftCapMinutes.value
          : this.dailySoftCapMinutes,
      readAloudEnabled: data.readAloudEnabled.present
          ? data.readAloudEnabled.value
          : this.readAloudEnabled,
      readAloudSensitivity: data.readAloudSensitivity.present
          ? data.readAloudSensitivity.value
          : this.readAloudSensitivity,
      localVideoEnabled: data.localVideoEnabled.present
          ? data.localVideoEnabled.value
          : this.localVideoEnabled,
      externalVideoEnabled: data.externalVideoEnabled.present
          ? data.externalVideoEnabled.value
          : this.externalVideoEnabled,
      childTextLabels: data.childTextLabels.present
          ? data.childTextLabels.value
          : this.childTextLabels,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('paceTier: $paceTier, ')
          ..write('dailyMinuteLimit: $dailyMinuteLimit, ')
          ..write('dailySoftCapMinutes: $dailySoftCapMinutes, ')
          ..write('readAloudEnabled: $readAloudEnabled, ')
          ..write('readAloudSensitivity: $readAloudSensitivity, ')
          ..write('localVideoEnabled: $localVideoEnabled, ')
          ..write('externalVideoEnabled: $externalVideoEnabled, ')
          ..write('childTextLabels: $childTextLabels')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    paceTier,
    dailyMinuteLimit,
    dailySoftCapMinutes,
    readAloudEnabled,
    readAloudSensitivity,
    localVideoEnabled,
    externalVideoEnabled,
    childTextLabels,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.paceTier == this.paceTier &&
          other.dailyMinuteLimit == this.dailyMinuteLimit &&
          other.dailySoftCapMinutes == this.dailySoftCapMinutes &&
          other.readAloudEnabled == this.readAloudEnabled &&
          other.readAloudSensitivity == this.readAloudSensitivity &&
          other.localVideoEnabled == this.localVideoEnabled &&
          other.externalVideoEnabled == this.externalVideoEnabled &&
          other.childTextLabels == this.childTextLabels);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<int> id;
  final Value<String?> displayName;
  final Value<String> paceTier;
  final Value<int> dailyMinuteLimit;
  final Value<int> dailySoftCapMinutes;
  final Value<bool> readAloudEnabled;
  final Value<String> readAloudSensitivity;
  final Value<bool> localVideoEnabled;
  final Value<bool> externalVideoEnabled;
  final Value<bool> childTextLabels;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.paceTier = const Value.absent(),
    this.dailyMinuteLimit = const Value.absent(),
    this.dailySoftCapMinutes = const Value.absent(),
    this.readAloudEnabled = const Value.absent(),
    this.readAloudSensitivity = const Value.absent(),
    this.localVideoEnabled = const Value.absent(),
    this.externalVideoEnabled = const Value.absent(),
    this.childTextLabels = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.paceTier = const Value.absent(),
    this.dailyMinuteLimit = const Value.absent(),
    this.dailySoftCapMinutes = const Value.absent(),
    this.readAloudEnabled = const Value.absent(),
    this.readAloudSensitivity = const Value.absent(),
    this.localVideoEnabled = const Value.absent(),
    this.externalVideoEnabled = const Value.absent(),
    this.childTextLabels = const Value.absent(),
  });
  static Insertable<Profile> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<String>? paceTier,
    Expression<int>? dailyMinuteLimit,
    Expression<int>? dailySoftCapMinutes,
    Expression<bool>? readAloudEnabled,
    Expression<String>? readAloudSensitivity,
    Expression<bool>? localVideoEnabled,
    Expression<bool>? externalVideoEnabled,
    Expression<bool>? childTextLabels,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (paceTier != null) 'pace_tier': paceTier,
      if (dailyMinuteLimit != null) 'daily_minute_limit': dailyMinuteLimit,
      if (dailySoftCapMinutes != null)
        'daily_soft_cap_minutes': dailySoftCapMinutes,
      if (readAloudEnabled != null) 'read_aloud_enabled': readAloudEnabled,
      if (readAloudSensitivity != null)
        'read_aloud_sensitivity': readAloudSensitivity,
      if (localVideoEnabled != null) 'local_video_enabled': localVideoEnabled,
      if (externalVideoEnabled != null)
        'external_video_enabled': externalVideoEnabled,
      if (childTextLabels != null) 'child_text_labels': childTextLabels,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String?>? displayName,
    Value<String>? paceTier,
    Value<int>? dailyMinuteLimit,
    Value<int>? dailySoftCapMinutes,
    Value<bool>? readAloudEnabled,
    Value<String>? readAloudSensitivity,
    Value<bool>? localVideoEnabled,
    Value<bool>? externalVideoEnabled,
    Value<bool>? childTextLabels,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      paceTier: paceTier ?? this.paceTier,
      dailyMinuteLimit: dailyMinuteLimit ?? this.dailyMinuteLimit,
      dailySoftCapMinutes: dailySoftCapMinutes ?? this.dailySoftCapMinutes,
      readAloudEnabled: readAloudEnabled ?? this.readAloudEnabled,
      readAloudSensitivity: readAloudSensitivity ?? this.readAloudSensitivity,
      localVideoEnabled: localVideoEnabled ?? this.localVideoEnabled,
      externalVideoEnabled: externalVideoEnabled ?? this.externalVideoEnabled,
      childTextLabels: childTextLabels ?? this.childTextLabels,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (paceTier.present) {
      map['pace_tier'] = Variable<String>(paceTier.value);
    }
    if (dailyMinuteLimit.present) {
      map['daily_minute_limit'] = Variable<int>(dailyMinuteLimit.value);
    }
    if (dailySoftCapMinutes.present) {
      map['daily_soft_cap_minutes'] = Variable<int>(dailySoftCapMinutes.value);
    }
    if (readAloudEnabled.present) {
      map['read_aloud_enabled'] = Variable<bool>(readAloudEnabled.value);
    }
    if (readAloudSensitivity.present) {
      map['read_aloud_sensitivity'] = Variable<String>(
        readAloudSensitivity.value,
      );
    }
    if (localVideoEnabled.present) {
      map['local_video_enabled'] = Variable<bool>(localVideoEnabled.value);
    }
    if (externalVideoEnabled.present) {
      map['external_video_enabled'] = Variable<bool>(
        externalVideoEnabled.value,
      );
    }
    if (childTextLabels.present) {
      map['child_text_labels'] = Variable<bool>(childTextLabels.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('paceTier: $paceTier, ')
          ..write('dailyMinuteLimit: $dailyMinuteLimit, ')
          ..write('dailySoftCapMinutes: $dailySoftCapMinutes, ')
          ..write('readAloudEnabled: $readAloudEnabled, ')
          ..write('readAloudSensitivity: $readAloudSensitivity, ')
          ..write('localVideoEnabled: $localVideoEnabled, ')
          ..write('externalVideoEnabled: $externalVideoEnabled, ')
          ..write('childTextLabels: $childTextLabels')
          ..write(')'))
        .toString();
  }
}

class $LessonProgressTable extends LessonProgress
    with TableInfo<$LessonProgressTable, LessonProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('not_started'),
  );
  static const VerificationMeta _starsEarnedMeta = const VerificationMeta(
    'starsEarned',
  );
  @override
  late final GeneratedColumn<int> starsEarned = GeneratedColumn<int>(
    'stars_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lessonId,
    unitId,
    status,
    starsEarned,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('stars_earned')) {
      context.handle(
        _starsEarnedMeta,
        starsEarned.isAcceptableOrUnknown(
          data['stars_earned']!,
          _starsEarnedMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId};
  @override
  LessonProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonProgressData(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      starsEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars_earned'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $LessonProgressTable createAlias(String alias) {
    return $LessonProgressTable(attachedDatabase, alias);
  }
}

class LessonProgressData extends DataClass
    implements Insertable<LessonProgressData> {
  final String lessonId;
  final String unitId;
  final String status;
  final int starsEarned;
  final DateTime? completedAt;
  const LessonProgressData({
    required this.lessonId,
    required this.unitId,
    required this.status,
    required this.starsEarned,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    map['unit_id'] = Variable<String>(unitId);
    map['status'] = Variable<String>(status);
    map['stars_earned'] = Variable<int>(starsEarned);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  LessonProgressCompanion toCompanion(bool nullToAbsent) {
    return LessonProgressCompanion(
      lessonId: Value(lessonId),
      unitId: Value(unitId),
      status: Value(status),
      starsEarned: Value(starsEarned),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory LessonProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonProgressData(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      status: serializer.fromJson<String>(json['status']),
      starsEarned: serializer.fromJson<int>(json['starsEarned']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'unitId': serializer.toJson<String>(unitId),
      'status': serializer.toJson<String>(status),
      'starsEarned': serializer.toJson<int>(starsEarned),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  LessonProgressData copyWith({
    String? lessonId,
    String? unitId,
    String? status,
    int? starsEarned,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => LessonProgressData(
    lessonId: lessonId ?? this.lessonId,
    unitId: unitId ?? this.unitId,
    status: status ?? this.status,
    starsEarned: starsEarned ?? this.starsEarned,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  LessonProgressData copyWithCompanion(LessonProgressCompanion data) {
    return LessonProgressData(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      status: data.status.present ? data.status.value : this.status,
      starsEarned: data.starsEarned.present
          ? data.starsEarned.value
          : this.starsEarned,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressData(')
          ..write('lessonId: $lessonId, ')
          ..write('unitId: $unitId, ')
          ..write('status: $status, ')
          ..write('starsEarned: $starsEarned, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(lessonId, unitId, status, starsEarned, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonProgressData &&
          other.lessonId == this.lessonId &&
          other.unitId == this.unitId &&
          other.status == this.status &&
          other.starsEarned == this.starsEarned &&
          other.completedAt == this.completedAt);
}

class LessonProgressCompanion extends UpdateCompanion<LessonProgressData> {
  final Value<String> lessonId;
  final Value<String> unitId;
  final Value<String> status;
  final Value<int> starsEarned;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const LessonProgressCompanion({
    this.lessonId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.status = const Value.absent(),
    this.starsEarned = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonProgressCompanion.insert({
    required String lessonId,
    required String unitId,
    this.status = const Value.absent(),
    this.starsEarned = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       unitId = Value(unitId);
  static Insertable<LessonProgressData> custom({
    Expression<String>? lessonId,
    Expression<String>? unitId,
    Expression<String>? status,
    Expression<int>? starsEarned,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (unitId != null) 'unit_id': unitId,
      if (status != null) 'status': status,
      if (starsEarned != null) 'stars_earned': starsEarned,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonProgressCompanion copyWith({
    Value<String>? lessonId,
    Value<String>? unitId,
    Value<String>? status,
    Value<int>? starsEarned,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return LessonProgressCompanion(
      lessonId: lessonId ?? this.lessonId,
      unitId: unitId ?? this.unitId,
      status: status ?? this.status,
      starsEarned: starsEarned ?? this.starsEarned,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (starsEarned.present) {
      map['stars_earned'] = Variable<int>(starsEarned.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('unitId: $unitId, ')
          ..write('status: $status, ')
          ..write('starsEarned: $starsEarned, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyLogTable extends DailyLog
    with TableInfo<$DailyLogTable, DailyLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonsDoneMeta = const VerificationMeta(
    'lessonsDone',
  );
  @override
  late final GeneratedColumn<int> lessonsDone = GeneratedColumn<int>(
    'lessons_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minutesSpentMeta = const VerificationMeta(
    'minutesSpent',
  );
  @override
  late final GeneratedColumn<int> minutesSpent = GeneratedColumn<int>(
    'minutes_spent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetMetMeta = const VerificationMeta(
    'targetMet',
  );
  @override
  late final GeneratedColumn<bool> targetMet = GeneratedColumn<bool>(
    'target_met',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("target_met" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    lessonsDone,
    minutesSpent,
    targetMet,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('lessons_done')) {
      context.handle(
        _lessonsDoneMeta,
        lessonsDone.isAcceptableOrUnknown(
          data['lessons_done']!,
          _lessonsDoneMeta,
        ),
      );
    }
    if (data.containsKey('minutes_spent')) {
      context.handle(
        _minutesSpentMeta,
        minutesSpent.isAcceptableOrUnknown(
          data['minutes_spent']!,
          _minutesSpentMeta,
        ),
      );
    }
    if (data.containsKey('target_met')) {
      context.handle(
        _targetMetMeta,
        targetMet.isAcceptableOrUnknown(data['target_met']!, _targetMetMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DailyLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyLogData(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      lessonsDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lessons_done'],
      )!,
      minutesSpent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes_spent'],
      )!,
      targetMet: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}target_met'],
      )!,
    );
  }

  @override
  $DailyLogTable createAlias(String alias) {
    return $DailyLogTable(attachedDatabase, alias);
  }
}

class DailyLogData extends DataClass implements Insertable<DailyLogData> {
  final String date;
  final int lessonsDone;
  final int minutesSpent;
  final bool targetMet;
  const DailyLogData({
    required this.date,
    required this.lessonsDone,
    required this.minutesSpent,
    required this.targetMet,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['lessons_done'] = Variable<int>(lessonsDone);
    map['minutes_spent'] = Variable<int>(minutesSpent);
    map['target_met'] = Variable<bool>(targetMet);
    return map;
  }

  DailyLogCompanion toCompanion(bool nullToAbsent) {
    return DailyLogCompanion(
      date: Value(date),
      lessonsDone: Value(lessonsDone),
      minutesSpent: Value(minutesSpent),
      targetMet: Value(targetMet),
    );
  }

  factory DailyLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyLogData(
      date: serializer.fromJson<String>(json['date']),
      lessonsDone: serializer.fromJson<int>(json['lessonsDone']),
      minutesSpent: serializer.fromJson<int>(json['minutesSpent']),
      targetMet: serializer.fromJson<bool>(json['targetMet']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'lessonsDone': serializer.toJson<int>(lessonsDone),
      'minutesSpent': serializer.toJson<int>(minutesSpent),
      'targetMet': serializer.toJson<bool>(targetMet),
    };
  }

  DailyLogData copyWith({
    String? date,
    int? lessonsDone,
    int? minutesSpent,
    bool? targetMet,
  }) => DailyLogData(
    date: date ?? this.date,
    lessonsDone: lessonsDone ?? this.lessonsDone,
    minutesSpent: minutesSpent ?? this.minutesSpent,
    targetMet: targetMet ?? this.targetMet,
  );
  DailyLogData copyWithCompanion(DailyLogCompanion data) {
    return DailyLogData(
      date: data.date.present ? data.date.value : this.date,
      lessonsDone: data.lessonsDone.present
          ? data.lessonsDone.value
          : this.lessonsDone,
      minutesSpent: data.minutesSpent.present
          ? data.minutesSpent.value
          : this.minutesSpent,
      targetMet: data.targetMet.present ? data.targetMet.value : this.targetMet,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyLogData(')
          ..write('date: $date, ')
          ..write('lessonsDone: $lessonsDone, ')
          ..write('minutesSpent: $minutesSpent, ')
          ..write('targetMet: $targetMet')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, lessonsDone, minutesSpent, targetMet);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyLogData &&
          other.date == this.date &&
          other.lessonsDone == this.lessonsDone &&
          other.minutesSpent == this.minutesSpent &&
          other.targetMet == this.targetMet);
}

class DailyLogCompanion extends UpdateCompanion<DailyLogData> {
  final Value<String> date;
  final Value<int> lessonsDone;
  final Value<int> minutesSpent;
  final Value<bool> targetMet;
  final Value<int> rowid;
  const DailyLogCompanion({
    this.date = const Value.absent(),
    this.lessonsDone = const Value.absent(),
    this.minutesSpent = const Value.absent(),
    this.targetMet = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyLogCompanion.insert({
    required String date,
    this.lessonsDone = const Value.absent(),
    this.minutesSpent = const Value.absent(),
    this.targetMet = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<DailyLogData> custom({
    Expression<String>? date,
    Expression<int>? lessonsDone,
    Expression<int>? minutesSpent,
    Expression<bool>? targetMet,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (lessonsDone != null) 'lessons_done': lessonsDone,
      if (minutesSpent != null) 'minutes_spent': minutesSpent,
      if (targetMet != null) 'target_met': targetMet,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyLogCompanion copyWith({
    Value<String>? date,
    Value<int>? lessonsDone,
    Value<int>? minutesSpent,
    Value<bool>? targetMet,
    Value<int>? rowid,
  }) {
    return DailyLogCompanion(
      date: date ?? this.date,
      lessonsDone: lessonsDone ?? this.lessonsDone,
      minutesSpent: minutesSpent ?? this.minutesSpent,
      targetMet: targetMet ?? this.targetMet,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (lessonsDone.present) {
      map['lessons_done'] = Variable<int>(lessonsDone.value);
    }
    if (minutesSpent.present) {
      map['minutes_spent'] = Variable<int>(minutesSpent.value);
    }
    if (targetMet.present) {
      map['target_met'] = Variable<bool>(targetMet.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyLogCompanion(')
          ..write('date: $date, ')
          ..write('lessonsDone: $lessonsDone, ')
          ..write('minutesSpent: $minutesSpent, ')
          ..write('targetMet: $targetMet, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RewardsTable extends Rewards with TableInfo<$RewardsTable, Reward> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RewardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _starsTotalMeta = const VerificationMeta(
    'starsTotal',
  );
  @override
  late final GeneratedColumn<int> starsTotal = GeneratedColumn<int>(
    'stars_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stickersJsonMeta = const VerificationMeta(
    'stickersJson',
  );
  @override
  late final GeneratedColumn<String> stickersJson = GeneratedColumn<String>(
    'stickers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _gardenItemsJsonMeta = const VerificationMeta(
    'gardenItemsJson',
  );
  @override
  late final GeneratedColumn<String> gardenItemsJson = GeneratedColumn<String>(
    'garden_items_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _streakCurrentMeta = const VerificationMeta(
    'streakCurrent',
  );
  @override
  late final GeneratedColumn<int> streakCurrent = GeneratedColumn<int>(
    'streak_current',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _streakBestMeta = const VerificationMeta(
    'streakBest',
  );
  @override
  late final GeneratedColumn<int> streakBest = GeneratedColumn<int>(
    'streak_best',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastStudyDateMeta = const VerificationMeta(
    'lastStudyDate',
  );
  @override
  late final GeneratedColumn<String> lastStudyDate = GeneratedColumn<String>(
    'last_study_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    starsTotal,
    stickersJson,
    gardenItemsJson,
    streakCurrent,
    streakBest,
    lastStudyDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rewards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reward> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('stars_total')) {
      context.handle(
        _starsTotalMeta,
        starsTotal.isAcceptableOrUnknown(data['stars_total']!, _starsTotalMeta),
      );
    }
    if (data.containsKey('stickers_json')) {
      context.handle(
        _stickersJsonMeta,
        stickersJson.isAcceptableOrUnknown(
          data['stickers_json']!,
          _stickersJsonMeta,
        ),
      );
    }
    if (data.containsKey('garden_items_json')) {
      context.handle(
        _gardenItemsJsonMeta,
        gardenItemsJson.isAcceptableOrUnknown(
          data['garden_items_json']!,
          _gardenItemsJsonMeta,
        ),
      );
    }
    if (data.containsKey('streak_current')) {
      context.handle(
        _streakCurrentMeta,
        streakCurrent.isAcceptableOrUnknown(
          data['streak_current']!,
          _streakCurrentMeta,
        ),
      );
    }
    if (data.containsKey('streak_best')) {
      context.handle(
        _streakBestMeta,
        streakBest.isAcceptableOrUnknown(data['streak_best']!, _streakBestMeta),
      );
    }
    if (data.containsKey('last_study_date')) {
      context.handle(
        _lastStudyDateMeta,
        lastStudyDate.isAcceptableOrUnknown(
          data['last_study_date']!,
          _lastStudyDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reward map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reward(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      starsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars_total'],
      )!,
      stickersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stickers_json'],
      )!,
      gardenItemsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garden_items_json'],
      )!,
      streakCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_current'],
      )!,
      streakBest: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_best'],
      )!,
      lastStudyDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_study_date'],
      ),
    );
  }

  @override
  $RewardsTable createAlias(String alias) {
    return $RewardsTable(attachedDatabase, alias);
  }
}

class Reward extends DataClass implements Insertable<Reward> {
  final int id;
  final int starsTotal;
  final String stickersJson;
  final String gardenItemsJson;
  final int streakCurrent;
  final int streakBest;
  final String? lastStudyDate;
  const Reward({
    required this.id,
    required this.starsTotal,
    required this.stickersJson,
    required this.gardenItemsJson,
    required this.streakCurrent,
    required this.streakBest,
    this.lastStudyDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['stars_total'] = Variable<int>(starsTotal);
    map['stickers_json'] = Variable<String>(stickersJson);
    map['garden_items_json'] = Variable<String>(gardenItemsJson);
    map['streak_current'] = Variable<int>(streakCurrent);
    map['streak_best'] = Variable<int>(streakBest);
    if (!nullToAbsent || lastStudyDate != null) {
      map['last_study_date'] = Variable<String>(lastStudyDate);
    }
    return map;
  }

  RewardsCompanion toCompanion(bool nullToAbsent) {
    return RewardsCompanion(
      id: Value(id),
      starsTotal: Value(starsTotal),
      stickersJson: Value(stickersJson),
      gardenItemsJson: Value(gardenItemsJson),
      streakCurrent: Value(streakCurrent),
      streakBest: Value(streakBest),
      lastStudyDate: lastStudyDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastStudyDate),
    );
  }

  factory Reward.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reward(
      id: serializer.fromJson<int>(json['id']),
      starsTotal: serializer.fromJson<int>(json['starsTotal']),
      stickersJson: serializer.fromJson<String>(json['stickersJson']),
      gardenItemsJson: serializer.fromJson<String>(json['gardenItemsJson']),
      streakCurrent: serializer.fromJson<int>(json['streakCurrent']),
      streakBest: serializer.fromJson<int>(json['streakBest']),
      lastStudyDate: serializer.fromJson<String?>(json['lastStudyDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'starsTotal': serializer.toJson<int>(starsTotal),
      'stickersJson': serializer.toJson<String>(stickersJson),
      'gardenItemsJson': serializer.toJson<String>(gardenItemsJson),
      'streakCurrent': serializer.toJson<int>(streakCurrent),
      'streakBest': serializer.toJson<int>(streakBest),
      'lastStudyDate': serializer.toJson<String?>(lastStudyDate),
    };
  }

  Reward copyWith({
    int? id,
    int? starsTotal,
    String? stickersJson,
    String? gardenItemsJson,
    int? streakCurrent,
    int? streakBest,
    Value<String?> lastStudyDate = const Value.absent(),
  }) => Reward(
    id: id ?? this.id,
    starsTotal: starsTotal ?? this.starsTotal,
    stickersJson: stickersJson ?? this.stickersJson,
    gardenItemsJson: gardenItemsJson ?? this.gardenItemsJson,
    streakCurrent: streakCurrent ?? this.streakCurrent,
    streakBest: streakBest ?? this.streakBest,
    lastStudyDate: lastStudyDate.present
        ? lastStudyDate.value
        : this.lastStudyDate,
  );
  Reward copyWithCompanion(RewardsCompanion data) {
    return Reward(
      id: data.id.present ? data.id.value : this.id,
      starsTotal: data.starsTotal.present
          ? data.starsTotal.value
          : this.starsTotal,
      stickersJson: data.stickersJson.present
          ? data.stickersJson.value
          : this.stickersJson,
      gardenItemsJson: data.gardenItemsJson.present
          ? data.gardenItemsJson.value
          : this.gardenItemsJson,
      streakCurrent: data.streakCurrent.present
          ? data.streakCurrent.value
          : this.streakCurrent,
      streakBest: data.streakBest.present
          ? data.streakBest.value
          : this.streakBest,
      lastStudyDate: data.lastStudyDate.present
          ? data.lastStudyDate.value
          : this.lastStudyDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reward(')
          ..write('id: $id, ')
          ..write('starsTotal: $starsTotal, ')
          ..write('stickersJson: $stickersJson, ')
          ..write('gardenItemsJson: $gardenItemsJson, ')
          ..write('streakCurrent: $streakCurrent, ')
          ..write('streakBest: $streakBest, ')
          ..write('lastStudyDate: $lastStudyDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    starsTotal,
    stickersJson,
    gardenItemsJson,
    streakCurrent,
    streakBest,
    lastStudyDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reward &&
          other.id == this.id &&
          other.starsTotal == this.starsTotal &&
          other.stickersJson == this.stickersJson &&
          other.gardenItemsJson == this.gardenItemsJson &&
          other.streakCurrent == this.streakCurrent &&
          other.streakBest == this.streakBest &&
          other.lastStudyDate == this.lastStudyDate);
}

class RewardsCompanion extends UpdateCompanion<Reward> {
  final Value<int> id;
  final Value<int> starsTotal;
  final Value<String> stickersJson;
  final Value<String> gardenItemsJson;
  final Value<int> streakCurrent;
  final Value<int> streakBest;
  final Value<String?> lastStudyDate;
  const RewardsCompanion({
    this.id = const Value.absent(),
    this.starsTotal = const Value.absent(),
    this.stickersJson = const Value.absent(),
    this.gardenItemsJson = const Value.absent(),
    this.streakCurrent = const Value.absent(),
    this.streakBest = const Value.absent(),
    this.lastStudyDate = const Value.absent(),
  });
  RewardsCompanion.insert({
    this.id = const Value.absent(),
    this.starsTotal = const Value.absent(),
    this.stickersJson = const Value.absent(),
    this.gardenItemsJson = const Value.absent(),
    this.streakCurrent = const Value.absent(),
    this.streakBest = const Value.absent(),
    this.lastStudyDate = const Value.absent(),
  });
  static Insertable<Reward> custom({
    Expression<int>? id,
    Expression<int>? starsTotal,
    Expression<String>? stickersJson,
    Expression<String>? gardenItemsJson,
    Expression<int>? streakCurrent,
    Expression<int>? streakBest,
    Expression<String>? lastStudyDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (starsTotal != null) 'stars_total': starsTotal,
      if (stickersJson != null) 'stickers_json': stickersJson,
      if (gardenItemsJson != null) 'garden_items_json': gardenItemsJson,
      if (streakCurrent != null) 'streak_current': streakCurrent,
      if (streakBest != null) 'streak_best': streakBest,
      if (lastStudyDate != null) 'last_study_date': lastStudyDate,
    });
  }

  RewardsCompanion copyWith({
    Value<int>? id,
    Value<int>? starsTotal,
    Value<String>? stickersJson,
    Value<String>? gardenItemsJson,
    Value<int>? streakCurrent,
    Value<int>? streakBest,
    Value<String?>? lastStudyDate,
  }) {
    return RewardsCompanion(
      id: id ?? this.id,
      starsTotal: starsTotal ?? this.starsTotal,
      stickersJson: stickersJson ?? this.stickersJson,
      gardenItemsJson: gardenItemsJson ?? this.gardenItemsJson,
      streakCurrent: streakCurrent ?? this.streakCurrent,
      streakBest: streakBest ?? this.streakBest,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (starsTotal.present) {
      map['stars_total'] = Variable<int>(starsTotal.value);
    }
    if (stickersJson.present) {
      map['stickers_json'] = Variable<String>(stickersJson.value);
    }
    if (gardenItemsJson.present) {
      map['garden_items_json'] = Variable<String>(gardenItemsJson.value);
    }
    if (streakCurrent.present) {
      map['streak_current'] = Variable<int>(streakCurrent.value);
    }
    if (streakBest.present) {
      map['streak_best'] = Variable<int>(streakBest.value);
    }
    if (lastStudyDate.present) {
      map['last_study_date'] = Variable<String>(lastStudyDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RewardsCompanion(')
          ..write('id: $id, ')
          ..write('starsTotal: $starsTotal, ')
          ..write('stickersJson: $stickersJson, ')
          ..write('gardenItemsJson: $gardenItemsJson, ')
          ..write('streakCurrent: $streakCurrent, ')
          ..write('streakBest: $streakBest, ')
          ..write('lastStudyDate: $lastStudyDate')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(19),
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  @override
  List<GeneratedColumn> get $columns => [weekday, enabled, hour, minute];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekday};
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final int weekday;
  final bool enabled;
  final int hour;
  final int minute;
  const Reminder({
    required this.weekday,
    required this.enabled,
    required this.hour,
    required this.minute,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['weekday'] = Variable<int>(weekday);
    map['enabled'] = Variable<bool>(enabled);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      weekday: Value(weekday),
      enabled: Value(enabled),
      hour: Value(hour),
      minute: Value(minute),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      weekday: serializer.fromJson<int>(json['weekday']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekday': serializer.toJson<int>(weekday),
      'enabled': serializer.toJson<bool>(enabled),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
    };
  }

  Reminder copyWith({int? weekday, bool? enabled, int? hour, int? minute}) =>
      Reminder(
        weekday: weekday ?? this.weekday,
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
      );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('weekday: $weekday, ')
          ..write('enabled: $enabled, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(weekday, enabled, hour, minute);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.weekday == this.weekday &&
          other.enabled == this.enabled &&
          other.hour == this.hour &&
          other.minute == this.minute);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<int> weekday;
  final Value<bool> enabled;
  final Value<int> hour;
  final Value<int> minute;
  const RemindersCompanion({
    this.weekday = const Value.absent(),
    this.enabled = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
  });
  RemindersCompanion.insert({
    this.weekday = const Value.absent(),
    this.enabled = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
  });
  static Insertable<Reminder> custom({
    Expression<int>? weekday,
    Expression<bool>? enabled,
    Expression<int>? hour,
    Expression<int>? minute,
  }) {
    return RawValuesInsertable({
      if (weekday != null) 'weekday': weekday,
      if (enabled != null) 'enabled': enabled,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? weekday,
    Value<bool>? enabled,
    Value<int>? hour,
    Value<int>? minute,
  }) {
    return RemindersCompanion(
      weekday: weekday ?? this.weekday,
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('weekday: $weekday, ')
          ..write('enabled: $enabled, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute')
          ..write(')'))
        .toString();
  }
}

class $ConfigMetaTable extends ConfigMeta
    with TableInfo<$ConfigMetaTable, ConfigMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfigMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _curriculumPackIdMeta = const VerificationMeta(
    'curriculumPackId',
  );
  @override
  late final GeneratedColumn<String> curriculumPackId = GeneratedColumn<String>(
    'curriculum_pack_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('l0_base'),
  );
  static const VerificationMeta _packVersionMeta = const VerificationMeta(
    'packVersion',
  );
  @override
  late final GeneratedColumn<int> packVersion = GeneratedColumn<int>(
    'pack_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _parentGateEnabledMeta = const VerificationMeta(
    'parentGateEnabled',
  );
  @override
  late final GeneratedColumn<bool> parentGateEnabled = GeneratedColumn<bool>(
    'parent_gate_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("parent_gate_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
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
    curriculumPackId,
    packVersion,
    parentGateEnabled,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'config_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfigMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('curriculum_pack_id')) {
      context.handle(
        _curriculumPackIdMeta,
        curriculumPackId.isAcceptableOrUnknown(
          data['curriculum_pack_id']!,
          _curriculumPackIdMeta,
        ),
      );
    }
    if (data.containsKey('pack_version')) {
      context.handle(
        _packVersionMeta,
        packVersion.isAcceptableOrUnknown(
          data['pack_version']!,
          _packVersionMeta,
        ),
      );
    }
    if (data.containsKey('parent_gate_enabled')) {
      context.handle(
        _parentGateEnabledMeta,
        parentGateEnabled.isAcceptableOrUnknown(
          data['parent_gate_enabled']!,
          _parentGateEnabledMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConfigMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfigMetaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      curriculumPackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}curriculum_pack_id'],
      )!,
      packVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_version'],
      )!,
      parentGateEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}parent_gate_enabled'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ConfigMetaTable createAlias(String alias) {
    return $ConfigMetaTable(attachedDatabase, alias);
  }
}

class ConfigMetaData extends DataClass implements Insertable<ConfigMetaData> {
  final int id;
  final String curriculumPackId;
  final int packVersion;
  final bool parentGateEnabled;
  final DateTime updatedAt;
  const ConfigMetaData({
    required this.id,
    required this.curriculumPackId,
    required this.packVersion,
    required this.parentGateEnabled,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['curriculum_pack_id'] = Variable<String>(curriculumPackId);
    map['pack_version'] = Variable<int>(packVersion);
    map['parent_gate_enabled'] = Variable<bool>(parentGateEnabled);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConfigMetaCompanion toCompanion(bool nullToAbsent) {
    return ConfigMetaCompanion(
      id: Value(id),
      curriculumPackId: Value(curriculumPackId),
      packVersion: Value(packVersion),
      parentGateEnabled: Value(parentGateEnabled),
      updatedAt: Value(updatedAt),
    );
  }

  factory ConfigMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfigMetaData(
      id: serializer.fromJson<int>(json['id']),
      curriculumPackId: serializer.fromJson<String>(json['curriculumPackId']),
      packVersion: serializer.fromJson<int>(json['packVersion']),
      parentGateEnabled: serializer.fromJson<bool>(json['parentGateEnabled']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'curriculumPackId': serializer.toJson<String>(curriculumPackId),
      'packVersion': serializer.toJson<int>(packVersion),
      'parentGateEnabled': serializer.toJson<bool>(parentGateEnabled),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ConfigMetaData copyWith({
    int? id,
    String? curriculumPackId,
    int? packVersion,
    bool? parentGateEnabled,
    DateTime? updatedAt,
  }) => ConfigMetaData(
    id: id ?? this.id,
    curriculumPackId: curriculumPackId ?? this.curriculumPackId,
    packVersion: packVersion ?? this.packVersion,
    parentGateEnabled: parentGateEnabled ?? this.parentGateEnabled,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ConfigMetaData copyWithCompanion(ConfigMetaCompanion data) {
    return ConfigMetaData(
      id: data.id.present ? data.id.value : this.id,
      curriculumPackId: data.curriculumPackId.present
          ? data.curriculumPackId.value
          : this.curriculumPackId,
      packVersion: data.packVersion.present
          ? data.packVersion.value
          : this.packVersion,
      parentGateEnabled: data.parentGateEnabled.present
          ? data.parentGateEnabled.value
          : this.parentGateEnabled,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfigMetaData(')
          ..write('id: $id, ')
          ..write('curriculumPackId: $curriculumPackId, ')
          ..write('packVersion: $packVersion, ')
          ..write('parentGateEnabled: $parentGateEnabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    curriculumPackId,
    packVersion,
    parentGateEnabled,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfigMetaData &&
          other.id == this.id &&
          other.curriculumPackId == this.curriculumPackId &&
          other.packVersion == this.packVersion &&
          other.parentGateEnabled == this.parentGateEnabled &&
          other.updatedAt == this.updatedAt);
}

class ConfigMetaCompanion extends UpdateCompanion<ConfigMetaData> {
  final Value<int> id;
  final Value<String> curriculumPackId;
  final Value<int> packVersion;
  final Value<bool> parentGateEnabled;
  final Value<DateTime> updatedAt;
  const ConfigMetaCompanion({
    this.id = const Value.absent(),
    this.curriculumPackId = const Value.absent(),
    this.packVersion = const Value.absent(),
    this.parentGateEnabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ConfigMetaCompanion.insert({
    this.id = const Value.absent(),
    this.curriculumPackId = const Value.absent(),
    this.packVersion = const Value.absent(),
    this.parentGateEnabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<ConfigMetaData> custom({
    Expression<int>? id,
    Expression<String>? curriculumPackId,
    Expression<int>? packVersion,
    Expression<bool>? parentGateEnabled,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (curriculumPackId != null) 'curriculum_pack_id': curriculumPackId,
      if (packVersion != null) 'pack_version': packVersion,
      if (parentGateEnabled != null) 'parent_gate_enabled': parentGateEnabled,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ConfigMetaCompanion copyWith({
    Value<int>? id,
    Value<String>? curriculumPackId,
    Value<int>? packVersion,
    Value<bool>? parentGateEnabled,
    Value<DateTime>? updatedAt,
  }) {
    return ConfigMetaCompanion(
      id: id ?? this.id,
      curriculumPackId: curriculumPackId ?? this.curriculumPackId,
      packVersion: packVersion ?? this.packVersion,
      parentGateEnabled: parentGateEnabled ?? this.parentGateEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (curriculumPackId.present) {
      map['curriculum_pack_id'] = Variable<String>(curriculumPackId.value);
    }
    if (packVersion.present) {
      map['pack_version'] = Variable<int>(packVersion.value);
    }
    if (parentGateEnabled.present) {
      map['parent_gate_enabled'] = Variable<bool>(parentGateEnabled.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfigMetaCompanion(')
          ..write('id: $id, ')
          ..write('curriculumPackId: $curriculumPackId, ')
          ..write('packVersion: $packVersion, ')
          ..write('parentGateEnabled: $parentGateEnabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $LessonProgressTable lessonProgress = $LessonProgressTable(this);
  late final $DailyLogTable dailyLog = $DailyLogTable(this);
  late final $RewardsTable rewards = $RewardsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $ConfigMetaTable configMeta = $ConfigMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    lessonProgress,
    dailyLog,
    rewards,
    reminders,
    configMeta,
  ];
}

typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String?> displayName,
      Value<String> paceTier,
      Value<int> dailyMinuteLimit,
      Value<int> dailySoftCapMinutes,
      Value<bool> readAloudEnabled,
      Value<String> readAloudSensitivity,
      Value<bool> localVideoEnabled,
      Value<bool> externalVideoEnabled,
      Value<bool> childTextLabels,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String?> displayName,
      Value<String> paceTier,
      Value<int> dailyMinuteLimit,
      Value<int> dailySoftCapMinutes,
      Value<bool> readAloudEnabled,
      Value<String> readAloudSensitivity,
      Value<bool> localVideoEnabled,
      Value<bool> externalVideoEnabled,
      Value<bool> childTextLabels,
    });

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paceTier => $composableBuilder(
    column: $table.paceTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyMinuteLimit => $composableBuilder(
    column: $table.dailyMinuteLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailySoftCapMinutes => $composableBuilder(
    column: $table.dailySoftCapMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get readAloudEnabled => $composableBuilder(
    column: $table.readAloudEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readAloudSensitivity => $composableBuilder(
    column: $table.readAloudSensitivity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get localVideoEnabled => $composableBuilder(
    column: $table.localVideoEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get externalVideoEnabled => $composableBuilder(
    column: $table.externalVideoEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get childTextLabels => $composableBuilder(
    column: $table.childTextLabels,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paceTier => $composableBuilder(
    column: $table.paceTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyMinuteLimit => $composableBuilder(
    column: $table.dailyMinuteLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailySoftCapMinutes => $composableBuilder(
    column: $table.dailySoftCapMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get readAloudEnabled => $composableBuilder(
    column: $table.readAloudEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readAloudSensitivity => $composableBuilder(
    column: $table.readAloudSensitivity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get localVideoEnabled => $composableBuilder(
    column: $table.localVideoEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get externalVideoEnabled => $composableBuilder(
    column: $table.externalVideoEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get childTextLabels => $composableBuilder(
    column: $table.childTextLabels,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paceTier =>
      $composableBuilder(column: $table.paceTier, builder: (column) => column);

  GeneratedColumn<int> get dailyMinuteLimit => $composableBuilder(
    column: $table.dailyMinuteLimit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailySoftCapMinutes => $composableBuilder(
    column: $table.dailySoftCapMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get readAloudEnabled => $composableBuilder(
    column: $table.readAloudEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readAloudSensitivity => $composableBuilder(
    column: $table.readAloudSensitivity,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get localVideoEnabled => $composableBuilder(
    column: $table.localVideoEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get externalVideoEnabled => $composableBuilder(
    column: $table.externalVideoEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get childTextLabels => $composableBuilder(
    column: $table.childTextLabels,
    builder: (column) => column,
  );
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
          Profile,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> paceTier = const Value.absent(),
                Value<int> dailyMinuteLimit = const Value.absent(),
                Value<int> dailySoftCapMinutes = const Value.absent(),
                Value<bool> readAloudEnabled = const Value.absent(),
                Value<String> readAloudSensitivity = const Value.absent(),
                Value<bool> localVideoEnabled = const Value.absent(),
                Value<bool> externalVideoEnabled = const Value.absent(),
                Value<bool> childTextLabels = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                displayName: displayName,
                paceTier: paceTier,
                dailyMinuteLimit: dailyMinuteLimit,
                dailySoftCapMinutes: dailySoftCapMinutes,
                readAloudEnabled: readAloudEnabled,
                readAloudSensitivity: readAloudSensitivity,
                localVideoEnabled: localVideoEnabled,
                externalVideoEnabled: externalVideoEnabled,
                childTextLabels: childTextLabels,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> paceTier = const Value.absent(),
                Value<int> dailyMinuteLimit = const Value.absent(),
                Value<int> dailySoftCapMinutes = const Value.absent(),
                Value<bool> readAloudEnabled = const Value.absent(),
                Value<String> readAloudSensitivity = const Value.absent(),
                Value<bool> localVideoEnabled = const Value.absent(),
                Value<bool> externalVideoEnabled = const Value.absent(),
                Value<bool> childTextLabels = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                paceTier: paceTier,
                dailyMinuteLimit: dailyMinuteLimit,
                dailySoftCapMinutes: dailySoftCapMinutes,
                readAloudEnabled: readAloudEnabled,
                readAloudSensitivity: readAloudSensitivity,
                localVideoEnabled: localVideoEnabled,
                externalVideoEnabled: externalVideoEnabled,
                childTextLabels: childTextLabels,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
      Profile,
      PrefetchHooks Function()
    >;
typedef $$LessonProgressTableCreateCompanionBuilder =
    LessonProgressCompanion Function({
      required String lessonId,
      required String unitId,
      Value<String> status,
      Value<int> starsEarned,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$LessonProgressTableUpdateCompanionBuilder =
    LessonProgressCompanion Function({
      Value<String> lessonId,
      Value<String> unitId,
      Value<String> status,
      Value<int> starsEarned,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$LessonProgressTableFilterComposer
    extends Composer<_$AppDatabase, $LessonProgressTable> {
  $$LessonProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonProgressTable> {
  $$LessonProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonProgressTable> {
  $$LessonProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$LessonProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonProgressTable,
          LessonProgressData,
          $$LessonProgressTableFilterComposer,
          $$LessonProgressTableOrderingComposer,
          $$LessonProgressTableAnnotationComposer,
          $$LessonProgressTableCreateCompanionBuilder,
          $$LessonProgressTableUpdateCompanionBuilder,
          (
            LessonProgressData,
            BaseReferences<
              _$AppDatabase,
              $LessonProgressTable,
              LessonProgressData
            >,
          ),
          LessonProgressData,
          PrefetchHooks Function()
        > {
  $$LessonProgressTableTableManager(
    _$AppDatabase db,
    $LessonProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> starsEarned = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressCompanion(
                lessonId: lessonId,
                unitId: unitId,
                status: status,
                starsEarned: starsEarned,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                required String unitId,
                Value<String> status = const Value.absent(),
                Value<int> starsEarned = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressCompanion.insert(
                lessonId: lessonId,
                unitId: unitId,
                status: status,
                starsEarned: starsEarned,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonProgressTable,
      LessonProgressData,
      $$LessonProgressTableFilterComposer,
      $$LessonProgressTableOrderingComposer,
      $$LessonProgressTableAnnotationComposer,
      $$LessonProgressTableCreateCompanionBuilder,
      $$LessonProgressTableUpdateCompanionBuilder,
      (
        LessonProgressData,
        BaseReferences<_$AppDatabase, $LessonProgressTable, LessonProgressData>,
      ),
      LessonProgressData,
      PrefetchHooks Function()
    >;
typedef $$DailyLogTableCreateCompanionBuilder =
    DailyLogCompanion Function({
      required String date,
      Value<int> lessonsDone,
      Value<int> minutesSpent,
      Value<bool> targetMet,
      Value<int> rowid,
    });
typedef $$DailyLogTableUpdateCompanionBuilder =
    DailyLogCompanion Function({
      Value<String> date,
      Value<int> lessonsDone,
      Value<int> minutesSpent,
      Value<bool> targetMet,
      Value<int> rowid,
    });

class $$DailyLogTableFilterComposer
    extends Composer<_$AppDatabase, $DailyLogTable> {
  $$DailyLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonsDone => $composableBuilder(
    column: $table.lessonsDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutesSpent => $composableBuilder(
    column: $table.minutesSpent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get targetMet => $composableBuilder(
    column: $table.targetMet,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyLogTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyLogTable> {
  $$DailyLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonsDone => $composableBuilder(
    column: $table.lessonsDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutesSpent => $composableBuilder(
    column: $table.minutesSpent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get targetMet => $composableBuilder(
    column: $table.targetMet,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyLogTable> {
  $$DailyLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get lessonsDone => $composableBuilder(
    column: $table.lessonsDone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutesSpent => $composableBuilder(
    column: $table.minutesSpent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get targetMet =>
      $composableBuilder(column: $table.targetMet, builder: (column) => column);
}

class $$DailyLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyLogTable,
          DailyLogData,
          $$DailyLogTableFilterComposer,
          $$DailyLogTableOrderingComposer,
          $$DailyLogTableAnnotationComposer,
          $$DailyLogTableCreateCompanionBuilder,
          $$DailyLogTableUpdateCompanionBuilder,
          (
            DailyLogData,
            BaseReferences<_$AppDatabase, $DailyLogTable, DailyLogData>,
          ),
          DailyLogData,
          PrefetchHooks Function()
        > {
  $$DailyLogTableTableManager(_$AppDatabase db, $DailyLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<int> lessonsDone = const Value.absent(),
                Value<int> minutesSpent = const Value.absent(),
                Value<bool> targetMet = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyLogCompanion(
                date: date,
                lessonsDone: lessonsDone,
                minutesSpent: minutesSpent,
                targetMet: targetMet,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                Value<int> lessonsDone = const Value.absent(),
                Value<int> minutesSpent = const Value.absent(),
                Value<bool> targetMet = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyLogCompanion.insert(
                date: date,
                lessonsDone: lessonsDone,
                minutesSpent: minutesSpent,
                targetMet: targetMet,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyLogTable,
      DailyLogData,
      $$DailyLogTableFilterComposer,
      $$DailyLogTableOrderingComposer,
      $$DailyLogTableAnnotationComposer,
      $$DailyLogTableCreateCompanionBuilder,
      $$DailyLogTableUpdateCompanionBuilder,
      (
        DailyLogData,
        BaseReferences<_$AppDatabase, $DailyLogTable, DailyLogData>,
      ),
      DailyLogData,
      PrefetchHooks Function()
    >;
typedef $$RewardsTableCreateCompanionBuilder =
    RewardsCompanion Function({
      Value<int> id,
      Value<int> starsTotal,
      Value<String> stickersJson,
      Value<String> gardenItemsJson,
      Value<int> streakCurrent,
      Value<int> streakBest,
      Value<String?> lastStudyDate,
    });
typedef $$RewardsTableUpdateCompanionBuilder =
    RewardsCompanion Function({
      Value<int> id,
      Value<int> starsTotal,
      Value<String> stickersJson,
      Value<String> gardenItemsJson,
      Value<int> streakCurrent,
      Value<int> streakBest,
      Value<String?> lastStudyDate,
    });

class $$RewardsTableFilterComposer
    extends Composer<_$AppDatabase, $RewardsTable> {
  $$RewardsTableFilterComposer({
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

  ColumnFilters<int> get starsTotal => $composableBuilder(
    column: $table.starsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stickersJson => $composableBuilder(
    column: $table.stickersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gardenItemsJson => $composableBuilder(
    column: $table.gardenItemsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakCurrent => $composableBuilder(
    column: $table.streakCurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakBest => $composableBuilder(
    column: $table.streakBest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastStudyDate => $composableBuilder(
    column: $table.lastStudyDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RewardsTableOrderingComposer
    extends Composer<_$AppDatabase, $RewardsTable> {
  $$RewardsTableOrderingComposer({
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

  ColumnOrderings<int> get starsTotal => $composableBuilder(
    column: $table.starsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stickersJson => $composableBuilder(
    column: $table.stickersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gardenItemsJson => $composableBuilder(
    column: $table.gardenItemsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakCurrent => $composableBuilder(
    column: $table.streakCurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakBest => $composableBuilder(
    column: $table.streakBest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastStudyDate => $composableBuilder(
    column: $table.lastStudyDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RewardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RewardsTable> {
  $$RewardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get starsTotal => $composableBuilder(
    column: $table.starsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stickersJson => $composableBuilder(
    column: $table.stickersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gardenItemsJson => $composableBuilder(
    column: $table.gardenItemsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakCurrent => $composableBuilder(
    column: $table.streakCurrent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakBest => $composableBuilder(
    column: $table.streakBest,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastStudyDate => $composableBuilder(
    column: $table.lastStudyDate,
    builder: (column) => column,
  );
}

class $$RewardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RewardsTable,
          Reward,
          $$RewardsTableFilterComposer,
          $$RewardsTableOrderingComposer,
          $$RewardsTableAnnotationComposer,
          $$RewardsTableCreateCompanionBuilder,
          $$RewardsTableUpdateCompanionBuilder,
          (Reward, BaseReferences<_$AppDatabase, $RewardsTable, Reward>),
          Reward,
          PrefetchHooks Function()
        > {
  $$RewardsTableTableManager(_$AppDatabase db, $RewardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RewardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RewardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RewardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> starsTotal = const Value.absent(),
                Value<String> stickersJson = const Value.absent(),
                Value<String> gardenItemsJson = const Value.absent(),
                Value<int> streakCurrent = const Value.absent(),
                Value<int> streakBest = const Value.absent(),
                Value<String?> lastStudyDate = const Value.absent(),
              }) => RewardsCompanion(
                id: id,
                starsTotal: starsTotal,
                stickersJson: stickersJson,
                gardenItemsJson: gardenItemsJson,
                streakCurrent: streakCurrent,
                streakBest: streakBest,
                lastStudyDate: lastStudyDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> starsTotal = const Value.absent(),
                Value<String> stickersJson = const Value.absent(),
                Value<String> gardenItemsJson = const Value.absent(),
                Value<int> streakCurrent = const Value.absent(),
                Value<int> streakBest = const Value.absent(),
                Value<String?> lastStudyDate = const Value.absent(),
              }) => RewardsCompanion.insert(
                id: id,
                starsTotal: starsTotal,
                stickersJson: stickersJson,
                gardenItemsJson: gardenItemsJson,
                streakCurrent: streakCurrent,
                streakBest: streakBest,
                lastStudyDate: lastStudyDate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RewardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RewardsTable,
      Reward,
      $$RewardsTableFilterComposer,
      $$RewardsTableOrderingComposer,
      $$RewardsTableAnnotationComposer,
      $$RewardsTableCreateCompanionBuilder,
      $$RewardsTableUpdateCompanionBuilder,
      (Reward, BaseReferences<_$AppDatabase, $RewardsTable, Reward>),
      Reward,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder =
    RemindersCompanion Function({
      Value<int> weekday,
      Value<bool> enabled,
      Value<int> hour,
      Value<int> minute,
    });
typedef $$RemindersTableUpdateCompanionBuilder =
    RemindersCompanion Function({
      Value<int> weekday,
      Value<bool> enabled,
      Value<int> hour,
      Value<int> minute,
    });

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
          Reminder,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> weekday = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
              }) => RemindersCompanion(
                weekday: weekday,
                enabled: enabled,
                hour: hour,
                minute: minute,
              ),
          createCompanionCallback:
              ({
                Value<int> weekday = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
              }) => RemindersCompanion.insert(
                weekday: weekday,
                enabled: enabled,
                hour: hour,
                minute: minute,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
      Reminder,
      PrefetchHooks Function()
    >;
typedef $$ConfigMetaTableCreateCompanionBuilder =
    ConfigMetaCompanion Function({
      Value<int> id,
      Value<String> curriculumPackId,
      Value<int> packVersion,
      Value<bool> parentGateEnabled,
      Value<DateTime> updatedAt,
    });
typedef $$ConfigMetaTableUpdateCompanionBuilder =
    ConfigMetaCompanion Function({
      Value<int> id,
      Value<String> curriculumPackId,
      Value<int> packVersion,
      Value<bool> parentGateEnabled,
      Value<DateTime> updatedAt,
    });

class $$ConfigMetaTableFilterComposer
    extends Composer<_$AppDatabase, $ConfigMetaTable> {
  $$ConfigMetaTableFilterComposer({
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

  ColumnFilters<String> get curriculumPackId => $composableBuilder(
    column: $table.curriculumPackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get parentGateEnabled => $composableBuilder(
    column: $table.parentGateEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConfigMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $ConfigMetaTable> {
  $$ConfigMetaTableOrderingComposer({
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

  ColumnOrderings<String> get curriculumPackId => $composableBuilder(
    column: $table.curriculumPackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get parentGateEnabled => $composableBuilder(
    column: $table.parentGateEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfigMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConfigMetaTable> {
  $$ConfigMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get curriculumPackId => $composableBuilder(
    column: $table.curriculumPackId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get parentGateEnabled => $composableBuilder(
    column: $table.parentGateEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConfigMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConfigMetaTable,
          ConfigMetaData,
          $$ConfigMetaTableFilterComposer,
          $$ConfigMetaTableOrderingComposer,
          $$ConfigMetaTableAnnotationComposer,
          $$ConfigMetaTableCreateCompanionBuilder,
          $$ConfigMetaTableUpdateCompanionBuilder,
          (
            ConfigMetaData,
            BaseReferences<_$AppDatabase, $ConfigMetaTable, ConfigMetaData>,
          ),
          ConfigMetaData,
          PrefetchHooks Function()
        > {
  $$ConfigMetaTableTableManager(_$AppDatabase db, $ConfigMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConfigMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConfigMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConfigMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> curriculumPackId = const Value.absent(),
                Value<int> packVersion = const Value.absent(),
                Value<bool> parentGateEnabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ConfigMetaCompanion(
                id: id,
                curriculumPackId: curriculumPackId,
                packVersion: packVersion,
                parentGateEnabled: parentGateEnabled,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> curriculumPackId = const Value.absent(),
                Value<int> packVersion = const Value.absent(),
                Value<bool> parentGateEnabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ConfigMetaCompanion.insert(
                id: id,
                curriculumPackId: curriculumPackId,
                packVersion: packVersion,
                parentGateEnabled: parentGateEnabled,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfigMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConfigMetaTable,
      ConfigMetaData,
      $$ConfigMetaTableFilterComposer,
      $$ConfigMetaTableOrderingComposer,
      $$ConfigMetaTableAnnotationComposer,
      $$ConfigMetaTableCreateCompanionBuilder,
      $$ConfigMetaTableUpdateCompanionBuilder,
      (
        ConfigMetaData,
        BaseReferences<_$AppDatabase, $ConfigMetaTable, ConfigMetaData>,
      ),
      ConfigMetaData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$LessonProgressTableTableManager get lessonProgress =>
      $$LessonProgressTableTableManager(_db, _db.lessonProgress);
  $$DailyLogTableTableManager get dailyLog =>
      $$DailyLogTableTableManager(_db, _db.dailyLog);
  $$RewardsTableTableManager get rewards =>
      $$RewardsTableTableManager(_db, _db.rewards);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$ConfigMetaTableTableManager get configMeta =>
      $$ConfigMetaTableTableManager(_db, _db.configMeta);
}
