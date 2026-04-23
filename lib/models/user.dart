class User {
  final String id;
  final String phoneNumber;
  final String name;
  final String email;
  final String role;
  final bool isPremium;

  User({required this.id, required this.phoneNumber, required this.name,
        required this.email, required this.role, required this.isPremium});

  factory User.fromJson(Map<String, dynamic> j) => User(
    id:          j['id'],
    phoneNumber: j['phone_number'],
    name:        j['name'] ?? '',
    email:       j['email'] ?? '',
    role:        j['role'],
    isPremium:   j['is_premium'] ?? false,
  );
}
