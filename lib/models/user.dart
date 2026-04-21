class User {
  final String id;
  final String email;
  final String password;
  final String? name;

  User({required this.id, required this.email, required this.password, this.name})
      : assert(id.isNotEmpty),
        assert(email.isNotEmpty),
        assert(password.isNotEmpty);

  @override
  String toString() => 'User(id: $id, email: $email)';
}