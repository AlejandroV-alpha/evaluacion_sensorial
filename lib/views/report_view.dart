import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../viewmodels/report_viewmodel.dart';
import '../viewmodels/plato_viewmodel.dart';

import '../models/internal/plato_chart_data.dart';

class ReportView extends StatefulWidget {
  const ReportView({super.key});

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  String criterioSeleccionado = 'promedio'; // valor inicial

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportViewModel>().listenRanking();
    });
  }

  Color getBarColor(double valor) {
    if (valor >= 8) return Colors.blue;
    if (valor >= 5) return Colors.orange;
    return Colors.red;
  }

  IconData getMedallaIcon(int index) {
    switch (index) {
      case 0:
        return Icons.emoji_events; // oro
      case 1:
        return Icons.emoji_events_outlined; // plata
      case 2:
        return Icons.emoji_events_outlined; // bronce
      default:
        return Icons.star_border; // otros
    }
  }

  Color getMedallaColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber; // oro
      case 1:
        return Colors.grey; // plata
      case 2:
        return Colors.brown; // bronce
      default:
        return Colors.white70;
    }
  }

  Widget buildLegend() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 20,
          runSpacing: 8,
          children: [
            legendItem(Colors.blue, 'Excelente (>= 8)'),
            legendItem(Colors.orange, 'Aceptable (>= 5 y < 8)'),
            legendItem(Colors.red, 'Deficiente (< 5)'),
          ],
        ),
      ),
    );
  }

  Widget legendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.black26),
          ),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final platosVM = context.watch<PlatoViewModel>();

    if (vm.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (vm.error != null) {
      return Scaffold(
        body: Center(
          child: Text(vm.error!, style: const TextStyle(color: Colors.red)),
        ),
      );
    }

    // Obtener el Top 5 ordenado por el criterio seleccionado
    final top5 = vm.getTopPlatos(criterioSeleccionado, top: 5);

    // Convertimos el ranking a datos para el gráfico
    final chartData = top5.map((item) {
      final plato = platosVM.platos.firstWhere((p) => p.id == item['plato_id']);
      return PlatoChartData(
        nombre: plato.nombre,
        valor: (item[criterioSeleccionado] as num).toDouble(),
        cantidad: item['cantidad'] as int,
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.leaderboard, color: Colors.white),
            SizedBox(width: 8),
            Text('Ranking de Platos', style: TextStyle(color: Colors.white)),
          ],
        ),
        centerTitle: true,
        elevation: 4,
        backgroundColor: Colors.deepOrange,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: DropdownButtonFormField<String>(
                  value: criterioSeleccionado,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    labelText: 'Filtrar por criterio',
                    prefixIcon: Icon(Icons.filter_list),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'promedio', child: Text('General')),
                    DropdownMenuItem(value: 'olor', child: Text('Olor')),
                    DropdownMenuItem(value: 'sabor', child: Text('Sabor')),
                    DropdownMenuItem(value: 'textura', child: Text('Textura')),
                    DropdownMenuItem(
                      value: 'apariencia',
                      child: Text('Apariencia'),
                    ),
                    DropdownMenuItem(
                      value: 'cantidad',
                      child: Text('Cantidad'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        criterioSeleccionado = value;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Leyenda de colores
            buildLegend(),
            const SizedBox(height: 12),

            // Grafico dinámico Top 5 según filtro
            Expanded(
              child: SfCartesianChart(
                title: ChartTitle(
                  text: criterioSeleccionado == 'promedio'
                      ? 'Top 5 General'
                      : 'Top 5 por ${criterioSeleccionado[0].toUpperCase()}${criterioSeleccionado.substring(1)}',
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                tooltipBehavior: TooltipBehavior(enable: true),
                primaryXAxis: CategoryAxis(
                  title: AxisTitle(text: 'Platos'),
                  isInversed: true,
                  labelStyle: const TextStyle(fontSize: 12),
                ),
                primaryYAxis: NumericAxis(
                  title: AxisTitle(
                    text: criterioSeleccionado == 'cantidad'
                        ? 'Cantidad'
                        : 'Promedio',
                  ),
                  minimum: 0,
                  maximum: criterioSeleccionado == 'cantidad' ? null : 10,
                  interval: criterioSeleccionado == 'cantidad' ? null : 1,
                  labelStyle: const TextStyle(fontSize: 12),
                ),
                series: <CartesianSeries>[
                  BarSeries<PlatoChartData, String>(
                    dataSource: chartData,
                    xValueMapper: (PlatoChartData data, _) => data.nombre,
                    yValueMapper: (PlatoChartData data, _) => data.valor,
                    name: criterioSeleccionado,
                    pointColorMapper: (PlatoChartData data, _) =>
                        getBarColor(data.valor),
                    dataLabelSettings: DataLabelSettings(
                      isVisible: true,
                      labelAlignment: ChartDataLabelAlignment.middle,
                      builder:
                          (
                            dynamic data,
                            dynamic point,
                            dynamic series,
                            int pointIndex,
                            int seriesIndex,
                          ) {
                            final p = data as PlatoChartData;
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      getMedallaIcon(pointIndex),
                                      size: 16,
                                      color: getMedallaColor(pointIndex),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      criterioSeleccionado == 'cantidad'
                                          ? '${p.valor.toInt()}'
                                          : p.valor.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Evaluaciones: ${p.cantidad}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            );
                          },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
