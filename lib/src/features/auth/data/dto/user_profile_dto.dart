import '../../domain/app_user.dart';

class UserProfileDto {
  const UserProfileDto({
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

  factory UserProfileDto.fromDomain(AppUser user) {
    return UserProfileDto(
      uid: user.uid,
      email: user.email,
      emailLower: user.emailLower,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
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
