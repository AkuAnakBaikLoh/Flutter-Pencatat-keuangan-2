import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../models/user_model.dart';

class AuthService {
  static const String baseUrl =
      'https://68e3cb458e14f4523daeb260.mockapi.io/Users';

  static final logger = Logger();

  // ================= REGISTER =================
  static Future<bool> registerUser(UserModel user) async {
    try {
      final jsonBody = jsonEncode(user.toJson());
      logger.i('Registering user with body: $jsonBody');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );

      logger.i('Register status code: ${response.statusCode}');
      logger.i('Register response body: ${response.body}');

      return response.statusCode == 201;
    } catch (e) {
      logger.e('Register error: $e');
      return false;
    }
  }

  // ================= LOGIN =================
  static Future<UserModel?> loginUser(String email, String password) async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final users = data.map((json) => UserModel.fromJson(json)).toList();

        for (var user in users) {
          if (user.email == email && user.password == password) {
            return user;
          }
        }
      }
    } catch (e) {
      logger.e('Login error: $e');
    }
    return null;
  }

  // ================= GET USER BY ID =================
  static Future<UserModel?> getUserById(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$userId'));

      if (response.statusCode == 200) {
        return UserModel.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      logger.e('Get user by id error: $e');
    }
    return null;
  }

  // ================= UPDATE USER (DENGAN FOTO) =================
  static Future<bool> updateUser(UserModel user) async {
    try {
      final jsonBody = jsonEncode(user.toJson());
      logger.i('Updating user with body: $jsonBody');

      final response = await http.put(
        Uri.parse('$baseUrl/${user.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );

      logger.i('Update status code: ${response.statusCode}');
      logger.i('Update response body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      logger.e('Update user error: $e');
      return false;
    }
  }
}
