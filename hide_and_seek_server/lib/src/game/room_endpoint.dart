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

  /// Saves all three of the player's latest votes while the room is in the lobby.
  Future<Lobby> submitVote(
    Session session,
    String joinCode,
    int userId,
    GameMode mode,
    int headStartSeconds,
    int hidingTimeMinutes,
  ) => _submitVote(
    session,
    joinCode,
    userId,
    mode,
    headStartSeconds,
    hidingTimeMinutes,
  );

  Future<Lobby> _submitVote(
    Session session,
    String joinCode,
    int userId,
    GameMode mode,
    int headStartSeconds,
    int hidingTimeMinutes,
  ) async {
    if (headStartSeconds < 10 || headStartSeconds > 50) {
      throw RoomException(message: 'Head start must be from 10 to 50 seconds.');
    }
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
        player.copyWith(
          modeVote: mode,
          headStartVoteSeconds: headStartSeconds,
          hidingTimeVote: hidingTimeMinutes,
        ),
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

      final voters = players.where(_hasVote).toList();
      if (voters.isEmpty) {
        throw RoomException(message: 'Vote before starting.');
      }

      final mode = _chooseMode(voters);
      final timeVotes = voters
          .map((player) => player.hidingTimeVote)
          .whereType<int>()
          .toList();
      final hidingMinutes = timeVotes.isEmpty
          ? 1
          : (timeVotes.reduce((a, b) => a + b) / timeVotes.length).round();
      final headStartVotes = voters
          .map((player) => player.headStartVoteSeconds)
          .whereType<int>()
          .toList();
      final headStartSeconds =
          (headStartVotes.reduce((a, b) => a + b) / headStartVotes.length)
              .round();
      final now = DateTime.now().toUtc();
      final hidingEndsAt = now.add(Duration(seconds: headStartSeconds));
      final huntEndsAt = mode == GameMode.unlimited
          ? null
          : hidingEndsAt.add(Duration(minutes: hidingMinutes));
      final chaserIndex = _random.nextInt(players.length);

      await Room.db.updateRow(
        session,
        room.copyWith(
          status: RoomStatus.playing,
          gameMode: mode,
          headStartSeconds: headStartSeconds,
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

  /// Starts another round with the same room settings and a new random chaser.
  Future<Lobby> playAgain(Session session, String joinCode, int userId) async {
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
      if (room == null || room.status != RoomStatus.finished) {
        throw RoomException(message: 'Only a finished game can be replayed.');
      }
      final players = await Player.db.find(
        session,
        where: (t) => t.roomId.equals(room.id!),
        orderBy: (t) => t.id,
        transaction: tx,
      );
      final caller = players.where((player) => player.userId == userId);
      if (caller.isEmpty || !caller.first.isHost) {
        throw RoomException(message: 'Only the host can play again.');
      }
      final mode = room.gameMode;
      final headStartSeconds = room.headStartSeconds;
      final hidersMinutes = room.hidingTimeMinutes;
      if (players.length < 2 ||
          mode == null ||
          headStartSeconds == null ||
          hidersMinutes == null) {
        throw RoomException(message: 'This game cannot be restarted.');
      }
      final now = DateTime.now().toUtc();
      final headStartEndsAt = now.add(Duration(seconds: headStartSeconds));
      await Room.db.updateRow(
        session,
        room.copyWith(
          status: RoomStatus.playing,
          startedAt: now,
          hidingEndsAt: headStartEndsAt,
          huntEndsAt: mode == GameMode.unlimited
              ? null
              : headStartEndsAt.add(Duration(minutes: hidersMinutes)),
          endedAt: null,
        ),
        transaction: tx,
      );
      final chaserIndex = _random.nextInt(players.length);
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

  /// Lets a player return to the lobby; only the host resets it for everyone.
  Future<Lobby> returnToLobby(
    Session session,
    String joinCode,
    int userId,
  ) async {
    final code = _normalizeJoinCode(joinCode);
    final found = await _findRoomOrThrow(session, code);
    var reset = false;
    await session.db.transaction((tx) async {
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
      final players = await Player.db.find(
        session,
        where: (t) => t.roomId.equals(found.id!),
        transaction: tx,
      );
      final player = players.where((value) => value.userId == userId);
      if (player.isEmpty) {
        throw RoomException(message: 'Only room players can return.');
      }
      if (room?.status == RoomStatus.waiting) return;
      if (room?.status != RoomStatus.finished) {
        throw RoomException(message: 'The game has not finished yet.');
      }
      if (player.first.isHost) {
        await Room.db.updateRow(
          session,
          room!.copyWith(
            status: RoomStatus.waiting,
            gameMode: null,
            headStartSeconds: null,
            hidingTimeMinutes: null,
            startedAt: null,
            hidingEndsAt: null,
            huntEndsAt: null,
            endedAt: null,
          ),
          transaction: tx,
        );
        for (final value in players) {
          await Player.db.updateRow(
            session,
            value.copyWith(
              role: null,
              modeVote: null,
              headStartVoteSeconds: null,
              hidingTimeVote: null,
            ),
            transaction: tx,
          );
        }
        reset = true;
      }
    });
    final lobby = await _loadLobby(session, code);
    if (reset) await session.messages.postMessage(_lobbyChannel(code), lobby);
    return lobby;
  }

  /// Removes a member from the room and publishes the updated player list.
  Future<void> leaveRoom(Session session, String joinCode, int userId) async {
    final code = _normalizeJoinCode(joinCode);
    final room = await _findRoomOrThrow(session, code);
    final player = await Player.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(room.id!) & t.userId.equals(userId),
    );
    if (player == null) {
      throw RoomException(message: 'Only room players can leave.');
    }
    await Player.db.deleteRow(session, player);
    await _publishLobby(session, code);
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
      headStartSeconds: room.headStartSeconds,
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

  bool _hasVote(Player player) =>
      player.modeVote != null &&
      player.headStartVoteSeconds != null &&
      player.hidingTimeVote != null;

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
