class User {
  
  final int residentId;
  final String username;
  final String password;
  final String permissions;

  User({

    required this.residentId,
    required this.username,
    required this.password,
    required this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
   
      residentId: json['resident_id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      password: json['password'] as String? ?? '',
      permissions: json['permissions'] as String? ?? 'resident',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'resident_id': residentId,
      'username': username,
      'password': password,
      'permissions': permissions,
    };
  }
}