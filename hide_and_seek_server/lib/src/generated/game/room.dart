/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:hide_and_seek_server/src/generated/protocol.dart' as _ig1djfyx;
import 'package:serverpod/serverpod.dart' as _is;
import '../game/game_mode.dart' as _in8sp60c;
import '../game/player.dart' as _ibfaeedy;
import '../game/room_status.dart' as _ir0hoo7j;

/// A multiplayer hide-and-seek game room.
abstract class Room implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Room._({
    this.id,
    required this.joinCode,
    _ir0hoo7j.RoomStatus? status,
    this.gameMode,
    this.headStartSeconds,
    this.hidingTimeMinutes,
    this.startedAt,
    this.hidingEndsAt,
    this.huntEndsAt,
    this.endedAt,
    DateTime? createdAt,
    this.players,
  }) : status = status ?? _ir0hoo7j.RoomStatus.waiting,
       createdAt = createdAt ?? DateTime.now();

  factory Room({
    int? id,
    required String joinCode,
    _ir0hoo7j.RoomStatus? status,
    _in8sp60c.GameMode? gameMode,
    int? headStartSeconds,
    int? hidingTimeMinutes,
    DateTime? startedAt,
    DateTime? hidingEndsAt,
    DateTime? huntEndsAt,
    DateTime? endedAt,
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players,
  }) = _RoomImpl;

  factory Room.fromJson(Map<String, dynamic> jsonSerialization) {
    return Room(
      id: jsonSerialization['id'] as int?,
      joinCode: jsonSerialization['joinCode'] as String,
      status: jsonSerialization['status'] == null
          ? null
          : _ir0hoo7j.RoomStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      gameMode: jsonSerialization['gameMode'] == null
          ? null
          : _in8sp60c.GameMode.fromJson(
              (jsonSerialization['gameMode'] as String),
            ),
      headStartSeconds: jsonSerialization['headStartSeconds'] as int?,
      hidingTimeMinutes: jsonSerialization['hidingTimeMinutes'] as int?,
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      hidingEndsAt: jsonSerialization['hidingEndsAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['hidingEndsAt'],
            ),
      huntEndsAt: jsonSerialization['huntEndsAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['huntEndsAt']),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      players: jsonSerialization['players'] == null
          ? null
          : _ig1djfyx.Protocol().deserialize<List<_ibfaeedy.Player>>(
              jsonSerialization['players'],
            ),
    );
  }

  static final t = RoomTable();

  static const db = RoomRepository._();

  @override
  int? id;

  /// Unique code used by players to join the room.
  String joinCode;

  /// Current lifecycle status of the room.
  _ir0hoo7j.RoomStatus status;

  /// Mode chosen when the host starts the game.
  _in8sp60c.GameMode? gameMode;

  /// The averaged duration of the hiders' head start, in seconds.
  int? headStartSeconds;

  /// The averaged duration of the hunt, in minutes.
  int? hidingTimeMinutes;

  /// When the host started the game.
  DateTime? startedAt;

  /// When the hiding phase ends.
  DateTime? hidingEndsAt;

  /// When the timed hunt ends; null for Unlimited mode.
  DateTime? huntEndsAt;

  /// When the game was marked finished.
  DateTime? endedAt;

  /// Timestamp when the room was created.
  DateTime createdAt;

  /// Players currently in this room.
  List<_ibfaeedy.Player>? players;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Room copyWith({
    int? id,
    String? joinCode,
    _ir0hoo7j.RoomStatus? status,
    _in8sp60c.GameMode? gameMode,
    int? headStartSeconds,
    int? hidingTimeMinutes,
    DateTime? startedAt = const _is.$UndefinedDateTime(),
    DateTime? hidingEndsAt = const _is.$UndefinedDateTime(),
    DateTime? huntEndsAt = const _is.$UndefinedDateTime(),
    DateTime? endedAt = const _is.$UndefinedDateTime(),
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players =
        const _is.$UndefinedList<_ibfaeedy.Player>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'joinCode': joinCode,
      'status': status.toJson(),
      if (gameMode != null) 'gameMode': gameMode?.toJson(),
      if (headStartSeconds != null) 'headStartSeconds': headStartSeconds,
      if (hidingTimeMinutes != null) 'hidingTimeMinutes': hidingTimeMinutes,
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (hidingEndsAt != null) 'hidingEndsAt': hidingEndsAt?.toJson(),
      if (huntEndsAt != null) 'huntEndsAt': huntEndsAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'createdAt': createdAt.toJson(),
      if (players != null)
        'players': players?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'joinCode': joinCode,
      'status': status.toJson(),
      if (gameMode != null) 'gameMode': gameMode?.toJson(),
      if (headStartSeconds != null) 'headStartSeconds': headStartSeconds,
      if (hidingTimeMinutes != null) 'hidingTimeMinutes': hidingTimeMinutes,
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (hidingEndsAt != null) 'hidingEndsAt': hidingEndsAt?.toJson(),
      if (huntEndsAt != null) 'huntEndsAt': huntEndsAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'createdAt': createdAt.toJson(),
      if (players != null)
        'players': players?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  static RoomInclude include({_ibfaeedy.PlayerIncludeList? players}) {
    return RoomInclude._(players: players);
  }

  static RoomIncludeList includeList({
    _is.WhereExpressionBuilder<RoomTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomTable>? orderBy,
    _is.OrderByListBuilder<RoomTable>? orderByList,
    RoomInclude? include,
  }) {
    return RoomIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Room.t),
      orderByList: orderByList?.call(Room.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomImpl extends Room {
  _RoomImpl({
    int? id,
    required String joinCode,
    _ir0hoo7j.RoomStatus? status,
    _in8sp60c.GameMode? gameMode,
    int? headStartSeconds,
    int? hidingTimeMinutes,
    DateTime? startedAt,
    DateTime? hidingEndsAt,
    DateTime? huntEndsAt,
    DateTime? endedAt,
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players,
  }) : super._(
         id: id,
         joinCode: joinCode,
         status: status,
         gameMode: gameMode,
         headStartSeconds: headStartSeconds,
         hidingTimeMinutes: hidingTimeMinutes,
         startedAt: startedAt,
         hidingEndsAt: hidingEndsAt,
         huntEndsAt: huntEndsAt,
         endedAt: endedAt,
         createdAt: createdAt,
         players: players,
       );

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Room copyWith({
    Object? id = _Undefined,
    String? joinCode,
    _ir0hoo7j.RoomStatus? status,
    Object? gameMode = _Undefined,
    Object? headStartSeconds = _Undefined,
    Object? hidingTimeMinutes = _Undefined,
    DateTime? startedAt = const _is.$UndefinedDateTime(),
    DateTime? hidingEndsAt = const _is.$UndefinedDateTime(),
    DateTime? huntEndsAt = const _is.$UndefinedDateTime(),
    DateTime? endedAt = const _is.$UndefinedDateTime(),
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players =
        const _is.$UndefinedList<_ibfaeedy.Player>(),
  }) {
    return Room(
      id: id is int? ? id : this.id,
      joinCode: joinCode ?? this.joinCode,
      status: status ?? this.status,
      gameMode: gameMode is _in8sp60c.GameMode? ? gameMode : this.gameMode,
      headStartSeconds: headStartSeconds is int?
          ? headStartSeconds
          : this.headStartSeconds,
      hidingTimeMinutes: hidingTimeMinutes is int?
          ? hidingTimeMinutes
          : this.hidingTimeMinutes,
      startedAt: startedAt is _is.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      hidingEndsAt: hidingEndsAt is _is.UndefinedSentinel
          ? this.hidingEndsAt
          : hidingEndsAt,
      huntEndsAt: huntEndsAt is _is.UndefinedSentinel
          ? this.huntEndsAt
          : huntEndsAt,
      endedAt: endedAt is _is.UndefinedSentinel ? this.endedAt : endedAt,
      createdAt: createdAt ?? this.createdAt,
      players: players is _is.UndefinedSentinel
          ? this.players?.map((e0) => e0.copyWith()).toList()
          : players,
    );
  }
}

class RoomUpdateTable extends _is.UpdateTable<RoomTable> {
  RoomUpdateTable(super.table);

  _is.ColumnValue<String, String> joinCode(String value) => _is.ColumnValue(
    table.joinCode,
    value,
  );

  _is.ColumnValue<_ir0hoo7j.RoomStatus, _ir0hoo7j.RoomStatus> status(
    _ir0hoo7j.RoomStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<_in8sp60c.GameMode, _in8sp60c.GameMode> gameMode(
    _in8sp60c.GameMode? value,
  ) => _is.ColumnValue(
    table.gameMode,
    value,
  );

  _is.ColumnValue<int, int> headStartSeconds(int? value) => _is.ColumnValue(
    table.headStartSeconds,
    value,
  );

  _is.ColumnValue<int, int> hidingTimeMinutes(int? value) => _is.ColumnValue(
    table.hidingTimeMinutes,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime? value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> hidingEndsAt(DateTime? value) =>
      _is.ColumnValue(
        table.hidingEndsAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> huntEndsAt(DateTime? value) =>
      _is.ColumnValue(
        table.huntEndsAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> endedAt(DateTime? value) =>
      _is.ColumnValue(
        table.endedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RoomTable extends _is.Table<int?> {
  RoomTable({super.tableRelation}) : super(tableName: 'room') {
    updateTable = RoomUpdateTable(this);
    joinCode = _is.ColumnString(
      'joinCode',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    gameMode = _is.ColumnEnum(
      'gameMode',
      this,
      _is.EnumSerialization.byName,
    );
    headStartSeconds = _is.ColumnInt(
      'headStartSeconds',
      this,
    );
    hidingTimeMinutes = _is.ColumnInt(
      'hidingTimeMinutes',
      this,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
    );
    hidingEndsAt = _is.ColumnDateTime(
      'hidingEndsAt',
      this,
    );
    huntEndsAt = _is.ColumnDateTime(
      'huntEndsAt',
      this,
    );
    endedAt = _is.ColumnDateTime(
      'endedAt',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final RoomUpdateTable updateTable;

  /// Unique code used by players to join the room.
  late final _is.ColumnString joinCode;

  /// Current lifecycle status of the room.
  late final _is.ColumnEnum<_ir0hoo7j.RoomStatus> status;

  /// Mode chosen when the host starts the game.
  late final _is.ColumnEnum<_in8sp60c.GameMode> gameMode;

  /// The averaged duration of the hiders' head start, in seconds.
  late final _is.ColumnInt headStartSeconds;

  /// The averaged duration of the hunt, in minutes.
  late final _is.ColumnInt hidingTimeMinutes;

  /// When the host started the game.
  late final _is.ColumnDateTime startedAt;

  /// When the hiding phase ends.
  late final _is.ColumnDateTime hidingEndsAt;

  /// When the timed hunt ends; null for Unlimited mode.
  late final _is.ColumnDateTime huntEndsAt;

  /// When the game was marked finished.
  late final _is.ColumnDateTime endedAt;

  /// Timestamp when the room was created.
  late final _is.ColumnDateTime createdAt;

  /// Players currently in this room.
  _ibfaeedy.PlayerTable? ___players;

  /// Players currently in this room.
  _is.ManyRelation<_ibfaeedy.PlayerTable>? _players;

  _ibfaeedy.PlayerTable get __players {
    if (___players != null) return ___players!;
    ___players = _is.createRelationTable(
      relationFieldName: '__players',
      field: Room.t.id,
      foreignField: _ibfaeedy.Player.t.roomId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ibfaeedy.PlayerTable(tableRelation: foreignTableRelation),
    );
    return ___players!;
  }

  _is.ManyRelation<_ibfaeedy.PlayerTable> get players {
    if (_players != null) return _players!;
    var relationTable = _is.createRelationTable(
      relationFieldName: 'players',
      field: Room.t.id,
      foreignField: _ibfaeedy.Player.t.roomId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ibfaeedy.PlayerTable(tableRelation: foreignTableRelation),
    );
    _players = _is.ManyRelation<_ibfaeedy.PlayerTable>(
      tableWithRelations: relationTable,
      table: _ibfaeedy.PlayerTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _players!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    joinCode,
    status,
    gameMode,
    headStartSeconds,
    hidingTimeMinutes,
    startedAt,
    hidingEndsAt,
    huntEndsAt,
    endedAt,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'players') {
      return __players;
    }
    return null;
  }
}

class RoomInclude extends _is.IncludeObject {
  RoomInclude._({_ibfaeedy.PlayerIncludeList? players}) {
    _players = players;
  }

  _ibfaeedy.PlayerIncludeList? _players;

  @override
  Map<String, _is.Include?> get includes => {'players': _players};

  @override
  _is.Table<int?> get table => Room.t;
}

class RoomIncludeList extends _is.IncludeList {
  RoomIncludeList._({
    _is.WhereExpressionBuilder<RoomTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Room.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Room.t;
}

class RoomRepository {
  const RoomRepository._();

  final attach = const RoomAttachRepository._();

  final attachRow = const RoomAttachRowRepository._();

  /// Returns a list of [Room]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Room>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomTable>? orderBy,
    _is.OrderByListBuilder<RoomTable>? orderByList,
    _is.Transaction? transaction,
    RoomInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Room>(
      where: where?.call(Room.t),
      orderBy: orderBy?.call(Room.t),
      orderByList: orderByList?.call(Room.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Room]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Room.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Room>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomTable>? orderBy,
    _is.OrderByListBuilder<RoomTable>? orderByList,
    RoomInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Room>(
      where: where?.call(Room.t),
      orderBy: orderBy?.call(Room.t),
      orderByList: orderByList?.call(Room.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Room] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Room?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomTable>? where,
    int? offset,
    _is.OrderByBuilder<RoomTable>? orderBy,
    _is.OrderByListBuilder<RoomTable>? orderByList,
    _is.Transaction? transaction,
    RoomInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Room>(
      where: where?.call(Room.t),
      orderBy: orderBy?.call(Room.t),
      orderByList: orderByList?.call(Room.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Room] by its [id] or null if no such row exists.
  Future<Room?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    RoomInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Room>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Room]s in the list and returns the inserted rows.
  ///
  /// The returned [Room]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Room>> insert(
    _is.DatabaseSession session,
    List<Room> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Room>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Room] and returns the inserted row.
  ///
  /// The returned [Room] will have its `id` field set.
  Future<Room> insertRow(
    _is.DatabaseSession session,
    Room row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Room>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Room]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Room]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Room>> upsert(
    _is.DatabaseSession session,
    List<Room> rows, {
    required _is.ColumnSelections<RoomTable> conflictColumns,
    _is.ColumnSelections<RoomTable>? updateColumns,
    _is.WhereExpressionBuilder<RoomTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Room>(
      rows,
      conflictColumns: conflictColumns(Room.t),
      updateColumns: updateColumns?.call(Room.t),
      updateWhere: updateWhere?.call(Room.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Room] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Room] will have its `id` field set.
  Future<Room?> upsertRow(
    _is.DatabaseSession session,
    Room row, {
    required _is.ColumnSelections<RoomTable> conflictColumns,
    _is.ColumnSelections<RoomTable>? updateColumns,
    _is.WhereExpressionBuilder<RoomTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Room>(
      row,
      conflictColumns: conflictColumns(Room.t),
      updateColumns: updateColumns?.call(Room.t),
      updateWhere: updateWhere?.call(Room.t),
      transaction: transaction,
    );
  }

  /// Updates all [Room]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Room>> update(
    _is.DatabaseSession session,
    List<Room> rows, {
    _is.ColumnSelections<RoomTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Room>(
      rows,
      columns: columns?.call(Room.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Room]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Room> updateRow(
    _is.DatabaseSession session,
    Room row, {
    _is.ColumnSelections<RoomTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Room>(
      row,
      columns: columns?.call(Room.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Room] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Room?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RoomUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Room>(
      id,
      columnValues: columnValues(Room.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Room]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Room>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RoomUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RoomTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomTable>? orderBy,
    _is.OrderByListBuilder<RoomTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Room>(
      columnValues: columnValues(Room.t.updateTable),
      where: where(Room.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Room.t),
      orderByList: orderByList?.call(Room.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Room]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Room>> delete(
    _is.DatabaseSession session,
    List<Room> rows, {
    _is.OrderByBuilder<RoomTable>? orderBy,
    _is.OrderByListBuilder<RoomTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Room>(
      rows,
      orderBy: orderBy?.call(Room.t),
      orderByList: orderByList?.call(Room.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Room].
  Future<Room> deleteRow(
    _is.DatabaseSession session,
    Room row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Room>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Room>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoomTable> where,
    _is.OrderByBuilder<RoomTable>? orderBy,
    _is.OrderByListBuilder<RoomTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Room>(
      where: where(Room.t),
      orderBy: orderBy?.call(Room.t),
      orderByList: orderByList?.call(Room.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Room>(
      where: where?.call(Room.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Room] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoomTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Room>(
      where: where(Room.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RoomAttachRepository {
  const RoomAttachRepository._();

  /// Creates a relation between this [Room] and the given [Player]s
  /// by setting each [Player]'s foreign key `roomId` to refer to this [Room].
  Future<void> players(
    _is.DatabaseSession session,
    Room room,
    List<_ibfaeedy.Player> player, {
    _is.Transaction? transaction,
  }) async {
    if (player.any((e) => e.id == null)) {
      throw ArgumentError.notNull('player.id');
    }
    if (room.id == null) {
      throw ArgumentError.notNull('room.id');
    }

    var $player = player.map((e) => e.copyWith(roomId: room.id)).toList();
    await session.db.update<_ibfaeedy.Player>(
      $player,
      columns: [_ibfaeedy.Player.t.roomId],
      transaction: transaction,
    );
  }
}

class RoomAttachRowRepository {
  const RoomAttachRowRepository._();

  /// Creates a relation between this [Room] and the given [Player]
  /// by setting the [Player]'s foreign key `roomId` to refer to this [Room].
  Future<void> players(
    _is.DatabaseSession session,
    Room room,
    _ibfaeedy.Player player, {
    _is.Transaction? transaction,
  }) async {
    if (player.id == null) {
      throw ArgumentError.notNull('player.id');
    }
    if (room.id == null) {
      throw ArgumentError.notNull('room.id');
    }

    var $player = player.copyWith(roomId: room.id);
    await session.db.updateRow<_ibfaeedy.Player>(
      $player,
      columns: [_ibfaeedy.Player.t.roomId],
      transaction: transaction,
    );
  }
}
