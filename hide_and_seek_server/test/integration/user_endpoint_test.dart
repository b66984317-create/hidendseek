import 'package:hide_and_seek_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given User endpoint', (sessionBuilder, endpoints) {
    test('trims and normalizes a username', () async {
      final user = await endpoints.user.claimUsername(
        sessionBuilder,
        '  Ranger  ',
      );
      expect(user.id, isNotNull);
      expect(user.username, 'ranger');
    });

    test('rejects an empty username', () async {
      await expectLater(
        endpoints.user.claimUsername(sessionBuilder, '   '),
        throwsA(
          isA<UserException>().having(
            (error) => error.message,
            'message',
            contains('empty'),
          ),
        ),
      );
    });

    test('rejects duplicate usernames ignoring case', () async {
      await endpoints.user.claimUsername(sessionBuilder, 'Ranger');
      await expectLater(
        endpoints.user.claimUsername(sessionBuilder, ' ranger '),
        throwsA(
          isA<UserException>().having(
            (error) => error.message,
            'message',
            contains('taken'),
          ),
        ),
      );
    });
  });
}
