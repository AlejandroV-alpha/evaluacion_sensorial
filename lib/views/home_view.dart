import 'package:evaluacion_sensorial/viewmodels/plato_detail_viewmodel.dart';
import 'package:evaluacion_sensorial/views/plato_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/plato_viewmodel.dart';
import '../models/plato.dart';
import 'login_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    // Cargar los platos al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<PlatoViewModel>();
      vm.fetchPlatos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final platoVM = context.watch<PlatoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema Gastronómico'),
        backgroundColor: Colors.blue,
        elevation: 4,
        actions: _buildActions(context, authVM),
      ),
      body: _buildBody(platoVM),
    );
  }

  /// Construir la UI según el estado del viewmodel
  Widget _buildBody(PlatoViewModel vm) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.error != null) {
      return Center(
        child: Text(
          vm.error!,
          style: const TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }

    if (vm.platos.isEmpty) {
      return const Center(
        child: Text(
          'No hay platos disponibles',
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: vm.platos.length,
      itemBuilder: (_, i) {
        final Plato plato = vm.platos[i];

        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plato.nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  plato.descripcion,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider(
                            create: (_) => PlatoDetailViewModel(),
                            child: PlatoDetailView(platoId: plato.id!),
                          ),
                        ),
                      );
                    },
                    child: const Text("Ver detalles"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Acciones del AppBar
  List<Widget> _buildActions(BuildContext context, AuthViewModel authVM) {
    return [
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
