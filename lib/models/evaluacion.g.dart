// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evaluacion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Evaluacion _$EvaluacionFromJson(Map<String, dynamic> json) => Evaluacion(
  id: (json['id'] as num?)?.toInt(),
  platoId: (json['plato_id'] as num).toInt(),
  olor: (json['olor'] as num).toInt(),
  sabor: (json['sabor'] as num).toInt(),
  textura: (json['textura'] as num).toInt(),
  apariencia: (json['apariencia'] as num).toInt(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$EvaluacionToJson(Evaluacion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plato_id': instance.platoId,
      'olor': instance.olor,
      'sabor': instance.sabor,
      'textura': instance.textura,
      'apariencia': instance.apariencia,
      'created_at': instance.createdAt?.toIso8601String(),
    };
