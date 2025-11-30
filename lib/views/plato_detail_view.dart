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
    final platoVM = context.watch<PlatoDetailViewModel>();
    final authVM = context.watch<AuthViewModel>();

    if (platoVM.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (platoVM.error != null) {
      return Scaffold(
        body: Center(
          child: Text(
            platoVM.error!,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    if (platoVM.plato == null) {
      return const Scaffold(body: Center(child: Text('Plato no encontrado')));
    }

    final plato = platoVM.plato!;
    return Scaffold(
      appBar: AppBar(
        title: Text(plato.nombre),
        backgroundColor: Colors.blue,
        elevation: 4,
        actions: authVM.isAuthenticated ? _buildActions(context, platoVM) : [],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _buildImagen(plato.imagenUrl),
            const SizedBox(height: 16),
            _buildTitulo(plato.nombre),
            const SizedBox(height: 8),
            _buildDescripcion(plato.descripcion),
            const SizedBox(height: 16),
            _buildInfoRow('Creado por:', plato.createdBy ?? 'Desconocido'),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Fecha de creación:',
              plato.createdAt != null
                  ? plato.createdAt!.toLocal().toString()
                  : 'Desconocida',
            ),
            const SizedBox(height: 24),
            _buildEvaluacionesSection(plato.id!),
          ],
        ),
      ),
    );
  }

  /// Imagen del plato
  Widget _buildImagen(String? url) {
    if (url == null || url.isEmpty) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  /// Título del plato
  Widget _buildTitulo(String nombre) {
    return Text(
      nombre,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  /// Descripción del plato
  Widget _buildDescripcion(String descripcion) {
    return Text(descripcion, style: const TextStyle(fontSize: 16));
  }

  /// Fila de información (ej. creado por, fecha)
  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text('$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    );
  }

  /// Sección de evaluaciones y formulario
  Widget _buildEvaluacionesSection(int platoId) {
    return ChangeNotifierProvider(
      create: (_) {
        final evalVM = EvaluacionViewModel()
          ..listenPromedio(platoId)
          ..listenCantidad(platoId); // agregamos cantidad en tiempo real
        return evalVM;
      },
      child: Consumer<EvaluacionViewModel>(
        builder: (context, evalVM, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (evalVM.isLoadingPromedio || evalVM.isLoadingCantidad)
                const CircularProgressIndicator()
              else if (evalVM.errorPromedio != null || evalVM.errorCantidad != null)
                Text(
                  evalVM.errorPromedio ?? evalVM.errorCantidad!,
                  style: const TextStyle(color: Colors.red),
                )
              else
                _buildPromedios(evalVM),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _showEvaluarForm = !_showEvaluarForm;
                  });
                },
                child: Text(
                  _showEvaluarForm
                      ? "Cancelar evaluación"
                      : "Agregar una evaluación",
                ),
              ),
              if (_showEvaluarForm)
                PlatoEvaluarForm(
                  platoId: platoId,
                  onSubmitted: () {
                    setState(() => _showEvaluarForm = false);
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  /// Promedios de evaluaciones y cantidad
  Widget _buildPromedios(EvaluacionViewModel evalVM) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cantidad de evaluaciones: ${evalVM.cantidadEvaluaciones}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          'Promedio general: ${evalVM.promedio['general']!.toStringAsFixed(1)}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildPromedioItem('Olor', evalVM.promedio['olor']!),
            _buildPromedioItem('Sabor', evalVM.promedio['sabor']!),
            _buildPromedioItem('Textura', evalVM.promedio['textura']!),
            _buildPromedioItem('Apariencia', evalVM.promedio['apariencia']!),
          ],
        ),
      ],
    );
  }

  Widget _buildPromedioItem(String label, double value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Text(value.toStringAsFixed(1)),
        ],
      ),
    );
  }

  /// Acciones del AppBar (ej. eliminar plato)
  List<Widget> _buildActions(BuildContext context, PlatoDetailViewModel vm) {
    return [
      IconButton(
        icon: const Icon(Icons.delete),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Confirmar eliminación'),
              content: const Text(
                '¿Estás seguro que quieres eliminar este plato?',
              ),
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
                SnackBar(content: Text(vm.error!), backgroundColor: Colors.red),
              );
            }
          }
        },
      ),
    ];
  }
}
