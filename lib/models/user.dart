class AppUser {
  AppUser({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    this.profilePic,
  });

  final String userId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String? profilePic;
}
