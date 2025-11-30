import 'package:flutter/material.dart';
import '../dao/evaluacion_dao.dart';

class ReportViewModel extends ChangeNotifier {
  final EvaluacionDAO _dao = EvaluacionDAO();

  bool isLoading = true; // estado de carga
  String? error;

  /// Lista de ranking de platos
  /// Cada item: { 'plato_id': int, 'promedio': double, 'cantidad': int }
  List<Map<String, dynamic>> ranking = [];

  /// Escuchar ranking en tiempo real
  void listenRanking() {
    isLoading = true;
    error = null;
    notifyListeners();

    _dao.streamRankingPlatos().listen(
      (data) {
        ranking = data;
        isLoading = false;
        error = null;
        notifyListeners();
      },
      onError: (e) {
        ranking = [];
        isLoading = false;
        error = 'No se pudo obtener el ranking en tiempo real';
        notifyListeners();
      },
    );
  }
}
