import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for creating, joining, and inspecting multiplayer game rooms.
class RoomEndpoint extends Endpoint {
  static const int _joinCodeLength = 6;
  static const int _maxCodeAttempts = 10;
  static const String _joinCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final math.Random _random = math.Random.secure();

  /// Creates a new waiting room with a unique 6-character join code and adds
  /// the host player.
  Future<Room> createRoom(Session session, int userId) async {
    final room = await session.db.transaction((tx) async {
      final user = await User.db.findById(session, userId, transaction: tx);
      if (user == null) {
        throw UserException(message: 'User was not found.');
      }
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
          userId: user.id!,
          roomId: room.id!,
          isHost: true,
        ),
        transaction: tx,
      );

      return room.copyWith(players: [hostPlayer.copyWith(user: user)]);
    });
    await _publishLobby(session, room.joinCode);
    return room;
  }

  /// Adds a player to an existing waiting room.
  Future<Player> joinRoom(Session session, String joinCode, int userId) async {
    final normalizedCode = _normalizeJoinCode(joinCode);
    final user = await User.db.findById(session, userId);
    if (user == null) {
      throw UserException(message: 'User was not found.');
    }

    final player = await session.db.transaction((tx) async {
      final found = await _findRoomOrThrow(
        session,
        normalizedCode,
        transaction: tx,
      );
      await Room.db.lockRows(
        session,
        where: (t) => t.id.equals(found.id!),
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      final room = await Room.db.findById(
        session,
        found.id!,
        transaction: tx,
      );
      if (room == null || room.status != RoomStatus.waiting) {
        throw RoomException(message: 'This room is no longer open.');
      }

      final existingPlayer = await Player.db.findFirstRow(
        session,
        where: (t) => t.roomId.equals(room.id!) & t.userId.equals(userId),
        transaction: tx,
      );
      if (existingPlayer != null) return existingPlayer;

      final players = await Player.db.find(
        session,
        where: (t) => t.roomId.equals(room.id!),
        transaction: tx,
      );
      if (players.length >= 50) {
        throw RoomException(message: 'This room is full (50 players).');
      }

      return Player.db.insertRow(
        session,
        Player(userId: user.id!, roomId: room.id!, isHost: false),
        transaction: tx,
      );
    });
    await _publishLobby(session, normalizedCode);
    return player.copyWith(user: user);
  }

  /// Saves both of the player's latest votes while the room is in the lobby.
  Future<Lobby> submitVote(
    Session session,
    String joinCode,
    int userId,
    GameMode mode,
    int hidingTimeMinutes,
  ) async {
    if (hidingTimeMinutes < 1 || hidingTimeMinutes > 60) {
      throw RoomException(message: 'Hiding time must be from 1 to 60 minutes.');
    }
    final code = _normalizeJoinCode(joinCode);

    await session.db.transaction((tx) async {
      final found = await _findRoomOrThrow(session, code, transaction: tx);
      await Room.db.lockRows(
        session,
        where: (t) => t.id.equals(found.id!),
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      final room = await Room.db.findById(
        session,
        found.id!,
        transaction: tx,
      );
      if (room == null || room.status != RoomStatus.waiting) {
        throw RoomException(message: 'Voting has ended for this room.');
      }
      final player = await Player.db.findFirstRow(
        session,
        where: (t) => t.roomId.equals(room.id!) & t.userId.equals(userId),
        transaction: tx,
      );
      if (player == null) {
        throw RoomException(message: 'Only room players can vote.');
      }
      await Player.db.updateRow(
        session,
        player.copyWith(modeVote: mode, hidingTimeVote: hidingTimeMinutes),
        transaction: tx,
      );
    });

    final lobby = await _loadLobby(session, code);
    await session.messages.postMessage(_lobbyChannel(code), lobby);
    return lobby;
  }

  /// Starts the game after validating the host, player count, and room state.
  Future<Lobby> startGame(
    Session session,
    String joinCode,
    int userId,
  ) async {
    final code = _normalizeJoinCode(joinCode);
    await session.db.transaction((tx) async {
      final found = await _findRoomOrThrow(session, code, transaction: tx);
      await Room.db.lockRows(
        session,
        where: (t) => t.id.equals(found.id!),
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      final room = await Room.db.findById(
        session,
        found.id!,
        transaction: tx,
      );
      if (room == null || room.status != RoomStatus.waiting) {
        throw RoomException(message: 'This room has already started.');
      }

      final players = await Player.db.find(
        session,
        where: (t) => t.roomId.equals(room.id!),
        orderBy: (t) => t.id,
        transaction: tx,
      );
      final caller = players.where((player) => player.userId == userId);
      if (caller.isEmpty || !caller.first.isHost) {
        throw RoomException(message: 'Only the host can start this room.');
      }
      if (players.length < 2) {
        throw RoomException(message: 'At least 2 players are required.');
      }

      final mode = _chooseMode(players);
      final timeVotes = players
          .map((player) => player.hidingTimeVote)
          .whereType<int>()
          .toList();
      final hidingMinutes = timeVotes.isEmpty
          ? 1
          : (timeVotes.reduce((a, b) => a + b) / timeVotes.length).round();
      final now = DateTime.now().toUtc();
      final hidingEndsAt = now.add(Duration(minutes: hidingMinutes));
      final huntEndsAt = mode == GameMode.unlimited
          ? null
          : hidingEndsAt.add(const Duration(minutes: 10));
      final chaserIndex = _random.nextInt(players.length);

      await Room.db.updateRow(
        session,
        room.copyWith(
          status: RoomStatus.playing,
          gameMode: mode,
          hidingTimeMinutes: hidingMinutes,
          startedAt: now,
          hidingEndsAt: hidingEndsAt,
          huntEndsAt: huntEndsAt,
        ),
        transaction: tx,
      );
      for (var i = 0; i < players.length; i++) {
        await Player.db.updateRow(
          session,
          players[i].copyWith(
            role: i == chaserIndex ? PlayerRole.chaser : PlayerRole.hider,
          ),
          transaction: tx,
        );
      }
    });

    final lobby = await _loadLobby(session, code);
    await session.messages.postMessage(_lobbyChannel(code), lobby);
    return lobby;
  }

  /// Returns the server-calculated phase and remaining time for a room member.
  Future<Lobby> getGameState(
    Session session,
    String joinCode,
    int userId,
  ) async {
    final code = _normalizeJoinCode(joinCode);
    final room = await _findRoomOrThrow(session, code);
    final player = await Player.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(room.id!) & t.userId.equals(userId),
    );
    if (player == null) {
      throw RoomException(message: 'Only room players can view game state.');
    }
    return _loadLobby(session, code);
  }

  /// Returns all players in the room identified by [joinCode].
  Future<List<Player>> listPlayers(Session session, String joinCode) async {
    final normalizedCode = _normalizeJoinCode(joinCode);
    final room = await _findRoomOrThrow(session, normalizedCode);

    return Player.db.find(
      session,
      include: Player.include(user: User.include()),
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.id,
    );
  }

  /// Streams an initial lobby snapshot and every subsequent room update.
  Stream<Lobby> watchLobby(Session session, String joinCode) async* {
    final code = _normalizeJoinCode(joinCode);
    await _findRoomOrThrow(session, code);
    final updates = session.messages.createStream<Lobby>(_lobbyChannel(code));
    yield await _loadLobby(session, code);
    await for (final lobby in updates) {
      yield lobby;
    }
  }

  Future<Lobby> _loadLobby(Session session, String code) async {
    var room = await _findRoomOrThrow(session, code);
    final now = DateTime.now().toUtc();
    if (room.status == RoomStatus.playing &&
        room.huntEndsAt != null &&
        !now.isBefore(room.huntEndsAt!)) {
      await session.db.transaction((tx) async {
        await Room.db.lockRows(
          session,
          where: (t) => t.id.equals(room.id!),
          lockMode: LockMode.forUpdate,
          transaction: tx,
        );
        final current = await Room.db.findById(
          session,
          room.id!,
          transaction: tx,
        );
        if (current?.status == RoomStatus.playing &&
            current?.huntEndsAt != null &&
            !now.isBefore(current!.huntEndsAt!)) {
          room = await Room.db.updateRow(
            session,
            current.copyWith(
              status: RoomStatus.finished,
              endedAt: current.huntEndsAt,
            ),
            transaction: tx,
          );
        }
      });
      room = await _findRoomOrThrow(session, code);
    }
    final players = await Player.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.id,
      include: Player.include(user: User.include()),
    );
    final phase = _phaseFor(room, now);
    final deadline = switch (phase) {
      GamePhase.hiding => room.hidingEndsAt,
      GamePhase.hunting => room.huntEndsAt,
      _ => null,
    };
    final secondsRemaining = deadline == null
        ? null
        : math.max(0, deadline.difference(now).inSeconds).toInt();
    return Lobby(
      joinCode: room.joinCode,
      status: room.status,
      phase: phase,
      gameMode: room.gameMode,
      hidingTimeMinutes: room.hidingTimeMinutes,
      secondsRemaining: secondsRemaining,
      serverTime: now,
      players: players,
    );
  }

  GameMode _chooseMode(List<Player> players) {
    final counts = <GameMode, int>{for (final mode in GameMode.values) mode: 0};
    for (final player in players) {
      final vote = player.modeVote;
      if (vote != null) counts[vote] = counts[vote]! + 1;
    }
    final highest = counts.values.fold<int>(0, math.max);
    if (highest == 0) return GameMode.simple;
    final tied = counts.entries
        .where((entry) => entry.value == highest)
        .map((entry) => entry.key)
        .toList();
    return tied[_random.nextInt(tied.length)];
  }

  GamePhase _phaseFor(Room room, DateTime now) {
    if (room.status == RoomStatus.finished) return GamePhase.finished;
    if (room.status != RoomStatus.playing) return GamePhase.lobby;
    if (room.hidingEndsAt != null && now.isBefore(room.hidingEndsAt!)) {
      return GamePhase.hiding;
    }
    if (room.huntEndsAt == null || now.isBefore(room.huntEndsAt!)) {
      return GamePhase.hunting;
    }
    return GamePhase.finished;
  }

  Future<void> _publishLobby(Session session, String code) async {
    final lobby = await _loadLobby(session, code);
    await session.messages.postMessage(_lobbyChannel(code), lobby);
  }

  String _lobbyChannel(String code) => 'lobby-${code.toUpperCase()}';

  String _normalizeJoinCode(String joinCode) {
    final normalized = joinCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw RoomException(message: 'Join code cannot be empty.');
    }
    return normalized;
  }

  Future<Room> _findRoomOrThrow(
    Session session,
    String normalizedCode, {
    Transaction? transaction,
  }) async {
    final room = await Room.db.findFirstRow(
      session,
      where: (t) => t.joinCode.equals(normalizedCode),
      transaction: transaction,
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
