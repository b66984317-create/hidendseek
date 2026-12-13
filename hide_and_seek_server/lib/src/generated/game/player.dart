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
import '../game/player_role.dart' as _i17f1jjo;
import '../game/room.dart' as _idr5g09u;
import '../game/user.dart' as _in0nbgfp;

/// A player participating in a hide-and-seek room.
abstract class Player implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Player._({
    this.id,
    required this.userId,
    this.user,
    required this.roomId,
    this.room,
    bool? isHost,
    this.role,
    this.modeVote,
    this.headStartVoteSeconds,
    this.hidingTimeVote,
  }) : isHost = isHost ?? false;

  factory Player({
    int? id,
    required int userId,
    _in0nbgfp.User? user,
    required int roomId,
    _idr5g09u.Room? room,
    bool? isHost,
    _i17f1jjo.PlayerRole? role,
    _in8sp60c.GameMode? modeVote,
    int? headStartVoteSeconds,
    int? hidingTimeVote,
  }) = _PlayerImpl;

  factory Player.fromJson(Map<String, dynamic> jsonSerialization) {
    return Player(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as int,
      user: jsonSerialization['user'] == null
          ? null
          : _ig1djfyx.Protocol().deserialize<_in0nbgfp.User>(
              jsonSerialization['user'],
            ),
      roomId: jsonSerialization['roomId'] as int,
      room: jsonSerialization['room'] == null
          ? null
          : _ig1djfyx.Protocol().deserialize<_idr5g09u.Room>(
              jsonSerialization['room'],
            ),
      isHost: jsonSerialization['isHost'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isHost']),
      role: jsonSerialization['role'] == null
          ? null
          : _i17f1jjo.PlayerRole.fromJson(
              (jsonSerialization['role'] as String),
            ),
      modeVote: jsonSerialization['modeVote'] == null
          ? null
          : _in8sp60c.GameMode.fromJson(
              (jsonSerialization['modeVote'] as String),
            ),
      headStartVoteSeconds: jsonSerialization['headStartVoteSeconds'] as int?,
      hidingTimeVote: jsonSerialization['hidingTimeVote'] as int?,
    );
  }

  static final t = PlayerTable();

  static const db = PlayerRepository._();

  @override
  int? id;

  int userId;

  /// The account playing in this room.
  _in0nbgfp.User? user;

  int roomId;

  /// The room this player belongs to.
  _idr5g09u.Room? room;

  /// Whether this player is the host of the room.
  bool isHost;

  /// Optional role assigned to the player once the game starts.
  _i17f1jjo.PlayerRole? role;

  /// This player's latest game mode vote.
  _in8sp60c.GameMode? modeVote;

  /// This player's latest head start vote in seconds.
  int? headStartVoteSeconds;

  /// This player's latest hiders' time vote in whole minutes.
  int? hidingTimeVote;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Player]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Player copyWith({
    int? id,
    int? userId,
    _in0nbgfp.User? user = const _UndefinedPlayer$user(),
    int? roomId,
    _idr5g09u.Room? room = const _UndefinedPlayer$room(),
    bool? isHost,
    _i17f1jjo.PlayerRole? role,
    _in8sp60c.GameMode? modeVote,
    int? headStartVoteSeconds,
    int? hidingTimeVote,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Player',
      if (id != null) 'id': id,
      'userId': userId,
      if (user != null) 'user': user?.toJson(),
      'roomId': roomId,
      if (room != null) 'room': room?.toJson(),
      'isHost': isHost,
      if (role != null) 'role': role?.toJson(),
      if (modeVote != null) 'modeVote': modeVote?.toJson(),
      if (headStartVoteSeconds != null)
        'headStartVoteSeconds': headStartVoteSeconds,
      if (hidingTimeVote != null) 'hidingTimeVote': hidingTimeVote,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Player',
      if (id != null) 'id': id,
      'userId': userId,
      if (user != null) 'user': user?.toJsonForProtocol(),
      'roomId': roomId,
      if (room != null) 'room': room?.toJsonForProtocol(),
      'isHost': isHost,
      if (role != null) 'role': role?.toJson(),
      if (modeVote != null) 'modeVote': modeVote?.toJson(),
      if (headStartVoteSeconds != null)
        'headStartVoteSeconds': headStartVoteSeconds,
      if (hidingTimeVote != null) 'hidingTimeVote': hidingTimeVote,
    };
  }

  static PlayerInclude include({
    _in0nbgfp.UserInclude? user,
    _idr5g09u.RoomInclude? room,
  }) {
    return PlayerInclude._(
      user: user,
      room: room,
    );
  }

  static PlayerIncludeList includeList({
    _is.WhereExpressionBuilder<PlayerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerTable>? orderBy,
    _is.OrderByListBuilder<PlayerTable>? orderByList,
    PlayerInclude? include,
  }) {
    return PlayerIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Player.t),
      orderByList: orderByList?.call(Player.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPlayer$user extends _is.UndefinedSentinel
    implements _in0nbgfp.User {
  const _UndefinedPlayer$user();
}

class _UndefinedPlayer$room extends _is.UndefinedSentinel
    implements _idr5g09u.Room {
  const _UndefinedPlayer$room();
}

class _PlayerImpl extends Player {
  _PlayerImpl({
    int? id,
    required int userId,
    _in0nbgfp.User? user,
    required int roomId,
    _idr5g09u.Room? room,
    bool? isHost,
    _i17f1jjo.PlayerRole? role,
    _in8sp60c.GameMode? modeVote,
    int? headStartVoteSeconds,
    int? hidingTimeVote,
  }) : super._(
         id: id,
         userId: userId,
         user: user,
         roomId: roomId,
         room: room,
         isHost: isHost,
         role: role,
         modeVote: modeVote,
         headStartVoteSeconds: headStartVoteSeconds,
         hidingTimeVote: hidingTimeVote,
       );

  /// Returns a shallow copy of this [Player]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Player copyWith({
    Object? id = _Undefined,
    int? userId,
    _in0nbgfp.User? user = const _UndefinedPlayer$user(),
    int? roomId,
    _idr5g09u.Room? room = const _UndefinedPlayer$room(),
    bool? isHost,
    Object? role = _Undefined,
    Object? modeVote = _Undefined,
    Object? headStartVoteSeconds = _Undefined,
    Object? hidingTimeVote = _Undefined,
  }) {
    return Player(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      user: user is _is.UndefinedSentinel ? this.user?.copyWith() : user,
      roomId: roomId ?? this.roomId,
      room: room is _is.UndefinedSentinel ? this.room?.copyWith() : room,
      isHost: isHost ?? this.isHost,
      role: role is _i17f1jjo.PlayerRole? ? role : this.role,
      modeVote: modeVote is _in8sp60c.GameMode? ? modeVote : this.modeVote,
      headStartVoteSeconds: headStartVoteSeconds is int?
          ? headStartVoteSeconds
          : this.headStartVoteSeconds,
      hidingTimeVote: hidingTimeVote is int?
          ? hidingTimeVote
          : this.hidingTimeVote,
    );
  }
}

class PlayerUpdateTable extends _is.UpdateTable<PlayerTable> {
  PlayerUpdateTable(super.table);

  _is.ColumnValue<int, int> userId(int value) => _is.ColumnValue(
    table.userId,
    value,
  );

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<bool, bool> isHost(bool value) => _is.ColumnValue(
    table.isHost,
    value,
  );

  _is.ColumnValue<_i17f1jjo.PlayerRole, _i17f1jjo.PlayerRole> role(
    _i17f1jjo.PlayerRole? value,
  ) => _is.ColumnValue(
    table.role,
    value,
  );

  _is.ColumnValue<_in8sp60c.GameMode, _in8sp60c.GameMode> modeVote(
    _in8sp60c.GameMode? value,
  ) => _is.ColumnValue(
    table.modeVote,
    value,
  );

  _is.ColumnValue<int, int> headStartVoteSeconds(int? value) => _is.ColumnValue(
    table.headStartVoteSeconds,
    value,
  );

  _is.ColumnValue<int, int> hidingTimeVote(int? value) => _is.ColumnValue(
    table.hidingTimeVote,
    value,
  );
}

class PlayerTable extends _is.Table<int?> {
  PlayerTable({super.tableRelation}) : super(tableName: 'player') {
    updateTable = PlayerUpdateTable(this);
    userId = _is.ColumnInt(
      'userId',
      this,
    );
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    isHost = _is.ColumnBool(
      'isHost',
      this,
      hasDefault: true,
    );
    role = _is.ColumnEnum(
      'role',
      this,
      _is.EnumSerialization.byName,
    );
    modeVote = _is.ColumnEnum(
      'modeVote',
      this,
      _is.EnumSerialization.byName,
    );
    headStartVoteSeconds = _is.ColumnInt(
      'headStartVoteSeconds',
      this,
    );
    hidingTimeVote = _is.ColumnInt(
      'hidingTimeVote',
      this,
    );
  }

  late final PlayerUpdateTable updateTable;

  late final _is.ColumnInt userId;

  /// The account playing in this room.
  _in0nbgfp.UserTable? _user;

  late final _is.ColumnInt roomId;

  /// The room this player belongs to.
  _idr5g09u.RoomTable? _room;

  /// Whether this player is the host of the room.
  late final _is.ColumnBool isHost;

  /// Optional role assigned to the player once the game starts.
  late final _is.ColumnEnum<_i17f1jjo.PlayerRole> role;

  /// This player's latest game mode vote.
  late final _is.ColumnEnum<_in8sp60c.GameMode> modeVote;

  /// This player's latest head start vote in seconds.
  late final _is.ColumnInt headStartVoteSeconds;

  /// This player's latest hiders' time vote in whole minutes.
  late final _is.ColumnInt hidingTimeVote;

  _in0nbgfp.UserTable get user {
    if (_user != null) return _user!;
    _user = _is.createRelationTable(
      relationFieldName: 'user',
      field: Player.t.userId,
      foreignField: _in0nbgfp.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _in0nbgfp.UserTable(tableRelation: foreignTableRelation),
    );
    return _user!;
  }

  _idr5g09u.RoomTable get room {
    if (_room != null) return _room!;
    _room = _is.createRelationTable(
      relationFieldName: 'room',
      field: Player.t.roomId,
      foreignField: _idr5g09u.Room.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _idr5g09u.RoomTable(tableRelation: foreignTableRelation),
    );
    return _room!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    roomId,
    isHost,
    role,
    modeVote,
    headStartVoteSeconds,
    hidingTimeVote,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'user') {
      return user;
    }
    if (relationField == 'room') {
      return room;
    }
    return null;
  }
}

class PlayerInclude extends _is.IncludeObject {
  PlayerInclude._({
    _in0nbgfp.UserInclude? user,
    _idr5g09u.RoomInclude? room,
  }) {
    _user = user;
    _room = room;
  }

  _in0nbgfp.UserInclude? _user;

  _idr5g09u.RoomInclude? _room;

  @override
  Map<String, _is.Include?> get includes => {
    'user': _user,
    'room': _room,
  };

  @override
  _is.Table<int?> get table => Player.t;
}

class PlayerIncludeList extends _is.IncludeList {
  PlayerIncludeList._({
    _is.WhereExpressionBuilder<PlayerTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Player.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Player.t;
}

class PlayerRepository {
  const PlayerRepository._();

  final attachRow = const PlayerAttachRowRepository._();

  /// Returns a list of [Player]s matching the given query parameters.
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
  Future<List<Player>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerTable>? orderBy,
    _is.OrderByListBuilder<PlayerTable>? orderByList,
    _is.Transaction? transaction,
    PlayerInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Player>(
      where: where?.call(Player.t),
      orderBy: orderBy?.call(Player.t),
      orderByList: orderByList?.call(Player.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Player]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Player.t`.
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
  _ida.Stream<List<Player>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerTable>? orderBy,
    _is.OrderByListBuilder<PlayerTable>? orderByList,
    PlayerInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Player>(
      where: where?.call(Player.t),
      orderBy: orderBy?.call(Player.t),
      orderByList: orderByList?.call(Player.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Player] matching the given query parameters.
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
  Future<Player?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerTable>? where,
    int? offset,
    _is.OrderByBuilder<PlayerTable>? orderBy,
    _is.OrderByListBuilder<PlayerTable>? orderByList,
    _is.Transaction? transaction,
    PlayerInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Player>(
      where: where?.call(Player.t),
      orderBy: orderBy?.call(Player.t),
      orderByList: orderByList?.call(Player.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Player] by its [id] or null if no such row exists.
  Future<Player?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    PlayerInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Player>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Player]s in the list and returns the inserted rows.
  ///
  /// The returned [Player]s will have their `id` fields set.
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
  Future<List<Player>> insert(
    _is.DatabaseSession session,
    List<Player> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Player>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Player] and returns the inserted row.
  ///
  /// The returned [Player] will have its `id` field set.
  Future<Player> insertRow(
    _is.DatabaseSession session,
    Player row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Player>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Player]s in the list and returns the resulting rows.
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
  /// The returned [Player]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Player>> upsert(
    _is.DatabaseSession session,
    List<Player> rows, {
    required _is.ColumnSelections<PlayerTable> conflictColumns,
    _is.ColumnSelections<PlayerTable>? updateColumns,
    _is.WhereExpressionBuilder<PlayerTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Player>(
      rows,
      conflictColumns: conflictColumns(Player.t),
      updateColumns: updateColumns?.call(Player.t),
      updateWhere: updateWhere?.call(Player.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Player] and returns the resulting row.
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
  /// The returned [Player] will have its `id` field set.
  Future<Player?> upsertRow(
    _is.DatabaseSession session,
    Player row, {
    required _is.ColumnSelections<PlayerTable> conflictColumns,
    _is.ColumnSelections<PlayerTable>? updateColumns,
    _is.WhereExpressionBuilder<PlayerTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Player>(
      row,
      conflictColumns: conflictColumns(Player.t),
      updateColumns: updateColumns?.call(Player.t),
      updateWhere: updateWhere?.call(Player.t),
      transaction: transaction,
    );
  }

  /// Updates all [Player]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Player>> update(
    _is.DatabaseSession session,
    List<Player> rows, {
    _is.ColumnSelections<PlayerTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Player>(
      rows,
      columns: columns?.call(Player.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Player]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Player> updateRow(
    _is.DatabaseSession session,
    Player row, {
    _is.ColumnSelections<PlayerTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Player>(
      row,
      columns: columns?.call(Player.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Player] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Player?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PlayerUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Player>(
      id,
      columnValues: columnValues(Player.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Player]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Player>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PlayerUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PlayerTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerTable>? orderBy,
    _is.OrderByListBuilder<PlayerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Player>(
      columnValues: columnValues(Player.t.updateTable),
      where: where(Player.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Player.t),
      orderByList: orderByList?.call(Player.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Player]s in the list and returns the deleted rows.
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
  Future<List<Player>> delete(
    _is.DatabaseSession session,
    List<Player> rows, {
    _is.OrderByBuilder<PlayerTable>? orderBy,
    _is.OrderByListBuilder<PlayerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Player>(
      rows,
      orderBy: orderBy?.call(Player.t),
      orderByList: orderByList?.call(Player.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Player].
  Future<Player> deleteRow(
    _is.DatabaseSession session,
    Player row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Player>(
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
  Future<List<Player>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlayerTable> where,
    _is.OrderByBuilder<PlayerTable>? orderBy,
    _is.OrderByListBuilder<PlayerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Player>(
      where: where(Player.t),
      orderBy: orderBy?.call(Player.t),
      orderByList: orderByList?.call(Player.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Player>(
      where: where?.call(Player.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Player] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlayerTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Player>(
      where: where(Player.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class PlayerAttachRowRepository {
  const PlayerAttachRowRepository._();

  /// Creates a relation between the given [Player] and [User]
  /// by setting the [Player]'s foreign key `userId` to refer to the [User].
  Future<void> user(
    _is.DatabaseSession session,
    Player player,
    _in0nbgfp.User user, {
    _is.Transaction? transaction,
  }) async {
    if (player.id == null) {
      throw ArgumentError.notNull('player.id');
    }
    if (user.id == null) {
      throw ArgumentError.notNull('user.id');
    }

    var $player = player.copyWith(userId: user.id);
    await session.db.updateRow<Player>(
      $player,
      columns: [Player.t.userId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Player] and [Room]
  /// by setting the [Player]'s foreign key `roomId` to refer to the [Room].
  Future<void> room(
    _is.DatabaseSession session,
    Player player,
    _idr5g09u.Room room, {
    _is.Transaction? transaction,
  }) async {
    if (player.id == null) {
      throw ArgumentError.notNull('player.id');
    }
    if (room.id == null) {
      throw ArgumentError.notNull('room.id');
    }

    var $player = player.copyWith(roomId: room.id);
    await session.db.updateRow<Player>(
      $player,
      columns: [Player.t.roomId],
      transaction: transaction,
    );
  }
}
