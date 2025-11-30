import 'package:flutter/material.dart';
import '../dao/plato_dao.dart';
import '../models/plato.dart';
import '../exceptions/app_failure.dart';

class PlatoViewModel extends ChangeNotifier {
  final PlatoDAO _dao = PlatoDAO();

  List<Plato> platos = [];
  bool isLoading = false;
  String? error;

  /// Método para traer todos los platos
  Future<void> fetchPlatos() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      platos = await _dao.getAllPlatos();
    } on AppFailure catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Ocurrió un error inesperado. Intenta nuevamente.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Método para refrescar la lista (opcional)
  Future<void> refreshPlatos() async {
    await fetchPlatos();
  }
}
