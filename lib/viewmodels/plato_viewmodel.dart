import 'package:flutter/material.dart';
import '../dao/plato_dao.dart';
import '../models/plato.dart';
import '../exceptions/app_failure.dart';
import '../data/supabase_client.dart';

class PlatoViewModel extends ChangeNotifier {
  final PlatoDAO _dao = PlatoDAO();

  List<Plato> platos = [];            // lista completa
  List<Plato> platosFiltrados = [];   // lista filtrada para UI
  bool isLoading = false;
  String? error;

  /// Método para traer todos los platos
  Future<void> fetchPlatos() async {
    _setLoading(true);
    try {
      platos = await _dao.getAllPlatos();
      platosFiltrados = platos;
    } on AppFailure catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Ocurrió un error inesperado. Intenta nuevamente.';
    } finally {
      _setLoading(false);
    }
  }

  /// Método para refrescar la lista
  Future<void> refreshPlatos() async {
    await fetchPlatos();
  }

  /// Método para crear un plato
  Future<void> createPlato({
    required String nombre,
    required String descripcion,
    String? imagenUrl,
  }) async {
    _setLoading(true);
    error = null;

    try {
      final nuevoPlato = Plato(
        nombre: nombre.toUpperCase(),
        descripcion: descripcion,
        imagenUrl: imagenUrl,
        createdBy: SupabaseClientManager.client.auth.currentUser?.id,
        createdAt: DateTime.now(),
      );

      await _dao.createPlato(nuevoPlato);

      // Refrescar lista
      await fetchPlatos();
    } on AppFailure catch (e) {
      error = e.message;
    } catch (_) {
      error = 'No se pudo crear el plato.';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  /// Método de búsqueda
  Future<void> searchPlatos(String query) async {
    if (query.isEmpty) {
      // si está vacío, mostrar todos
      platosFiltrados = platos;
      notifyListeners();
      return;
    }

    _setLoading(true);
    error = null;

    try {
      platosFiltrados = await _dao.searchPlatosByNombre(query);
    } catch (e) {
      error = e.toString();
    } finally {
      _setLoading(false);
    }
  }
}