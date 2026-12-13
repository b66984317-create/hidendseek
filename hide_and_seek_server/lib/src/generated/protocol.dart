/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:hide_and_seek_server/src/generated/game/player.dart'
    as _i2aa8aqw;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'game/game_mode.dart' as _iq93n39m;
import 'game/game_phase.dart' as _ide2h629;
import 'game/lobby.dart' as _i5weu4zp;
import 'game/player.dart' as _id5q07gg;
import 'game/player_role.dart' as _i0i5sb8w;
import 'game/room.dart' as _i74n8aud;
import 'game/room_exception.dart' as _iwgi23nq;
import 'game/room_status.dart' as _iut5ah7w;
import 'game/user.dart' as _iq7ziw5h;
import 'game/user_exception.dart' as _ir5lp26h;
import 'greetings/greeting.dart' as _izw8z7ou;
export 'game/game_mode.dart';
export 'game/game_phase.dart';
export 'game/lobby.dart';
export 'game/player.dart';
export 'game/player_role.dart';
export 'game/room.dart';
export 'game/room_exception.dart';
export 'game/room_status.dart';
export 'game/user.dart';
export 'game/user_exception.dart';
export 'greetings/greeting.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_iq93n39m.GameMode>,
          _is.getType<_ide2h629.GamePhase>,
          _is.getType<_i5weu4zp.Lobby>,
          _is.getType<_id5q07gg.Player>,
          _is.getType<_i0i5sb8w.PlayerRole>,
          _is.getType<_i74n8aud.Room>,
          _is.getType<_iwgi23nq.RoomException>,
          _is.getType<_iut5ah7w.RoomStatus>,
          _is.getType<_iq7ziw5h.User>,
          _is.getType<_ir5lp26h.UserException>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_iq93n39m.GameMode?>,
          _is.getType<_ide2h629.GamePhase?>,
          _is.getType<_i5weu4zp.Lobby?>,
          _is.getType<_id5q07gg.Player?>,
          _is.getType<_i0i5sb8w.PlayerRole?>,
          _is.getType<_i74n8aud.Room?>,
          _is.getType<_iwgi23nq.RoomException?>,
          _is.getType<_iut5ah7w.RoomStatus?>,
          _is.getType<_iq7ziw5h.User?>,
          _is.getType<_ir5lp26h.UserException?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<List<_id5q07gg.Player>>,
          _is.getType<List<_id5q07gg.Player>?>,
          _is.getType<List<_i2aa8aqw.Player>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'GameMode',
          'GamePhase',
          'Lobby',
          'Player',
          'PlayerRole',
          'Room',
          'RoomException',
          'RoomStatus',
          'User',
          'UserException',
          'Greeting',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'app_user',
      dartName: 'User',
      schema: 'public',
      module: 'hide_and_seek',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'username',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'app_user_username_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'username',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'player',
      dartName: 'Player',
      schema: 'public',
      module: 'hide_and_seek',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'isHost',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:PlayerRole?',
        ),
        _isp.ColumnDefinition(
          name: 'modeVote',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:GameMode?',
        ),
        _isp.ColumnDefinition(
          name: 'headStartVoteSeconds',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'hidingTimeVote',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'player_fk_0',
          columns: ['userId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'player_fk_1',
          columns: ['roomId'],
          referenceTable: 'room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'player_user_room_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'room',
      dartName: 'Room',
      schema: 'public',
      module: 'hide_and_seek',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'joinCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RoomStatus',
          columnDefault: '\'waiting\'',
        ),
        _isp.ColumnDefinition(
          name: 'gameMode',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:GameMode?',
        ),
        _isp.ColumnDefinition(
          name: 'headStartSeconds',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'hidingTimeMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'hidingEndsAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'huntEndsAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'endedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'room_join_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'joinCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iq93n39m.GameMode) {
      return _iq93n39m.GameMode.fromJson(data) as T;
    }
    if (t == _ide2h629.GamePhase) {
      return _ide2h629.GamePhase.fromJson(data) as T;
    }
    if (t == _i5weu4zp.Lobby) {
      return _i5weu4zp.Lobby.fromJson(data) as T;
    }
    if (t == _id5q07gg.Player) {
      return _id5q07gg.Player.fromJson(data) as T;
    }
    if (t == _i0i5sb8w.PlayerRole) {
      return _i0i5sb8w.PlayerRole.fromJson(data) as T;
    }
    if (t == _i74n8aud.Room) {
      return _i74n8aud.Room.fromJson(data) as T;
    }
    if (t == _iwgi23nq.RoomException) {
      return _iwgi23nq.RoomException.fromJson(data) as T;
    }
    if (t == _iut5ah7w.RoomStatus) {
      return _iut5ah7w.RoomStatus.fromJson(data) as T;
    }
    if (t == _iq7ziw5h.User) {
      return _iq7ziw5h.User.fromJson(data) as T;
    }
    if (t == _ir5lp26h.UserException) {
      return _ir5lp26h.UserException.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _is.getType<_iq93n39m.GameMode?>()) {
      return (data != null ? _iq93n39m.GameMode.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ide2h629.GamePhase?>()) {
      return (data != null ? _ide2h629.GamePhase.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5weu4zp.Lobby?>()) {
      return (data != null ? _i5weu4zp.Lobby.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_id5q07gg.Player?>()) {
      return (data != null ? _id5q07gg.Player.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0i5sb8w.PlayerRole?>()) {
      return (data != null ? _i0i5sb8w.PlayerRole.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i74n8aud.Room?>()) {
      return (data != null ? _i74n8aud.Room.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwgi23nq.RoomException?>()) {
      return (data != null ? _iwgi23nq.RoomException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iut5ah7w.RoomStatus?>()) {
      return (data != null ? _iut5ah7w.RoomStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iq7ziw5h.User?>()) {
      return (data != null ? _iq7ziw5h.User.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ir5lp26h.UserException?>()) {
      return (data != null ? _ir5lp26h.UserException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == List<_id5q07gg.Player>) {
      return (data as List)
              .map((e) => deserialize<_id5q07gg.Player>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<_id5q07gg.Player>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_id5q07gg.Player>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i2aa8aqw.Player>) {
      return (data as List)
              .map((e) => deserialize<_i2aa8aqw.Player>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iq93n39m.GameMode => 'GameMode',
      _ide2h629.GamePhase => 'GamePhase',
      _i5weu4zp.Lobby => 'Lobby',
      _id5q07gg.Player => 'Player',
      _i0i5sb8w.PlayerRole => 'PlayerRole',
      _i74n8aud.Room => 'Room',
      _iwgi23nq.RoomException => 'RoomException',
      _iut5ah7w.RoomStatus => 'RoomStatus',
      _iq7ziw5h.User => 'User',
      _ir5lp26h.UserException => 'UserException',
      _izw8z7ou.Greeting => 'Greeting',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'hide_and_seek.',
        '',
      );
    }

    switch (data) {
      case _iq93n39m.GameMode():
        return 'GameMode';
      case _ide2h629.GamePhase():
        return 'GamePhase';
      case _i5weu4zp.Lobby():
        return 'Lobby';
      case _id5q07gg.Player():
        return 'Player';
      case _i0i5sb8w.PlayerRole():
        return 'PlayerRole';
      case _i74n8aud.Room():
        return 'Room';
      case _iwgi23nq.RoomException():
        return 'RoomException';
      case _iut5ah7w.RoomStatus():
        return 'RoomStatus';
      case _iq7ziw5h.User():
        return 'User';
      case _ir5lp26h.UserException():
        return 'UserException';
      case _izw8z7ou.Greeting():
        return 'Greeting';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'GameMode') {
      return deserialize<_iq93n39m.GameMode>(data['data']);
    }
    if (dataClassName == 'GamePhase') {
      return deserialize<_ide2h629.GamePhase>(data['data']);
    }
    if (dataClassName == 'Lobby') {
      return deserialize<_i5weu4zp.Lobby>(data['data']);
    }
    if (dataClassName == 'Player') {
      return deserialize<_id5q07gg.Player>(data['data']);
    }
    if (dataClassName == 'PlayerRole') {
      return deserialize<_i0i5sb8w.PlayerRole>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_i74n8aud.Room>(data['data']);
    }
    if (dataClassName == 'RoomException') {
      return deserialize<_iwgi23nq.RoomException>(data['data']);
    }
    if (dataClassName == 'RoomStatus') {
      return deserialize<_iut5ah7w.RoomStatus>(data['data']);
    }
    if (dataClassName == 'User') {
      return deserialize<_iq7ziw5h.User>(data['data']);
    }
    if (dataClassName == 'UserException') {
      return deserialize<_ir5lp26h.UserException>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('hide_and_seek', this);
    _iacs.Protocol().registerHostProtocol('hide_and_seek', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _id5q07gg.Player:
        return _id5q07gg.Player.t;
      case _i74n8aud.Room:
        return _i74n8aud.Room.t;
      case _iq7ziw5h.User:
        return _iq7ziw5h.User.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'hide_and_seek';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
