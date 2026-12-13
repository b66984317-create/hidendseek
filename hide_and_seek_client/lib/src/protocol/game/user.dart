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

/// A player account identified only by a unique username.
abstract class User
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  User._({
    this.id,
    required this.username,
    DateTime? createdAt,
    this.players,
  }) : createdAt = createdAt ?? DateTime.now();

  factory User({
    int? id,
    required String username,
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players,
  }) = _UserImpl;

  factory User.fromJson(Map<String, dynamic> jsonSerialization) {
    return User(
      id: jsonSerialization['id'] as int?,
      username: jsonSerialization['username'] as String,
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

  /// Unique name chosen by the player. Stored trimmed.
  String username;

  /// When this username was claimed.
  DateTime createdAt;

  /// Room memberships for this account.
  List<_ibfaeedy.Player>? players;

  /// Returns a shallow copy of this [User]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  User copyWith({
    int? id,
    String? username,
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players =
        const _isc.$UndefinedList<_ibfaeedy.Player>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'User',
      if (id != null) 'id': id,
      'username': username,
      'createdAt': createdAt.toJson(),
      if (players != null)
        'players': players?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'User',
      if (id != null) 'id': id,
      'username': username,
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

class _UserImpl extends User {
  _UserImpl({
    int? id,
    required String username,
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players,
  }) : super._(
         id: id,
         username: username,
         createdAt: createdAt,
         players: players,
       );

  /// Returns a shallow copy of this [User]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  User copyWith({
    Object? id = _Undefined,
    String? username,
    DateTime? createdAt,
    List<_ibfaeedy.Player>? players =
        const _isc.$UndefinedList<_ibfaeedy.Player>(),
  }) {
    return User(
      id: id is int? ? id : this.id,
      username: username ?? this.username,
      createdAt: createdAt ?? this.createdAt,
      players: players is _isc.UndefinedSentinel
          ? this.players?.map((e0) => e0.copyWith()).toList()
          : players,
    );
  }
}
