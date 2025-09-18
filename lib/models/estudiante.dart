import 'package:hive/hive.dart';

part 'estudiante.g.dart';

@HiveType(typeId: 0)
class Estudiante extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String nombre;

  @HiveField(2)
  String apellido;

  @HiveField(3)
  String email;

  @HiveField(4)
  String telefono;

  @HiveField(5)
  DateTime fechaNacimiento;

  @HiveField(6)
  String carrera;

  @HiveField(7)
  DateTime fechaRegistro;

  Estudiante({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.telefono,
    required this.fechaNacimiento,
    required this.carrera,
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  // Constructor para SQLite
  Estudiante.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        nombre = map['nombre'],
        apellido = map['apellido'],
        email = map['email'],
        telefono = map['telefono'],
        fechaNacimiento = DateTime.parse(map['fecha_nacimiento']),
        carrera = map['carrera'],
        fechaRegistro = DateTime.parse(map['fecha_registro']);

  // Convertir a Map para SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'fecha_nacimiento': fechaNacimiento.toIso8601String(),
      'carrera': carrera,
      'fecha_registro': fechaRegistro.toIso8601String(),
    };
  }

  String get nombreCompleto => '$nombre $apellido';

  @override
  String toString() {
    return 'Estudiante{id: $id, nombre: $nombre, apellido: $apellido, email: $email}';
  }
}