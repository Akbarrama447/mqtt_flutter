import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/sensor_data.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'sensor_data.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sensor_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL,
        temperature REAL NOT NULL,
        humidity REAL NOT NULL
      )
    ''');
  }

  Future<int> insertSensorData(SensorData sensorData) async {
    final db = await database;
    return await db.insert('sensor_data', sensorData.toMap());
  }

  Future<List<SensorData>> getAllSensorData() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('sensor_data', orderBy: 'timestamp DESC');
    
    return List.generate(maps.length, (i) {
      return SensorData.fromMap(maps[i]);
    });
  }

  Future<List<SensorData>> getSensorDataByDateRange(DateTime start, DateTime end) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sensor_data',
      where: 'timestamp BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'timestamp DESC',
    );
    
    return List.generate(maps.length, (i) {
      return SensorData.fromMap(maps[i]);
    });
  }

  Future<void> clearSensorData() async {
    final db = await database;
    await db.delete('sensor_data');
  }
}