class User {
  int? id;
  String name;
  String email;
  String password; // plain text for demo; in production hash it
  String userType; // 'Student' or 'General'

  User({this.id, required this.name, required this.email, required this.password, required this.userType});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'userType': userType,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      userType: map['userType'],
    );
  }
}