/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:hide_and_seek_client/src/protocol/protocol.dart' as _ixol9uz8;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../game/game_mode.dart' as _in8sp60c;
import '../game/game_phase.dart' as _if0vmkzi;
import '../game/player.dart' as _ibfaeedy;
import '../game/room_status.dart' as _ir0hoo7j;

/// A live snapshot of who is currently in a room.
abstract class Lobby
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Lobby._({
    required this.joinCode,
    required this.status,
    required this.phase,
    this.gameMode,
    this.hidingTimeMinutes,
    this.headStartSeconds,
    this.secondsRemaining,
    required this.serverTime,
    required this.players,
  });

  factory Lobby({
    required String joinCode,
    required _ir0hoo7j.RoomStatus status,
    required _if0vmkzi.GamePhase phase,
    _in8sp60c.GameMode? gameMode,
    int? hidingTimeMinutes,
    int? headStartSeconds,
    int? secondsRemaining,
    required DateTime serverTime,
    required List<_ibfaeedy.Player> players,
  }) = _LobbyImpl;

  factory Lobby.fromJson(Map<String, dynamic> jsonSerialization) {
    return Lobby(
      joinCode: jsonSerialization['joinCode'] as String,
      status: _ir0hoo7j.RoomStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      phase: _if0vmkzi.GamePhase.fromJson(
        (jsonSerialization['phase'] as String),
      ),
      gameMode: jsonSerialization['gameMode'] == null
          ? null
          : _in8sp60c.GameMode.fromJson(
              (jsonSerialization['gameMode'] as String),
            ),
      hidingTimeMinutes: jsonSerialization['hidingTimeMinutes'] as int?,
      headStartSeconds: jsonSerialization['headStartSeconds'] as int?,
      secondsRemaining: jsonSerialization['secondsRemaining'] as int?,
      serverTime: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['serverTime'],
      ),
      players: _ixol9uz8.Protocol().deserialize<List<_ibfaeedy.Player>>(
        jsonSerialization['players'],
      ),
    );
  }

  /// Join code for the room.
  String joinCode;

  /// Current room lifecycle status.
  _ir0hoo7j.RoomStatus status;

  /// Current server-calculated game phase.
  _if0vmkzi.GamePhase phase;

  /// Chosen game mode after the host starts.
  _in8sp60c.GameMode? gameMode;

  /// Chosen hiders' time in minutes.
  int? hidingTimeMinutes;

  /// Chosen head start in seconds.
  int? headStartSeconds;

  /// Seconds remaining in the active timed phase.
  int? secondsRemaining;

  /// Current server time used for the snapshot.
  DateTime serverTime;

  /// Players in the room, including the host, oldest membership first.
  List<_ibfaeedy.Player> players;

  /// Returns a shallow copy of this [Lobby]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Lobby copyWith({
    String? joinCode,
    _ir0hoo7j.RoomStatus? status,
    _if0vmkzi.GamePhase? phase,
    _in8sp60c.GameMode? gameMode,
    int? hidingTimeMinutes,
    int? headStartSeconds,
    int? secondsRemaining,
    DateTime? serverTime,
    List<_ibfaeedy.Player>? players,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Lobby',
      'joinCode': joinCode,
      'status': status.toJson(),
      'phase': phase.toJson(),
      if (gameMode != null) 'gameMode': gameMode?.toJson(),
      if (hidingTimeMinutes != null) 'hidingTimeMinutes': hidingTimeMinutes,
      if (headStartSeconds != null) 'headStartSeconds': headStartSeconds,
      if (secondsRemaining != null) 'secondsRemaining': secondsRemaining,
      'serverTime': serverTime.toJson(),
      'players': players.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Lobby',
      'joinCode': joinCode,
      'status': status.toJson(),
      'phase': phase.toJson(),
      if (gameMode != null) 'gameMode': gameMode?.toJson(),
      if (hidingTimeMinutes != null) 'hidingTimeMinutes': hidingTimeMinutes,
      if (headStartSeconds != null) 'headStartSeconds': headStartSeconds,
      if (secondsRemaining != null) 'secondsRemaining': secondsRemaining,
      'serverTime': serverTime.toJson(),
      'players': players.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LobbyImpl extends Lobby {
  _LobbyImpl({
    required String joinCode,
    required _ir0hoo7j.RoomStatus status,
    required _if0vmkzi.GamePhase phase,
    _in8sp60c.GameMode? gameMode,
    int? hidingTimeMinutes,
    int? headStartSeconds,
    int? secondsRemaining,
    required DateTime serverTime,
    required List<_ibfaeedy.Player> players,
  }) : super._(
         joinCode: joinCode,
         status: status,
         phase: phase,
         gameMode: gameMode,
         hidingTimeMinutes: hidingTimeMinutes,
         headStartSeconds: headStartSeconds,
         secondsRemaining: secondsRemaining,
         serverTime: serverTime,
         players: players,
       );

  /// Returns a shallow copy of this [Lobby]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Lobby copyWith({
    String? joinCode,
    _ir0hoo7j.RoomStatus? status,
    _if0vmkzi.GamePhase? phase,
    Object? gameMode = _Undefined,
    Object? hidingTimeMinutes = _Undefined,
    Object? headStartSeconds = _Undefined,
    Object? secondsRemaining = _Undefined,
    DateTime? serverTime,
    List<_ibfaeedy.Player>? players,
  }) {
    return Lobby(
      joinCode: joinCode ?? this.joinCode,
      status: status ?? this.status,
      phase: phase ?? this.phase,
      gameMode: gameMode is _in8sp60c.GameMode? ? gameMode : this.gameMode,
      hidingTimeMinutes: hidingTimeMinutes is int?
          ? hidingTimeMinutes
          : this.hidingTimeMinutes,
      headStartSeconds: headStartSeconds is int?
          ? headStartSeconds
          : this.headStartSeconds,
      secondsRemaining: secondsRemaining is int?
          ? secondsRemaining
          : this.secondsRemaining,
      serverTime: serverTime ?? this.serverTime,
      players: players ?? this.players.map((e0) => e0.copyWith()).toList(),
    );
  }
}
