import 'package:flutter/material.dart';
import '../dao/plato_dao.dart';
import '../models/plato.dart';
import '../exceptions/app_failure.dart';

class PlatoDetailViewModel extends ChangeNotifier {
  final PlatoDAO _dao = PlatoDAO();

  Plato? plato;
  bool isLoading = false;
  String? error;

  /// Obtener un plato por ID
  Future<void> fetchPlato(int id) async {
    _setLoading(true);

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
      _setLoading(false);
    }
  }

  /// Eliminar un plato
  Future<void> deletePlato(int id) async {
    _setLoading(true);

    try {
      await _dao.deletePlato(id);
      plato = null;
    } on AppFailure catch (e) {
      error = e.message;
    } catch (_) {
      error = 'No se pudo eliminar el plato.';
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