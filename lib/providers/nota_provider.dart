import 'package:flutter/material.dart';
import '../models/nota.dart';
import '../database/database_helper.dart';
import '../database/hive_helper.dart';
import 'estudiante_provider.dart';

class NotaProvider with ChangeNotifier {
  List<Nota> _notas = [];
  DatabaseType _databaseType = DatabaseType.sqlite;
  bool _isLoading = false;

  List<Nota> get notas => _notas;
  DatabaseType get databaseType => _databaseType;
  bool get isLoading => _isLoading;

  void setDatabaseType(DatabaseType type) {
    _databaseType = type;
    loadNotas();
    notifyListeners();
  }

  Future<void> loadNotas() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_databaseType == DatabaseType.sqlite) {
        _notas = await DatabaseHelper().getNotas();
      } else {
        await HiveHelper.init();
        _notas = HiveHelper.getNotas();
      }
    } catch (e) {
      debugPrint('Error al cargar notas: $e');
      _notas = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addNota(Nota nota) async {
    try {
      if (_databaseType == DatabaseType.sqlite) {
        int id = await DatabaseHelper().insertNota(nota);
        nota.id = id;
      } else {
        await HiveHelper.insertNota(nota);
      }
      
      _notas.add(nota);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al agregar nota: $e');
      return false;
    }
  }

  Future<bool> updateNota(Nota nota) async {
    try {
      if (_databaseType == DatabaseType.sqlite) {
        await DatabaseHelper().updateNota(nota);
      } else {
        await HiveHelper.updateNota(nota);
      }

      int index = _notas.indexWhere((n) => n.id == nota.id);
      if (index != -1) {
        _notas[index] = nota;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error al actualizar nota: $e');
      return false;
    }
  }

  Future<bool> deleteNota(int id) async {
    try {
      if (_databaseType == DatabaseType.sqlite) {
        await DatabaseHelper().deleteNota(id);
      } else {
        await HiveHelper.deleteNota(id);
      }

      _notas.removeWhere((n) => n.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al eliminar nota: $e');
      return false;
    }
  }

  List<Nota> getNotasByEstudiante(int estudianteId) {
    return _notas.where((nota) => nota.estudianteId == estudianteId).toList();
  }

  List<Nota> getNotasByMateria(String materia) {
    return _notas.where((nota) => nota.materia == materia).toList();
  }

  double getPromedioEstudiante(int estudianteId) {
    if (_databaseType == DatabaseType.sqlite) {
      // Para SQLite, podríamos hacer una consulta directa, pero usaremos el método local
      final notasEstudiante = getNotasByEstudiante(estudianteId);
      if (notasEstudiante.isEmpty) return 0.0;
      
      double suma = notasEstudiante.fold(0.0, (sum, nota) => sum + nota.calificacion);
      return suma / notasEstudiante.length;
    } else {
      return HiveHelper.getPromedioEstudiante(estudianteId);
    }
  }

  double getPromedioMateria(String materia) {
    final notasMateria = getNotasByMateria(materia);
    if (notasMateria.isEmpty) return 0.0;
    
    double suma = notasMateria.fold(0.0, (sum, nota) => sum + nota.calificacion);
    return suma / notasMateria.length;
  }

  List<String> getMateriasUnicas() {
    return _notas.map((n) => n.materia).toSet().toList()..sort();
  }

  List<String> getTiposEvaluacionUnicos() {
    return _notas.map((n) => n.tipoEvaluacion).toSet().toList()..sort();
  }

  List<Nota> searchNotas(String query) {
    if (query.isEmpty) return _notas;
    
    return _notas.where((nota) {
      return nota.materia.toLowerCase().contains(query.toLowerCase()) ||
             nota.tipoEvaluacion.toLowerCase().contains(query.toLowerCase()) ||
             (nota.observaciones?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  Map<String, dynamic> getEstadisticasGenerales() {
    if (_notas.isEmpty) {
      return {
        'totalNotas': 0,
        'promedioGeneral': 0.0,
        'mejorNota': 0.0,
        'peorNota': 0.0,
        'notasExcelentes': 0,
        'notasBuenas': 0,
        'notasAceptables': 0,
        'notasInsuficientes': 0,
      };
    }

    double suma = _notas.fold(0.0, (sum, nota) => sum + nota.calificacion);
    double promedioGeneral = suma / _notas.length;
    
    double mejorNota = _notas.map((n) => n.calificacion).reduce((a, b) => a > b ? a : b);
    double peorNota = _notas.map((n) => n.calificacion).reduce((a, b) => a < b ? a : b);

    int notasExcelentes = _notas.where((n) => n.calificacion >= 4.0).length;
    int notasBuenas = _notas.where((n) => n.calificacion >= 3.5 && n.calificacion < 4.0).length;
    int notasAceptables = _notas.where((n) => n.calificacion >= 3.0 && n.calificacion < 3.5).length;
    int notasInsuficientes = _notas.where((n) => n.calificacion < 3.0).length;

    return {
      'totalNotas': _notas.length,
      'promedioGeneral': promedioGeneral,
      'mejorNota': mejorNota,
      'peorNota': peorNota,
      'notasExcelentes': notasExcelentes,
      'notasBuenas': notasBuenas,
      'notasAceptables': notasAceptables,
      'notasInsuficientes': notasInsuficientes,
    };
  }

  int get totalNotas => _notas.length;

  double get promedioGeneral {
    if (_notas.isEmpty) return 0.0;
    double suma = _notas.fold(0.0, (sum, nota) => sum + nota.calificacion);
    return suma / _notas.length;
  }

  int get notasAprobadas => _notas.where((n) => n.calificacion >= 3.0).length;

  int get notasReprobadas => _notas.where((n) => n.calificacion < 3.0).length;
}