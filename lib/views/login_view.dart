import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  LoginViewState createState() {
    return LoginViewState();
  }
}

class LoginViewState extends State<LoginView> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar Sesión'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTextFields(),
            const SizedBox(height: 20),
            _buildLoginButton(context),
          ],
        ),
      ),
    );
  }

  /// Campos de texto separados
  Widget _buildTextFields() {
    return Column(
      children: [
        TextField(
          controller: emailController,
          decoration: const InputDecoration(
            labelText: 'Correo',
          ),
        ),
        TextField(
          controller: passwordController,
          decoration: const InputDecoration(
            labelText: 'Contraseña',
          ),
          obscureText: true,
        ),
      ],
    );
  }

  /// Botón de login separado
  Widget _buildLoginButton(BuildContext context) {
    return loading
        ? const CircularProgressIndicator()
        : ElevatedButton(
            onPressed: () => _handleLogin(context),
            child: const Text('Iniciar Sesión'),
          );
  }

  /// Lógica de login separada
  Future<void> _handleLogin(BuildContext context) async {
    setState(() {
      loading = true;
    });

    final authVM = context.read<AuthViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await authVM.signIn(
        emailController.text,
        passwordController.text,
      );

      if (!mounted) {
        return;
      }
      navigator.pop();
    } catch (e) {
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }
}