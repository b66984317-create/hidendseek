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
import '../game/player.dart' as _ibfaeedy;
import '../game/room_status.dart' as _ir0hoo7j;

/// A multiplayer hide-and-seek game room.
abstract class Room
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      hidingEndsAt: jsonSerialization['hidingEndsAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['hidingEndsAt'],
            ),
      huntEndsAt: jsonSerialization['huntEndsAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['huntEndsAt'],
            ),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      players: jsonSerialization['players'] == null
          ? null
          : _ixol9uz8.Protocol().deserialize<List<_ibfaeedy.Player>>(
              jsonSerialization['players'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Room copyWith({
    int? id,
    String? joinCode,
    _ir0hoo7j.RoomStatus? status,
    _in8sp60c.GameMode? gameMode,
    int? headStartSeconds,
    int? hidingTimeMinutes,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? hidingEndsAt = const _isc.$UndefinedDateTime(),
    DateTime? huntEndsAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players =
        const _isc.$UndefinedList<_ibfaeedy.Player>(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
  @override
  Room copyWith({
    Object? id = _Undefined,
    String? joinCode,
    _ir0hoo7j.RoomStatus? status,
    Object? gameMode = _Undefined,
    Object? headStartSeconds = _Undefined,
    Object? hidingTimeMinutes = _Undefined,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? hidingEndsAt = const _isc.$UndefinedDateTime(),
    DateTime? huntEndsAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players =
        const _isc.$UndefinedList<_ibfaeedy.Player>(),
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
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      hidingEndsAt: hidingEndsAt is _isc.UndefinedSentinel
          ? this.hidingEndsAt
          : hidingEndsAt,
      huntEndsAt: huntEndsAt is _isc.UndefinedSentinel
          ? this.huntEndsAt
          : huntEndsAt,
      endedAt: endedAt is _isc.UndefinedSentinel ? this.endedAt : endedAt,
      createdAt: createdAt ?? this.createdAt,
      players: players is _isc.UndefinedSentinel
          ? this.players?.map((e0) => e0.copyWith()).toList()
          : players,
    );
  }
}
