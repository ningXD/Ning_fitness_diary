class Account {
  int? id;
  String username;
  String password;
  String? email;
  String createdAt;
  String updatedAt;

  Account({
    this.id,
    required this.username,
    required this.password,
    this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  // 从Map转换为Account对象
  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      email: map['email'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  // 从Account对象转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'email': email,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // 重写toString方法，方便调试
  @override
  String toString() {
    return 'Account{id: $id, username: $username, email: $email, createdAt: $createdAt, updatedAt: $updatedAt}';
  }
}