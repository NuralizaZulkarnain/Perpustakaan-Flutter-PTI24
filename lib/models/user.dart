class User {
  final String id;
  String name;
  String email;
  String password;
  String phone;
  String address;
  final String role;
  final bool isActive;
  final DateTime registeredAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.phone = '',
    this.address = '',
    this.role = 'member',
    this.isActive = true,
    DateTime? registeredAt,
  }) : registeredAt = registeredAt ?? DateTime.now();
}
