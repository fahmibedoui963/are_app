class AppUser {
  final String id;
  final String name;
  final String email;
  final String password;
  final String role;

  // 'admin' or 'user'

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  bool get isAdmin => role == 'admin';
}
