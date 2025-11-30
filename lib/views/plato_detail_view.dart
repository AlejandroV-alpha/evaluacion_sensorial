import 'package:evaluacion_sensorial/viewmodels/evaluacion_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/plato_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/widgets/evaluacion_form.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/plato_detail_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';

class PlatoDetailView extends StatefulWidget {
  final int platoId;

  const PlatoDetailView({super.key, required this.platoId});

  @override
  State<PlatoDetailView> createState() => _PlatoDetailViewState();
}

class _PlatoDetailViewState extends State<PlatoDetailView> {
  bool _showEvaluarForm = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlatoDetailViewModel>().fetchPlato(widget.platoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlatoDetailViewModel>();
    final authVM = context.watch<AuthViewModel>();

    if (vm.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.error != null) {
      return Scaffold(
        body: Center(
          child: Text(vm.error!, style: const TextStyle(color: Colors.red)),
        ),
      );
    }

    if (vm.plato == null) {
      return const Scaffold(
        body: Center(child: Text('Plato no encontrado')),
      );
    }

    final plato = vm.plato!;
    return Scaffold(
      appBar: AppBar(
        title: Text(plato.nombre),
        backgroundColor: Colors.blue,
        elevation: 4,
        actions: authVM.isAuthenticated ? _buildActions(context, vm) : [],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (plato.imagenUrl != null && plato.imagenUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  plato.imagenUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              plato.nombre,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(plato.descripcion, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Creado por: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(plato.createdBy ?? 'Desconocido'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'Fecha de creación: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(plato.createdAt != null
                    ? plato.createdAt!.toLocal().toString()
                    : 'Desconocida'),
              ],
            ),
            const SizedBox(height: 24),

            // Mensaje para usuarios no autenticados debajo del detalle
            // dentro del body de PlatoDetailView
            if (!authVM.isAuthenticated)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _showEvaluarForm = !_showEvaluarForm;
                      });
                    },
                    child: Text(_showEvaluarForm
                        ? "Cancelar evaluación"
                        : "Agregar una evaluación"),
                  ),
                  if (_showEvaluarForm)
                    ChangeNotifierProvider(
                      create: (_) => EvaluacionViewModel(),
                      child: PlatoEvaluarForm(
                        platoId: plato.id!,
                        onSubmitted: () {
                          setState(() => _showEvaluarForm = false);
                        },
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Construye las acciones del AppBar si está autenticado
  List<Widget> _buildActions(
      BuildContext context, PlatoDetailViewModel vm) {
    return [
      IconButton(
        icon: const Icon(Icons.delete),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Confirmar eliminación'),
              content: const Text(
                  '¿Estás seguro que quieres eliminar este plato?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Eliminar'),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await vm.deletePlato(widget.platoId);

            if (!context.mounted) return;

            final homeVM = context.read<PlatoViewModel>();
            await homeVM.refreshPlatos();

            if (!context.mounted) return;

            if (vm.error == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Plato eliminado correctamente'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.of(context).pop();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(vm.error!),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    ];
  }
}