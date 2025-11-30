import 'package:json_annotation/json_annotation.dart';

part 'evaluacion.g.dart';

@JsonSerializable()
class Evaluacion {
  final int? id;

  @JsonKey(name: 'plato_id')
  final int platoId;

  final int olor;
  final int sabor;
  final int textura;
  final int apariencia;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const Evaluacion({
    this.id,
    required this.platoId,
    required this.olor,
    required this.sabor,
    required this.textura,
    required this.apariencia,
    this.createdAt,
  });

  factory Evaluacion.fromJson(Map<String, dynamic> json) =>
      _$EvaluacionFromJson(json);

  Map<String, dynamic> toJson() => _$EvaluacionToJson(this);
}
