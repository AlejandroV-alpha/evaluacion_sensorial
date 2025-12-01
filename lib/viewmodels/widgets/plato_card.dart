import 'package:evaluacion_sensorial/views/plato_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/plato.dart';
import '../../viewmodels/evaluacion_viewmodel.dart';
import '../../viewmodels/plato_detail_viewmodel.dart';

class PlatoCard extends StatefulWidget {
  final Plato plato;
  const PlatoCard({required this.plato, super.key});

  @override
  State<PlatoCard> createState() => _PlatoCardState();
}

class _PlatoCardState extends State<PlatoCard> {
  late final EvaluacionViewModel evalVM;

  @override
  void initState() {
    super.initState();
    evalVM = EvaluacionViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.plato.id != null) {
        evalVM.listenCantidad(widget.plato.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final plato = widget.plato;

    return ChangeNotifierProvider.value(
      value: evalVM,
      child: Consumer<EvaluacionViewModel>(
        builder: (context, evalVM, _) {
          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlatoHeaderImage(url: plato.imagenUrl),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plato.nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(plato.descripcion, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
                      const SizedBox(height: 12),
                      evalVM.isLoadingCantidad
                          ? const SizedBox(height: 16, child: LinearProgressIndicator())
                          : Row(
                              children: [
                                const Icon(Icons.people, size: 20, color: Colors.deepOrange),
                                const SizedBox(width: 6),
                                Text('${evalVM.cantidadEvaluaciones} evaluaciones',
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              ],
                            ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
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
                          icon: const Icon(Icons.restaurant_menu),
                          label: const Text('Ver detalles'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PlatoHeaderImage extends StatelessWidget {
  final String? url;
  const _PlatoHeaderImage({required this.url});

  @override
  Widget build(BuildContext context) {
    final border = const BorderRadius.vertical(top: Radius.circular(16));

    if (url != null && url!.isNotEmpty) {
      return ClipRRect(
        borderRadius: border,
        child: Image.network(
          url!,
          height: 220,
          width: double.infinity,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              height: 220,
              color: Colors.orange.shade100,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.deepOrange),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return _fallback();
          },
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: const Center(
        child: Icon(Icons.fastfood, size: 56, color: Colors.deepOrange),
      ),
    );
  }
}