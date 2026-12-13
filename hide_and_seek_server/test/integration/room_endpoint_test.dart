import 'dart:async';

import 'package:hide_and_seek_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Room endpoint', (sessionBuilder, endpoints) {
    final session = sessionBuilder.build();

    Future<User> user(String name) =>
        endpoints.user.claimUsername(sessionBuilder, name);

    Future<void> castVote(
      String code,
      int userId, {
      GameMode mode = GameMode.simple,
      int headStartSeconds = 20,
      int hidersMinutes = 10,
    }) async {
      await endpoints.room.submitVote(
        sessionBuilder,
        code,
        userId,
        mode,
        headStartSeconds,
        hidersMinutes,
      );
    }

    test('creates a room with a host user', () async {
      final alice = await user('alice');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);

      expect(room.joinCode, matches(RegExp(r'^[A-Z0-9]{6}$')));
      expect(room.status, RoomStatus.waiting);
      expect(room.players, hasLength(1));
      expect(room.players!.single.userId, alice.id);
      expect(room.players!.single.isHost, isTrue);
      final stored = await Room.db.findById(
        session,
        room.id!,
        include: Room.include(
          players: Player.includeList(
            include: Player.include(user: User.include()),
          ),
        ),
      );
      expect(stored!.players!.single.user!.username, 'alice');
    });

    test('creates unique room codes', () async {
      final host = await user('codes-host');
      final codes = <String>{};
      for (var i = 0; i < 5; i++) {
        codes.add(
          (await endpoints.room.createRoom(sessionBuilder, host.id!)).joinCode,
        );
      }
      expect(codes, hasLength(5));
    });

    test('joins by code using the claimed user and lists user names', () async {
      final alice = await user('alice-host');
      final bob = await user('bob');
      final charlie = await user('charlie');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);

      final joined = await endpoints.room.joinRoom(
        sessionBuilder,
        ' ${room.joinCode.toLowerCase()} ',
        bob.id!,
      );
      expect(joined.userId, bob.id);
      expect(joined.isHost, isFalse);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, charlie.id!);

      final players = await endpoints.room.listPlayers(
        sessionBuilder,
        room.joinCode,
      );
      expect(players.map((p) => p.user!.username), [
        'alice-host',
        'bob',
        'charlie',
      ]);
      expect(players.map((p) => p.isHost), [true, false, false]);
    });

    test('streams lobby joins and live vote updates', () async {
      final alice = await user('stream-host');
      final bob = await user('stream-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      final updates = StreamIterator(
        endpoints.room.watchLobby(sessionBuilder, room.joinCode),
      );

      try {
        expect(await updates.moveNext(), isTrue);
        expect(updates.current.players, hasLength(1));
        await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
        expect(
          await updates.moveNext().timeout(const Duration(seconds: 5)),
          isTrue,
        );
        expect(updates.current.players, hasLength(2));
        await endpoints.room.submitVote(
          sessionBuilder,
          room.joinCode,
          alice.id!,
          GameMode.zombie,
          37,
          12,
        );
        expect(
          await updates.moveNext().timeout(const Duration(seconds: 5)),
          isTrue,
        );
        expect(updates.current.players.first.modeVote, GameMode.zombie);
        expect(updates.current.players.first.headStartVoteSeconds, 37);
        expect(updates.current.players.first.hidingTimeVote, 12);
      } finally {
        await updates.cancel();
      }
    });

    test('rejects invalid slider values and votes from non-players', () async {
      final alice = await user('vote-host');
      final bob = await user('vote-guest');
      final outsider = await user('vote-outsider');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);

      for (final invalidTime in [0, 61]) {
        await expectLater(
          endpoints.room.submitVote(
            sessionBuilder,
            room.joinCode,
            alice.id!,
            GameMode.simple,
            20,
            invalidTime,
          ),
          throwsA(isA<RoomException>()),
        );
      }
      for (final invalidHeadStart in [9, 51]) {
        await expectLater(
          endpoints.room.submitVote(
            sessionBuilder,
            room.joinCode,
            alice.id!,
            GameMode.simple,
            invalidHeadStart,
            10,
          ),
          throwsA(isA<RoomException>()),
        );
      }
      await expectLater(
        endpoints.room.submitVote(
          sessionBuilder,
          room.joinCode,
          outsider.id!,
          GameMode.simple,
          20,
          10,
        ),
        throwsA(isA<RoomException>()),
      );
    });

    test('chooses randomly among tied modes', () async {
      final alice = await user('tie-host');
      final bob = await user('tie-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await castVote(
        room.joinCode,
        alice.id!,
        mode: GameMode.simple,
        hidersMinutes: 3,
      );
      await castVote(
        room.joinCode,
        bob.id!,
        mode: GameMode.unlimited,
        hidersMinutes: 5,
      );

      final started = await endpoints.room.startGame(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );

      expect(started.gameMode, anyOf(GameMode.simple, GameMode.unlimited));
    });

    test('cannot start until at least one player submits a vote', () async {
      final alice = await user('no-vote-host');
      final bob = await user('no-vote-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);

      await expectLater(
        endpoints.room.startGame(sessionBuilder, room.joinCode, alice.id!),
        throwsA(isA<RoomException>()),
      );
    });

    test('Unlimited has no hunt deadline or hunting countdown', () async {
      final alice = await user('unlimited-host');
      final bob = await user('unlimited-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await castVote(
        room.joinCode,
        alice.id!,
        mode: GameMode.unlimited,
        hidersMinutes: 1,
      );
      await castVote(
        room.joinCode,
        bob.id!,
        mode: GameMode.unlimited,
        hidersMinutes: 1,
      );
      final started = await endpoints.room.startGame(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );
      expect(started.gameMode, GameMode.unlimited);

      final storedRoom = (await Room.db.findFirstRow(
        session,
        where: (t) => t.joinCode.equals(room.joinCode),
      ))!;
      expect(storedRoom.huntEndsAt, isNull);
      await Room.db.updateRow(
        session,
        storedRoom.copyWith(
          hidingEndsAt: DateTime.now().toUtc().subtract(
            const Duration(seconds: 1),
          ),
        ),
      );
      final hunting = await endpoints.room.getGameState(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );
      expect(hunting.phase, GamePhase.hunting);
      expect(hunting.secondsRemaining, isNull);
    });

    test('averages head start and hiders time and rounds half up', () async {
      final alice = await user('average-host');
      final bob = await user('average-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await castVote(
        room.joinCode,
        alice.id!,
        mode: GameMode.simple,
        headStartSeconds: 10,
        hidersMinutes: 3,
      );
      await castVote(
        room.joinCode,
        bob.id!,
        mode: GameMode.simple,
        headStartSeconds: 11,
        hidersMinutes: 4,
      );

      final started = await endpoints.room.startGame(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );
      expect(started.hidingTimeMinutes, 4);
      expect(started.headStartSeconds, 11);
    });

    test(
      'does not count an earlier vote after the player changes it',
      () async {
        final alice = await user('latest-host');
        final bob = await user('latest-guest');
        final charlie = await user('latest-third');
        final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
        await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
        await endpoints.room.joinRoom(
          sessionBuilder,
          room.joinCode,
          charlie.id!,
        );
        await castVote(
          room.joinCode,
          alice.id!,
          mode: GameMode.simple,
          hidersMinutes: 4,
        );
        await castVote(
          room.joinCode,
          alice.id!,
          mode: GameMode.zombie,
          hidersMinutes: 4,
        );
        await castVote(
          room.joinCode,
          bob.id!,
          mode: GameMode.unlimited,
          hidersMinutes: 4,
        );
        await castVote(
          room.joinCode,
          charlie.id!,
          mode: GameMode.unlimited,
          hidersMinutes: 4,
        );

        final started = await endpoints.room.startGame(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );
        expect(started.gameMode, GameMode.unlimited);
      },
    );

    test('only the host can start the game', () async {
      final alice = await user('host-check');
      final bob = await user('guest-check');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);

      await expectLater(
        endpoints.room.startGame(sessionBuilder, room.joinCode, bob.id!),
        throwsA(isA<RoomException>()),
      );
    });

    test('requires at least two players to start', () async {
      final alice = await user('alone-host');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);

      await expectLater(
        endpoints.room.startGame(sessionBuilder, room.joinCode, alice.id!),
        throwsA(isA<RoomException>()),
      );
    });

    test('cannot start a room twice', () async {
      final alice = await user('double-host');
      final bob = await user('double-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await castVote(room.joinCode, alice.id!, mode: GameMode.simple);
      await endpoints.room.startGame(sessionBuilder, room.joinCode, alice.id!);

      await expectLater(
        endpoints.room.startGame(sessionBuilder, room.joinCode, alice.id!),
        throwsA(isA<RoomException>()),
      );
    });

    test('rejects joining and voting after the game starts', () async {
      final alice = await user('closed-host');
      final bob = await user('closed-guest');
      final lateUser = await user('closed-late');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await castVote(room.joinCode, alice.id!);
      await endpoints.room.startGame(sessionBuilder, room.joinCode, alice.id!);

      await expectLater(
        endpoints.room.joinRoom(sessionBuilder, room.joinCode, lateUser.id!),
        throwsA(isA<RoomException>()),
      );
      await expectLater(
        endpoints.room.submitVote(
          sessionBuilder,
          room.joinCode,
          alice.id!,
          GameMode.zombie,
          20,
          2,
        ),
        throwsA(isA<RoomException>()),
      );
    });

    test(
      'server advances phases from stored timestamps without waiting',
      () async {
        final alice = await user('phase-host');
        final bob = await user('phase-guest');
        final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
        await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
        await castVote(room.joinCode, alice.id!);
        await endpoints.room.startGame(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );

        final headStart = await endpoints.room.getGameState(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );
        expect(headStart.phase, GamePhase.hiding);
        expect(headStart.secondsRemaining, lessThanOrEqualTo(20));

        final now = DateTime.now().toUtc();
        var storedRoom = (await Room.db.findFirstRow(
          session,
          where: (t) => t.joinCode.equals(room.joinCode),
        ))!;
        storedRoom = await Room.db.updateRow(
          session,
          storedRoom.copyWith(
            hidingEndsAt: now.subtract(const Duration(seconds: 1)),
            huntEndsAt: now.add(const Duration(minutes: 1)),
          ),
        );
        final hunting = await endpoints.room.getGameState(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );
        expect(hunting.phase, GamePhase.hunting);
        expect(hunting.secondsRemaining, lessThanOrEqualTo(60));

        final huntDeadline = now.subtract(const Duration(seconds: 1));
        await Room.db.updateRow(
          session,
          storedRoom.copyWith(huntEndsAt: huntDeadline),
        );
        final finished = await endpoints.room.getGameState(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );
        expect(finished.phase, GamePhase.finished);
        expect(finished.status, RoomStatus.finished);
        final finishedRoom = (await Room.db.findFirstRow(
          session,
          where: (t) => t.joinCode.equals(room.joinCode),
        ))!;
        expect(finishedRoom.endedAt, huntDeadline);
      },
    );

    test('rejects users that do not exist', () async {
      await expectLater(
        endpoints.room.createRoom(sessionBuilder, 999999),
        throwsA(isA<UserException>()),
      );
    });

    test(
      'host can replay with the same settings and a new timed round',
      () async {
        final alice = await user('replay-host');
        final bob = await user('replay-guest');
        final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
        await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
        await castVote(
          room.joinCode,
          alice.id!,
          mode: GameMode.zombie,
          headStartSeconds: 30,
          hidersMinutes: 15,
        );
        final firstRound = await endpoints.room.startGame(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );
        final firstStartedAt = (await Room.db.findById(
          session,
          room.id!,
        ))!.startedAt!;
        await Room.db.updateRow(
          session,
          (await Room.db.findById(session, room.id!))!.copyWith(
            status: RoomStatus.finished,
            endedAt: DateTime.now().toUtc(),
          ),
        );

        await expectLater(
          endpoints.room.playAgain(sessionBuilder, room.joinCode, bob.id!),
          throwsA(isA<RoomException>()),
        );
        final replay = await endpoints.room.playAgain(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );
        final replayRoom = (await Room.db.findById(session, room.id!))!;
        expect(replay.status, RoomStatus.playing);
        expect(replay.phase, GamePhase.hiding);
        expect(replay.gameMode, firstRound.gameMode);
        expect(replay.headStartSeconds, 30);
        expect(replay.hidingTimeMinutes, 15);
        expect(replayRoom.startedAt!.isAfter(firstStartedAt), isTrue);
        expect(replayRoom.endedAt, isNull);
        expect(
          replay.players.where((p) => p.role == PlayerRole.chaser),
          hasLength(1),
        );
        expect(replay.players, hasLength(2));
      },
    );

    test('host return resets the room and clears votes for everyone', () async {
      final alice = await user('reset-host');
      final bob = await user('reset-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await castVote(room.joinCode, alice.id!, headStartSeconds: 25);
      await castVote(room.joinCode, bob.id!, headStartSeconds: 35);
      await endpoints.room.startGame(sessionBuilder, room.joinCode, alice.id!);
      final playingRoom = (await Room.db.findById(session, room.id!))!;
      await Room.db.updateRow(
        session,
        playingRoom.copyWith(
          status: RoomStatus.finished,
          endedAt: DateTime.now().toUtc(),
        ),
      );

      final waitingGuest = await endpoints.room.returnToLobby(
        sessionBuilder,
        room.joinCode,
        bob.id!,
      );
      expect(waitingGuest.status, RoomStatus.finished);
      final lobby = await endpoints.room.returnToLobby(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );
      final resetRoom = (await Room.db.findById(session, room.id!))!;
      expect(lobby.status, RoomStatus.waiting);
      expect(lobby.players, hasLength(2));
      expect(resetRoom.gameMode, isNull);
      expect(resetRoom.headStartSeconds, isNull);
      expect(resetRoom.hidingTimeMinutes, isNull);
      expect(resetRoom.startedAt, isNull);
      expect(resetRoom.hidingEndsAt, isNull);
      expect(resetRoom.huntEndsAt, isNull);
      expect(resetRoom.endedAt, isNull);
      for (final player in lobby.players) {
        expect(player.role, isNull);
        expect(player.modeVote, isNull);
        expect(player.headStartVoteSeconds, isNull);
        expect(player.hidingTimeVote, isNull);
      }
    });

    test('rejects empty join codes and unknown rooms', () async {
      final bob = await user('join-code-bob');
      await expectLater(
        endpoints.room.joinRoom(sessionBuilder, ' ', bob.id!),
        throwsA(isA<RoomException>()),
      );
      await expectLater(
        endpoints.room.listPlayers(sessionBuilder, 'NOPE99'),
        throwsA(isA<RoomException>()),
      );
      await expectLater(
        endpoints.room.joinRoom(sessionBuilder, 'NOPE99', bob.id!),
        throwsA(isA<RoomException>()),
      );
      await expectLater(
        endpoints.room.listPlayers(sessionBuilder, ''),
        throwsA(isA<RoomException>()),
      );
    });

    for (final status in [RoomStatus.playing, RoomStatus.finished]) {
      test('rejects joining a ${status.name} room', () async {
        final alice = await user('host-${status.name}');
        final bob = await user('guest-${status.name}');
        final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
        await Room.db.updateRow(session, room.copyWith(status: status));
        await expectLater(
          endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!),
          throwsA(isA<RoomException>()),
        );
      });
    }
  });
}
