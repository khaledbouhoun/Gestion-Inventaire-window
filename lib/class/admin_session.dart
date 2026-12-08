/// The administrator logged in on this back-office, with their personal
/// Sanctum token (Authorization: Bearer). Kept in memory only: the
/// back-office asks for the password at each start.
class AdminSession {
  AdminSession._();

  static String? token;
  static int? usrNo;
  static String? usrNom;

  /// Called when the server refuses the token (expired / revoked).
  static void Function()? onExpired;

  static bool get isLoggedIn => (token ?? '').isNotEmpty;

  static void clear() {
    token = null;
    usrNo = null;
    usrNom = null;
  }

  /// Answer of the server meaning "log in again".
  static bool isSessionRejected(int statusCode, dynamic body) =>
      statusCode == 401 && body is Map && (body['code'] == 'invalid_token' || body['code'] == 'token_required');
}
