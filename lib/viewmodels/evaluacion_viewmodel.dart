import 'package:flutter/material.dart';
import '../dao/evaluacion_dao.dart';
import '../models/evaluacion.dart';
import '../exceptions/app_failure.dart';

class EvaluacionViewModel extends ChangeNotifier {
  final EvaluacionDAO _dao = EvaluacionDAO();

  String? error;
  bool isLoading = false;

  /// Crear una evaluación
  Future<void> createEvaluacion(Evaluacion evaluacion) async {
    _setLoading(true);

    try {
      await _dao.createEvaluacion(evaluacion);
    } on AppFailure catch (e) {
      error = e.message;
    } catch (_) {
      error = 'No se pudo crear la evaluación. Intenta nuevamente.';
    } finally {
      _setLoading(false);
    }
  }

  /// Helper para manejar estado de carga
  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}