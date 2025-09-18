import 'package:hive/hive.dart';
import '../models/estudiante.dart';
import '../models/nota.dart';

class HiveHelper {
  static const String estudiantesBox = 'estudiantes';
  static const String notasBox = 'notas';
  static const String contadoresBox = 'contadores';

  static Future<void> init() async {
    await Hive.openBox<Estudiante>(estudiantesBox);
    await Hive.openBox<Nota>(notasBox);
    await Hive.openBox<int>(contadoresBox);
  }

  // Obtener boxes
  static Box<Estudiante> get _estudiantesBox => Hive.box<Estudiante>(estudiantesBox);
  static Box<Nota> get _notasBox => Hive.box<Nota>(notasBox);
  static Box<int> get _contadoresBox => Hive.box<int>(contadoresBox);

  // Generar IDs únicos
  static int _getNextEstudianteId() {
    int currentId = _contadoresBox.get('estudiante_id', defaultValue: 0)!;
    int nextId = currentId + 1;
    _contadoresBox.put('estudiante_id', nextId);
    return nextId;
  }

  static int _getNextNotaId() {
    int currentId = _contadoresBox.get('nota_id', defaultValue: 0)!;
    int nextId = currentId + 1;
    _contadoresBox.put('nota_id', nextId);
    return nextId;
  }

  // CRUD Estudiantes
  static Future<int> insertEstudiante(Estudiante estudiante) async {
    estudiante.id = _getNextEstudianteId();
    await _estudiantesBox.put(estudiante.id, estudiante);
    return estudiante.id!;
  }

  static List<Estudiante> getEstudiantes() {
    return _estudiantesBox.values.toList();
  }

  static Estudiante? getEstudiante(int id) {
    return _estudiantesBox.get(id);
  }

  static Future<void> updateEstudiante(Estudiante estudiante) async {
    if (estudiante.id != null) {
      await _estudiantesBox.put(estudiante.id, estudiante);
    }
  }

  static Future<void> deleteEstudiante(int id) async {
    await _estudiantesBox.delete(id);
    // También eliminar todas las notas del estudiante
    final notasAEliminar = _notasBox.values
        .where((nota) => nota.estudianteId == id)
        .toList();
    
    for (var nota in notasAEliminar) {
      if (nota.id != null) {
        await _notasBox.delete(nota.id);
      }
    }
  }

  // CRUD Notas
  static Future<int> insertNota(Nota nota) async {
    nota.id = _getNextNotaId();
    await _notasBox.put(nota.id, nota);
    return nota.id!;
  }

  static List<Nota> getNotas() {
    return _notasBox.values.toList();
  }

  static List<Nota> getNotasByEstudiante(int estudianteId) {
    return _notasBox.values
        .where((nota) => nota.estudianteId == estudianteId)
        .toList();
  }

  static Nota? getNota(int id) {
    return _notasBox.get(id);
  }

  static Future<void> updateNota(Nota nota) async {
    if (nota.id != null) {
      await _notasBox.put(nota.id, nota);
    }
  }

  static Future<void> deleteNota(int id) async {
    await _notasBox.delete(id);
  }

  static double getPromedioEstudiante(int estudianteId) {
    final notas = getNotasByEstudiante(estudianteId);
    if (notas.isEmpty) return 0.0;
    
    double suma = notas.fold(0.0, (sum, nota) => sum + nota.calificacion);
    return suma / notas.length;
  }

  // Métodos de utilidad
  static Future<void> clearAllData() async {
    await _estudiantesBox.clear();
    await _notasBox.clear();
    await _contadoresBox.clear();
  }

  static Future<void> close() async {
    await _estudiantesBox.close();
    await _notasBox.close();
    await _contadoresBox.close();
  }

  // Estadísticas
  static Map<String, dynamic> getEstadisticas() {
    final estudiantes = getEstudiantes();
    final notas = getNotas();
    
    if (notas.isEmpty) {
      return {
        'totalEstudiantes': estudiantes.length,
        'totalNotas': 0,
        'promedioGeneral': 0.0,
        'mejorPromedio': 0.0,
        'peorPromedio': 0.0,
      };
    }

    double sumaTotal = notas.fold(0.0, (sum, nota) => sum + nota.calificacion);
    double promedioGeneral = sumaTotal / notas.length;

    List<double> promediosEstudiantes = estudiantes
        .map((e) => getPromedioEstudiante(e.id!))
        .where((promedio) => promedio > 0)
        .toList();

    double mejorPromedio = promediosEstudiantes.isNotEmpty 
        ? promediosEstudiantes.reduce((a, b) => a > b ? a : b)
        : 0.0;
    
    double peorPromedio = promediosEstudiantes.isNotEmpty
        ? promediosEstudiantes.reduce((a, b) => a < b ? a : b)
        : 0.0;

    return {
      'totalEstudiantes': estudiantes.length,
      'totalNotas': notas.length,
      'promedioGeneral': promedioGeneral,
      'mejorPromedio': mejorPromedio,
      'peorPromedio': peorPromedio,
    };
  }
}