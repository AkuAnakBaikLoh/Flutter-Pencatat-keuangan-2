// models/user_model.dart
class UserModel {
  final String username;
  final String email;
  final String password;
  final String? id;
  final String? photo; // FOTO PROFIL (Base64 / URL)

  UserModel({
    required this.username,
    required this.email,
    required this.password,
    this.id,
    this.photo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    username: json['username'],
    email: json['email'],
    password: json['password'],
    photo: json['photo'], // ambil foto dari MockAPI
  );

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'photo': photo, // simpan foto ke MockAPI
    };
  }
}
