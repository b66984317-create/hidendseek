import 'dart:async';

import 'package:hide_and_seek_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Room endpoint', (sessionBuilder, endpoints) {
    final session = sessionBuilder.build();

    Future<User> user(String name) =>
        endpoints.user.claimUsername(sessionBuilder, name);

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
          12,
        );
        expect(
          await updates.moveNext().timeout(const Duration(seconds: 5)),
          isTrue,
        );
        expect(updates.current.players.first.modeVote, GameMode.zombie);
        expect(updates.current.players.first.hidingTimeVote, 12);
      } finally {
        await updates.cancel();
      }
    });

    test('rejects invalid times and votes from non-players', () async {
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
            invalidTime,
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
      await endpoints.room.submitVote(
        sessionBuilder,
        room.joinCode,
        alice.id!,
        GameMode.simple,
        3,
      );
      await endpoints.room.submitVote(
        sessionBuilder,
        room.joinCode,
        bob.id!,
        GameMode.unlimited,
        5,
      );

      final started = await endpoints.room.startGame(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );

      expect(started.gameMode, anyOf(GameMode.simple, GameMode.unlimited));
    });

    test('defaults to Simple and one minute when nobody votes', () async {
      final alice = await user('no-vote-host');
      final bob = await user('no-vote-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);

      final started = await endpoints.room.startGame(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );

      expect(started.gameMode, GameMode.simple);
      expect(started.hidingTimeMinutes, 1);
      expect(started.phase, GamePhase.hiding);
      expect(
        started.players.where((p) => p.role == PlayerRole.chaser),
        hasLength(1),
      );
    });

    test('Unlimited has no hunt deadline or hunting countdown', () async {
      final alice = await user('unlimited-host');
      final bob = await user('unlimited-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await endpoints.room.submitVote(
        sessionBuilder,
        room.joinCode,
        alice.id!,
        GameMode.unlimited,
        1,
      );
      await endpoints.room.submitVote(
        sessionBuilder,
        room.joinCode,
        bob.id!,
        GameMode.unlimited,
        1,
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

    test('averages hiding votes and rounds half up', () async {
      final alice = await user('average-host');
      final bob = await user('average-guest');
      final room = await endpoints.room.createRoom(sessionBuilder, alice.id!);
      await endpoints.room.joinRoom(sessionBuilder, room.joinCode, bob.id!);
      await endpoints.room.submitVote(
        sessionBuilder,
        room.joinCode,
        alice.id!,
        GameMode.simple,
        3,
      );
      await endpoints.room.submitVote(
        sessionBuilder,
        room.joinCode,
        bob.id!,
        GameMode.simple,
        4,
      );

      final started = await endpoints.room.startGame(
        sessionBuilder,
        room.joinCode,
        alice.id!,
      );
      expect(started.hidingTimeMinutes, 4);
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
        await endpoints.room.submitVote(
          sessionBuilder,
          room.joinCode,
          alice.id!,
          GameMode.simple,
          4,
        );
        await endpoints.room.submitVote(
          sessionBuilder,
          room.joinCode,
          alice.id!,
          GameMode.zombie,
          4,
        );
        await endpoints.room.submitVote(
          sessionBuilder,
          room.joinCode,
          bob.id!,
          GameMode.unlimited,
          4,
        );
        await endpoints.room.submitVote(
          sessionBuilder,
          room.joinCode,
          charlie.id!,
          GameMode.unlimited,
          4,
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
        await endpoints.room.startGame(
          sessionBuilder,
          room.joinCode,
          alice.id!,
        );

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
