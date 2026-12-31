/// Represents an authenticated LEXIVA user session.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.name,
    required this.email,
  });

  final String uid;
  final String name;
  final String email;

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
      };

  factory AuthUser.fromMap(Map<String, dynamic> map) => AuthUser(
        uid: (map['uid'] ?? '') as String,
        name: (map['name'] ?? '') as String,
        email: (map['email'] ?? '') as String,
      );
}

/// Typed authentication exception with user-friendly error messages.
class AuthException implements Exception {
  const AuthException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}

/// Abstract authentication contract mirroring Firebase Authentication.
///
/// Swap [LocalAuthService] for a `FirebaseAuth` implementation once
/// Firebase project credentials (`google-services.json`) are added.
abstract interface class AuthService {
  Future<AuthUser?> getCurrentUser();

  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}
