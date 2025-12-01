import 'package:evaluacion_sensorial/viewmodels/evaluacion_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/plato_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/widgets/evaluacion_form.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/plato_detail_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'package:intl/intl.dart';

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
        title: Text(plato.nombre, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepOrange,
        elevation: 2,
        actions: authVM.isAuthenticated ? _buildActions(context, platoVM) : [],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildImagen(plato.imagenUrl),
          const SizedBox(height: 16),
          _buildTitulo(plato.nombre),
          const SizedBox(height: 8),
          _buildDescripcion(plato.descripcion),
          const SizedBox(height: 16),
          _buildInfoCard(plato),
          const SizedBox(height: 24),
          _buildEvaluacionesSection(plato.id!),
        ],
      ),
    );
  }

  /// Imagen del plato
  Widget _buildImagen(String? url) {
    if (url == null || url.isEmpty) {
      return Container(
        height: 300, // altura mayor para web
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Icon(Icons.fastfood, size: 64, color: Colors.deepOrange),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        height: 300, // altura mayor para web
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            height: 300,
            color: Colors.orange.shade100,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.deepOrange),
            ),
          );
        },
        errorBuilder: (_, __, ___) => Container(
          height: 300,
          color: Colors.orange.shade100,
          child: const Center(
            child: Icon(Icons.broken_image, size: 64, color: Colors.deepOrange),
          ),
        ),
      ),
    );
  }

  /// Título del plato
  Widget _buildTitulo(String nombre) {
    return Text(
      nombre,
      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
    );
  }

  /// Descripción del plato
  Widget _buildDescripcion(String descripcion) {
    return Text(
      descripcion,
      style: const TextStyle(fontSize: 16, color: Colors.black87),
    );
  }

  /// Tarjeta con info adicional
  Widget _buildInfoCard(plato) {
    final fechaFormateada = plato.createdAt != null
        ? DateFormat('dd/MM/yyyy').format(plato.createdAt!.toLocal())
        : 'Desconocida';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _buildInfoRow(
              Icons.calendar_today,
              'Fecha de creación:',
              fechaFormateada,
            ),
          ],
        ),
      ),
    );
  }

  /// Fila de información con icono
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepOrange, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              overflow:
                  TextOverflow.ellipsis, // evita overflow en pantallas pequeñas
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  /// Sección de evaluaciones
  Widget _buildEvaluacionesSection(int platoId) {
    return ChangeNotifierProvider(
      create: (_) {
        final evalVM = EvaluacionViewModel()
          ..listenPromedio(platoId)
          ..listenCantidad(platoId);
        return evalVM;
      },
      child: Consumer<EvaluacionViewModel>(
        builder: (context, evalVM, _) {
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (evalVM.isLoadingPromedio || evalVM.isLoadingCantidad)
                    const Center(child: CircularProgressIndicator())
                  else if (evalVM.errorPromedio != null ||
                      evalVM.errorCantidad != null)
                    Text(
                      evalVM.errorPromedio ?? evalVM.errorCantidad!,
                      style: const TextStyle(color: Colors.red),
                    )
                  else
                    _buildPromedios(evalVM),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _showEvaluarForm = !_showEvaluarForm;
                      });
                    },
                    icon: Icon(_showEvaluarForm ? Icons.close : Icons.add),
                    label: Text(
                      _showEvaluarForm
                          ? "Cancelar evaluación"
                          : "Agregar una evaluación",
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
              ),
            ),
          );
        },
      ),
    );
  }

  /// Promedios de evaluaciones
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
        const SizedBox(height: 12),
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
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            value.toStringAsFixed(1),
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  /// Acciones del AppBar
  List<Widget> _buildActions(BuildContext context, PlatoDetailViewModel vm) {
    return [
      IconButton(
        icon: const Icon(Icons.delete, color: Colors.white),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: const [
                  Icon(Icons.warning, color: Colors.deepOrange, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Confirmar eliminación',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: const Text(
                '¿Estás seguro que quieres eliminar este plato?\n'
                'Esta acción no se puede deshacer.',
                style: TextStyle(fontSize: 16),
              ),
              actionsPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  label: const Text('Eliminar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, true),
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
