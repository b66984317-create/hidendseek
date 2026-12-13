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
import '../game/player_role.dart' as _i17f1jjo;
import '../game/room.dart' as _idr5g09u;
import '../game/user.dart' as _in0nbgfp;

/// A player participating in a hide-and-seek room.
abstract class Player
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
          : _ixol9uz8.Protocol().deserialize<_in0nbgfp.User>(
              jsonSerialization['user'],
            ),
      roomId: jsonSerialization['roomId'] as int,
      room: jsonSerialization['room'] == null
          ? null
          : _ixol9uz8.Protocol().deserialize<_idr5g09u.Room>(
              jsonSerialization['room'],
            ),
      isHost: jsonSerialization['isHost'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isHost']),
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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

  /// Returns a shallow copy of this [Player]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPlayer$user extends _isc.UndefinedSentinel
    implements _in0nbgfp.User {
  const _UndefinedPlayer$user();
}

class _UndefinedPlayer$room extends _isc.UndefinedSentinel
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
  @_isc.useResult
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
      user: user is _isc.UndefinedSentinel ? this.user?.copyWith() : user,
      roomId: roomId ?? this.roomId,
      room: room is _isc.UndefinedSentinel ? this.room?.copyWith() : room,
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
