import 'package:evaluacion_sensorial/exceptions/app_failure.dart';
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

      if (response.user == null) {
        throw AppFailure('Correo o contraseña incorrectos. Intenta nuevamente.');
      }

      user = response.user;
      notifyListeners();
    } on AuthException catch (_) {
      throw AppFailure('Correo o contraseña incorrectos. Intenta nuevamente.');
    } catch (_) {
      throw AppFailure(
        'Hubo un problema al conectarse. Verifica tu conexión a internet e inténtalo más tarde.',
      );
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
