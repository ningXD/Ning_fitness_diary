class Account {
  int? id;
  String phoneNumber;
  String password;
  String? username;
  String? email;
  bool? isAdmin;
  String createdAt;
  String updatedAt;

  Account({
    this.id,
    required this.phoneNumber,
    required this.password,
    this.username,
    this.email,
    this.isAdmin = false,
    required this.createdAt,
    required this.updatedAt,
  });

  // 从Map转换为Account对象
  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'],
      phoneNumber: map['phone_number'],
      password: map['password'],
      username: map['username'],
      email: map['email'],
      isAdmin: map['is_admin'] == 1,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  // 从Account对象转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'password': password,
      'username': username,
      'email': email,
      'is_admin': isAdmin == true ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // 重写toString方法，方便调试
  @override
  String toString() {
    return 'Account{id: $id, phoneNumber: $phoneNumber, username: $username, email: $email, createdAt: $createdAt, updatedAt: $updatedAt}';
  }
}
