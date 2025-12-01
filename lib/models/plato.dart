import 'package:json_annotation/json_annotation.dart';

part 'plato.g.dart';

@JsonSerializable()
class Plato {
  final int? id;
  final String nombre;
  final String descripcion;

  @JsonKey(name: 'imagen_url')
  final String? imagenUrl;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'created_by')
  final String? createdBy;

  const Plato({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.imagenUrl,
    this.createdAt,
    this.createdBy,
  });

  factory Plato.fromJson(Map<String, dynamic> json) => _$PlatoFromJson(json);

  Map<String, dynamic> toJson() => _$PlatoToJson(this);
}
