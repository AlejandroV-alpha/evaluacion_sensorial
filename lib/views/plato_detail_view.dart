import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/plato_detail_viewmodel.dart';

class PlatoDetailView extends StatefulWidget {
  final int platoId;

  const PlatoDetailView({super.key, required this.platoId});

  @override
  State<PlatoDetailView> createState() => _PlatoDetailViewState();
}

class _PlatoDetailViewState extends State<PlatoDetailView> {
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
            Text(plato.nombre,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(plato.descripcion, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Creado por: ',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(plato.createdBy ?? 'Desconocido'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Fecha de creación: ',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(plato.createdAt != null
                    ? plato.createdAt!.toLocal().toString()
                    : 'Desconocida'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}