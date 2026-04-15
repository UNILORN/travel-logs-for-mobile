class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;

  String get emailLower => email.toLowerCase();

  Map<String, Object?> toDocument() {
    return {
      'uid': uid,
      'email': email,
      'emailLower': emailLower,
      'displayName': displayName,
      'photoUrl': photoUrl,
    };
  }
}
