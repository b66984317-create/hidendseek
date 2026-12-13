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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Exception thrown when a username cannot be claimed.
abstract class UserException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  UserException._({required this.message});

  factory UserException({required String message}) = _UserExceptionImpl;

  factory UserException.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserException(message: jsonSerialization['message'] as String);
  }

  /// Human-readable error message explaining why the username was rejected.
  String message;

  /// Returns a shallow copy of this [UserException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserException',
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserException',
      'message': message,
    };
  }

  @override
  String toString() {
    return 'UserException(message: $message)';
  }
}

class _UserExceptionImpl extends UserException {
  _UserExceptionImpl({required String message}) : super._(message: message);

  /// Returns a shallow copy of this [UserException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserException copyWith({String? message}) {
    return UserException(message: message ?? this.message);
  }
}
