import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'login_view.dart';
//import 'gestion_platos_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema Gastronómico'),
        backgroundColor: Colors.blue,
        elevation: 4,
        actions: _buildActions(context, authVM),
      ),
      body: const Center(
        child: Text('Bienvenido al sistema de evaluación gastronómica'),
      ),
    );
  }

  /// Acciones del AppBar separadas
  List<Widget> _buildActions(BuildContext context, AuthViewModel authVM) {
    return [
      if (authVM.isAuthenticated)
        TextButton(
          onPressed: () {
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(builder: (_) => const GestionPlatosView()),
            // );
          },
          child: const Text(
            'Gestión Platos',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      TextButton(
        onPressed: () {
          if (authVM.isAuthenticated) {
            authVM.signOut();
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginView()),
            );
          }
        },
        child: Text(
          authVM.isAuthenticated ? 'Cerrar Sesión' : 'Iniciar Sesión',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ];
  }
}