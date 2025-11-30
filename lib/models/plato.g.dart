// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plato.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Plato _$PlatoFromJson(Map<String, dynamic> json) => Plato(
  id: (json['id'] as num?)?.toInt(),
  nombre: json['nombre'] as String,
  descripcion: json['descripcion'] as String,
  imagenUrl: json['imagen_url'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  createdBy: json['created_by'] as String?,
);

Map<String, dynamic> _$PlatoToJson(Plato instance) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'descripcion': instance.descripcion,
  'imagen_url': instance.imagenUrl,
  'created_at': instance.createdAt?.toIso8601String(),
  'created_by': instance.createdBy,
};
