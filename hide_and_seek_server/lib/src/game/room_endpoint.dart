import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for creating, joining, and inspecting multiplayer game rooms.
class RoomEndpoint extends Endpoint {
  static const int _joinCodeLength = 6;
  static const int _maxCodeAttempts = 10;
  static const String _joinCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _random = Random.secure();

  /// Creates a new waiting room with a unique 6-character join code and adds
  /// the host player.
  Future<Room> createRoom(Session session, String hostName) async {
    final trimmedHostName = _requireNonEmpty(hostName, 'Host name');

    return session.db.transaction((tx) async {
      final joinCode = await _generateUniqueJoinCode(session, transaction: tx);

      final room = await Room.db.insertRow(
        session,
        Room(
          joinCode: joinCode,
          status: RoomStatus.waiting,
          createdAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );

      final hostPlayer = await Player.db.insertRow(
        session,
        Player(
          name: trimmedHostName,
          roomId: room.id!,
          isHost: true,
        ),
        transaction: tx,
      );

      return room.copyWith(players: [hostPlayer]);
    });
  }

  /// Adds a player to an existing room if the room is currently waiting.
  Future<Player> joinRoom(
    Session session,
    String joinCode,
    String playerName,
  ) async {
    final normalizedCode = _normalizeJoinCode(joinCode);
    final trimmedPlayerName = _requireNonEmpty(playerName, 'Player name');

    final room = await _findRoomOrThrow(session, normalizedCode);
    if (room.status != RoomStatus.waiting) {
      throw RoomException(
        message:
            'Cannot join room "$normalizedCode" because it is ${room.status.name}.',
      );
    }

    return Player.db.insertRow(
      session,
      Player(
        name: trimmedPlayerName,
        roomId: room.id!,
        isHost: false,
      ),
    );
  }

  /// Returns all players in the room identified by [joinCode].
  Future<List<Player>> listPlayers(Session session, String joinCode) async {
    final normalizedCode = _normalizeJoinCode(joinCode);
    final room = await _findRoomOrThrow(session, normalizedCode);

    return Player.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.id,
    );
  }

  String _requireNonEmpty(String value, String fieldLabel) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw RoomException(message: '$fieldLabel cannot be empty.');
    }
    return trimmed;
  }

  String _normalizeJoinCode(String joinCode) {
    final normalized = joinCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw RoomException(message: 'Join code cannot be empty.');
    }
    return normalized;
  }

  Future<Room> _findRoomOrThrow(Session session, String normalizedCode) async {
    final room = await Room.db.findFirstRow(
      session,
      where: (t) => t.joinCode.equals(normalizedCode),
    );
    if (room == null) {
      throw RoomException(
        message: 'Room with join code "$normalizedCode" was not found.',
      );
    }
    return room;
  }

  Future<String> _generateUniqueJoinCode(
    Session session, {
    Transaction? transaction,
  }) async {
    for (var attempt = 0; attempt < _maxCodeAttempts; attempt++) {
      final code = List.generate(
        _joinCodeLength,
        (_) => _joinCodeAlphabet[_random.nextInt(_joinCodeAlphabet.length)],
      ).join();

      final existing = await Room.db.findFirstRow(
        session,
        where: (t) => t.joinCode.equals(code),
        transaction: transaction,
      );
      if (existing == null) {
        return code;
      }
    }

    throw RoomException(
      message: 'Failed to generate a unique room join code. Please try again.',
    );
  }
}
