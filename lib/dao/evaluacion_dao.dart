import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/supabase_client.dart';
import '../models/evaluacion.dart';
import '../exceptions/app_failure.dart';

class EvaluacionDAO {
  final SupabaseClient _client = SupabaseClientManager.client;

  /// Stream de todas las evaluaciones en tiempo real
  Stream<List<Evaluacion>> streamAllEvaluaciones() {
    return _client
        .from('evaluaciones')
        .stream(primaryKey: ['id']) // 👈 importante: clave primaria
        .order('created_at', ascending: false)
        .map((rows) => rows
            .map((json) => Evaluacion.fromJson(json))
            .toList());
  }

  /// Stream de evaluaciones de un plato específico
  Stream<List<Evaluacion>> streamEvaluacionesByPlatoId(int platoId) {
    return _client
        .from('evaluaciones')
        .stream(primaryKey: ['id'])
        .eq('plato_id', platoId)
        .order('created_at', ascending: false)
        .map((rows) => rows
            .map((json) => Evaluacion.fromJson(json))
            .toList());
  }

  /// Crear evaluación (sigue siendo Future, pero se reflejará en el stream)
  Future<Evaluacion> createEvaluacion(Evaluacion evaluacion) async {
    try {
      final json = await _client
          .from('evaluaciones')
          .insert(evaluacion.toJson()..remove('id'))
          .select()
          .single();

      return Evaluacion.fromJson(json);
    } catch (_) {
      throw AppFailure('No se pudo crear la evaluación. Verifica los datos.');
    }
  }
}