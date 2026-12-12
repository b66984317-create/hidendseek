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
import '../game/player.dart' as _ibfaeedy;
import '../game/room_status.dart' as _ir0hoo7j;

/// A multiplayer hide-and-seek game room.
abstract class Room
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Room._({
    this.id,
    required this.joinCode,
    _ir0hoo7j.RoomStatus? status,
    DateTime? createdAt,
    this.players,
  }) : status = status ?? _ir0hoo7j.RoomStatus.waiting,
       createdAt = createdAt ?? DateTime.now();

  factory Room({
    int? id,
    required String joinCode,
    _ir0hoo7j.RoomStatus? status,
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
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players,
  }) : super._(
         id: id,
         joinCode: joinCode,
         status: status,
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
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players =
        const _isc.$UndefinedList<_ibfaeedy.Player>(),
  }) {
    return Room(
      id: id is int? ? id : this.id,
      joinCode: joinCode ?? this.joinCode,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      players: players is _isc.UndefinedSentinel
          ? this.players?.map((e0) => e0.copyWith()).toList()
          : players,
    );
  }
}
