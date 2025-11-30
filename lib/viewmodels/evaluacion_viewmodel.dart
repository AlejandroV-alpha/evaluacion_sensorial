import 'package:flutter/material.dart';
import '../dao/evaluacion_dao.dart';
import '../models/evaluacion.dart';
import '../exceptions/app_failure.dart';

class EvaluacionViewModel extends ChangeNotifier {
  final EvaluacionDAO _dao = EvaluacionDAO();

  String? error;
  bool isLoading = false;

  // Promedios
  Map<String, double> promedio = {
    'olor': 0,
    'sabor': 0,
    'textura': 0,
    'apariencia': 0,
    'general': 0,
  };

  bool isLoadingPromedio = false;
  String? errorPromedio;

  // Cantidad de evaluaciones en tiempo real
  int cantidadEvaluaciones = 0;
  bool isLoadingCantidad = false;
  String? errorCantidad;

  /// Crear una evaluación
  Future<void> createEvaluacion(Evaluacion evaluacion) async {
    _setLoading(true);

    try {
      await _dao.createEvaluacion(evaluacion);
      error = null;
    } on AppFailure catch (e) {
      error = e.message;
    } catch (_) {
      error = 'No se pudo crear la evaluación. Intenta nuevamente.';
    } finally {
      _setLoading(false);
    }
  }

  /// Escuchar el promedio en tiempo real de un plato
  void listenPromedio(int platoId) {
    isLoadingPromedio = true;
    errorPromedio = null;
    notifyListeners();

    _dao.streamPromedioByPlatoId(platoId).listen(
      (data) {
        promedio = data;
        isLoadingPromedio = false;
        errorPromedio = null;
        notifyListeners();
      },
      onError: (_) {
        errorPromedio = 'No se pudo obtener el promedio.';
        isLoadingPromedio = false;
        notifyListeners();
      },
    );
  }

  /// Escuchar la cantidad de evaluaciones en tiempo real de un plato
  void listenCantidad(int platoId) {
    isLoadingCantidad = true;
    errorCantidad = null;
    notifyListeners();

    _dao.streamCantidadByPlatoId(platoId).listen(
      (data) {
        cantidadEvaluaciones = data;
        isLoadingCantidad = false;
        errorCantidad = null;
        notifyListeners();
      },
      onError: (_) {
        errorCantidad = 'No se pudo obtener la cantidad de evaluaciones.';
        isLoadingCantidad = false;
        notifyListeners();
      },
    );
  }

  /// Helper para manejar estado de carga
  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}
