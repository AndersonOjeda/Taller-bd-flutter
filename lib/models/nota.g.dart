// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nota.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NotaAdapter extends TypeAdapter<Nota> {
  @override
  final int typeId = 1;

  @override
  Nota read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Nota(
      id: fields[0] as int?,
      estudianteId: fields[1] as int,
      materia: fields[2] as String,
      calificacion: fields[3] as double,
      tipoEvaluacion: fields[4] as String,
      fecha: fields[5] as DateTime,
      observaciones: fields[6] as String?,
      fechaRegistro: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Nota obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.estudianteId)
      ..writeByte(2)
      ..write(obj.materia)
      ..writeByte(3)
      ..write(obj.calificacion)
      ..writeByte(4)
      ..write(obj.tipoEvaluacion)
      ..writeByte(5)
      ..write(obj.fecha)
      ..writeByte(6)
      ..write(obj.observaciones)
      ..writeByte(7)
      ..write(obj.fechaRegistro);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}