class User {
  final int?   id;
  final String name;
  final String username;
  final String password;
  final String role;

  User({
    this.id,
    required this.name,
    required this.username,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() => {
    'id':       id,
    'name':     name,
    'username': username,
    'password': password,
    'role':     role,
  };

  factory User.fromMap(Map<String, dynamic> map) => User(
    id:       map['id'],
    name:     map['name'],
    username: map['username'],
    password: map['password'],
    role:     map['role'],
  );

  User copyWith({
    int?    id,
    String? name,
    String? username,
    String? password,
    String? role,
  }) =>
      User(
        id:       id       ?? this.id,
        name:     name     ?? this.name,
        username: username ?? this.username,
        password: password ?? this.password,
        role:     role     ?? this.role,
      );

  @override
  String toString() =>
      'User(id: $id, name: $name, username: $username, role: $role)';
}