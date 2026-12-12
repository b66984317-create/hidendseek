import 'package:hide_and_seek_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Room endpoint', (sessionBuilder, endpoints) {
    final session = sessionBuilder.build();

    group('when creating a room', () {
      test(
        'then creates a waiting room with a 6-character join code and host player',
        () async {
          final room = await endpoints.room.createRoom(
            sessionBuilder,
            '  Alice  ',
          );

          expect(room.id, isNotNull);
          expect(room.joinCode, matches(RegExp(r'^[A-Z0-9]{6}$')));
          expect(room.status, RoomStatus.waiting);
          expect(room.players, hasLength(1));

          final host = room.players!.single;
          expect(host.name, 'Alice');
          expect(host.isHost, isTrue);
          expect(host.role, isNull);
          expect(host.roomId, room.id);

          final storedRoom = await Room.db.findById(
            session,
            room.id!,
            include: Room.include(players: Player.includeList()),
          );
          expect(storedRoom, isNotNull);
          expect(storedRoom!.joinCode, room.joinCode);
          expect(storedRoom.players, hasLength(1));
          expect(storedRoom.players!.single.isHost, isTrue);
        },
      );

      test('then generates unique join codes across multiple rooms', () async {
        final codes = <String>{};
        for (var i = 0; i < 5; i++) {
          final room = await endpoints.room.createRoom(
            sessionBuilder,
            'Host $i',
          );
          codes.add(room.joinCode);
        }

        expect(codes, hasLength(5));
      });

      test('then rejects an empty host name with a clear error', () async {
        await expectLater(
          endpoints.room.createRoom(sessionBuilder, '   '),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('Host name cannot be empty'),
            ),
          ),
        );

        expect(await Room.db.find(session), isEmpty);
      });
    });

    group('when joining a room', () {
      test(
        'then adds a non-host player when the room exists and is waiting',
        () async {
          final room = await endpoints.room.createRoom(sessionBuilder, 'Alice');

          final player = await endpoints.room.joinRoom(
            sessionBuilder,
            ' ${room.joinCode.toLowerCase()} ',
            '  Bob  ',
          );

          expect(player.id, isNotNull);
          expect(player.name, 'Bob');
          expect(player.isHost, isFalse);
          expect(player.role, isNull);
          expect(player.roomId, room.id);
        },
      );

      test('then rejects an empty player name with a clear error', () async {
        final room = await endpoints.room.createRoom(sessionBuilder, 'Alice');

        await expectLater(
          endpoints.room.joinRoom(sessionBuilder, room.joinCode, ''),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('Player name cannot be empty'),
            ),
          ),
        );
      });

      test('then rejects an empty join code with a clear error', () async {
        await expectLater(
          endpoints.room.joinRoom(sessionBuilder, '  ', 'Bob'),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('Join code cannot be empty'),
            ),
          ),
        );
      });

      test('then rejects when the room does not exist', () async {
        await expectLater(
          endpoints.room.joinRoom(sessionBuilder, 'ZZZZZZ', 'Bob'),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('was not found'),
            ),
          ),
        );
      });

      test('then rejects when the room is already playing', () async {
        final room = await endpoints.room.createRoom(sessionBuilder, 'Alice');
        await Room.db.updateRow(
          session,
          room.copyWith(status: RoomStatus.playing),
        );

        await expectLater(
          endpoints.room.joinRoom(sessionBuilder, room.joinCode, 'Bob'),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('playing'),
            ),
          ),
        );
      });

      test('then rejects when the room is finished', () async {
        final room = await endpoints.room.createRoom(sessionBuilder, 'Alice');
        await Room.db.updateRow(
          session,
          room.copyWith(status: RoomStatus.finished),
        );

        await expectLater(
          endpoints.room.joinRoom(sessionBuilder, room.joinCode, 'Bob'),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('finished'),
            ),
          ),
        );
      });
    });

    group('when listing players', () {
      test('then returns the host and all joined players in order', () async {
        final room = await endpoints.room.createRoom(sessionBuilder, 'Alice');
        await endpoints.room.joinRoom(sessionBuilder, room.joinCode, 'Bob');
        await endpoints.room.joinRoom(sessionBuilder, room.joinCode, 'Charlie');

        final players = await endpoints.room.listPlayers(
          sessionBuilder,
          room.joinCode.toLowerCase(),
        );

        expect(players.map((p) => p.name), ['Alice', 'Bob', 'Charlie']);
        expect(players.map((p) => p.isHost), [true, false, false]);
      });

      test('then rejects an empty join code with a clear error', () async {
        await expectLater(
          endpoints.room.listPlayers(sessionBuilder, ''),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('Join code cannot be empty'),
            ),
          ),
        );
      });

      test('then rejects when the room does not exist', () async {
        await expectLater(
          endpoints.room.listPlayers(sessionBuilder, 'NOPE99'),
          throwsA(
            isA<RoomException>().having(
              (e) => e.message,
              'message',
              contains('was not found'),
            ),
          ),
        );
      });
    });
  });
}
