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
import 'package:hide_and_seek_client/src/protocol/game/player.dart'
    as _i8rj7god;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_iq93n39m.GameMode>,
          _isc.getType<_ide2h629.GamePhase>,
          _isc.getType<_i5weu4zp.Lobby>,
          _isc.getType<_id5q07gg.Player>,
          _isc.getType<_i0i5sb8w.PlayerRole>,
          _isc.getType<_i74n8aud.Room>,
          _isc.getType<_iwgi23nq.RoomException>,
          _isc.getType<_iut5ah7w.RoomStatus>,
          _isc.getType<_iq7ziw5h.User>,
          _isc.getType<_ir5lp26h.UserException>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_iq93n39m.GameMode?>,
          _isc.getType<_ide2h629.GamePhase?>,
          _isc.getType<_i5weu4zp.Lobby?>,
          _isc.getType<_id5q07gg.Player?>,
          _isc.getType<_i0i5sb8w.PlayerRole?>,
          _isc.getType<_i74n8aud.Room?>,
          _isc.getType<_iwgi23nq.RoomException?>,
          _isc.getType<_iut5ah7w.RoomStatus?>,
          _isc.getType<_iq7ziw5h.User?>,
          _isc.getType<_ir5lp26h.UserException?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<List<_id5q07gg.Player>>,
          _isc.getType<List<_id5q07gg.Player>?>,
          _isc.getType<List<_i8rj7god.Player>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_iq93n39m.GameMode?>()) {
      return (data != null ? _iq93n39m.GameMode.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ide2h629.GamePhase?>()) {
      return (data != null ? _ide2h629.GamePhase.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5weu4zp.Lobby?>()) {
      return (data != null ? _i5weu4zp.Lobby.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_id5q07gg.Player?>()) {
      return (data != null ? _id5q07gg.Player.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0i5sb8w.PlayerRole?>()) {
      return (data != null ? _i0i5sb8w.PlayerRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i74n8aud.Room?>()) {
      return (data != null ? _i74n8aud.Room.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwgi23nq.RoomException?>()) {
      return (data != null ? _iwgi23nq.RoomException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iut5ah7w.RoomStatus?>()) {
      return (data != null ? _iut5ah7w.RoomStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iq7ziw5h.User?>()) {
      return (data != null ? _iq7ziw5h.User.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ir5lp26h.UserException?>()) {
      return (data != null ? _ir5lp26h.UserException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == List<_id5q07gg.Player>) {
      return (data as List)
              .map((e) => deserialize<_id5q07gg.Player>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_id5q07gg.Player>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_id5q07gg.Player>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i8rj7god.Player>) {
      return (data as List)
              .map((e) => deserialize<_i8rj7god.Player>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('hide_and_seek', this);
    _iacc.Protocol().registerHostProtocol('hide_and_seek', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
