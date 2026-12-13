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

/// A live snapshot of who is currently in a room.
abstract class Lobby
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Lobby._({
    required this.joinCode,
    required this.players,
  });

  factory Lobby({
    required String joinCode,
    required List<_ibfaeedy.Player> players,
  }) = _LobbyImpl;

  factory Lobby.fromJson(Map<String, dynamic> jsonSerialization) {
    return Lobby(
      joinCode: jsonSerialization['joinCode'] as String,
      players: _ixol9uz8.Protocol().deserialize<List<_ibfaeedy.Player>>(
        jsonSerialization['players'],
      ),
    );
  }

  /// Join code for the room.
  String joinCode;

  /// Players in the room, including the host, oldest membership first.
  List<_ibfaeedy.Player> players;

  /// Returns a shallow copy of this [Lobby]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Lobby copyWith({
    String? joinCode,
    List<_ibfaeedy.Player>? players,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Lobby',
      'joinCode': joinCode,
      'players': players.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Lobby',
      'joinCode': joinCode,
      'players': players.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LobbyImpl extends Lobby {
  _LobbyImpl({
    required String joinCode,
    required List<_ibfaeedy.Player> players,
  }) : super._(
         joinCode: joinCode,
         players: players,
       );

  /// Returns a shallow copy of this [Lobby]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Lobby copyWith({
    String? joinCode,
    List<_ibfaeedy.Player>? players,
  }) {
    return Lobby(
      joinCode: joinCode ?? this.joinCode,
      players: players ?? this.players.map((e0) => e0.copyWith()).toList(),
    );
  }
}
