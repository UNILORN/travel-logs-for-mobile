class UserDirectoryEntryDto {
  const UserDirectoryEntryDto({
    required this.uid,
    required this.email,
    required this.emailLower,
    required this.displayName,
    required this.photoUrl,
  });

  final String uid;
  final String email;
  final String emailLower;
  final String displayName;
  final String? photoUrl;

  factory UserDirectoryEntryDto.fromDocument(Map<String, dynamic> data) {
    return UserDirectoryEntryDto(
      uid: data['uid'] as String? ?? '',
      email: data['email'] as String? ?? '',
      emailLower: data['emailLower'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
    );
  }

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
