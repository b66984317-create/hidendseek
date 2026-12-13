import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class UserEndpoint extends Endpoint {
  Future<User> claimUsername(Session session, String username) async {
    final normalized = username.trim().toLowerCase();
    if (normalized.isEmpty) {
      throw UserException(message: 'Username cannot be empty.');
    }

    try {
      return await User.db.insertRow(
        session,
        User(username: normalized),
      );
    } on DatabaseException {
      throw UserException(message: 'Username is already taken.');
    }
  }
}
