import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/supabase_client.dart';
import '../models/plato.dart';
import '../exceptions/app_failure.dart';

class PlatoDAO {
  final SupabaseClient _client = SupabaseClientManager.client;

  /// Obtener todos los platos
  Stream<List<Plato>> getAllPlatos() {
    return _client
        .from('platos')
        .stream(primaryKey: ['id'])
        .order('nombre', ascending: true)
        .map((rows) => rows
            .map((json) => Plato.fromJson(json))
            .toList());
  }

  /// Obtener un plato por su ID
  Future<Plato?> getPlatoById(int id) async {
    try {
      final json = await _client
          .from('platos')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (json == null) {
        return null;
      }

      return Plato.fromJson(json);
    } catch (e) {
      throw AppFailure('No se pudo obtener el plato con ID $id. Intenta nuevamente.');
    }
  }

  /// Crear un nuevo plato
  Future<Plato> createPlato(Plato plato) async {
    try {
      final json = await _client
          .from('platos')
          .insert(plato.toJson())
          .select()
          .single();

      return Plato.fromJson(json);
    } catch (e) {
      throw AppFailure('No se pudo crear el plato. Verifica los datos e inténtalo otra vez.');
    }
  }

  /// Actualizar un plato existente
  Future<Plato> updatePlato(Plato plato) async {
    if (plato.id == null) {
      throw AppFailure('El plato debe tener un ID válido para actualizarse.');
    }

    try {
      final json = await _client
          .from('platos')
          .update(plato.toJson())
          .eq('id', plato.id!)
          .select()
          .single();

      return Plato.fromJson(json);
    } catch (e) {
      throw AppFailure('No se pudo actualizar el plato. Intenta nuevamente más tarde.');
    }
  }

  /// Eliminar un plato
  Future<void> deletePlato(int id) async {
    try {
      await _client
          .from('platos')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw AppFailure('No se pudo eliminar el plato con ID $id. Intenta nuevamente.');
    }
  }
}