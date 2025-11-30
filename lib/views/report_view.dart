import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/report_viewmodel.dart';
import '../viewmodels/plato_viewmodel.dart';

class ReportView extends StatefulWidget {
  const ReportView({super.key});

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportViewModel>().listenRanking();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final platosVM = context.watch<PlatoViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ranking de Platos')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: vm.isLoading
            ? const Center(child: CircularProgressIndicator())
            : vm.error != null
                ? Center(child: Text(vm.error!, style: const TextStyle(color: Colors.red)))
                : ListView.builder(
                    itemCount: vm.ranking.length,
                    itemBuilder: (context, index) {
                      final item = vm.ranking[index];
                      final plato = platosVM.platos.firstWhere(
                        (p) => p.id == item['plato_id']
                      );

                      return ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(plato.nombre),
                        subtitle: Text('Promedio: ${item['promedio'].toStringAsFixed(1)} | Evaluaciones: ${item['cantidad']}'),
                      );
                    },
                  ),
      ),
    );
  }
}
