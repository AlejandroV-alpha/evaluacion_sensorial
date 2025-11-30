import 'package:evaluacion_sensorial/viewmodels/evaluacion_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/plato_detail_viewmodel.dart';
import 'package:evaluacion_sensorial/views/plato_create_view.dart';
import 'package:evaluacion_sensorial/views/plato_detail_view.dart';
import 'package:evaluacion_sensorial/views/report_view.dart';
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

  Widget _buildBody(PlatoViewModel vm) {
    if (vm.isLoading) return const Center(child: CircularProgressIndicator());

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

        return ChangeNotifierProvider(
          create: (_) {
            final evalVM = EvaluacionViewModel();
            evalVM.listenCantidad(plato.id!);
            return evalVM;
          },
          child: Consumer<EvaluacionViewModel>(
            builder: (context, evalVM, _) {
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
                      const SizedBox(height: 6),
                      evalVM.isLoadingCantidad
                          ? const SizedBox(height: 16, child: LinearProgressIndicator())
                          : Text(
                              'Evaluaciones: ${evalVM.cantidadEvaluaciones}',
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold),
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
          ),
        );
      },
    );
  }

  List<Widget> _buildActions(BuildContext context, AuthViewModel authVM) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isMobile) {
      return [
        PopupMenuButton<String>(
          icon: const Icon(Icons.menu, color: Colors.white),
          onSelected: (value) {
            if (value == 'registrar') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlatoCreateView()),
              );
            } else if (value == 'reportes') {
              // Aquí iría la pantalla de reportes
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportView()));
            } else if (value == 'auth') {
              if (authVM.isAuthenticated) {
                authVM.signOut();
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginView()),
                );
              }
            }
          },
          itemBuilder: (context) => [
            if (authVM.isAuthenticated)
              const PopupMenuItem(
                value: 'registrar',
                child: Text('Registrar Plato'),
              ),
            if (authVM.isAuthenticated)
              const PopupMenuItem(
                value: 'reportes',
                child: Text('Reportes'),
              ),
            PopupMenuItem(
              value: 'auth',
              child: Text(authVM.isAuthenticated ? 'Cerrar Sesión' : 'Iniciar Sesión'),
            ),
          ],
        ),
      ];
    } else {
      final actions = <Widget>[];

      if (authVM.isAuthenticated) {
        actions.add(
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlatoCreateView()),
              );
            },
            child: const Text(
              'Registrar Plato',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );

        actions.add(
          TextButton(
            onPressed: () {
              // Aquí iría la pantalla de reportes
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportView()));
            },
            child: const Text(
              'Reportes',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }

      actions.add(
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
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );

      return actions;
    }
  }

}
