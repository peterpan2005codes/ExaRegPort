class Credentials {
  Credentials._();

  // Admin email is an identifier, not a password.
  static const String adminEmail = 'exaregport@gmail.com';

  static bool isAdminEmail(String? email) {
    return email?.trim().toLowerCase() == adminEmail.toLowerCase();
  }
}
