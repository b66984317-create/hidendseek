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

    test('streams the initial lobby and live joins', () async {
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
      } finally {
        await updates.cancel();
      }
    });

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
