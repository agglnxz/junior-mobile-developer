class User {
  final int? id;
  final String fullname;
  final String username;
  final String email;
  final String password;
  final String role;

  User(
      {this.id,
      required this.fullname,
      required this.username,
      required this.email,
      required this.password,
      required this.role});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullname': fullname,
      'username': username,
      'email': email,
      'password': password,
      'role': role,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      fullname: map['fullname'],
      username: map['username'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
    );
  }

  User copyWith({
    int? id,
    String? fullname,
    String? username,
    String? email,
    String? password,
    String? role,
  }) {
    return User(
      id: id ?? this.id,
      fullname: fullname ?? this.fullname,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
    );
  }
}
