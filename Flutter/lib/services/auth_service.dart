
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _emailKey = 'user_email';
  static const String _nomKey = 'user_nom';

  // Enregistrer la session locale
  static Future<void> saveSession({
    required String email,
    String? nom,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_emailKey, email);

    if (nom != null) {
      await prefs.setString(_nomKey, nom);
    }
  }

  // Récupérer l'email
  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  // Récupérer le nom
  static Future<String?> getNom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nomKey);
  }

  // Vérifier si l'utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final email = await getEmail();
    return email != null && email.isNotEmpty;
  }

  // Déconnexion
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_emailKey);
    await prefs.remove(_nomKey);
  }
}
