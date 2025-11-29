import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/supabase_client.dart';

class AuthViewModel extends ChangeNotifier {
  User? user;

  AuthViewModel() {
    user = SupabaseClientManager.client.auth.currentUser;
    SupabaseClientManager.client.auth.onAuthStateChange.listen((data) {
      user = data.session?.user;
      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) async {
    try {
      final response = await SupabaseClientManager.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        user = response.user;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Error al iniciar sesión: $e');
    }
  }

  Future<void> signOut() async {
    await SupabaseClientManager.client.auth.signOut();
    user = null;
    notifyListeners();
  }

  bool get isAuthenticated {
    return user != null;
  }
}
