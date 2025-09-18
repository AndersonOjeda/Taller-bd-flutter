import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/estudiante.dart';
import '../models/nota.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'estudiantes.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Crear tabla estudiantes
    await db.execute('''
      CREATE TABLE estudiantes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        telefono TEXT NOT NULL,
        fecha_nacimiento TEXT NOT NULL,
        carrera TEXT NOT NULL,
        fecha_registro TEXT NOT NULL
      )
    ''');

    // Crear tabla notas
    await db.execute('''
      CREATE TABLE notas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        estudiante_id INTEGER NOT NULL,
        materia TEXT NOT NULL,
        calificacion REAL NOT NULL,
        tipo_evaluacion TEXT NOT NULL,
        fecha TEXT NOT NULL,
        observaciones TEXT,
        fecha_registro TEXT NOT NULL,
        FOREIGN KEY (estudiante_id) REFERENCES estudiantes (id) ON DELETE CASCADE
      )
    ''');
  }

  // CRUD Estudiantes
  Future<int> insertEstudiante(Estudiante estudiante) async {
    final db = await database;
    return await db.insert('estudiantes', estudiante.toMap());
  }

  Future<List<Estudiante>> getEstudiantes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('estudiantes');
    return List.generate(maps.length, (i) => Estudiante.fromMap(maps[i]));
  }

  Future<Estudiante?> getEstudiante(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'estudiantes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Estudiante.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateEstudiante(Estudiante estudiante) async {
    final db = await database;
    return await db.update(
      'estudiantes',
      estudiante.toMap(),
      where: 'id = ?',
      whereArgs: [estudiante.id],
    );
  }

  Future<int> deleteEstudiante(int id) async {
    final db = await database;
    return await db.delete(
      'estudiantes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Notas
  Future<int> insertNota(Nota nota) async {
    final db = await database;
    return await db.insert('notas', nota.toMap());
  }

  Future<List<Nota>> getNotas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('notas');
    return List.generate(maps.length, (i) => Nota.fromMap(maps[i]));
  }

  Future<List<Nota>> getNotasByEstudiante(int estudianteId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notas',
      where: 'estudiante_id = ?',
      whereArgs: [estudianteId],
    );
    return List.generate(maps.length, (i) => Nota.fromMap(maps[i]));
  }

  Future<Nota?> getNota(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notas',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Nota.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateNota(Nota nota) async {
    final db = await database;
    return await db.update(
      'notas',
      nota.toMap(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  Future<int> deleteNota(int id) async {
    final db = await database;
    return await db.delete(
      'notas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getPromedioEstudiante(int estudianteId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT AVG(calificacion) as promedio FROM notas WHERE estudiante_id = ?',
      [estudianteId],
    );
    return result.first['promedio'] as double? ?? 0.0;
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}