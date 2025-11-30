import 'package:flutter/material.dart';
import '../dao/plato_dao.dart';
import '../models/plato.dart';
import '../exceptions/app_failure.dart';

class PlatoDetailViewModel extends ChangeNotifier {
  final PlatoDAO _dao = PlatoDAO();

  Plato? plato;
  bool isLoading = false;
  String? error;

  Future<void> fetchPlato(int id) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      plato = await _dao.getPlatoById(id);
      if (plato == null) {
        error = 'Plato no encontrado';
      }
    } on AppFailure catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Ocurrió un error inesperado.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}