class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final bool isActive;
  final DateTime registeredAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.isActive = true,
    DateTime? registeredAt,
  }) : registeredAt = registeredAt ?? DateTime.now();
}