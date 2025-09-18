import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../database/database_helper.dart';
import '../database/hive_helper.dart';

enum DatabaseType { sqlite, hive }

class EstudianteProvider with ChangeNotifier {
  List<Estudiante> _estudiantes = [];
  DatabaseType _databaseType = DatabaseType.sqlite;
  bool _isLoading = false;

  List<Estudiante> get estudiantes => _estudiantes;
  DatabaseType get databaseType => _databaseType;
  bool get isLoading => _isLoading;

  void setDatabaseType(DatabaseType type) {
    _databaseType = type;
    loadEstudiantes();
    notifyListeners();
  }

  Future<void> loadEstudiantes() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_databaseType == DatabaseType.sqlite) {
        _estudiantes = await DatabaseHelper().getEstudiantes();
      } else {
        await HiveHelper.init();
        _estudiantes = HiveHelper.getEstudiantes();
      }
    } catch (e) {
      debugPrint('Error al cargar estudiantes: $e');
      _estudiantes = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addEstudiante(Estudiante estudiante) async {
    try {
      if (_databaseType == DatabaseType.sqlite) {
        int id = await DatabaseHelper().insertEstudiante(estudiante);
        estudiante.id = id;
      } else {
        await HiveHelper.insertEstudiante(estudiante);
      }
      
      _estudiantes.add(estudiante);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al agregar estudiante: $e');
      return false;
    }
  }

  Future<bool> updateEstudiante(Estudiante estudiante) async {
    try {
      if (_databaseType == DatabaseType.sqlite) {
        await DatabaseHelper().updateEstudiante(estudiante);
      } else {
        await HiveHelper.updateEstudiante(estudiante);
      }

      int index = _estudiantes.indexWhere((e) => e.id == estudiante.id);
      if (index != -1) {
        _estudiantes[index] = estudiante;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error al actualizar estudiante: $e');
      return false;
    }
  }

  Future<bool> deleteEstudiante(int id) async {
    try {
      if (_databaseType == DatabaseType.sqlite) {
        await DatabaseHelper().deleteEstudiante(id);
      } else {
        await HiveHelper.deleteEstudiante(id);
      }

      _estudiantes.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al eliminar estudiante: $e');
      return false;
    }
  }

  Estudiante? getEstudianteById(int id) {
    try {
      return _estudiantes.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Estudiante> searchEstudiantes(String query) {
    if (query.isEmpty) return _estudiantes;
    
    return _estudiantes.where((estudiante) {
      return estudiante.nombre.toLowerCase().contains(query.toLowerCase()) ||
             estudiante.apellido.toLowerCase().contains(query.toLowerCase()) ||
             estudiante.email.toLowerCase().contains(query.toLowerCase()) ||
             estudiante.carrera.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Estudiante> getEstudiantesByCarrera(String carrera) {
    return _estudiantes.where((e) => e.carrera == carrera).toList();
  }

  List<String> getCarrerasUnicas() {
    return _estudiantes.map((e) => e.carrera).toSet().toList()..sort();
  }

  int get totalEstudiantes => _estudiantes.length;
}