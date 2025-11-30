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
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map((json) => Evaluacion.fromJson(json)).toList());
  }

  /// Stream de evaluaciones de un plato específico
  Stream<List<Evaluacion>> streamEvaluacionesByPlatoId(int platoId) {
    return _client
        .from('evaluaciones')
        .stream(primaryKey: ['id'])
        .eq('plato_id', platoId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((json) => Evaluacion.fromJson(json)).toList());
  }

  /// Crear evaluación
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

  /// Stream del promedio de evaluaciones de un plato en tiempo real
  Stream<Map<String, double>> streamPromedioByPlatoId(int platoId) {
    return _client
        .from('evaluaciones')
        .stream(primaryKey: ['id'])
        .eq('plato_id', platoId)
        .order('created_at', ascending: false)
        .map((rows) {
          if (rows.isEmpty) {
            return {
              'olor': 0,
              'sabor': 0,
              'textura': 0,
              'apariencia': 0,
              'general': 0,
            };
          }

          final evaluaciones = rows
              .map((json) => Evaluacion.fromJson(json))
              .toList();

          final total = evaluaciones.length;
          final promedioOlor =
              evaluaciones.map((e) => e.olor).reduce((a, b) => a + b) / total;
          final promedioSabor =
              evaluaciones.map((e) => e.sabor).reduce((a, b) => a + b) / total;
          final promedioTextura =
              evaluaciones.map((e) => e.textura).reduce((a, b) => a + b) /
              total;
          final promedioApariencia =
              evaluaciones.map((e) => e.apariencia).reduce((a, b) => a + b) /
              total;

          final promedioGeneral =
              (promedioOlor +
                  promedioSabor +
                  promedioTextura +
                  promedioApariencia) /
              4;

          return {
            'olor': promedioOlor,
            'sabor': promedioSabor,
            'textura': promedioTextura,
            'apariencia': promedioApariencia,
            'general': promedioGeneral,
          };
        });
  }

  /// Stream de cantidad de evaluaciones de un plato en tiempo real
  Stream<int> streamCantidadByPlatoId(int platoId) {
    return _client
        .from('evaluaciones')
        .stream(primaryKey: ['id'])
        .eq('plato_id', platoId)
        .map((rows) => rows.length);
  }

  /// Stream de ranking de platos en tiempo real
  /// Devuelve promedio general, cantidad y promedios individuales
  Stream<List<Map<String, dynamic>>> streamRankingPlatos() {
    return _client.from('evaluaciones').stream(primaryKey: ['id']).map((rows) {
      if (rows.isEmpty) return <Map<String, dynamic>>[];

      final evaluaciones = rows
          .map((json) => Evaluacion.fromJson(json))
          .toList();

      final Map<int, List<Evaluacion>> grouped = {};
      for (var e in evaluaciones) {
        grouped.putIfAbsent(e.platoId, () => []).add(e);
      }

      final List<Map<String, dynamic>> ranking = [];
      grouped.forEach((platoId, evals) {
        final total = evals.length;

        final promedioOlor =
            evals.map((e) => e.olor).reduce((a, b) => a + b) / total;
        final promedioSabor =
            evals.map((e) => e.sabor).reduce((a, b) => a + b) / total;
        final promedioTextura =
            evals.map((e) => e.textura).reduce((a, b) => a + b) / total;
        final promedioApariencia =
            evals.map((e) => e.apariencia).reduce((a, b) => a + b) / total;

        final promedioGeneral =
            (promedioOlor +
                promedioSabor +
                promedioTextura +
                promedioApariencia) /
            4;

        ranking.add({
          'plato_id': platoId,
          'promedio': promedioGeneral,
          'cantidad': total,
          'olor': promedioOlor,
          'sabor': promedioSabor,
          'textura': promedioTextura,
          'apariencia': promedioApariencia,
        });
      });

      // Ordenar por promedio general descendente
      ranking.sort(
        (a, b) => (b['promedio'] as double).compareTo(a['promedio'] as double),
      );

      return ranking;
    });
  }
}
