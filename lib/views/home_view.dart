import 'package:evaluacion_sensorial/viewmodels/widgets/plato_card.dart';
import 'package:evaluacion_sensorial/views/plato_create_view.dart';
import 'package:evaluacion_sensorial/views/report_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/plato_viewmodel.dart';
import 'login_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController searchController = TextEditingController();
  bool searching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlatoViewModel>().fetchPlatos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final platoVM = context.watch<PlatoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.fastfood, color: Colors.white),
            SizedBox(width: 8),
            Text('PlatiFy', style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.deepOrange,
        elevation: 2,
        actions: _buildActions(context, authVM),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'Buscar platos por nombre...',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.deepOrange,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: searching ? null : _triggerSearch,
                      icon: const Icon(Icons.search),
                      label: const Text('Buscar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(platoVM)),
        ],
      ),
    );
  }

  void _triggerSearch() async {
    final vm = context.read<PlatoViewModel>();
    final query = searchController.text.trim();

    setState(() => searching = true);
    await vm.searchPlatos(query);
    if (mounted) setState(() => searching = false);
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
    if (vm.platosFiltrados.isEmpty) {
      return const Center(
        child: Text(
          'No hay platos disponibles',
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: vm.platosFiltrados.length,
          itemBuilder: (_, i) => PlatoCard(plato: vm.platosFiltrados[i]),
        ),
      ),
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportView()),
              );
            } else if (value == 'auth') {
              authVM.isAuthenticated
                  ? authVM.signOut()
                  : Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginView()),
                    );
            }
          },
          itemBuilder: (context) => [
            if (authVM.isAuthenticated)
              const PopupMenuItem(
                value: 'registrar',
                child: ListTile(
                  leading: Icon(Icons.add_circle_outline, color: Colors.deepOrange),
                  title: Text('Registrar Plato'),
                ),
              ),
            if (authVM.isAuthenticated)
              const PopupMenuItem(
                value: 'reportes',
                child: ListTile(
                  leading: Icon(Icons.bar_chart, color: Colors.deepOrange),
                  title: Text('Reportes'),
                ),
              ),
            PopupMenuItem(
              value: 'auth',
              child: ListTile(
                leading: Icon(
                  authVM.isAuthenticated ? Icons.logout : Icons.login,
                  color: Colors.deepOrange,
                ),
                title: Text(
                  authVM.isAuthenticated ? 'Cerrar Sesión' : 'Iniciar Sesión',
                ),
              ),
            ),
          ],
        ),
      ];
    } else {
      return [
        if (authVM.isAuthenticated)
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlatoCreateView()),
            ),
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            label: const Text(
              'Registrar Plato',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        if (authVM.isAuthenticated)
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportView()),
            ),
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            label: const Text(
              'Reportes',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        TextButton.icon(
          onPressed: () => authVM.isAuthenticated
              ? authVM.signOut()
              : Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginView()),
                ),
          icon: Icon(
            authVM.isAuthenticated ? Icons.logout : Icons.login,
            color: Colors.white,
          ),
          label: Text(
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
}
