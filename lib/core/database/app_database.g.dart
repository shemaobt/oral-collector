// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalRecordingsTable extends LocalRecordings
    with TableInfo<$LocalRecordingsTable, LocalRecording> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRecordingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genreIdMeta = const VerificationMeta(
    'genreId',
  );
  @override
  late final GeneratedColumn<String> genreId = GeneratedColumn<String>(
    'genre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subcategoryIdMeta = const VerificationMeta(
    'subcategoryId',
  );
  @override
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
    'subcategory_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<double> durationSeconds = GeneratedColumn<double>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('m4a'),
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadStatusMeta = const VerificationMeta(
    'uploadStatus',
  );
  @override
  late final GeneratedColumn<String> uploadStatus = GeneratedColumn<String>(
    'upload_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gcsUrlMeta = const VerificationMeta('gcsUrl');
  @override
  late final GeneratedColumn<String> gcsUrl = GeneratedColumn<String>(
    'gcs_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registerIdMeta = const VerificationMeta(
    'registerId',
  );
  @override
  late final GeneratedColumn<String> registerId = GeneratedColumn<String>(
    'register_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondaryGenreIdMeta = const VerificationMeta(
    'secondaryGenreId',
  );
  @override
  late final GeneratedColumn<String> secondaryGenreId = GeneratedColumn<String>(
    'secondary_genre_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondarySubcategoryIdMeta =
      const VerificationMeta('secondarySubcategoryId');
  @override
  late final GeneratedColumn<String> secondarySubcategoryId =
      GeneratedColumn<String>(
        'secondary_subcategory_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _secondaryRegisterIdMeta =
      const VerificationMeta('secondaryRegisterId');
  @override
  late final GeneratedColumn<String> secondaryRegisterId =
      GeneratedColumn<String>(
        'secondary_register_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _storytellerIdMeta = const VerificationMeta(
    'storytellerId',
  );
  @override
  late final GeneratedColumn<String> storytellerId = GeneratedColumn<String>(
    'storyteller_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cleaningStatusMeta = const VerificationMeta(
    'cleaningStatus',
  );
  @override
  late final GeneratedColumn<String> cleaningStatus = GeneratedColumn<String>(
    'cleaning_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastRetryAtMeta = const VerificationMeta(
    'lastRetryAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastRetryAt = GeneratedColumn<DateTime>(
    'last_retry_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resumableSessionUriMeta =
      const VerificationMeta('resumableSessionUri');
  @override
  late final GeneratedColumn<String> resumableSessionUri =
      GeneratedColumn<String>(
        'resumable_session_uri',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _uploadedBytesMeta = const VerificationMeta(
    'uploadedBytes',
  );
  @override
  late final GeneratedColumn<int> uploadedBytes = GeneratedColumn<int>(
    'uploaded_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _md5HashMeta = const VerificationMeta(
    'md5Hash',
  );
  @override
  late final GeneratedColumn<String> md5Hash = GeneratedColumn<String>(
    'md5_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _splitFromIdMeta = const VerificationMeta(
    'splitFromId',
  );
  @override
  late final GeneratedColumn<String> splitFromId = GeneratedColumn<String>(
    'split_from_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _splitIndexMeta = const VerificationMeta(
    'splitIndex',
  );
  @override
  late final GeneratedColumn<int> splitIndex = GeneratedColumn<int>(
    'split_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _splitSegmentCountMeta = const VerificationMeta(
    'splitSegmentCount',
  );
  @override
  late final GeneratedColumn<int> splitSegmentCount = GeneratedColumn<int>(
    'split_segment_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewFlagsJsonMeta = const VerificationMeta(
    'reviewFlagsJson',
  );
  @override
  late final GeneratedColumn<String> reviewFlagsJson = GeneratedColumn<String>(
    'review_flags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _metadataSyncStatusMeta =
      const VerificationMeta('metadataSyncStatus');
  @override
  late final GeneratedColumn<String> metadataSyncStatus =
      GeneratedColumn<String>(
        'metadata_sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('synced'),
      );
  static const VerificationMeta _pendingMetadataJsonMeta =
      const VerificationMeta('pendingMetadataJson');
  @override
  late final GeneratedColumn<String> pendingMetadataJson =
      GeneratedColumn<String>(
        'pending_metadata_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _metadataRetryCountMeta =
      const VerificationMeta('metadataRetryCount');
  @override
  late final GeneratedColumn<int> metadataRetryCount = GeneratedColumn<int>(
    'metadata_retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _metadataLastRetryAtMeta =
      const VerificationMeta('metadataLastRetryAt');
  @override
  late final GeneratedColumn<DateTime> metadataLastRetryAt =
      GeneratedColumn<DateTime>(
        'metadata_last_retry_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _metadataEditedByUserIdMeta =
      const VerificationMeta('metadataEditedByUserId');
  @override
  late final GeneratedColumn<String> metadataEditedByUserId =
      GeneratedColumn<String>(
        'metadata_edited_by_user_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _automaticTitleMeta = const VerificationMeta(
    'automaticTitle',
  );
  @override
  late final GeneratedColumn<String> automaticTitle = GeneratedColumn<String>(
    'automatic_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedAtMeta = const VerificationMeta(
    'uploadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> uploadedAt = GeneratedColumn<DateTime>(
    'uploaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadStopCauseMeta = const VerificationMeta(
    'uploadStopCause',
  );
  @override
  late final GeneratedColumn<String> uploadStopCause = GeneratedColumn<String>(
    'upload_stop_cause',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    genreId,
    subcategoryId,
    title,
    description,
    durationSeconds,
    fileSizeBytes,
    format,
    localFilePath,
    uploadStatus,
    serverId,
    gcsUrl,
    registerId,
    secondaryGenreId,
    secondarySubcategoryId,
    secondaryRegisterId,
    storytellerId,
    userId,
    cleaningStatus,
    recordedAt,
    createdAt,
    retryCount,
    lastRetryAt,
    resumableSessionUri,
    uploadedBytes,
    md5Hash,
    splitFromId,
    splitIndex,
    splitSegmentCount,
    reviewFlagsJson,
    metadataSyncStatus,
    pendingMetadataJson,
    metadataRetryCount,
    metadataLastRetryAt,
    metadataEditedByUserId,
    automaticTitle,
    uploadedAt,
    uploadStopCause,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_recordings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRecording> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('genre_id')) {
      context.handle(
        _genreIdMeta,
        genreId.isAcceptableOrUnknown(data['genre_id']!, _genreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_genreIdMeta);
    }
    if (data.containsKey('subcategory_id')) {
      context.handle(
        _subcategoryIdMeta,
        subcategoryId.isAcceptableOrUnknown(
          data['subcategory_id']!,
          _subcategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localFilePathMeta);
    }
    if (data.containsKey('upload_status')) {
      context.handle(
        _uploadStatusMeta,
        uploadStatus.isAcceptableOrUnknown(
          data['upload_status']!,
          _uploadStatusMeta,
        ),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('gcs_url')) {
      context.handle(
        _gcsUrlMeta,
        gcsUrl.isAcceptableOrUnknown(data['gcs_url']!, _gcsUrlMeta),
      );
    }
    if (data.containsKey('register_id')) {
      context.handle(
        _registerIdMeta,
        registerId.isAcceptableOrUnknown(data['register_id']!, _registerIdMeta),
      );
    }
    if (data.containsKey('secondary_genre_id')) {
      context.handle(
        _secondaryGenreIdMeta,
        secondaryGenreId.isAcceptableOrUnknown(
          data['secondary_genre_id']!,
          _secondaryGenreIdMeta,
        ),
      );
    }
    if (data.containsKey('secondary_subcategory_id')) {
      context.handle(
        _secondarySubcategoryIdMeta,
        secondarySubcategoryId.isAcceptableOrUnknown(
          data['secondary_subcategory_id']!,
          _secondarySubcategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('secondary_register_id')) {
      context.handle(
        _secondaryRegisterIdMeta,
        secondaryRegisterId.isAcceptableOrUnknown(
          data['secondary_register_id']!,
          _secondaryRegisterIdMeta,
        ),
      );
    }
    if (data.containsKey('storyteller_id')) {
      context.handle(
        _storytellerIdMeta,
        storytellerId.isAcceptableOrUnknown(
          data['storyteller_id']!,
          _storytellerIdMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('cleaning_status')) {
      context.handle(
        _cleaningStatusMeta,
        cleaningStatus.isAcceptableOrUnknown(
          data['cleaning_status']!,
          _cleaningStatusMeta,
        ),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('last_retry_at')) {
      context.handle(
        _lastRetryAtMeta,
        lastRetryAt.isAcceptableOrUnknown(
          data['last_retry_at']!,
          _lastRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('resumable_session_uri')) {
      context.handle(
        _resumableSessionUriMeta,
        resumableSessionUri.isAcceptableOrUnknown(
          data['resumable_session_uri']!,
          _resumableSessionUriMeta,
        ),
      );
    }
    if (data.containsKey('uploaded_bytes')) {
      context.handle(
        _uploadedBytesMeta,
        uploadedBytes.isAcceptableOrUnknown(
          data['uploaded_bytes']!,
          _uploadedBytesMeta,
        ),
      );
    }
    if (data.containsKey('md5_hash')) {
      context.handle(
        _md5HashMeta,
        md5Hash.isAcceptableOrUnknown(data['md5_hash']!, _md5HashMeta),
      );
    }
    if (data.containsKey('split_from_id')) {
      context.handle(
        _splitFromIdMeta,
        splitFromId.isAcceptableOrUnknown(
          data['split_from_id']!,
          _splitFromIdMeta,
        ),
      );
    }
    if (data.containsKey('split_index')) {
      context.handle(
        _splitIndexMeta,
        splitIndex.isAcceptableOrUnknown(data['split_index']!, _splitIndexMeta),
      );
    }
    if (data.containsKey('split_segment_count')) {
      context.handle(
        _splitSegmentCountMeta,
        splitSegmentCount.isAcceptableOrUnknown(
          data['split_segment_count']!,
          _splitSegmentCountMeta,
        ),
      );
    }
    if (data.containsKey('review_flags_json')) {
      context.handle(
        _reviewFlagsJsonMeta,
        reviewFlagsJson.isAcceptableOrUnknown(
          data['review_flags_json']!,
          _reviewFlagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('metadata_sync_status')) {
      context.handle(
        _metadataSyncStatusMeta,
        metadataSyncStatus.isAcceptableOrUnknown(
          data['metadata_sync_status']!,
          _metadataSyncStatusMeta,
        ),
      );
    }
    if (data.containsKey('pending_metadata_json')) {
      context.handle(
        _pendingMetadataJsonMeta,
        pendingMetadataJson.isAcceptableOrUnknown(
          data['pending_metadata_json']!,
          _pendingMetadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('metadata_retry_count')) {
      context.handle(
        _metadataRetryCountMeta,
        metadataRetryCount.isAcceptableOrUnknown(
          data['metadata_retry_count']!,
          _metadataRetryCountMeta,
        ),
      );
    }
    if (data.containsKey('metadata_last_retry_at')) {
      context.handle(
        _metadataLastRetryAtMeta,
        metadataLastRetryAt.isAcceptableOrUnknown(
          data['metadata_last_retry_at']!,
          _metadataLastRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('metadata_edited_by_user_id')) {
      context.handle(
        _metadataEditedByUserIdMeta,
        metadataEditedByUserId.isAcceptableOrUnknown(
          data['metadata_edited_by_user_id']!,
          _metadataEditedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('automatic_title')) {
      context.handle(
        _automaticTitleMeta,
        automaticTitle.isAcceptableOrUnknown(
          data['automatic_title']!,
          _automaticTitleMeta,
        ),
      );
    }
    if (data.containsKey('uploaded_at')) {
      context.handle(
        _uploadedAtMeta,
        uploadedAt.isAcceptableOrUnknown(data['uploaded_at']!, _uploadedAtMeta),
      );
    }
    if (data.containsKey('upload_stop_cause')) {
      context.handle(
        _uploadStopCauseMeta,
        uploadStopCause.isAcceptableOrUnknown(
          data['upload_stop_cause']!,
          _uploadStopCauseMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRecording map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRecording(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      genreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_id'],
      )!,
      subcategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duration_seconds'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      )!,
      uploadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_status'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      gcsUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gcs_url'],
      ),
      registerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}register_id'],
      ),
      secondaryGenreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_genre_id'],
      ),
      secondarySubcategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_subcategory_id'],
      ),
      secondaryRegisterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_register_id'],
      ),
      storytellerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storyteller_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      cleaningStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cleaning_status'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      lastRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_retry_at'],
      ),
      resumableSessionUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resumable_session_uri'],
      ),
      uploadedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uploaded_bytes'],
      )!,
      md5Hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}md5_hash'],
      ),
      splitFromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}split_from_id'],
      ),
      splitIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}split_index'],
      ),
      splitSegmentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}split_segment_count'],
      ),
      reviewFlagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_flags_json'],
      )!,
      metadataSyncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_sync_status'],
      )!,
      pendingMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending_metadata_json'],
      )!,
      metadataRetryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metadata_retry_count'],
      )!,
      metadataLastRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}metadata_last_retry_at'],
      ),
      metadataEditedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_edited_by_user_id'],
      ),
      automaticTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}automatic_title'],
      ),
      uploadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}uploaded_at'],
      ),
      uploadStopCause: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_stop_cause'],
      ),
    );
  }

  @override
  $LocalRecordingsTable createAlias(String alias) {
    return $LocalRecordingsTable(attachedDatabase, alias);
  }
}

class LocalRecording extends DataClass implements Insertable<LocalRecording> {
  final String id;
  final String projectId;
  final String genreId;
  final String? subcategoryId;
  final String? title;
  final String? description;
  final double durationSeconds;
  final int fileSizeBytes;
  final String format;
  final String localFilePath;
  final String uploadStatus;
  final String? serverId;
  final String? gcsUrl;
  final String? registerId;
  final String? secondaryGenreId;
  final String? secondarySubcategoryId;
  final String? secondaryRegisterId;
  final String? storytellerId;
  final String? userId;
  final String cleaningStatus;
  final DateTime recordedAt;
  final DateTime createdAt;
  final int retryCount;
  final DateTime? lastRetryAt;
  final String? resumableSessionUri;
  final int uploadedBytes;
  final String? md5Hash;
  final String? splitFromId;
  final int? splitIndex;
  final int? splitSegmentCount;

  /// Server-reported review flags, JSON-encoded (ENG-374). Stored so a device
  /// reading its local rows offline still knows what each recording owes;
  /// encoded as text like `RecordingSessions.segmentPathsJson` rather than
  /// through a converter, which is the existing shape for a list in this schema.
  final String reviewFlagsJson;

  /// Metadata-outbox state (ENG-403): which fields this device edited while the
  /// server was unreachable, and the retry bookkeeping for pushing them.
  ///
  /// Columns on the recording rather than a queue table because the relation is
  /// 1:1 — a recording owes at most one set of fields — and because the values
  /// are not stored here at all: the row already holds the desired state, so
  /// [pendingMetadataJson] only names the fields the drain must read back off
  /// it. Successive offline edits therefore collapse instead of replaying.
  ///
  /// [metadataRetryCount] / [metadataLastRetryAt] mirror the upload queue's
  /// `retryCount` / `lastRetryAt` and feed the same backoff.
  final String metadataSyncStatus;
  final String pendingMetadataJson;
  final int metadataRetryCount;
  final DateTime? metadataLastRetryAt;
  final String? metadataEditedByUserId;
  final String? automaticTitle;
  final DateTime? uploadedAt;
  final String? uploadStopCause;
  const LocalRecording({
    required this.id,
    required this.projectId,
    required this.genreId,
    this.subcategoryId,
    this.title,
    this.description,
    required this.durationSeconds,
    required this.fileSizeBytes,
    required this.format,
    required this.localFilePath,
    required this.uploadStatus,
    this.serverId,
    this.gcsUrl,
    this.registerId,
    this.secondaryGenreId,
    this.secondarySubcategoryId,
    this.secondaryRegisterId,
    this.storytellerId,
    this.userId,
    required this.cleaningStatus,
    required this.recordedAt,
    required this.createdAt,
    required this.retryCount,
    this.lastRetryAt,
    this.resumableSessionUri,
    required this.uploadedBytes,
    this.md5Hash,
    this.splitFromId,
    this.splitIndex,
    this.splitSegmentCount,
    required this.reviewFlagsJson,
    required this.metadataSyncStatus,
    required this.pendingMetadataJson,
    required this.metadataRetryCount,
    this.metadataLastRetryAt,
    this.metadataEditedByUserId,
    this.automaticTitle,
    this.uploadedAt,
    this.uploadStopCause,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['genre_id'] = Variable<String>(genreId);
    if (!nullToAbsent || subcategoryId != null) {
      map['subcategory_id'] = Variable<String>(subcategoryId);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['duration_seconds'] = Variable<double>(durationSeconds);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['format'] = Variable<String>(format);
    map['local_file_path'] = Variable<String>(localFilePath);
    map['upload_status'] = Variable<String>(uploadStatus);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    if (!nullToAbsent || gcsUrl != null) {
      map['gcs_url'] = Variable<String>(gcsUrl);
    }
    if (!nullToAbsent || registerId != null) {
      map['register_id'] = Variable<String>(registerId);
    }
    if (!nullToAbsent || secondaryGenreId != null) {
      map['secondary_genre_id'] = Variable<String>(secondaryGenreId);
    }
    if (!nullToAbsent || secondarySubcategoryId != null) {
      map['secondary_subcategory_id'] = Variable<String>(
        secondarySubcategoryId,
      );
    }
    if (!nullToAbsent || secondaryRegisterId != null) {
      map['secondary_register_id'] = Variable<String>(secondaryRegisterId);
    }
    if (!nullToAbsent || storytellerId != null) {
      map['storyteller_id'] = Variable<String>(storytellerId);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['cleaning_status'] = Variable<String>(cleaningStatus);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastRetryAt != null) {
      map['last_retry_at'] = Variable<DateTime>(lastRetryAt);
    }
    if (!nullToAbsent || resumableSessionUri != null) {
      map['resumable_session_uri'] = Variable<String>(resumableSessionUri);
    }
    map['uploaded_bytes'] = Variable<int>(uploadedBytes);
    if (!nullToAbsent || md5Hash != null) {
      map['md5_hash'] = Variable<String>(md5Hash);
    }
    if (!nullToAbsent || splitFromId != null) {
      map['split_from_id'] = Variable<String>(splitFromId);
    }
    if (!nullToAbsent || splitIndex != null) {
      map['split_index'] = Variable<int>(splitIndex);
    }
    if (!nullToAbsent || splitSegmentCount != null) {
      map['split_segment_count'] = Variable<int>(splitSegmentCount);
    }
    map['review_flags_json'] = Variable<String>(reviewFlagsJson);
    map['metadata_sync_status'] = Variable<String>(metadataSyncStatus);
    map['pending_metadata_json'] = Variable<String>(pendingMetadataJson);
    map['metadata_retry_count'] = Variable<int>(metadataRetryCount);
    if (!nullToAbsent || metadataLastRetryAt != null) {
      map['metadata_last_retry_at'] = Variable<DateTime>(metadataLastRetryAt);
    }
    if (!nullToAbsent || metadataEditedByUserId != null) {
      map['metadata_edited_by_user_id'] = Variable<String>(
        metadataEditedByUserId,
      );
    }
    if (!nullToAbsent || automaticTitle != null) {
      map['automatic_title'] = Variable<String>(automaticTitle);
    }
    if (!nullToAbsent || uploadedAt != null) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt);
    }
    if (!nullToAbsent || uploadStopCause != null) {
      map['upload_stop_cause'] = Variable<String>(uploadStopCause);
    }
    return map;
  }

  LocalRecordingsCompanion toCompanion(bool nullToAbsent) {
    return LocalRecordingsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      genreId: Value(genreId),
      subcategoryId: subcategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      durationSeconds: Value(durationSeconds),
      fileSizeBytes: Value(fileSizeBytes),
      format: Value(format),
      localFilePath: Value(localFilePath),
      uploadStatus: Value(uploadStatus),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      gcsUrl: gcsUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(gcsUrl),
      registerId: registerId == null && nullToAbsent
          ? const Value.absent()
          : Value(registerId),
      secondaryGenreId: secondaryGenreId == null && nullToAbsent
          ? const Value.absent()
          : Value(secondaryGenreId),
      secondarySubcategoryId: secondarySubcategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(secondarySubcategoryId),
      secondaryRegisterId: secondaryRegisterId == null && nullToAbsent
          ? const Value.absent()
          : Value(secondaryRegisterId),
      storytellerId: storytellerId == null && nullToAbsent
          ? const Value.absent()
          : Value(storytellerId),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      cleaningStatus: Value(cleaningStatus),
      recordedAt: Value(recordedAt),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
      lastRetryAt: lastRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRetryAt),
      resumableSessionUri: resumableSessionUri == null && nullToAbsent
          ? const Value.absent()
          : Value(resumableSessionUri),
      uploadedBytes: Value(uploadedBytes),
      md5Hash: md5Hash == null && nullToAbsent
          ? const Value.absent()
          : Value(md5Hash),
      splitFromId: splitFromId == null && nullToAbsent
          ? const Value.absent()
          : Value(splitFromId),
      splitIndex: splitIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(splitIndex),
      splitSegmentCount: splitSegmentCount == null && nullToAbsent
          ? const Value.absent()
          : Value(splitSegmentCount),
      reviewFlagsJson: Value(reviewFlagsJson),
      metadataSyncStatus: Value(metadataSyncStatus),
      pendingMetadataJson: Value(pendingMetadataJson),
      metadataRetryCount: Value(metadataRetryCount),
      metadataLastRetryAt: metadataLastRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataLastRetryAt),
      metadataEditedByUserId: metadataEditedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataEditedByUserId),
      automaticTitle: automaticTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(automaticTitle),
      uploadedAt: uploadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedAt),
      uploadStopCause: uploadStopCause == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadStopCause),
    );
  }

  factory LocalRecording.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRecording(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      genreId: serializer.fromJson<String>(json['genreId']),
      subcategoryId: serializer.fromJson<String?>(json['subcategoryId']),
      title: serializer.fromJson<String?>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      durationSeconds: serializer.fromJson<double>(json['durationSeconds']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      format: serializer.fromJson<String>(json['format']),
      localFilePath: serializer.fromJson<String>(json['localFilePath']),
      uploadStatus: serializer.fromJson<String>(json['uploadStatus']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      gcsUrl: serializer.fromJson<String?>(json['gcsUrl']),
      registerId: serializer.fromJson<String?>(json['registerId']),
      secondaryGenreId: serializer.fromJson<String?>(json['secondaryGenreId']),
      secondarySubcategoryId: serializer.fromJson<String?>(
        json['secondarySubcategoryId'],
      ),
      secondaryRegisterId: serializer.fromJson<String?>(
        json['secondaryRegisterId'],
      ),
      storytellerId: serializer.fromJson<String?>(json['storytellerId']),
      userId: serializer.fromJson<String?>(json['userId']),
      cleaningStatus: serializer.fromJson<String>(json['cleaningStatus']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastRetryAt: serializer.fromJson<DateTime?>(json['lastRetryAt']),
      resumableSessionUri: serializer.fromJson<String?>(
        json['resumableSessionUri'],
      ),
      uploadedBytes: serializer.fromJson<int>(json['uploadedBytes']),
      md5Hash: serializer.fromJson<String?>(json['md5Hash']),
      splitFromId: serializer.fromJson<String?>(json['splitFromId']),
      splitIndex: serializer.fromJson<int?>(json['splitIndex']),
      splitSegmentCount: serializer.fromJson<int?>(json['splitSegmentCount']),
      reviewFlagsJson: serializer.fromJson<String>(json['reviewFlagsJson']),
      metadataSyncStatus: serializer.fromJson<String>(
        json['metadataSyncStatus'],
      ),
      pendingMetadataJson: serializer.fromJson<String>(
        json['pendingMetadataJson'],
      ),
      metadataRetryCount: serializer.fromJson<int>(json['metadataRetryCount']),
      metadataLastRetryAt: serializer.fromJson<DateTime?>(
        json['metadataLastRetryAt'],
      ),
      metadataEditedByUserId: serializer.fromJson<String?>(
        json['metadataEditedByUserId'],
      ),
      automaticTitle: serializer.fromJson<String?>(json['automaticTitle']),
      uploadedAt: serializer.fromJson<DateTime?>(json['uploadedAt']),
      uploadStopCause: serializer.fromJson<String?>(json['uploadStopCause']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'genreId': serializer.toJson<String>(genreId),
      'subcategoryId': serializer.toJson<String?>(subcategoryId),
      'title': serializer.toJson<String?>(title),
      'description': serializer.toJson<String?>(description),
      'durationSeconds': serializer.toJson<double>(durationSeconds),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'format': serializer.toJson<String>(format),
      'localFilePath': serializer.toJson<String>(localFilePath),
      'uploadStatus': serializer.toJson<String>(uploadStatus),
      'serverId': serializer.toJson<String?>(serverId),
      'gcsUrl': serializer.toJson<String?>(gcsUrl),
      'registerId': serializer.toJson<String?>(registerId),
      'secondaryGenreId': serializer.toJson<String?>(secondaryGenreId),
      'secondarySubcategoryId': serializer.toJson<String?>(
        secondarySubcategoryId,
      ),
      'secondaryRegisterId': serializer.toJson<String?>(secondaryRegisterId),
      'storytellerId': serializer.toJson<String?>(storytellerId),
      'userId': serializer.toJson<String?>(userId),
      'cleaningStatus': serializer.toJson<String>(cleaningStatus),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastRetryAt': serializer.toJson<DateTime?>(lastRetryAt),
      'resumableSessionUri': serializer.toJson<String?>(resumableSessionUri),
      'uploadedBytes': serializer.toJson<int>(uploadedBytes),
      'md5Hash': serializer.toJson<String?>(md5Hash),
      'splitFromId': serializer.toJson<String?>(splitFromId),
      'splitIndex': serializer.toJson<int?>(splitIndex),
      'splitSegmentCount': serializer.toJson<int?>(splitSegmentCount),
      'reviewFlagsJson': serializer.toJson<String>(reviewFlagsJson),
      'metadataSyncStatus': serializer.toJson<String>(metadataSyncStatus),
      'pendingMetadataJson': serializer.toJson<String>(pendingMetadataJson),
      'metadataRetryCount': serializer.toJson<int>(metadataRetryCount),
      'metadataLastRetryAt': serializer.toJson<DateTime?>(metadataLastRetryAt),
      'metadataEditedByUserId': serializer.toJson<String?>(
        metadataEditedByUserId,
      ),
      'automaticTitle': serializer.toJson<String?>(automaticTitle),
      'uploadedAt': serializer.toJson<DateTime?>(uploadedAt),
      'uploadStopCause': serializer.toJson<String?>(uploadStopCause),
    };
  }

  LocalRecording copyWith({
    String? id,
    String? projectId,
    String? genreId,
    Value<String?> subcategoryId = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> description = const Value.absent(),
    double? durationSeconds,
    int? fileSizeBytes,
    String? format,
    String? localFilePath,
    String? uploadStatus,
    Value<String?> serverId = const Value.absent(),
    Value<String?> gcsUrl = const Value.absent(),
    Value<String?> registerId = const Value.absent(),
    Value<String?> secondaryGenreId = const Value.absent(),
    Value<String?> secondarySubcategoryId = const Value.absent(),
    Value<String?> secondaryRegisterId = const Value.absent(),
    Value<String?> storytellerId = const Value.absent(),
    Value<String?> userId = const Value.absent(),
    String? cleaningStatus,
    DateTime? recordedAt,
    DateTime? createdAt,
    int? retryCount,
    Value<DateTime?> lastRetryAt = const Value.absent(),
    Value<String?> resumableSessionUri = const Value.absent(),
    int? uploadedBytes,
    Value<String?> md5Hash = const Value.absent(),
    Value<String?> splitFromId = const Value.absent(),
    Value<int?> splitIndex = const Value.absent(),
    Value<int?> splitSegmentCount = const Value.absent(),
    String? reviewFlagsJson,
    String? metadataSyncStatus,
    String? pendingMetadataJson,
    int? metadataRetryCount,
    Value<DateTime?> metadataLastRetryAt = const Value.absent(),
    Value<String?> metadataEditedByUserId = const Value.absent(),
    Value<String?> automaticTitle = const Value.absent(),
    Value<DateTime?> uploadedAt = const Value.absent(),
    Value<String?> uploadStopCause = const Value.absent(),
  }) => LocalRecording(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    genreId: genreId ?? this.genreId,
    subcategoryId: subcategoryId.present
        ? subcategoryId.value
        : this.subcategoryId,
    title: title.present ? title.value : this.title,
    description: description.present ? description.value : this.description,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    format: format ?? this.format,
    localFilePath: localFilePath ?? this.localFilePath,
    uploadStatus: uploadStatus ?? this.uploadStatus,
    serverId: serverId.present ? serverId.value : this.serverId,
    gcsUrl: gcsUrl.present ? gcsUrl.value : this.gcsUrl,
    registerId: registerId.present ? registerId.value : this.registerId,
    secondaryGenreId: secondaryGenreId.present
        ? secondaryGenreId.value
        : this.secondaryGenreId,
    secondarySubcategoryId: secondarySubcategoryId.present
        ? secondarySubcategoryId.value
        : this.secondarySubcategoryId,
    secondaryRegisterId: secondaryRegisterId.present
        ? secondaryRegisterId.value
        : this.secondaryRegisterId,
    storytellerId: storytellerId.present
        ? storytellerId.value
        : this.storytellerId,
    userId: userId.present ? userId.value : this.userId,
    cleaningStatus: cleaningStatus ?? this.cleaningStatus,
    recordedAt: recordedAt ?? this.recordedAt,
    createdAt: createdAt ?? this.createdAt,
    retryCount: retryCount ?? this.retryCount,
    lastRetryAt: lastRetryAt.present ? lastRetryAt.value : this.lastRetryAt,
    resumableSessionUri: resumableSessionUri.present
        ? resumableSessionUri.value
        : this.resumableSessionUri,
    uploadedBytes: uploadedBytes ?? this.uploadedBytes,
    md5Hash: md5Hash.present ? md5Hash.value : this.md5Hash,
    splitFromId: splitFromId.present ? splitFromId.value : this.splitFromId,
    splitIndex: splitIndex.present ? splitIndex.value : this.splitIndex,
    splitSegmentCount: splitSegmentCount.present
        ? splitSegmentCount.value
        : this.splitSegmentCount,
    reviewFlagsJson: reviewFlagsJson ?? this.reviewFlagsJson,
    metadataSyncStatus: metadataSyncStatus ?? this.metadataSyncStatus,
    pendingMetadataJson: pendingMetadataJson ?? this.pendingMetadataJson,
    metadataRetryCount: metadataRetryCount ?? this.metadataRetryCount,
    metadataLastRetryAt: metadataLastRetryAt.present
        ? metadataLastRetryAt.value
        : this.metadataLastRetryAt,
    metadataEditedByUserId: metadataEditedByUserId.present
        ? metadataEditedByUserId.value
        : this.metadataEditedByUserId,
    automaticTitle: automaticTitle.present
        ? automaticTitle.value
        : this.automaticTitle,
    uploadedAt: uploadedAt.present ? uploadedAt.value : this.uploadedAt,
    uploadStopCause: uploadStopCause.present
        ? uploadStopCause.value
        : this.uploadStopCause,
  );
  LocalRecording copyWithCompanion(LocalRecordingsCompanion data) {
    return LocalRecording(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      genreId: data.genreId.present ? data.genreId.value : this.genreId,
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      format: data.format.present ? data.format.value : this.format,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      uploadStatus: data.uploadStatus.present
          ? data.uploadStatus.value
          : this.uploadStatus,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      gcsUrl: data.gcsUrl.present ? data.gcsUrl.value : this.gcsUrl,
      registerId: data.registerId.present
          ? data.registerId.value
          : this.registerId,
      secondaryGenreId: data.secondaryGenreId.present
          ? data.secondaryGenreId.value
          : this.secondaryGenreId,
      secondarySubcategoryId: data.secondarySubcategoryId.present
          ? data.secondarySubcategoryId.value
          : this.secondarySubcategoryId,
      secondaryRegisterId: data.secondaryRegisterId.present
          ? data.secondaryRegisterId.value
          : this.secondaryRegisterId,
      storytellerId: data.storytellerId.present
          ? data.storytellerId.value
          : this.storytellerId,
      userId: data.userId.present ? data.userId.value : this.userId,
      cleaningStatus: data.cleaningStatus.present
          ? data.cleaningStatus.value
          : this.cleaningStatus,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastRetryAt: data.lastRetryAt.present
          ? data.lastRetryAt.value
          : this.lastRetryAt,
      resumableSessionUri: data.resumableSessionUri.present
          ? data.resumableSessionUri.value
          : this.resumableSessionUri,
      uploadedBytes: data.uploadedBytes.present
          ? data.uploadedBytes.value
          : this.uploadedBytes,
      md5Hash: data.md5Hash.present ? data.md5Hash.value : this.md5Hash,
      splitFromId: data.splitFromId.present
          ? data.splitFromId.value
          : this.splitFromId,
      splitIndex: data.splitIndex.present
          ? data.splitIndex.value
          : this.splitIndex,
      splitSegmentCount: data.splitSegmentCount.present
          ? data.splitSegmentCount.value
          : this.splitSegmentCount,
      reviewFlagsJson: data.reviewFlagsJson.present
          ? data.reviewFlagsJson.value
          : this.reviewFlagsJson,
      metadataSyncStatus: data.metadataSyncStatus.present
          ? data.metadataSyncStatus.value
          : this.metadataSyncStatus,
      pendingMetadataJson: data.pendingMetadataJson.present
          ? data.pendingMetadataJson.value
          : this.pendingMetadataJson,
      metadataRetryCount: data.metadataRetryCount.present
          ? data.metadataRetryCount.value
          : this.metadataRetryCount,
      metadataLastRetryAt: data.metadataLastRetryAt.present
          ? data.metadataLastRetryAt.value
          : this.metadataLastRetryAt,
      metadataEditedByUserId: data.metadataEditedByUserId.present
          ? data.metadataEditedByUserId.value
          : this.metadataEditedByUserId,
      automaticTitle: data.automaticTitle.present
          ? data.automaticTitle.value
          : this.automaticTitle,
      uploadedAt: data.uploadedAt.present
          ? data.uploadedAt.value
          : this.uploadedAt,
      uploadStopCause: data.uploadStopCause.present
          ? data.uploadStopCause.value
          : this.uploadStopCause,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecording(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('genreId: $genreId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('format: $format, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('serverId: $serverId, ')
          ..write('gcsUrl: $gcsUrl, ')
          ..write('registerId: $registerId, ')
          ..write('secondaryGenreId: $secondaryGenreId, ')
          ..write('secondarySubcategoryId: $secondarySubcategoryId, ')
          ..write('secondaryRegisterId: $secondaryRegisterId, ')
          ..write('storytellerId: $storytellerId, ')
          ..write('userId: $userId, ')
          ..write('cleaningStatus: $cleaningStatus, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastRetryAt: $lastRetryAt, ')
          ..write('resumableSessionUri: $resumableSessionUri, ')
          ..write('uploadedBytes: $uploadedBytes, ')
          ..write('md5Hash: $md5Hash, ')
          ..write('splitFromId: $splitFromId, ')
          ..write('splitIndex: $splitIndex, ')
          ..write('splitSegmentCount: $splitSegmentCount, ')
          ..write('reviewFlagsJson: $reviewFlagsJson, ')
          ..write('metadataSyncStatus: $metadataSyncStatus, ')
          ..write('pendingMetadataJson: $pendingMetadataJson, ')
          ..write('metadataRetryCount: $metadataRetryCount, ')
          ..write('metadataLastRetryAt: $metadataLastRetryAt, ')
          ..write('metadataEditedByUserId: $metadataEditedByUserId, ')
          ..write('automaticTitle: $automaticTitle, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('uploadStopCause: $uploadStopCause')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    projectId,
    genreId,
    subcategoryId,
    title,
    description,
    durationSeconds,
    fileSizeBytes,
    format,
    localFilePath,
    uploadStatus,
    serverId,
    gcsUrl,
    registerId,
    secondaryGenreId,
    secondarySubcategoryId,
    secondaryRegisterId,
    storytellerId,
    userId,
    cleaningStatus,
    recordedAt,
    createdAt,
    retryCount,
    lastRetryAt,
    resumableSessionUri,
    uploadedBytes,
    md5Hash,
    splitFromId,
    splitIndex,
    splitSegmentCount,
    reviewFlagsJson,
    metadataSyncStatus,
    pendingMetadataJson,
    metadataRetryCount,
    metadataLastRetryAt,
    metadataEditedByUserId,
    automaticTitle,
    uploadedAt,
    uploadStopCause,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRecording &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.genreId == this.genreId &&
          other.subcategoryId == this.subcategoryId &&
          other.title == this.title &&
          other.description == this.description &&
          other.durationSeconds == this.durationSeconds &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.format == this.format &&
          other.localFilePath == this.localFilePath &&
          other.uploadStatus == this.uploadStatus &&
          other.serverId == this.serverId &&
          other.gcsUrl == this.gcsUrl &&
          other.registerId == this.registerId &&
          other.secondaryGenreId == this.secondaryGenreId &&
          other.secondarySubcategoryId == this.secondarySubcategoryId &&
          other.secondaryRegisterId == this.secondaryRegisterId &&
          other.storytellerId == this.storytellerId &&
          other.userId == this.userId &&
          other.cleaningStatus == this.cleaningStatus &&
          other.recordedAt == this.recordedAt &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount &&
          other.lastRetryAt == this.lastRetryAt &&
          other.resumableSessionUri == this.resumableSessionUri &&
          other.uploadedBytes == this.uploadedBytes &&
          other.md5Hash == this.md5Hash &&
          other.splitFromId == this.splitFromId &&
          other.splitIndex == this.splitIndex &&
          other.splitSegmentCount == this.splitSegmentCount &&
          other.reviewFlagsJson == this.reviewFlagsJson &&
          other.metadataSyncStatus == this.metadataSyncStatus &&
          other.pendingMetadataJson == this.pendingMetadataJson &&
          other.metadataRetryCount == this.metadataRetryCount &&
          other.metadataLastRetryAt == this.metadataLastRetryAt &&
          other.metadataEditedByUserId == this.metadataEditedByUserId &&
          other.automaticTitle == this.automaticTitle &&
          other.uploadedAt == this.uploadedAt &&
          other.uploadStopCause == this.uploadStopCause);
}

class LocalRecordingsCompanion extends UpdateCompanion<LocalRecording> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> genreId;
  final Value<String?> subcategoryId;
  final Value<String?> title;
  final Value<String?> description;
  final Value<double> durationSeconds;
  final Value<int> fileSizeBytes;
  final Value<String> format;
  final Value<String> localFilePath;
  final Value<String> uploadStatus;
  final Value<String?> serverId;
  final Value<String?> gcsUrl;
  final Value<String?> registerId;
  final Value<String?> secondaryGenreId;
  final Value<String?> secondarySubcategoryId;
  final Value<String?> secondaryRegisterId;
  final Value<String?> storytellerId;
  final Value<String?> userId;
  final Value<String> cleaningStatus;
  final Value<DateTime> recordedAt;
  final Value<DateTime> createdAt;
  final Value<int> retryCount;
  final Value<DateTime?> lastRetryAt;
  final Value<String?> resumableSessionUri;
  final Value<int> uploadedBytes;
  final Value<String?> md5Hash;
  final Value<String?> splitFromId;
  final Value<int?> splitIndex;
  final Value<int?> splitSegmentCount;
  final Value<String> reviewFlagsJson;
  final Value<String> metadataSyncStatus;
  final Value<String> pendingMetadataJson;
  final Value<int> metadataRetryCount;
  final Value<DateTime?> metadataLastRetryAt;
  final Value<String?> metadataEditedByUserId;
  final Value<String?> automaticTitle;
  final Value<DateTime?> uploadedAt;
  final Value<String?> uploadStopCause;
  final Value<int> rowid;
  const LocalRecordingsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.genreId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.format = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.serverId = const Value.absent(),
    this.gcsUrl = const Value.absent(),
    this.registerId = const Value.absent(),
    this.secondaryGenreId = const Value.absent(),
    this.secondarySubcategoryId = const Value.absent(),
    this.secondaryRegisterId = const Value.absent(),
    this.storytellerId = const Value.absent(),
    this.userId = const Value.absent(),
    this.cleaningStatus = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastRetryAt = const Value.absent(),
    this.resumableSessionUri = const Value.absent(),
    this.uploadedBytes = const Value.absent(),
    this.md5Hash = const Value.absent(),
    this.splitFromId = const Value.absent(),
    this.splitIndex = const Value.absent(),
    this.splitSegmentCount = const Value.absent(),
    this.reviewFlagsJson = const Value.absent(),
    this.metadataSyncStatus = const Value.absent(),
    this.pendingMetadataJson = const Value.absent(),
    this.metadataRetryCount = const Value.absent(),
    this.metadataLastRetryAt = const Value.absent(),
    this.metadataEditedByUserId = const Value.absent(),
    this.automaticTitle = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.uploadStopCause = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalRecordingsCompanion.insert({
    required String id,
    required String projectId,
    required String genreId,
    this.subcategoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.format = const Value.absent(),
    required String localFilePath,
    this.uploadStatus = const Value.absent(),
    this.serverId = const Value.absent(),
    this.gcsUrl = const Value.absent(),
    this.registerId = const Value.absent(),
    this.secondaryGenreId = const Value.absent(),
    this.secondarySubcategoryId = const Value.absent(),
    this.secondaryRegisterId = const Value.absent(),
    this.storytellerId = const Value.absent(),
    this.userId = const Value.absent(),
    this.cleaningStatus = const Value.absent(),
    required DateTime recordedAt,
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastRetryAt = const Value.absent(),
    this.resumableSessionUri = const Value.absent(),
    this.uploadedBytes = const Value.absent(),
    this.md5Hash = const Value.absent(),
    this.splitFromId = const Value.absent(),
    this.splitIndex = const Value.absent(),
    this.splitSegmentCount = const Value.absent(),
    this.reviewFlagsJson = const Value.absent(),
    this.metadataSyncStatus = const Value.absent(),
    this.pendingMetadataJson = const Value.absent(),
    this.metadataRetryCount = const Value.absent(),
    this.metadataLastRetryAt = const Value.absent(),
    this.metadataEditedByUserId = const Value.absent(),
    this.automaticTitle = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.uploadStopCause = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       genreId = Value(genreId),
       localFilePath = Value(localFilePath),
       recordedAt = Value(recordedAt);
  static Insertable<LocalRecording> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? genreId,
    Expression<String>? subcategoryId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<double>? durationSeconds,
    Expression<int>? fileSizeBytes,
    Expression<String>? format,
    Expression<String>? localFilePath,
    Expression<String>? uploadStatus,
    Expression<String>? serverId,
    Expression<String>? gcsUrl,
    Expression<String>? registerId,
    Expression<String>? secondaryGenreId,
    Expression<String>? secondarySubcategoryId,
    Expression<String>? secondaryRegisterId,
    Expression<String>? storytellerId,
    Expression<String>? userId,
    Expression<String>? cleaningStatus,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? retryCount,
    Expression<DateTime>? lastRetryAt,
    Expression<String>? resumableSessionUri,
    Expression<int>? uploadedBytes,
    Expression<String>? md5Hash,
    Expression<String>? splitFromId,
    Expression<int>? splitIndex,
    Expression<int>? splitSegmentCount,
    Expression<String>? reviewFlagsJson,
    Expression<String>? metadataSyncStatus,
    Expression<String>? pendingMetadataJson,
    Expression<int>? metadataRetryCount,
    Expression<DateTime>? metadataLastRetryAt,
    Expression<String>? metadataEditedByUserId,
    Expression<String>? automaticTitle,
    Expression<DateTime>? uploadedAt,
    Expression<String>? uploadStopCause,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (genreId != null) 'genre_id': genreId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (format != null) 'format': format,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (uploadStatus != null) 'upload_status': uploadStatus,
      if (serverId != null) 'server_id': serverId,
      if (gcsUrl != null) 'gcs_url': gcsUrl,
      if (registerId != null) 'register_id': registerId,
      if (secondaryGenreId != null) 'secondary_genre_id': secondaryGenreId,
      if (secondarySubcategoryId != null)
        'secondary_subcategory_id': secondarySubcategoryId,
      if (secondaryRegisterId != null)
        'secondary_register_id': secondaryRegisterId,
      if (storytellerId != null) 'storyteller_id': storytellerId,
      if (userId != null) 'user_id': userId,
      if (cleaningStatus != null) 'cleaning_status': cleaningStatus,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastRetryAt != null) 'last_retry_at': lastRetryAt,
      if (resumableSessionUri != null)
        'resumable_session_uri': resumableSessionUri,
      if (uploadedBytes != null) 'uploaded_bytes': uploadedBytes,
      if (md5Hash != null) 'md5_hash': md5Hash,
      if (splitFromId != null) 'split_from_id': splitFromId,
      if (splitIndex != null) 'split_index': splitIndex,
      if (splitSegmentCount != null) 'split_segment_count': splitSegmentCount,
      if (reviewFlagsJson != null) 'review_flags_json': reviewFlagsJson,
      if (metadataSyncStatus != null)
        'metadata_sync_status': metadataSyncStatus,
      if (pendingMetadataJson != null)
        'pending_metadata_json': pendingMetadataJson,
      if (metadataRetryCount != null)
        'metadata_retry_count': metadataRetryCount,
      if (metadataLastRetryAt != null)
        'metadata_last_retry_at': metadataLastRetryAt,
      if (metadataEditedByUserId != null)
        'metadata_edited_by_user_id': metadataEditedByUserId,
      if (automaticTitle != null) 'automatic_title': automaticTitle,
      if (uploadedAt != null) 'uploaded_at': uploadedAt,
      if (uploadStopCause != null) 'upload_stop_cause': uploadStopCause,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalRecordingsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? genreId,
    Value<String?>? subcategoryId,
    Value<String?>? title,
    Value<String?>? description,
    Value<double>? durationSeconds,
    Value<int>? fileSizeBytes,
    Value<String>? format,
    Value<String>? localFilePath,
    Value<String>? uploadStatus,
    Value<String?>? serverId,
    Value<String?>? gcsUrl,
    Value<String?>? registerId,
    Value<String?>? secondaryGenreId,
    Value<String?>? secondarySubcategoryId,
    Value<String?>? secondaryRegisterId,
    Value<String?>? storytellerId,
    Value<String?>? userId,
    Value<String>? cleaningStatus,
    Value<DateTime>? recordedAt,
    Value<DateTime>? createdAt,
    Value<int>? retryCount,
    Value<DateTime?>? lastRetryAt,
    Value<String?>? resumableSessionUri,
    Value<int>? uploadedBytes,
    Value<String?>? md5Hash,
    Value<String?>? splitFromId,
    Value<int?>? splitIndex,
    Value<int?>? splitSegmentCount,
    Value<String>? reviewFlagsJson,
    Value<String>? metadataSyncStatus,
    Value<String>? pendingMetadataJson,
    Value<int>? metadataRetryCount,
    Value<DateTime?>? metadataLastRetryAt,
    Value<String?>? metadataEditedByUserId,
    Value<String?>? automaticTitle,
    Value<DateTime?>? uploadedAt,
    Value<String?>? uploadStopCause,
    Value<int>? rowid,
  }) {
    return LocalRecordingsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      genreId: genreId ?? this.genreId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      format: format ?? this.format,
      localFilePath: localFilePath ?? this.localFilePath,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      serverId: serverId ?? this.serverId,
      gcsUrl: gcsUrl ?? this.gcsUrl,
      registerId: registerId ?? this.registerId,
      secondaryGenreId: secondaryGenreId ?? this.secondaryGenreId,
      secondarySubcategoryId:
          secondarySubcategoryId ?? this.secondarySubcategoryId,
      secondaryRegisterId: secondaryRegisterId ?? this.secondaryRegisterId,
      storytellerId: storytellerId ?? this.storytellerId,
      userId: userId ?? this.userId,
      cleaningStatus: cleaningStatus ?? this.cleaningStatus,
      recordedAt: recordedAt ?? this.recordedAt,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastRetryAt: lastRetryAt ?? this.lastRetryAt,
      resumableSessionUri: resumableSessionUri ?? this.resumableSessionUri,
      uploadedBytes: uploadedBytes ?? this.uploadedBytes,
      md5Hash: md5Hash ?? this.md5Hash,
      splitFromId: splitFromId ?? this.splitFromId,
      splitIndex: splitIndex ?? this.splitIndex,
      splitSegmentCount: splitSegmentCount ?? this.splitSegmentCount,
      reviewFlagsJson: reviewFlagsJson ?? this.reviewFlagsJson,
      metadataSyncStatus: metadataSyncStatus ?? this.metadataSyncStatus,
      pendingMetadataJson: pendingMetadataJson ?? this.pendingMetadataJson,
      metadataRetryCount: metadataRetryCount ?? this.metadataRetryCount,
      metadataLastRetryAt: metadataLastRetryAt ?? this.metadataLastRetryAt,
      metadataEditedByUserId:
          metadataEditedByUserId ?? this.metadataEditedByUserId,
      automaticTitle: automaticTitle ?? this.automaticTitle,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      uploadStopCause: uploadStopCause ?? this.uploadStopCause,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (genreId.present) {
      map['genre_id'] = Variable<String>(genreId.value);
    }
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<double>(durationSeconds.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (uploadStatus.present) {
      map['upload_status'] = Variable<String>(uploadStatus.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (gcsUrl.present) {
      map['gcs_url'] = Variable<String>(gcsUrl.value);
    }
    if (registerId.present) {
      map['register_id'] = Variable<String>(registerId.value);
    }
    if (secondaryGenreId.present) {
      map['secondary_genre_id'] = Variable<String>(secondaryGenreId.value);
    }
    if (secondarySubcategoryId.present) {
      map['secondary_subcategory_id'] = Variable<String>(
        secondarySubcategoryId.value,
      );
    }
    if (secondaryRegisterId.present) {
      map['secondary_register_id'] = Variable<String>(
        secondaryRegisterId.value,
      );
    }
    if (storytellerId.present) {
      map['storyteller_id'] = Variable<String>(storytellerId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (cleaningStatus.present) {
      map['cleaning_status'] = Variable<String>(cleaningStatus.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastRetryAt.present) {
      map['last_retry_at'] = Variable<DateTime>(lastRetryAt.value);
    }
    if (resumableSessionUri.present) {
      map['resumable_session_uri'] = Variable<String>(
        resumableSessionUri.value,
      );
    }
    if (uploadedBytes.present) {
      map['uploaded_bytes'] = Variable<int>(uploadedBytes.value);
    }
    if (md5Hash.present) {
      map['md5_hash'] = Variable<String>(md5Hash.value);
    }
    if (splitFromId.present) {
      map['split_from_id'] = Variable<String>(splitFromId.value);
    }
    if (splitIndex.present) {
      map['split_index'] = Variable<int>(splitIndex.value);
    }
    if (splitSegmentCount.present) {
      map['split_segment_count'] = Variable<int>(splitSegmentCount.value);
    }
    if (reviewFlagsJson.present) {
      map['review_flags_json'] = Variable<String>(reviewFlagsJson.value);
    }
    if (metadataSyncStatus.present) {
      map['metadata_sync_status'] = Variable<String>(metadataSyncStatus.value);
    }
    if (pendingMetadataJson.present) {
      map['pending_metadata_json'] = Variable<String>(
        pendingMetadataJson.value,
      );
    }
    if (metadataRetryCount.present) {
      map['metadata_retry_count'] = Variable<int>(metadataRetryCount.value);
    }
    if (metadataLastRetryAt.present) {
      map['metadata_last_retry_at'] = Variable<DateTime>(
        metadataLastRetryAt.value,
      );
    }
    if (metadataEditedByUserId.present) {
      map['metadata_edited_by_user_id'] = Variable<String>(
        metadataEditedByUserId.value,
      );
    }
    if (automaticTitle.present) {
      map['automatic_title'] = Variable<String>(automaticTitle.value);
    }
    if (uploadedAt.present) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt.value);
    }
    if (uploadStopCause.present) {
      map['upload_stop_cause'] = Variable<String>(uploadStopCause.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecordingsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('genreId: $genreId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('format: $format, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('serverId: $serverId, ')
          ..write('gcsUrl: $gcsUrl, ')
          ..write('registerId: $registerId, ')
          ..write('secondaryGenreId: $secondaryGenreId, ')
          ..write('secondarySubcategoryId: $secondarySubcategoryId, ')
          ..write('secondaryRegisterId: $secondaryRegisterId, ')
          ..write('storytellerId: $storytellerId, ')
          ..write('userId: $userId, ')
          ..write('cleaningStatus: $cleaningStatus, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastRetryAt: $lastRetryAt, ')
          ..write('resumableSessionUri: $resumableSessionUri, ')
          ..write('uploadedBytes: $uploadedBytes, ')
          ..write('md5Hash: $md5Hash, ')
          ..write('splitFromId: $splitFromId, ')
          ..write('splitIndex: $splitIndex, ')
          ..write('splitSegmentCount: $splitSegmentCount, ')
          ..write('reviewFlagsJson: $reviewFlagsJson, ')
          ..write('metadataSyncStatus: $metadataSyncStatus, ')
          ..write('pendingMetadataJson: $pendingMetadataJson, ')
          ..write('metadataRetryCount: $metadataRetryCount, ')
          ..write('metadataLastRetryAt: $metadataLastRetryAt, ')
          ..write('metadataEditedByUserId: $metadataEditedByUserId, ')
          ..write('automaticTitle: $automaticTitle, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('uploadStopCause: $uploadStopCause, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalGenresTable extends LocalGenres
    with TableInfo<$LocalGenresTable, LocalGenre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGenresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    icon,
    color,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_genres';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGenre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalGenre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGenre(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $LocalGenresTable createAlias(String alias) {
    return $LocalGenresTable(attachedDatabase, alias);
  }
}

class LocalGenre extends DataClass implements Insertable<LocalGenre> {
  final String id;
  final String name;
  final String? description;
  final String? icon;
  final String? color;
  final int sortOrder;
  const LocalGenre({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.color,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  LocalGenresCompanion toCompanion(bool nullToAbsent) {
    return LocalGenresCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      sortOrder: Value(sortOrder),
    );
  }

  factory LocalGenre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGenre(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      icon: serializer.fromJson<String?>(json['icon']),
      color: serializer.fromJson<String?>(json['color']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'icon': serializer.toJson<String?>(icon),
      'color': serializer.toJson<String?>(color),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  LocalGenre copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> icon = const Value.absent(),
    Value<String?> color = const Value.absent(),
    int? sortOrder,
  }) => LocalGenre(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    icon: icon.present ? icon.value : this.icon,
    color: color.present ? color.value : this.color,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  LocalGenre copyWithCompanion(LocalGenresCompanion data) {
    return LocalGenre(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGenre(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, icon, color, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGenre &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.sortOrder == this.sortOrder);
}

class LocalGenresCompanion extends UpdateCompanion<LocalGenre> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> icon;
  final Value<String?> color;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const LocalGenresCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGenresCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<LocalGenre> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? icon,
    Expression<String>? color,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGenresCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? icon,
    Value<String?>? color,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return LocalGenresCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGenresCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSubcategoriesTable extends LocalSubcategories
    with TableInfo<$LocalSubcategoriesTable, LocalSubcategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSubcategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genreIdMeta = const VerificationMeta(
    'genreId',
  );
  @override
  late final GeneratedColumn<String> genreId = GeneratedColumn<String>(
    'genre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    genreId,
    name,
    description,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_subcategories';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSubcategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('genre_id')) {
      context.handle(
        _genreIdMeta,
        genreId.isAcceptableOrUnknown(data['genre_id']!, _genreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_genreIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSubcategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSubcategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      genreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $LocalSubcategoriesTable createAlias(String alias) {
    return $LocalSubcategoriesTable(attachedDatabase, alias);
  }
}

class LocalSubcategory extends DataClass
    implements Insertable<LocalSubcategory> {
  final String id;
  final String genreId;
  final String name;
  final String? description;
  final int sortOrder;
  const LocalSubcategory({
    required this.id,
    required this.genreId,
    required this.name,
    this.description,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['genre_id'] = Variable<String>(genreId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  LocalSubcategoriesCompanion toCompanion(bool nullToAbsent) {
    return LocalSubcategoriesCompanion(
      id: Value(id),
      genreId: Value(genreId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      sortOrder: Value(sortOrder),
    );
  }

  factory LocalSubcategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSubcategory(
      id: serializer.fromJson<String>(json['id']),
      genreId: serializer.fromJson<String>(json['genreId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'genreId': serializer.toJson<String>(genreId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  LocalSubcategory copyWith({
    String? id,
    String? genreId,
    String? name,
    Value<String?> description = const Value.absent(),
    int? sortOrder,
  }) => LocalSubcategory(
    id: id ?? this.id,
    genreId: genreId ?? this.genreId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  LocalSubcategory copyWithCompanion(LocalSubcategoriesCompanion data) {
    return LocalSubcategory(
      id: data.id.present ? data.id.value : this.id,
      genreId: data.genreId.present ? data.genreId.value : this.genreId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSubcategory(')
          ..write('id: $id, ')
          ..write('genreId: $genreId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, genreId, name, description, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSubcategory &&
          other.id == this.id &&
          other.genreId == this.genreId &&
          other.name == this.name &&
          other.description == this.description &&
          other.sortOrder == this.sortOrder);
}

class LocalSubcategoriesCompanion extends UpdateCompanion<LocalSubcategory> {
  final Value<String> id;
  final Value<String> genreId;
  final Value<String> name;
  final Value<String?> description;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const LocalSubcategoriesCompanion({
    this.id = const Value.absent(),
    this.genreId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSubcategoriesCompanion.insert({
    required String id,
    required String genreId,
    required String name,
    this.description = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       genreId = Value(genreId),
       name = Value(name);
  static Insertable<LocalSubcategory> custom({
    Expression<String>? id,
    Expression<String>? genreId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (genreId != null) 'genre_id': genreId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSubcategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? genreId,
    Value<String>? name,
    Value<String?>? description,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return LocalSubcategoriesCompanion(
      id: id ?? this.id,
      genreId: genreId ?? this.genreId,
      name: name ?? this.name,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (genreId.present) {
      map['genre_id'] = Variable<String>(genreId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSubcategoriesCompanion(')
          ..write('id: $id, ')
          ..write('genreId: $genreId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalStorytellersTable extends LocalStorytellers
    with TableInfo<$LocalStorytellersTable, LocalStoryteller> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalStorytellersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dialectMeta = const VerificationMeta(
    'dialect',
  );
  @override
  late final GeneratedColumn<String> dialect = GeneratedColumn<String>(
    'dialect',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _externalAcceptanceConfirmedMeta =
      const VerificationMeta('externalAcceptanceConfirmed');
  @override
  late final GeneratedColumn<bool> externalAcceptanceConfirmed =
      GeneratedColumn<bool>(
        'external_acceptance_confirmed',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("external_acceptance_confirmed" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastRetryAtMeta = const VerificationMeta(
    'lastRetryAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastRetryAt = GeneratedColumn<DateTime>(
    'last_retry_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByUserIdMeta = const VerificationMeta(
    'createdByUserId',
  );
  @override
  late final GeneratedColumn<String> createdByUserId = GeneratedColumn<String>(
    'created_by_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    name,
    sex,
    age,
    location,
    dialect,
    externalAcceptanceConfirmed,
    createdAt,
    updatedAt,
    serverId,
    syncStatus,
    retryCount,
    lastRetryAt,
    createdByUserId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_storytellers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalStoryteller> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('dialect')) {
      context.handle(
        _dialectMeta,
        dialect.isAcceptableOrUnknown(data['dialect']!, _dialectMeta),
      );
    }
    if (data.containsKey('external_acceptance_confirmed')) {
      context.handle(
        _externalAcceptanceConfirmedMeta,
        externalAcceptanceConfirmed.isAcceptableOrUnknown(
          data['external_acceptance_confirmed']!,
          _externalAcceptanceConfirmedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('last_retry_at')) {
      context.handle(
        _lastRetryAtMeta,
        lastRetryAt.isAcceptableOrUnknown(
          data['last_retry_at']!,
          _lastRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('created_by_user_id')) {
      context.handle(
        _createdByUserIdMeta,
        createdByUserId.isAcceptableOrUnknown(
          data['created_by_user_id']!,
          _createdByUserIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalStoryteller map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalStoryteller(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      dialect: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dialect'],
      ),
      externalAcceptanceConfirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}external_acceptance_confirmed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      lastRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_retry_at'],
      ),
      createdByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_user_id'],
      ),
    );
  }

  @override
  $LocalStorytellersTable createAlias(String alias) {
    return $LocalStorytellersTable(attachedDatabase, alias);
  }
}

class LocalStoryteller extends DataClass
    implements Insertable<LocalStoryteller> {
  final String id;
  final String projectId;
  final String name;
  final String sex;
  final int? age;
  final String? location;
  final String? dialect;
  final bool externalAcceptanceConfirmed;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? serverId;
  final String syncStatus;
  final int retryCount;
  final DateTime? lastRetryAt;
  final String? createdByUserId;
  const LocalStoryteller({
    required this.id,
    required this.projectId,
    required this.name,
    required this.sex,
    this.age,
    this.location,
    this.dialect,
    required this.externalAcceptanceConfirmed,
    required this.createdAt,
    this.updatedAt,
    this.serverId,
    required this.syncStatus,
    required this.retryCount,
    this.lastRetryAt,
    this.createdByUserId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    map['sex'] = Variable<String>(sex);
    if (!nullToAbsent || age != null) {
      map['age'] = Variable<int>(age);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || dialect != null) {
      map['dialect'] = Variable<String>(dialect);
    }
    map['external_acceptance_confirmed'] = Variable<bool>(
      externalAcceptanceConfirmed,
    );
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastRetryAt != null) {
      map['last_retry_at'] = Variable<DateTime>(lastRetryAt);
    }
    if (!nullToAbsent || createdByUserId != null) {
      map['created_by_user_id'] = Variable<String>(createdByUserId);
    }
    return map;
  }

  LocalStorytellersCompanion toCompanion(bool nullToAbsent) {
    return LocalStorytellersCompanion(
      id: Value(id),
      projectId: Value(projectId),
      name: Value(name),
      sex: Value(sex),
      age: age == null && nullToAbsent ? const Value.absent() : Value(age),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      dialect: dialect == null && nullToAbsent
          ? const Value.absent()
          : Value(dialect),
      externalAcceptanceConfirmed: Value(externalAcceptanceConfirmed),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      syncStatus: Value(syncStatus),
      retryCount: Value(retryCount),
      lastRetryAt: lastRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRetryAt),
      createdByUserId: createdByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(createdByUserId),
    );
  }

  factory LocalStoryteller.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalStoryteller(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      sex: serializer.fromJson<String>(json['sex']),
      age: serializer.fromJson<int?>(json['age']),
      location: serializer.fromJson<String?>(json['location']),
      dialect: serializer.fromJson<String?>(json['dialect']),
      externalAcceptanceConfirmed: serializer.fromJson<bool>(
        json['externalAcceptanceConfirmed'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastRetryAt: serializer.fromJson<DateTime?>(json['lastRetryAt']),
      createdByUserId: serializer.fromJson<String?>(json['createdByUserId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'sex': serializer.toJson<String>(sex),
      'age': serializer.toJson<int?>(age),
      'location': serializer.toJson<String?>(location),
      'dialect': serializer.toJson<String?>(dialect),
      'externalAcceptanceConfirmed': serializer.toJson<bool>(
        externalAcceptanceConfirmed,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverId': serializer.toJson<String?>(serverId),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastRetryAt': serializer.toJson<DateTime?>(lastRetryAt),
      'createdByUserId': serializer.toJson<String?>(createdByUserId),
    };
  }

  LocalStoryteller copyWith({
    String? id,
    String? projectId,
    String? name,
    String? sex,
    Value<int?> age = const Value.absent(),
    Value<String?> location = const Value.absent(),
    Value<String?> dialect = const Value.absent(),
    bool? externalAcceptanceConfirmed,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<String?> serverId = const Value.absent(),
    String? syncStatus,
    int? retryCount,
    Value<DateTime?> lastRetryAt = const Value.absent(),
    Value<String?> createdByUserId = const Value.absent(),
  }) => LocalStoryteller(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    sex: sex ?? this.sex,
    age: age.present ? age.value : this.age,
    location: location.present ? location.value : this.location,
    dialect: dialect.present ? dialect.value : this.dialect,
    externalAcceptanceConfirmed:
        externalAcceptanceConfirmed ?? this.externalAcceptanceConfirmed,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverId: serverId.present ? serverId.value : this.serverId,
    syncStatus: syncStatus ?? this.syncStatus,
    retryCount: retryCount ?? this.retryCount,
    lastRetryAt: lastRetryAt.present ? lastRetryAt.value : this.lastRetryAt,
    createdByUserId: createdByUserId.present
        ? createdByUserId.value
        : this.createdByUserId,
  );
  LocalStoryteller copyWithCompanion(LocalStorytellersCompanion data) {
    return LocalStoryteller(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      sex: data.sex.present ? data.sex.value : this.sex,
      age: data.age.present ? data.age.value : this.age,
      location: data.location.present ? data.location.value : this.location,
      dialect: data.dialect.present ? data.dialect.value : this.dialect,
      externalAcceptanceConfirmed: data.externalAcceptanceConfirmed.present
          ? data.externalAcceptanceConfirmed.value
          : this.externalAcceptanceConfirmed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastRetryAt: data.lastRetryAt.present
          ? data.lastRetryAt.value
          : this.lastRetryAt,
      createdByUserId: data.createdByUserId.present
          ? data.createdByUserId.value
          : this.createdByUserId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalStoryteller(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('sex: $sex, ')
          ..write('age: $age, ')
          ..write('location: $location, ')
          ..write('dialect: $dialect, ')
          ..write('externalAcceptanceConfirmed: $externalAcceptanceConfirmed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverId: $serverId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastRetryAt: $lastRetryAt, ')
          ..write('createdByUserId: $createdByUserId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    name,
    sex,
    age,
    location,
    dialect,
    externalAcceptanceConfirmed,
    createdAt,
    updatedAt,
    serverId,
    syncStatus,
    retryCount,
    lastRetryAt,
    createdByUserId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalStoryteller &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.sex == this.sex &&
          other.age == this.age &&
          other.location == this.location &&
          other.dialect == this.dialect &&
          other.externalAcceptanceConfirmed ==
              this.externalAcceptanceConfirmed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverId == this.serverId &&
          other.syncStatus == this.syncStatus &&
          other.retryCount == this.retryCount &&
          other.lastRetryAt == this.lastRetryAt &&
          other.createdByUserId == this.createdByUserId);
}

class LocalStorytellersCompanion extends UpdateCompanion<LocalStoryteller> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> name;
  final Value<String> sex;
  final Value<int?> age;
  final Value<String?> location;
  final Value<String?> dialect;
  final Value<bool> externalAcceptanceConfirmed;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String?> serverId;
  final Value<String> syncStatus;
  final Value<int> retryCount;
  final Value<DateTime?> lastRetryAt;
  final Value<String?> createdByUserId;
  final Value<int> rowid;
  const LocalStorytellersCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.sex = const Value.absent(),
    this.age = const Value.absent(),
    this.location = const Value.absent(),
    this.dialect = const Value.absent(),
    this.externalAcceptanceConfirmed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastRetryAt = const Value.absent(),
    this.createdByUserId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalStorytellersCompanion.insert({
    required String id,
    required String projectId,
    required String name,
    required String sex,
    this.age = const Value.absent(),
    this.location = const Value.absent(),
    this.dialect = const Value.absent(),
    this.externalAcceptanceConfirmed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastRetryAt = const Value.absent(),
    this.createdByUserId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       name = Value(name),
       sex = Value(sex);
  static Insertable<LocalStoryteller> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<String>? sex,
    Expression<int>? age,
    Expression<String>? location,
    Expression<String>? dialect,
    Expression<bool>? externalAcceptanceConfirmed,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? serverId,
    Expression<String>? syncStatus,
    Expression<int>? retryCount,
    Expression<DateTime>? lastRetryAt,
    Expression<String>? createdByUserId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (sex != null) 'sex': sex,
      if (age != null) 'age': age,
      if (location != null) 'location': location,
      if (dialect != null) 'dialect': dialect,
      if (externalAcceptanceConfirmed != null)
        'external_acceptance_confirmed': externalAcceptanceConfirmed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverId != null) 'server_id': serverId,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastRetryAt != null) 'last_retry_at': lastRetryAt,
      if (createdByUserId != null) 'created_by_user_id': createdByUserId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalStorytellersCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? name,
    Value<String>? sex,
    Value<int?>? age,
    Value<String?>? location,
    Value<String?>? dialect,
    Value<bool>? externalAcceptanceConfirmed,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String?>? serverId,
    Value<String>? syncStatus,
    Value<int>? retryCount,
    Value<DateTime?>? lastRetryAt,
    Value<String?>? createdByUserId,
    Value<int>? rowid,
  }) {
    return LocalStorytellersCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      sex: sex ?? this.sex,
      age: age ?? this.age,
      location: location ?? this.location,
      dialect: dialect ?? this.dialect,
      externalAcceptanceConfirmed:
          externalAcceptanceConfirmed ?? this.externalAcceptanceConfirmed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverId: serverId ?? this.serverId,
      syncStatus: syncStatus ?? this.syncStatus,
      retryCount: retryCount ?? this.retryCount,
      lastRetryAt: lastRetryAt ?? this.lastRetryAt,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (dialect.present) {
      map['dialect'] = Variable<String>(dialect.value);
    }
    if (externalAcceptanceConfirmed.present) {
      map['external_acceptance_confirmed'] = Variable<bool>(
        externalAcceptanceConfirmed.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastRetryAt.present) {
      map['last_retry_at'] = Variable<DateTime>(lastRetryAt.value);
    }
    if (createdByUserId.present) {
      map['created_by_user_id'] = Variable<String>(createdByUserId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalStorytellersCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('sex: $sex, ')
          ..write('age: $age, ')
          ..write('location: $location, ')
          ..write('dialect: $dialect, ')
          ..write('externalAcceptanceConfirmed: $externalAcceptanceConfirmed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverId: $serverId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastRetryAt: $lastRetryAt, ')
          ..write('createdByUserId: $createdByUserId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordingSessionsTable extends RecordingSessions
    with TableInfo<$RecordingSessionsTable, RecordingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genreIdMeta = const VerificationMeta(
    'genreId',
  );
  @override
  late final GeneratedColumn<String> genreId = GeneratedColumn<String>(
    'genre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subcategoryIdMeta = const VerificationMeta(
    'subcategoryId',
  );
  @override
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
    'subcategory_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registerIdMeta = const VerificationMeta(
    'registerId',
  );
  @override
  late final GeneratedColumn<String> registerId = GeneratedColumn<String>(
    'register_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storytellerIdMeta = const VerificationMeta(
    'storytellerId',
  );
  @override
  late final GeneratedColumn<String> storytellerId = GeneratedColumn<String>(
    'storyteller_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastCheckpointAtMeta = const VerificationMeta(
    'lastCheckpointAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCheckpointAt =
      GeneratedColumn<DateTime>(
        'last_checkpoint_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _totalDurationSecondsMeta =
      const VerificationMeta('totalDurationSeconds');
  @override
  late final GeneratedColumn<double> totalDurationSeconds =
      GeneratedColumn<double>(
        'total_duration_seconds',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _segmentPathsJsonMeta = const VerificationMeta(
    'segmentPathsJson',
  );
  @override
  late final GeneratedColumn<String> segmentPathsJson = GeneratedColumn<String>(
    'segment_paths_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _isPausedMeta = const VerificationMeta(
    'isPaused',
  );
  @override
  late final GeneratedColumn<bool> isPaused = GeneratedColumn<bool>(
    'is_paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastSegmentIndexMeta = const VerificationMeta(
    'lastSegmentIndex',
  );
  @override
  late final GeneratedColumn<int> lastSegmentIndex = GeneratedColumn<int>(
    'last_segment_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(-1),
  );
  static const VerificationMeta _finalizedAudioPathMeta =
      const VerificationMeta('finalizedAudioPath');
  @override
  late final GeneratedColumn<String> finalizedAudioPath =
      GeneratedColumn<String>(
        'finalized_audio_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _finalizedDurationSecondsMeta =
      const VerificationMeta('finalizedDurationSeconds');
  @override
  late final GeneratedColumn<double> finalizedDurationSeconds =
      GeneratedColumn<double>(
        'finalized_duration_seconds',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    genreId,
    subcategoryId,
    registerId,
    storytellerId,
    userId,
    startedAt,
    lastCheckpointAt,
    status,
    totalDurationSeconds,
    segmentPathsJson,
    isPaused,
    lastSegmentIndex,
    finalizedAudioPath,
    finalizedDurationSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recording_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordingSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('genre_id')) {
      context.handle(
        _genreIdMeta,
        genreId.isAcceptableOrUnknown(data['genre_id']!, _genreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_genreIdMeta);
    }
    if (data.containsKey('subcategory_id')) {
      context.handle(
        _subcategoryIdMeta,
        subcategoryId.isAcceptableOrUnknown(
          data['subcategory_id']!,
          _subcategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('register_id')) {
      context.handle(
        _registerIdMeta,
        registerId.isAcceptableOrUnknown(data['register_id']!, _registerIdMeta),
      );
    }
    if (data.containsKey('storyteller_id')) {
      context.handle(
        _storytellerIdMeta,
        storytellerId.isAcceptableOrUnknown(
          data['storyteller_id']!,
          _storytellerIdMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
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
    if (data.containsKey('last_checkpoint_at')) {
      context.handle(
        _lastCheckpointAtMeta,
        lastCheckpointAt.isAcceptableOrUnknown(
          data['last_checkpoint_at']!,
          _lastCheckpointAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('total_duration_seconds')) {
      context.handle(
        _totalDurationSecondsMeta,
        totalDurationSeconds.isAcceptableOrUnknown(
          data['total_duration_seconds']!,
          _totalDurationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('segment_paths_json')) {
      context.handle(
        _segmentPathsJsonMeta,
        segmentPathsJson.isAcceptableOrUnknown(
          data['segment_paths_json']!,
          _segmentPathsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_paused')) {
      context.handle(
        _isPausedMeta,
        isPaused.isAcceptableOrUnknown(data['is_paused']!, _isPausedMeta),
      );
    }
    if (data.containsKey('last_segment_index')) {
      context.handle(
        _lastSegmentIndexMeta,
        lastSegmentIndex.isAcceptableOrUnknown(
          data['last_segment_index']!,
          _lastSegmentIndexMeta,
        ),
      );
    }
    if (data.containsKey('finalized_audio_path')) {
      context.handle(
        _finalizedAudioPathMeta,
        finalizedAudioPath.isAcceptableOrUnknown(
          data['finalized_audio_path']!,
          _finalizedAudioPathMeta,
        ),
      );
    }
    if (data.containsKey('finalized_duration_seconds')) {
      context.handle(
        _finalizedDurationSecondsMeta,
        finalizedDurationSeconds.isAcceptableOrUnknown(
          data['finalized_duration_seconds']!,
          _finalizedDurationSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordingSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      genreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_id'],
      )!,
      subcategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory_id'],
      ),
      registerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}register_id'],
      ),
      storytellerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storyteller_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      lastCheckpointAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_checkpoint_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      totalDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_duration_seconds'],
      )!,
      segmentPathsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_paths_json'],
      )!,
      isPaused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paused'],
      )!,
      lastSegmentIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_segment_index'],
      )!,
      finalizedAudioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finalized_audio_path'],
      ),
      finalizedDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}finalized_duration_seconds'],
      ),
    );
  }

  @override
  $RecordingSessionsTable createAlias(String alias) {
    return $RecordingSessionsTable(attachedDatabase, alias);
  }
}

class RecordingSession extends DataClass
    implements Insertable<RecordingSession> {
  final String id;
  final String projectId;
  final String genreId;
  final String? subcategoryId;
  final String? registerId;
  final String? storytellerId;
  final String? userId;
  final DateTime startedAt;
  final DateTime? lastCheckpointAt;
  final String status;
  final double totalDurationSeconds;
  final String segmentPathsJson;
  final bool isPaused;
  final int lastSegmentIndex;

  /// Where the finalized audio landed, and how long it is (ENG-420). Written
  /// as soon as the file exists, before the session is marked completed, so
  /// the row itself points at the artifact instead of leaving it to be found
  /// later by matching filenames.
  ///
  /// Null means "never anchored" — every session that predates v14, plus any
  /// that never finalized. It is a pointer, not a guarantee: a set value can
  /// name a file that is already gone (discarding from the save form deletes
  /// the audio and leaves the row untouched), and it survives a later status
  /// change (the orphan sweep flips `completed` back to `crashed` without
  /// clearing it), so a reader must stat the file rather than trust the row.
  final String? finalizedAudioPath;
  final double? finalizedDurationSeconds;
  const RecordingSession({
    required this.id,
    required this.projectId,
    required this.genreId,
    this.subcategoryId,
    this.registerId,
    this.storytellerId,
    this.userId,
    required this.startedAt,
    this.lastCheckpointAt,
    required this.status,
    required this.totalDurationSeconds,
    required this.segmentPathsJson,
    required this.isPaused,
    required this.lastSegmentIndex,
    this.finalizedAudioPath,
    this.finalizedDurationSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['genre_id'] = Variable<String>(genreId);
    if (!nullToAbsent || subcategoryId != null) {
      map['subcategory_id'] = Variable<String>(subcategoryId);
    }
    if (!nullToAbsent || registerId != null) {
      map['register_id'] = Variable<String>(registerId);
    }
    if (!nullToAbsent || storytellerId != null) {
      map['storyteller_id'] = Variable<String>(storytellerId);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || lastCheckpointAt != null) {
      map['last_checkpoint_at'] = Variable<DateTime>(lastCheckpointAt);
    }
    map['status'] = Variable<String>(status);
    map['total_duration_seconds'] = Variable<double>(totalDurationSeconds);
    map['segment_paths_json'] = Variable<String>(segmentPathsJson);
    map['is_paused'] = Variable<bool>(isPaused);
    map['last_segment_index'] = Variable<int>(lastSegmentIndex);
    if (!nullToAbsent || finalizedAudioPath != null) {
      map['finalized_audio_path'] = Variable<String>(finalizedAudioPath);
    }
    if (!nullToAbsent || finalizedDurationSeconds != null) {
      map['finalized_duration_seconds'] = Variable<double>(
        finalizedDurationSeconds,
      );
    }
    return map;
  }

  RecordingSessionsCompanion toCompanion(bool nullToAbsent) {
    return RecordingSessionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      genreId: Value(genreId),
      subcategoryId: subcategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryId),
      registerId: registerId == null && nullToAbsent
          ? const Value.absent()
          : Value(registerId),
      storytellerId: storytellerId == null && nullToAbsent
          ? const Value.absent()
          : Value(storytellerId),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      startedAt: Value(startedAt),
      lastCheckpointAt: lastCheckpointAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckpointAt),
      status: Value(status),
      totalDurationSeconds: Value(totalDurationSeconds),
      segmentPathsJson: Value(segmentPathsJson),
      isPaused: Value(isPaused),
      lastSegmentIndex: Value(lastSegmentIndex),
      finalizedAudioPath: finalizedAudioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(finalizedAudioPath),
      finalizedDurationSeconds: finalizedDurationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(finalizedDurationSeconds),
    );
  }

  factory RecordingSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordingSession(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      genreId: serializer.fromJson<String>(json['genreId']),
      subcategoryId: serializer.fromJson<String?>(json['subcategoryId']),
      registerId: serializer.fromJson<String?>(json['registerId']),
      storytellerId: serializer.fromJson<String?>(json['storytellerId']),
      userId: serializer.fromJson<String?>(json['userId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      lastCheckpointAt: serializer.fromJson<DateTime?>(
        json['lastCheckpointAt'],
      ),
      status: serializer.fromJson<String>(json['status']),
      totalDurationSeconds: serializer.fromJson<double>(
        json['totalDurationSeconds'],
      ),
      segmentPathsJson: serializer.fromJson<String>(json['segmentPathsJson']),
      isPaused: serializer.fromJson<bool>(json['isPaused']),
      lastSegmentIndex: serializer.fromJson<int>(json['lastSegmentIndex']),
      finalizedAudioPath: serializer.fromJson<String?>(
        json['finalizedAudioPath'],
      ),
      finalizedDurationSeconds: serializer.fromJson<double?>(
        json['finalizedDurationSeconds'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'genreId': serializer.toJson<String>(genreId),
      'subcategoryId': serializer.toJson<String?>(subcategoryId),
      'registerId': serializer.toJson<String?>(registerId),
      'storytellerId': serializer.toJson<String?>(storytellerId),
      'userId': serializer.toJson<String?>(userId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'lastCheckpointAt': serializer.toJson<DateTime?>(lastCheckpointAt),
      'status': serializer.toJson<String>(status),
      'totalDurationSeconds': serializer.toJson<double>(totalDurationSeconds),
      'segmentPathsJson': serializer.toJson<String>(segmentPathsJson),
      'isPaused': serializer.toJson<bool>(isPaused),
      'lastSegmentIndex': serializer.toJson<int>(lastSegmentIndex),
      'finalizedAudioPath': serializer.toJson<String?>(finalizedAudioPath),
      'finalizedDurationSeconds': serializer.toJson<double?>(
        finalizedDurationSeconds,
      ),
    };
  }

  RecordingSession copyWith({
    String? id,
    String? projectId,
    String? genreId,
    Value<String?> subcategoryId = const Value.absent(),
    Value<String?> registerId = const Value.absent(),
    Value<String?> storytellerId = const Value.absent(),
    Value<String?> userId = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> lastCheckpointAt = const Value.absent(),
    String? status,
    double? totalDurationSeconds,
    String? segmentPathsJson,
    bool? isPaused,
    int? lastSegmentIndex,
    Value<String?> finalizedAudioPath = const Value.absent(),
    Value<double?> finalizedDurationSeconds = const Value.absent(),
  }) => RecordingSession(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    genreId: genreId ?? this.genreId,
    subcategoryId: subcategoryId.present
        ? subcategoryId.value
        : this.subcategoryId,
    registerId: registerId.present ? registerId.value : this.registerId,
    storytellerId: storytellerId.present
        ? storytellerId.value
        : this.storytellerId,
    userId: userId.present ? userId.value : this.userId,
    startedAt: startedAt ?? this.startedAt,
    lastCheckpointAt: lastCheckpointAt.present
        ? lastCheckpointAt.value
        : this.lastCheckpointAt,
    status: status ?? this.status,
    totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
    segmentPathsJson: segmentPathsJson ?? this.segmentPathsJson,
    isPaused: isPaused ?? this.isPaused,
    lastSegmentIndex: lastSegmentIndex ?? this.lastSegmentIndex,
    finalizedAudioPath: finalizedAudioPath.present
        ? finalizedAudioPath.value
        : this.finalizedAudioPath,
    finalizedDurationSeconds: finalizedDurationSeconds.present
        ? finalizedDurationSeconds.value
        : this.finalizedDurationSeconds,
  );
  RecordingSession copyWithCompanion(RecordingSessionsCompanion data) {
    return RecordingSession(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      genreId: data.genreId.present ? data.genreId.value : this.genreId,
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      registerId: data.registerId.present
          ? data.registerId.value
          : this.registerId,
      storytellerId: data.storytellerId.present
          ? data.storytellerId.value
          : this.storytellerId,
      userId: data.userId.present ? data.userId.value : this.userId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      lastCheckpointAt: data.lastCheckpointAt.present
          ? data.lastCheckpointAt.value
          : this.lastCheckpointAt,
      status: data.status.present ? data.status.value : this.status,
      totalDurationSeconds: data.totalDurationSeconds.present
          ? data.totalDurationSeconds.value
          : this.totalDurationSeconds,
      segmentPathsJson: data.segmentPathsJson.present
          ? data.segmentPathsJson.value
          : this.segmentPathsJson,
      isPaused: data.isPaused.present ? data.isPaused.value : this.isPaused,
      lastSegmentIndex: data.lastSegmentIndex.present
          ? data.lastSegmentIndex.value
          : this.lastSegmentIndex,
      finalizedAudioPath: data.finalizedAudioPath.present
          ? data.finalizedAudioPath.value
          : this.finalizedAudioPath,
      finalizedDurationSeconds: data.finalizedDurationSeconds.present
          ? data.finalizedDurationSeconds.value
          : this.finalizedDurationSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordingSession(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('genreId: $genreId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('registerId: $registerId, ')
          ..write('storytellerId: $storytellerId, ')
          ..write('userId: $userId, ')
          ..write('startedAt: $startedAt, ')
          ..write('lastCheckpointAt: $lastCheckpointAt, ')
          ..write('status: $status, ')
          ..write('totalDurationSeconds: $totalDurationSeconds, ')
          ..write('segmentPathsJson: $segmentPathsJson, ')
          ..write('isPaused: $isPaused, ')
          ..write('lastSegmentIndex: $lastSegmentIndex, ')
          ..write('finalizedAudioPath: $finalizedAudioPath, ')
          ..write('finalizedDurationSeconds: $finalizedDurationSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    genreId,
    subcategoryId,
    registerId,
    storytellerId,
    userId,
    startedAt,
    lastCheckpointAt,
    status,
    totalDurationSeconds,
    segmentPathsJson,
    isPaused,
    lastSegmentIndex,
    finalizedAudioPath,
    finalizedDurationSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordingSession &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.genreId == this.genreId &&
          other.subcategoryId == this.subcategoryId &&
          other.registerId == this.registerId &&
          other.storytellerId == this.storytellerId &&
          other.userId == this.userId &&
          other.startedAt == this.startedAt &&
          other.lastCheckpointAt == this.lastCheckpointAt &&
          other.status == this.status &&
          other.totalDurationSeconds == this.totalDurationSeconds &&
          other.segmentPathsJson == this.segmentPathsJson &&
          other.isPaused == this.isPaused &&
          other.lastSegmentIndex == this.lastSegmentIndex &&
          other.finalizedAudioPath == this.finalizedAudioPath &&
          other.finalizedDurationSeconds == this.finalizedDurationSeconds);
}

class RecordingSessionsCompanion extends UpdateCompanion<RecordingSession> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> genreId;
  final Value<String?> subcategoryId;
  final Value<String?> registerId;
  final Value<String?> storytellerId;
  final Value<String?> userId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> lastCheckpointAt;
  final Value<String> status;
  final Value<double> totalDurationSeconds;
  final Value<String> segmentPathsJson;
  final Value<bool> isPaused;
  final Value<int> lastSegmentIndex;
  final Value<String?> finalizedAudioPath;
  final Value<double?> finalizedDurationSeconds;
  final Value<int> rowid;
  const RecordingSessionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.genreId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.registerId = const Value.absent(),
    this.storytellerId = const Value.absent(),
    this.userId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.lastCheckpointAt = const Value.absent(),
    this.status = const Value.absent(),
    this.totalDurationSeconds = const Value.absent(),
    this.segmentPathsJson = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.lastSegmentIndex = const Value.absent(),
    this.finalizedAudioPath = const Value.absent(),
    this.finalizedDurationSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordingSessionsCompanion.insert({
    required String id,
    required String projectId,
    required String genreId,
    this.subcategoryId = const Value.absent(),
    this.registerId = const Value.absent(),
    this.storytellerId = const Value.absent(),
    this.userId = const Value.absent(),
    required DateTime startedAt,
    this.lastCheckpointAt = const Value.absent(),
    this.status = const Value.absent(),
    this.totalDurationSeconds = const Value.absent(),
    this.segmentPathsJson = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.lastSegmentIndex = const Value.absent(),
    this.finalizedAudioPath = const Value.absent(),
    this.finalizedDurationSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       genreId = Value(genreId),
       startedAt = Value(startedAt);
  static Insertable<RecordingSession> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? genreId,
    Expression<String>? subcategoryId,
    Expression<String>? registerId,
    Expression<String>? storytellerId,
    Expression<String>? userId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? lastCheckpointAt,
    Expression<String>? status,
    Expression<double>? totalDurationSeconds,
    Expression<String>? segmentPathsJson,
    Expression<bool>? isPaused,
    Expression<int>? lastSegmentIndex,
    Expression<String>? finalizedAudioPath,
    Expression<double>? finalizedDurationSeconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (genreId != null) 'genre_id': genreId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (registerId != null) 'register_id': registerId,
      if (storytellerId != null) 'storyteller_id': storytellerId,
      if (userId != null) 'user_id': userId,
      if (startedAt != null) 'started_at': startedAt,
      if (lastCheckpointAt != null) 'last_checkpoint_at': lastCheckpointAt,
      if (status != null) 'status': status,
      if (totalDurationSeconds != null)
        'total_duration_seconds': totalDurationSeconds,
      if (segmentPathsJson != null) 'segment_paths_json': segmentPathsJson,
      if (isPaused != null) 'is_paused': isPaused,
      if (lastSegmentIndex != null) 'last_segment_index': lastSegmentIndex,
      if (finalizedAudioPath != null)
        'finalized_audio_path': finalizedAudioPath,
      if (finalizedDurationSeconds != null)
        'finalized_duration_seconds': finalizedDurationSeconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordingSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? genreId,
    Value<String?>? subcategoryId,
    Value<String?>? registerId,
    Value<String?>? storytellerId,
    Value<String?>? userId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? lastCheckpointAt,
    Value<String>? status,
    Value<double>? totalDurationSeconds,
    Value<String>? segmentPathsJson,
    Value<bool>? isPaused,
    Value<int>? lastSegmentIndex,
    Value<String?>? finalizedAudioPath,
    Value<double?>? finalizedDurationSeconds,
    Value<int>? rowid,
  }) {
    return RecordingSessionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      genreId: genreId ?? this.genreId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      registerId: registerId ?? this.registerId,
      storytellerId: storytellerId ?? this.storytellerId,
      userId: userId ?? this.userId,
      startedAt: startedAt ?? this.startedAt,
      lastCheckpointAt: lastCheckpointAt ?? this.lastCheckpointAt,
      status: status ?? this.status,
      totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
      segmentPathsJson: segmentPathsJson ?? this.segmentPathsJson,
      isPaused: isPaused ?? this.isPaused,
      lastSegmentIndex: lastSegmentIndex ?? this.lastSegmentIndex,
      finalizedAudioPath: finalizedAudioPath ?? this.finalizedAudioPath,
      finalizedDurationSeconds:
          finalizedDurationSeconds ?? this.finalizedDurationSeconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (genreId.present) {
      map['genre_id'] = Variable<String>(genreId.value);
    }
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (registerId.present) {
      map['register_id'] = Variable<String>(registerId.value);
    }
    if (storytellerId.present) {
      map['storyteller_id'] = Variable<String>(storytellerId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (lastCheckpointAt.present) {
      map['last_checkpoint_at'] = Variable<DateTime>(lastCheckpointAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (totalDurationSeconds.present) {
      map['total_duration_seconds'] = Variable<double>(
        totalDurationSeconds.value,
      );
    }
    if (segmentPathsJson.present) {
      map['segment_paths_json'] = Variable<String>(segmentPathsJson.value);
    }
    if (isPaused.present) {
      map['is_paused'] = Variable<bool>(isPaused.value);
    }
    if (lastSegmentIndex.present) {
      map['last_segment_index'] = Variable<int>(lastSegmentIndex.value);
    }
    if (finalizedAudioPath.present) {
      map['finalized_audio_path'] = Variable<String>(finalizedAudioPath.value);
    }
    if (finalizedDurationSeconds.present) {
      map['finalized_duration_seconds'] = Variable<double>(
        finalizedDurationSeconds.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('genreId: $genreId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('registerId: $registerId, ')
          ..write('storytellerId: $storytellerId, ')
          ..write('userId: $userId, ')
          ..write('startedAt: $startedAt, ')
          ..write('lastCheckpointAt: $lastCheckpointAt, ')
          ..write('status: $status, ')
          ..write('totalDurationSeconds: $totalDurationSeconds, ')
          ..write('segmentPathsJson: $segmentPathsJson, ')
          ..write('isPaused: $isPaused, ')
          ..write('lastSegmentIndex: $lastSegmentIndex, ')
          ..write('finalizedAudioPath: $finalizedAudioPath, ')
          ..write('finalizedDurationSeconds: $finalizedDurationSeconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OwedRemovalsTable extends OwedRemovals
    with TableInfo<$OwedRemovalsTable, OwedRemoval> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwedRemovalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [serverId, userId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owed_removals';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwedRemoval> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {serverId, userId};
  @override
  OwedRemoval map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwedRemoval(
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
    );
  }

  @override
  $OwedRemovalsTable createAlias(String alias) {
    return $OwedRemovalsTable(attachedDatabase, alias);
  }
}

class OwedRemoval extends DataClass implements Insertable<OwedRemoval> {
  final String serverId;
  final String userId;
  const OwedRemoval({required this.serverId, required this.userId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_id'] = Variable<String>(serverId);
    map['user_id'] = Variable<String>(userId);
    return map;
  }

  OwedRemovalsCompanion toCompanion(bool nullToAbsent) {
    return OwedRemovalsCompanion(
      serverId: Value(serverId),
      userId: Value(userId),
    );
  }

  factory OwedRemoval.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwedRemoval(
      serverId: serializer.fromJson<String>(json['serverId']),
      userId: serializer.fromJson<String>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverId': serializer.toJson<String>(serverId),
      'userId': serializer.toJson<String>(userId),
    };
  }

  OwedRemoval copyWith({String? serverId, String? userId}) => OwedRemoval(
    serverId: serverId ?? this.serverId,
    userId: userId ?? this.userId,
  );
  OwedRemoval copyWithCompanion(OwedRemovalsCompanion data) {
    return OwedRemoval(
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwedRemoval(')
          ..write('serverId: $serverId, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(serverId, userId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwedRemoval &&
          other.serverId == this.serverId &&
          other.userId == this.userId);
}

class OwedRemovalsCompanion extends UpdateCompanion<OwedRemoval> {
  final Value<String> serverId;
  final Value<String> userId;
  final Value<int> rowid;
  const OwedRemovalsCompanion({
    this.serverId = const Value.absent(),
    this.userId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwedRemovalsCompanion.insert({
    required String serverId,
    required String userId,
    this.rowid = const Value.absent(),
  }) : serverId = Value(serverId),
       userId = Value(userId);
  static Insertable<OwedRemoval> custom({
    Expression<String>? serverId,
    Expression<String>? userId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (serverId != null) 'server_id': serverId,
      if (userId != null) 'user_id': userId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwedRemovalsCompanion copyWith({
    Value<String>? serverId,
    Value<String>? userId,
    Value<int>? rowid,
  }) {
    return OwedRemovalsCompanion(
      serverId: serverId ?? this.serverId,
      userId: userId ?? this.userId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwedRemovalsCompanion(')
          ..write('serverId: $serverId, ')
          ..write('userId: $userId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalRecordingsTable localRecordings = $LocalRecordingsTable(
    this,
  );
  late final $LocalGenresTable localGenres = $LocalGenresTable(this);
  late final $LocalSubcategoriesTable localSubcategories =
      $LocalSubcategoriesTable(this);
  late final $LocalStorytellersTable localStorytellers =
      $LocalStorytellersTable(this);
  late final $RecordingSessionsTable recordingSessions =
      $RecordingSessionsTable(this);
  late final $OwedRemovalsTable owedRemovals = $OwedRemovalsTable(this);
  late final Index idxRecordingsProjectRecorded = Index(
    'idx_recordings_project_recorded',
    'CREATE INDEX idx_recordings_project_recorded ON local_recordings (project_id, recorded_at)',
  );
  late final Index idxRecordingsStatusRecorded = Index(
    'idx_recordings_status_recorded',
    'CREATE INDEX idx_recordings_status_recorded ON local_recordings (upload_status, recorded_at)',
  );
  late final Index idxRecordingsServerId = Index(
    'idx_recordings_server_id',
    'CREATE INDEX idx_recordings_server_id ON local_recordings (server_id)',
  );
  late final Index idxRecordingsStorytellerId = Index(
    'idx_recordings_storyteller_id',
    'CREATE INDEX idx_recordings_storyteller_id ON local_recordings (storyteller_id)',
  );
  late final Index idxStorytellersProjectId = Index(
    'idx_storytellers_project_id',
    'CREATE INDEX idx_storytellers_project_id ON local_storytellers (project_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localRecordings,
    localGenres,
    localSubcategories,
    localStorytellers,
    recordingSessions,
    owedRemovals,
    idxRecordingsProjectRecorded,
    idxRecordingsStatusRecorded,
    idxRecordingsServerId,
    idxRecordingsStorytellerId,
    idxStorytellersProjectId,
  ];
}

typedef $$LocalRecordingsTableCreateCompanionBuilder =
    LocalRecordingsCompanion Function({
      required String id,
      required String projectId,
      required String genreId,
      Value<String?> subcategoryId,
      Value<String?> title,
      Value<String?> description,
      Value<double> durationSeconds,
      Value<int> fileSizeBytes,
      Value<String> format,
      required String localFilePath,
      Value<String> uploadStatus,
      Value<String?> serverId,
      Value<String?> gcsUrl,
      Value<String?> registerId,
      Value<String?> secondaryGenreId,
      Value<String?> secondarySubcategoryId,
      Value<String?> secondaryRegisterId,
      Value<String?> storytellerId,
      Value<String?> userId,
      Value<String> cleaningStatus,
      required DateTime recordedAt,
      Value<DateTime> createdAt,
      Value<int> retryCount,
      Value<DateTime?> lastRetryAt,
      Value<String?> resumableSessionUri,
      Value<int> uploadedBytes,
      Value<String?> md5Hash,
      Value<String?> splitFromId,
      Value<int?> splitIndex,
      Value<int?> splitSegmentCount,
      Value<String> reviewFlagsJson,
      Value<String> metadataSyncStatus,
      Value<String> pendingMetadataJson,
      Value<int> metadataRetryCount,
      Value<DateTime?> metadataLastRetryAt,
      Value<String?> metadataEditedByUserId,
      Value<String?> automaticTitle,
      Value<DateTime?> uploadedAt,
      Value<String?> uploadStopCause,
      Value<int> rowid,
    });
typedef $$LocalRecordingsTableUpdateCompanionBuilder =
    LocalRecordingsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> genreId,
      Value<String?> subcategoryId,
      Value<String?> title,
      Value<String?> description,
      Value<double> durationSeconds,
      Value<int> fileSizeBytes,
      Value<String> format,
      Value<String> localFilePath,
      Value<String> uploadStatus,
      Value<String?> serverId,
      Value<String?> gcsUrl,
      Value<String?> registerId,
      Value<String?> secondaryGenreId,
      Value<String?> secondarySubcategoryId,
      Value<String?> secondaryRegisterId,
      Value<String?> storytellerId,
      Value<String?> userId,
      Value<String> cleaningStatus,
      Value<DateTime> recordedAt,
      Value<DateTime> createdAt,
      Value<int> retryCount,
      Value<DateTime?> lastRetryAt,
      Value<String?> resumableSessionUri,
      Value<int> uploadedBytes,
      Value<String?> md5Hash,
      Value<String?> splitFromId,
      Value<int?> splitIndex,
      Value<int?> splitSegmentCount,
      Value<String> reviewFlagsJson,
      Value<String> metadataSyncStatus,
      Value<String> pendingMetadataJson,
      Value<int> metadataRetryCount,
      Value<DateTime?> metadataLastRetryAt,
      Value<String?> metadataEditedByUserId,
      Value<String?> automaticTitle,
      Value<DateTime?> uploadedAt,
      Value<String?> uploadStopCause,
      Value<int> rowid,
    });

class $$LocalRecordingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRecordingsTable> {
  $$LocalRecordingsTableFilterComposer({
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

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gcsUrl => $composableBuilder(
    column: $table.gcsUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryGenreId => $composableBuilder(
    column: $table.secondaryGenreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondarySubcategoryId => $composableBuilder(
    column: $table.secondarySubcategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryRegisterId => $composableBuilder(
    column: $table.secondaryRegisterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storytellerId => $composableBuilder(
    column: $table.storytellerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cleaningStatus => $composableBuilder(
    column: $table.cleaningStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastRetryAt => $composableBuilder(
    column: $table.lastRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumableSessionUri => $composableBuilder(
    column: $table.resumableSessionUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uploadedBytes => $composableBuilder(
    column: $table.uploadedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get md5Hash => $composableBuilder(
    column: $table.md5Hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get splitFromId => $composableBuilder(
    column: $table.splitFromId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get splitIndex => $composableBuilder(
    column: $table.splitIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get splitSegmentCount => $composableBuilder(
    column: $table.splitSegmentCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewFlagsJson => $composableBuilder(
    column: $table.reviewFlagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataSyncStatus => $composableBuilder(
    column: $table.metadataSyncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendingMetadataJson => $composableBuilder(
    column: $table.pendingMetadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metadataRetryCount => $composableBuilder(
    column: $table.metadataRetryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get metadataLastRetryAt => $composableBuilder(
    column: $table.metadataLastRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataEditedByUserId => $composableBuilder(
    column: $table.metadataEditedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get automaticTitle => $composableBuilder(
    column: $table.automaticTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadStopCause => $composableBuilder(
    column: $table.uploadStopCause,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalRecordingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRecordingsTable> {
  $$LocalRecordingsTableOrderingComposer({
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

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gcsUrl => $composableBuilder(
    column: $table.gcsUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryGenreId => $composableBuilder(
    column: $table.secondaryGenreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondarySubcategoryId => $composableBuilder(
    column: $table.secondarySubcategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryRegisterId => $composableBuilder(
    column: $table.secondaryRegisterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storytellerId => $composableBuilder(
    column: $table.storytellerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cleaningStatus => $composableBuilder(
    column: $table.cleaningStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastRetryAt => $composableBuilder(
    column: $table.lastRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumableSessionUri => $composableBuilder(
    column: $table.resumableSessionUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uploadedBytes => $composableBuilder(
    column: $table.uploadedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get md5Hash => $composableBuilder(
    column: $table.md5Hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get splitFromId => $composableBuilder(
    column: $table.splitFromId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get splitIndex => $composableBuilder(
    column: $table.splitIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get splitSegmentCount => $composableBuilder(
    column: $table.splitSegmentCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewFlagsJson => $composableBuilder(
    column: $table.reviewFlagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataSyncStatus => $composableBuilder(
    column: $table.metadataSyncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendingMetadataJson => $composableBuilder(
    column: $table.pendingMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metadataRetryCount => $composableBuilder(
    column: $table.metadataRetryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get metadataLastRetryAt => $composableBuilder(
    column: $table.metadataLastRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataEditedByUserId => $composableBuilder(
    column: $table.metadataEditedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get automaticTitle => $composableBuilder(
    column: $table.automaticTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadStopCause => $composableBuilder(
    column: $table.uploadStopCause,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalRecordingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRecordingsTable> {
  $$LocalRecordingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get genreId =>
      $composableBuilder(column: $table.genreId, builder: (column) => column);

  GeneratedColumn<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get gcsUrl =>
      $composableBuilder(column: $table.gcsUrl, builder: (column) => column);

  GeneratedColumn<String> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryGenreId => $composableBuilder(
    column: $table.secondaryGenreId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondarySubcategoryId => $composableBuilder(
    column: $table.secondarySubcategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryRegisterId => $composableBuilder(
    column: $table.secondaryRegisterId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storytellerId => $composableBuilder(
    column: $table.storytellerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get cleaningStatus => $composableBuilder(
    column: $table.cleaningStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastRetryAt => $composableBuilder(
    column: $table.lastRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resumableSessionUri => $composableBuilder(
    column: $table.resumableSessionUri,
    builder: (column) => column,
  );

  GeneratedColumn<int> get uploadedBytes => $composableBuilder(
    column: $table.uploadedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get md5Hash =>
      $composableBuilder(column: $table.md5Hash, builder: (column) => column);

  GeneratedColumn<String> get splitFromId => $composableBuilder(
    column: $table.splitFromId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get splitIndex => $composableBuilder(
    column: $table.splitIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get splitSegmentCount => $composableBuilder(
    column: $table.splitSegmentCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewFlagsJson => $composableBuilder(
    column: $table.reviewFlagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataSyncStatus => $composableBuilder(
    column: $table.metadataSyncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pendingMetadataJson => $composableBuilder(
    column: $table.pendingMetadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metadataRetryCount => $composableBuilder(
    column: $table.metadataRetryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get metadataLastRetryAt => $composableBuilder(
    column: $table.metadataLastRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataEditedByUserId => $composableBuilder(
    column: $table.metadataEditedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get automaticTitle => $composableBuilder(
    column: $table.automaticTitle,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadStopCause => $composableBuilder(
    column: $table.uploadStopCause,
    builder: (column) => column,
  );
}

class $$LocalRecordingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalRecordingsTable,
          LocalRecording,
          $$LocalRecordingsTableFilterComposer,
          $$LocalRecordingsTableOrderingComposer,
          $$LocalRecordingsTableAnnotationComposer,
          $$LocalRecordingsTableCreateCompanionBuilder,
          $$LocalRecordingsTableUpdateCompanionBuilder,
          (
            LocalRecording,
            BaseReferences<
              _$AppDatabase,
              $LocalRecordingsTable,
              LocalRecording
            >,
          ),
          LocalRecording,
          PrefetchHooks Function()
        > {
  $$LocalRecordingsTableTableManager(
    _$AppDatabase db,
    $LocalRecordingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRecordingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRecordingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRecordingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> genreId = const Value.absent(),
                Value<String?> subcategoryId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<double> durationSeconds = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> localFilePath = const Value.absent(),
                Value<String> uploadStatus = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String?> gcsUrl = const Value.absent(),
                Value<String?> registerId = const Value.absent(),
                Value<String?> secondaryGenreId = const Value.absent(),
                Value<String?> secondarySubcategoryId = const Value.absent(),
                Value<String?> secondaryRegisterId = const Value.absent(),
                Value<String?> storytellerId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> cleaningStatus = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> lastRetryAt = const Value.absent(),
                Value<String?> resumableSessionUri = const Value.absent(),
                Value<int> uploadedBytes = const Value.absent(),
                Value<String?> md5Hash = const Value.absent(),
                Value<String?> splitFromId = const Value.absent(),
                Value<int?> splitIndex = const Value.absent(),
                Value<int?> splitSegmentCount = const Value.absent(),
                Value<String> reviewFlagsJson = const Value.absent(),
                Value<String> metadataSyncStatus = const Value.absent(),
                Value<String> pendingMetadataJson = const Value.absent(),
                Value<int> metadataRetryCount = const Value.absent(),
                Value<DateTime?> metadataLastRetryAt = const Value.absent(),
                Value<String?> metadataEditedByUserId = const Value.absent(),
                Value<String?> automaticTitle = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<String?> uploadStopCause = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecordingsCompanion(
                id: id,
                projectId: projectId,
                genreId: genreId,
                subcategoryId: subcategoryId,
                title: title,
                description: description,
                durationSeconds: durationSeconds,
                fileSizeBytes: fileSizeBytes,
                format: format,
                localFilePath: localFilePath,
                uploadStatus: uploadStatus,
                serverId: serverId,
                gcsUrl: gcsUrl,
                registerId: registerId,
                secondaryGenreId: secondaryGenreId,
                secondarySubcategoryId: secondarySubcategoryId,
                secondaryRegisterId: secondaryRegisterId,
                storytellerId: storytellerId,
                userId: userId,
                cleaningStatus: cleaningStatus,
                recordedAt: recordedAt,
                createdAt: createdAt,
                retryCount: retryCount,
                lastRetryAt: lastRetryAt,
                resumableSessionUri: resumableSessionUri,
                uploadedBytes: uploadedBytes,
                md5Hash: md5Hash,
                splitFromId: splitFromId,
                splitIndex: splitIndex,
                splitSegmentCount: splitSegmentCount,
                reviewFlagsJson: reviewFlagsJson,
                metadataSyncStatus: metadataSyncStatus,
                pendingMetadataJson: pendingMetadataJson,
                metadataRetryCount: metadataRetryCount,
                metadataLastRetryAt: metadataLastRetryAt,
                metadataEditedByUserId: metadataEditedByUserId,
                automaticTitle: automaticTitle,
                uploadedAt: uploadedAt,
                uploadStopCause: uploadStopCause,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String genreId,
                Value<String?> subcategoryId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<double> durationSeconds = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> format = const Value.absent(),
                required String localFilePath,
                Value<String> uploadStatus = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String?> gcsUrl = const Value.absent(),
                Value<String?> registerId = const Value.absent(),
                Value<String?> secondaryGenreId = const Value.absent(),
                Value<String?> secondarySubcategoryId = const Value.absent(),
                Value<String?> secondaryRegisterId = const Value.absent(),
                Value<String?> storytellerId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> cleaningStatus = const Value.absent(),
                required DateTime recordedAt,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> lastRetryAt = const Value.absent(),
                Value<String?> resumableSessionUri = const Value.absent(),
                Value<int> uploadedBytes = const Value.absent(),
                Value<String?> md5Hash = const Value.absent(),
                Value<String?> splitFromId = const Value.absent(),
                Value<int?> splitIndex = const Value.absent(),
                Value<int?> splitSegmentCount = const Value.absent(),
                Value<String> reviewFlagsJson = const Value.absent(),
                Value<String> metadataSyncStatus = const Value.absent(),
                Value<String> pendingMetadataJson = const Value.absent(),
                Value<int> metadataRetryCount = const Value.absent(),
                Value<DateTime?> metadataLastRetryAt = const Value.absent(),
                Value<String?> metadataEditedByUserId = const Value.absent(),
                Value<String?> automaticTitle = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<String?> uploadStopCause = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecordingsCompanion.insert(
                id: id,
                projectId: projectId,
                genreId: genreId,
                subcategoryId: subcategoryId,
                title: title,
                description: description,
                durationSeconds: durationSeconds,
                fileSizeBytes: fileSizeBytes,
                format: format,
                localFilePath: localFilePath,
                uploadStatus: uploadStatus,
                serverId: serverId,
                gcsUrl: gcsUrl,
                registerId: registerId,
                secondaryGenreId: secondaryGenreId,
                secondarySubcategoryId: secondarySubcategoryId,
                secondaryRegisterId: secondaryRegisterId,
                storytellerId: storytellerId,
                userId: userId,
                cleaningStatus: cleaningStatus,
                recordedAt: recordedAt,
                createdAt: createdAt,
                retryCount: retryCount,
                lastRetryAt: lastRetryAt,
                resumableSessionUri: resumableSessionUri,
                uploadedBytes: uploadedBytes,
                md5Hash: md5Hash,
                splitFromId: splitFromId,
                splitIndex: splitIndex,
                splitSegmentCount: splitSegmentCount,
                reviewFlagsJson: reviewFlagsJson,
                metadataSyncStatus: metadataSyncStatus,
                pendingMetadataJson: pendingMetadataJson,
                metadataRetryCount: metadataRetryCount,
                metadataLastRetryAt: metadataLastRetryAt,
                metadataEditedByUserId: metadataEditedByUserId,
                automaticTitle: automaticTitle,
                uploadedAt: uploadedAt,
                uploadStopCause: uploadStopCause,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalRecordingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalRecordingsTable,
      LocalRecording,
      $$LocalRecordingsTableFilterComposer,
      $$LocalRecordingsTableOrderingComposer,
      $$LocalRecordingsTableAnnotationComposer,
      $$LocalRecordingsTableCreateCompanionBuilder,
      $$LocalRecordingsTableUpdateCompanionBuilder,
      (
        LocalRecording,
        BaseReferences<_$AppDatabase, $LocalRecordingsTable, LocalRecording>,
      ),
      LocalRecording,
      PrefetchHooks Function()
    >;
typedef $$LocalGenresTableCreateCompanionBuilder =
    LocalGenresCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      Value<String?> icon,
      Value<String?> color,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$LocalGenresTableUpdateCompanionBuilder =
    LocalGenresCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String?> icon,
      Value<String?> color,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$LocalGenresTableFilterComposer
    extends Composer<_$AppDatabase, $LocalGenresTable> {
  $$LocalGenresTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGenresTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalGenresTable> {
  $$LocalGenresTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGenresTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalGenresTable> {
  $$LocalGenresTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$LocalGenresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalGenresTable,
          LocalGenre,
          $$LocalGenresTableFilterComposer,
          $$LocalGenresTableOrderingComposer,
          $$LocalGenresTableAnnotationComposer,
          $$LocalGenresTableCreateCompanionBuilder,
          $$LocalGenresTableUpdateCompanionBuilder,
          (
            LocalGenre,
            BaseReferences<_$AppDatabase, $LocalGenresTable, LocalGenre>,
          ),
          LocalGenre,
          PrefetchHooks Function()
        > {
  $$LocalGenresTableTableManager(_$AppDatabase db, $LocalGenresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGenresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalGenresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalGenresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGenresCompanion(
                id: id,
                name: name,
                description: description,
                icon: icon,
                color: color,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGenresCompanion.insert(
                id: id,
                name: name,
                description: description,
                icon: icon,
                color: color,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGenresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalGenresTable,
      LocalGenre,
      $$LocalGenresTableFilterComposer,
      $$LocalGenresTableOrderingComposer,
      $$LocalGenresTableAnnotationComposer,
      $$LocalGenresTableCreateCompanionBuilder,
      $$LocalGenresTableUpdateCompanionBuilder,
      (
        LocalGenre,
        BaseReferences<_$AppDatabase, $LocalGenresTable, LocalGenre>,
      ),
      LocalGenre,
      PrefetchHooks Function()
    >;
typedef $$LocalSubcategoriesTableCreateCompanionBuilder =
    LocalSubcategoriesCompanion Function({
      required String id,
      required String genreId,
      required String name,
      Value<String?> description,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$LocalSubcategoriesTableUpdateCompanionBuilder =
    LocalSubcategoriesCompanion Function({
      Value<String> id,
      Value<String> genreId,
      Value<String> name,
      Value<String?> description,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$LocalSubcategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSubcategoriesTable> {
  $$LocalSubcategoriesTableFilterComposer({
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

  ColumnFilters<String> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSubcategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSubcategoriesTable> {
  $$LocalSubcategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSubcategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSubcategoriesTable> {
  $$LocalSubcategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get genreId =>
      $composableBuilder(column: $table.genreId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$LocalSubcategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSubcategoriesTable,
          LocalSubcategory,
          $$LocalSubcategoriesTableFilterComposer,
          $$LocalSubcategoriesTableOrderingComposer,
          $$LocalSubcategoriesTableAnnotationComposer,
          $$LocalSubcategoriesTableCreateCompanionBuilder,
          $$LocalSubcategoriesTableUpdateCompanionBuilder,
          (
            LocalSubcategory,
            BaseReferences<
              _$AppDatabase,
              $LocalSubcategoriesTable,
              LocalSubcategory
            >,
          ),
          LocalSubcategory,
          PrefetchHooks Function()
        > {
  $$LocalSubcategoriesTableTableManager(
    _$AppDatabase db,
    $LocalSubcategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSubcategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSubcategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSubcategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> genreId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSubcategoriesCompanion(
                id: id,
                genreId: genreId,
                name: name,
                description: description,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String genreId,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSubcategoriesCompanion.insert(
                id: id,
                genreId: genreId,
                name: name,
                description: description,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSubcategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSubcategoriesTable,
      LocalSubcategory,
      $$LocalSubcategoriesTableFilterComposer,
      $$LocalSubcategoriesTableOrderingComposer,
      $$LocalSubcategoriesTableAnnotationComposer,
      $$LocalSubcategoriesTableCreateCompanionBuilder,
      $$LocalSubcategoriesTableUpdateCompanionBuilder,
      (
        LocalSubcategory,
        BaseReferences<
          _$AppDatabase,
          $LocalSubcategoriesTable,
          LocalSubcategory
        >,
      ),
      LocalSubcategory,
      PrefetchHooks Function()
    >;
typedef $$LocalStorytellersTableCreateCompanionBuilder =
    LocalStorytellersCompanion Function({
      required String id,
      required String projectId,
      required String name,
      required String sex,
      Value<int?> age,
      Value<String?> location,
      Value<String?> dialect,
      Value<bool> externalAcceptanceConfirmed,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String?> serverId,
      Value<String> syncStatus,
      Value<int> retryCount,
      Value<DateTime?> lastRetryAt,
      Value<String?> createdByUserId,
      Value<int> rowid,
    });
typedef $$LocalStorytellersTableUpdateCompanionBuilder =
    LocalStorytellersCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> name,
      Value<String> sex,
      Value<int?> age,
      Value<String?> location,
      Value<String?> dialect,
      Value<bool> externalAcceptanceConfirmed,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String?> serverId,
      Value<String> syncStatus,
      Value<int> retryCount,
      Value<DateTime?> lastRetryAt,
      Value<String?> createdByUserId,
      Value<int> rowid,
    });

class $$LocalStorytellersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalStorytellersTable> {
  $$LocalStorytellersTableFilterComposer({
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

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dialect => $composableBuilder(
    column: $table.dialect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get externalAcceptanceConfirmed => $composableBuilder(
    column: $table.externalAcceptanceConfirmed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastRetryAt => $composableBuilder(
    column: $table.lastRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByUserId => $composableBuilder(
    column: $table.createdByUserId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalStorytellersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalStorytellersTable> {
  $$LocalStorytellersTableOrderingComposer({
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

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dialect => $composableBuilder(
    column: $table.dialect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get externalAcceptanceConfirmed => $composableBuilder(
    column: $table.externalAcceptanceConfirmed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastRetryAt => $composableBuilder(
    column: $table.lastRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByUserId => $composableBuilder(
    column: $table.createdByUserId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalStorytellersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalStorytellersTable> {
  $$LocalStorytellersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get dialect =>
      $composableBuilder(column: $table.dialect, builder: (column) => column);

  GeneratedColumn<bool> get externalAcceptanceConfirmed => $composableBuilder(
    column: $table.externalAcceptanceConfirmed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastRetryAt => $composableBuilder(
    column: $table.lastRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdByUserId => $composableBuilder(
    column: $table.createdByUserId,
    builder: (column) => column,
  );
}

class $$LocalStorytellersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalStorytellersTable,
          LocalStoryteller,
          $$LocalStorytellersTableFilterComposer,
          $$LocalStorytellersTableOrderingComposer,
          $$LocalStorytellersTableAnnotationComposer,
          $$LocalStorytellersTableCreateCompanionBuilder,
          $$LocalStorytellersTableUpdateCompanionBuilder,
          (
            LocalStoryteller,
            BaseReferences<
              _$AppDatabase,
              $LocalStorytellersTable,
              LocalStoryteller
            >,
          ),
          LocalStoryteller,
          PrefetchHooks Function()
        > {
  $$LocalStorytellersTableTableManager(
    _$AppDatabase db,
    $LocalStorytellersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalStorytellersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalStorytellersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalStorytellersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<int?> age = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> dialect = const Value.absent(),
                Value<bool> externalAcceptanceConfirmed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> lastRetryAt = const Value.absent(),
                Value<String?> createdByUserId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalStorytellersCompanion(
                id: id,
                projectId: projectId,
                name: name,
                sex: sex,
                age: age,
                location: location,
                dialect: dialect,
                externalAcceptanceConfirmed: externalAcceptanceConfirmed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverId: serverId,
                syncStatus: syncStatus,
                retryCount: retryCount,
                lastRetryAt: lastRetryAt,
                createdByUserId: createdByUserId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String name,
                required String sex,
                Value<int?> age = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> dialect = const Value.absent(),
                Value<bool> externalAcceptanceConfirmed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> lastRetryAt = const Value.absent(),
                Value<String?> createdByUserId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalStorytellersCompanion.insert(
                id: id,
                projectId: projectId,
                name: name,
                sex: sex,
                age: age,
                location: location,
                dialect: dialect,
                externalAcceptanceConfirmed: externalAcceptanceConfirmed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverId: serverId,
                syncStatus: syncStatus,
                retryCount: retryCount,
                lastRetryAt: lastRetryAt,
                createdByUserId: createdByUserId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalStorytellersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalStorytellersTable,
      LocalStoryteller,
      $$LocalStorytellersTableFilterComposer,
      $$LocalStorytellersTableOrderingComposer,
      $$LocalStorytellersTableAnnotationComposer,
      $$LocalStorytellersTableCreateCompanionBuilder,
      $$LocalStorytellersTableUpdateCompanionBuilder,
      (
        LocalStoryteller,
        BaseReferences<
          _$AppDatabase,
          $LocalStorytellersTable,
          LocalStoryteller
        >,
      ),
      LocalStoryteller,
      PrefetchHooks Function()
    >;
typedef $$RecordingSessionsTableCreateCompanionBuilder =
    RecordingSessionsCompanion Function({
      required String id,
      required String projectId,
      required String genreId,
      Value<String?> subcategoryId,
      Value<String?> registerId,
      Value<String?> storytellerId,
      Value<String?> userId,
      required DateTime startedAt,
      Value<DateTime?> lastCheckpointAt,
      Value<String> status,
      Value<double> totalDurationSeconds,
      Value<String> segmentPathsJson,
      Value<bool> isPaused,
      Value<int> lastSegmentIndex,
      Value<String?> finalizedAudioPath,
      Value<double?> finalizedDurationSeconds,
      Value<int> rowid,
    });
typedef $$RecordingSessionsTableUpdateCompanionBuilder =
    RecordingSessionsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> genreId,
      Value<String?> subcategoryId,
      Value<String?> registerId,
      Value<String?> storytellerId,
      Value<String?> userId,
      Value<DateTime> startedAt,
      Value<DateTime?> lastCheckpointAt,
      Value<String> status,
      Value<double> totalDurationSeconds,
      Value<String> segmentPathsJson,
      Value<bool> isPaused,
      Value<int> lastSegmentIndex,
      Value<String?> finalizedAudioPath,
      Value<double?> finalizedDurationSeconds,
      Value<int> rowid,
    });

class $$RecordingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $RecordingSessionsTable> {
  $$RecordingSessionsTableFilterComposer({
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

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storytellerId => $composableBuilder(
    column: $table.storytellerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCheckpointAt => $composableBuilder(
    column: $table.lastCheckpointAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalDurationSeconds => $composableBuilder(
    column: $table.totalDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get segmentPathsJson => $composableBuilder(
    column: $table.segmentPathsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaused => $composableBuilder(
    column: $table.isPaused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSegmentIndex => $composableBuilder(
    column: $table.lastSegmentIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalizedAudioPath => $composableBuilder(
    column: $table.finalizedAudioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get finalizedDurationSeconds => $composableBuilder(
    column: $table.finalizedDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordingSessionsTable> {
  $$RecordingSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storytellerId => $composableBuilder(
    column: $table.storytellerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCheckpointAt => $composableBuilder(
    column: $table.lastCheckpointAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalDurationSeconds => $composableBuilder(
    column: $table.totalDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get segmentPathsJson => $composableBuilder(
    column: $table.segmentPathsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaused => $composableBuilder(
    column: $table.isPaused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSegmentIndex => $composableBuilder(
    column: $table.lastSegmentIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalizedAudioPath => $composableBuilder(
    column: $table.finalizedAudioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get finalizedDurationSeconds => $composableBuilder(
    column: $table.finalizedDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordingSessionsTable> {
  $$RecordingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get genreId =>
      $composableBuilder(column: $table.genreId, builder: (column) => column);

  GeneratedColumn<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storytellerId => $composableBuilder(
    column: $table.storytellerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastCheckpointAt => $composableBuilder(
    column: $table.lastCheckpointAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get totalDurationSeconds => $composableBuilder(
    column: $table.totalDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get segmentPathsJson => $composableBuilder(
    column: $table.segmentPathsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPaused =>
      $composableBuilder(column: $table.isPaused, builder: (column) => column);

  GeneratedColumn<int> get lastSegmentIndex => $composableBuilder(
    column: $table.lastSegmentIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get finalizedAudioPath => $composableBuilder(
    column: $table.finalizedAudioPath,
    builder: (column) => column,
  );

  GeneratedColumn<double> get finalizedDurationSeconds => $composableBuilder(
    column: $table.finalizedDurationSeconds,
    builder: (column) => column,
  );
}

class $$RecordingSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordingSessionsTable,
          RecordingSession,
          $$RecordingSessionsTableFilterComposer,
          $$RecordingSessionsTableOrderingComposer,
          $$RecordingSessionsTableAnnotationComposer,
          $$RecordingSessionsTableCreateCompanionBuilder,
          $$RecordingSessionsTableUpdateCompanionBuilder,
          (
            RecordingSession,
            BaseReferences<
              _$AppDatabase,
              $RecordingSessionsTable,
              RecordingSession
            >,
          ),
          RecordingSession,
          PrefetchHooks Function()
        > {
  $$RecordingSessionsTableTableManager(
    _$AppDatabase db,
    $RecordingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordingSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> genreId = const Value.absent(),
                Value<String?> subcategoryId = const Value.absent(),
                Value<String?> registerId = const Value.absent(),
                Value<String?> storytellerId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> lastCheckpointAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> totalDurationSeconds = const Value.absent(),
                Value<String> segmentPathsJson = const Value.absent(),
                Value<bool> isPaused = const Value.absent(),
                Value<int> lastSegmentIndex = const Value.absent(),
                Value<String?> finalizedAudioPath = const Value.absent(),
                Value<double?> finalizedDurationSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingSessionsCompanion(
                id: id,
                projectId: projectId,
                genreId: genreId,
                subcategoryId: subcategoryId,
                registerId: registerId,
                storytellerId: storytellerId,
                userId: userId,
                startedAt: startedAt,
                lastCheckpointAt: lastCheckpointAt,
                status: status,
                totalDurationSeconds: totalDurationSeconds,
                segmentPathsJson: segmentPathsJson,
                isPaused: isPaused,
                lastSegmentIndex: lastSegmentIndex,
                finalizedAudioPath: finalizedAudioPath,
                finalizedDurationSeconds: finalizedDurationSeconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String genreId,
                Value<String?> subcategoryId = const Value.absent(),
                Value<String?> registerId = const Value.absent(),
                Value<String?> storytellerId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> lastCheckpointAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> totalDurationSeconds = const Value.absent(),
                Value<String> segmentPathsJson = const Value.absent(),
                Value<bool> isPaused = const Value.absent(),
                Value<int> lastSegmentIndex = const Value.absent(),
                Value<String?> finalizedAudioPath = const Value.absent(),
                Value<double?> finalizedDurationSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingSessionsCompanion.insert(
                id: id,
                projectId: projectId,
                genreId: genreId,
                subcategoryId: subcategoryId,
                registerId: registerId,
                storytellerId: storytellerId,
                userId: userId,
                startedAt: startedAt,
                lastCheckpointAt: lastCheckpointAt,
                status: status,
                totalDurationSeconds: totalDurationSeconds,
                segmentPathsJson: segmentPathsJson,
                isPaused: isPaused,
                lastSegmentIndex: lastSegmentIndex,
                finalizedAudioPath: finalizedAudioPath,
                finalizedDurationSeconds: finalizedDurationSeconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordingSessionsTable,
      RecordingSession,
      $$RecordingSessionsTableFilterComposer,
      $$RecordingSessionsTableOrderingComposer,
      $$RecordingSessionsTableAnnotationComposer,
      $$RecordingSessionsTableCreateCompanionBuilder,
      $$RecordingSessionsTableUpdateCompanionBuilder,
      (
        RecordingSession,
        BaseReferences<
          _$AppDatabase,
          $RecordingSessionsTable,
          RecordingSession
        >,
      ),
      RecordingSession,
      PrefetchHooks Function()
    >;
typedef $$OwedRemovalsTableCreateCompanionBuilder =
    OwedRemovalsCompanion Function({
      required String serverId,
      required String userId,
      Value<int> rowid,
    });
typedef $$OwedRemovalsTableUpdateCompanionBuilder =
    OwedRemovalsCompanion Function({
      Value<String> serverId,
      Value<String> userId,
      Value<int> rowid,
    });

class $$OwedRemovalsTableFilterComposer
    extends Composer<_$AppDatabase, $OwedRemovalsTable> {
  $$OwedRemovalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OwedRemovalsTableOrderingComposer
    extends Composer<_$AppDatabase, $OwedRemovalsTable> {
  $$OwedRemovalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OwedRemovalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwedRemovalsTable> {
  $$OwedRemovalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);
}

class $$OwedRemovalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwedRemovalsTable,
          OwedRemoval,
          $$OwedRemovalsTableFilterComposer,
          $$OwedRemovalsTableOrderingComposer,
          $$OwedRemovalsTableAnnotationComposer,
          $$OwedRemovalsTableCreateCompanionBuilder,
          $$OwedRemovalsTableUpdateCompanionBuilder,
          (
            OwedRemoval,
            BaseReferences<_$AppDatabase, $OwedRemovalsTable, OwedRemoval>,
          ),
          OwedRemoval,
          PrefetchHooks Function()
        > {
  $$OwedRemovalsTableTableManager(_$AppDatabase db, $OwedRemovalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwedRemovalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwedRemovalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwedRemovalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> serverId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwedRemovalsCompanion(
                serverId: serverId,
                userId: userId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String serverId,
                required String userId,
                Value<int> rowid = const Value.absent(),
              }) => OwedRemovalsCompanion.insert(
                serverId: serverId,
                userId: userId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OwedRemovalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwedRemovalsTable,
      OwedRemoval,
      $$OwedRemovalsTableFilterComposer,
      $$OwedRemovalsTableOrderingComposer,
      $$OwedRemovalsTableAnnotationComposer,
      $$OwedRemovalsTableCreateCompanionBuilder,
      $$OwedRemovalsTableUpdateCompanionBuilder,
      (
        OwedRemoval,
        BaseReferences<_$AppDatabase, $OwedRemovalsTable, OwedRemoval>,
      ),
      OwedRemoval,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalRecordingsTableTableManager get localRecordings =>
      $$LocalRecordingsTableTableManager(_db, _db.localRecordings);
  $$LocalGenresTableTableManager get localGenres =>
      $$LocalGenresTableTableManager(_db, _db.localGenres);
  $$LocalSubcategoriesTableTableManager get localSubcategories =>
      $$LocalSubcategoriesTableTableManager(_db, _db.localSubcategories);
  $$LocalStorytellersTableTableManager get localStorytellers =>
      $$LocalStorytellersTableTableManager(_db, _db.localStorytellers);
  $$RecordingSessionsTableTableManager get recordingSessions =>
      $$RecordingSessionsTableTableManager(_db, _db.recordingSessions);
  $$OwedRemovalsTableTableManager get owedRemovals =>
      $$OwedRemovalsTableTableManager(_db, _db.owedRemovals);
}
