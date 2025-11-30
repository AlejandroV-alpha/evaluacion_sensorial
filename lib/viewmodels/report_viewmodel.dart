import 'dart:async';
import 'package:flutter/material.dart';
import '../dao/evaluacion_dao.dart';

class ReportViewModel extends ChangeNotifier {
  final EvaluacionDAO _dao = EvaluacionDAO();

  bool isLoading = true;
  String? error;

  /// Lista de ranking de platos
  /// Cada item: { 'plato_id': int, 'promedio': double, 'cantidad': int, 'olor': double, 'sabor': double, 'textura': double, 'apariencia': double }
  List<Map<String, dynamic>> ranking = [];

  StreamSubscription<List<Map<String, dynamic>>>? _rankingSub;

  /// Escuchar ranking en tiempo real
  void listenRanking() {
    _rankingSub?.cancel(); // cancelar suscripción previa

    isLoading = true;
    error = null;
    notifyListeners();

    _rankingSub = _dao.streamRankingPlatos().listen(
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

  /// Obtener ranking ordenado por un criterio específico
  /// criterio puede ser: 'promedio', 'sabor', 'olor', 'textura', 'apariencia', 'cantidad'
  /// En caso de empate, gana el que tenga más 'cantidad'
  List<Map<String, dynamic>> getRankingOrdenadoPor(String criterio,
      {bool descendente = true}) {
    final copia = [...ranking];
    copia.sort((a, b) {
      final aVal = a[criterio] as num;
      final bVal = b[criterio] as num;

      int cmp = descendente ? bVal.compareTo(aVal) : aVal.compareTo(bVal);

      if (cmp == 0) {
        // Desempate por cantidad de evaluaciones
        final aCant = a['cantidad'] as int;
        final bCant = b['cantidad'] as int;
        cmp = bCant.compareTo(aCant);
      }

      return cmp;
    });
    return copia;
  }

  /// Obtener el top N platos según un criterio
  List<Map<String, dynamic>> getTopPlatos(String criterio,
      {int top = 5, bool descendente = true}) {
    final ordenado = getRankingOrdenadoPor(criterio, descendente: descendente);
    return ordenado.take(top).toList();
  }

  @override
  void dispose() {
    _rankingSub?.cancel();
    super.dispose();
  }
}