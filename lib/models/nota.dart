import 'package:hive/hive.dart';

part 'nota.g.dart';

@HiveType(typeId: 1)
class Nota extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int estudianteId;

  @HiveField(2)
  String materia;

  @HiveField(3)
  double calificacion;

  @HiveField(4)
  String tipoEvaluacion;

  @HiveField(5)
  DateTime fecha;

  @HiveField(6)
  String? observaciones;

  @HiveField(7)
  DateTime fechaRegistro;

  Nota({
    this.id,
    required this.estudianteId,
    required this.materia,
    required this.calificacion,
    required this.tipoEvaluacion,
    required this.fecha,
    this.observaciones,
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  // Constructor para SQLite
  Nota.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        estudianteId = map['estudiante_id'],
        materia = map['materia'],
        calificacion = map['calificacion'].toDouble(),
        tipoEvaluacion = map['tipo_evaluacion'],
        fecha = DateTime.parse(map['fecha']),
        observaciones = map['observaciones'],
        fechaRegistro = DateTime.parse(map['fecha_registro']);

  // Convertir a Map para SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'estudiante_id': estudianteId,
      'materia': materia,
      'calificacion': calificacion,
      'tipo_evaluacion': tipoEvaluacion,
      'fecha': fecha.toIso8601String(),
      'observaciones': observaciones,
      'fecha_registro': fechaRegistro.toIso8601String(),
    };
  }

  String get estadoCalificacion {
    if (calificacion >= 4.0) return 'Excelente';
    if (calificacion >= 3.5) return 'Bueno';
    if (calificacion >= 3.0) return 'Aceptable';
    return 'Insuficiente';
  }

  @override
  String toString() {
    return 'Nota{id: $id, estudianteId: $estudianteId, materia: $materia, calificacion: $calificacion}';
  }
}