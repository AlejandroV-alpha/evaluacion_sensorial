import 'package:flutter/material.dart';
import '../dao/plato_dao.dart';
import '../models/plato.dart';

class PlatoViewModel extends ChangeNotifier {
  final PlatoDAO _dao = PlatoDAO();

  List<Plato> platos = [];
  bool isLoading = false;
  String? error;

  /// Método para traer todos los platos, suscripción en tiempo real
  void subscribePlatos() {
    isLoading = true;
    notifyListeners();

    _dao.getAllPlatos().listen((data) {
      platos = data;
      isLoading = false;
      notifyListeners();
    }, onError: (e) {
      error = 'No se pudieron obtener los platos. Intenta nuevamente más tarde.';
      isLoading = false;
      notifyListeners();
    });
  }
}