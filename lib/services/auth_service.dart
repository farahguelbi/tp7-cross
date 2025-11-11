import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String baseUrl = "http://10.0.2.2:8088";

  // -------------------- REGISTER --------------------
  static Future<User?> register(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["token"] != null) {
        final user = User.fromMap(data["user"]);
        user.token = data["token"];
        await _saveToken(user.token!);
        await saveUser(user);

        // ✅ Affichage du token dans la console
        print("Token après inscription : ${user.token}");

        return user;
      }
    } else {
      print("Email deja exisitant : ${response.body}");
    }
    return null;
  }

  // -------------------- LOGIN --------------------
  static Future<User?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["token"] != null) {
        final user = User.fromMap(data["user"]);
        user.token = data["token"];
        await _saveToken(user.token!);
        await saveUser(user);

        // ✅ Affichage du token dans la console
        print("Token après login : ${user.token}");

        return user;
      }
    } else {
      print("Erreur lors du login : ${response.body}");
    }
    return null;
  }

  // -------------------- AUTO LOGIN --------------------
  static Future<User?> autoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final email = prefs.getString('email');
    final id = prefs.getInt('id');

    if (token != null && email != null && id != null) {
      // ✅ Affichage du token récupéré
      print("Token récupéré depuis SharedPreferences : $token");

      return User(id: id, email: email, token: token);
    }

    print("Aucun token trouvé pour auto login");
    return null;
  }

  // -------------------- LOGOUT --------------------
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('email');
    await prefs.remove('id');
    print("Utilisateur déconnecté, token supprimé");
  }

  // -------------------- SAVE TOKEN --------------------
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // -------------------- SAVE USER --------------------
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', user.token!);
    await prefs.setString('email', user.email);
    await prefs.setInt('id', user.id!);
  }
}
