// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'estudiante.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EstudianteAdapter extends TypeAdapter<Estudiante> {
  @override
  final int typeId = 0;

  @override
  Estudiante read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Estudiante(
      id: fields[0] as int?,
      nombre: fields[1] as String,
      apellido: fields[2] as String,
      email: fields[3] as String,
      telefono: fields[4] as String,
      fechaNacimiento: fields[5] as DateTime,
      carrera: fields[6] as String,
      fechaRegistro: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Estudiante obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nombre)
      ..writeByte(2)
      ..write(obj.apellido)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.telefono)
      ..writeByte(5)
      ..write(obj.fechaNacimiento)
      ..writeByte(6)
      ..write(obj.carrera)
      ..writeByte(7)
      ..write(obj.fechaRegistro);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EstudianteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}