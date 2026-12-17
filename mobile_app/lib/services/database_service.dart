import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal() : _path = null;

  /// Opens the database at [path] instead of the app's own folder.
  DatabaseService.at(String path) : _path = path;

  final String? _path;

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = _path ??
        join(
            (await getApplicationDocumentsDirectory()).path, 'crop_disease.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createTables,
      onUpgrade: _upgradeTables,
    );
  }

  Future<void> _upgradeTables(Database db, int from, int to) async {
    if (from < 2) {
      // Version 1 only ever saved placeholder results.
      await db.execute(
          'ALTER TABLE diagnoses ADD COLUMN is_demo INTEGER NOT NULL DEFAULT 0');
      await db.execute(
          'ALTER TABLE diagnoses ADD COLUMN is_uploaded INTEGER NOT NULL DEFAULT 0');
      await db.update('diagnoses', {'is_demo': 1});
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  DiagnosisResult _fromRow(Map<String, Object?> row) {
    return DiagnosisResult.fromJson({
      ...row,
      'is_validated': row['is_validated'] == 1,
      'is_demo': row['is_demo'] == 1,
    });
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE diagnoses (
        id TEXT PRIMARY KEY,
        image_path TEXT NOT NULL,
        predicted_disease TEXT NOT NULL,
        confidence REAL NOT NULL,
        crop_type TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        farmer_confirmed_label TEXT,
        is_validated INTEGER DEFAULT 0,
        environmental_metadata TEXT,
        is_demo INTEGER NOT NULL DEFAULT 0,
        is_uploaded INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE diseases (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        crop TEXT NOT NULL,
        description TEXT,
        symptoms TEXT,
        causes TEXT,
        image_url TEXT,
        severity REAL DEFAULT 0.5
      )
    ''');

    await db.execute('''
      CREATE TABLE treatments (
        id TEXT PRIMARY KEY,
        disease_id TEXT NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        description TEXT,
        dosage TEXT,
        application_method TEXT,
        frequency TEXT,
        precautions TEXT,
        source_citation TEXT,
        FOREIGN KEY (disease_id) REFERENCES diseases (id)
      )
    ''');
  }

  // Diagnosis operations
  Future<void> saveDiagnosis(DiagnosisResult diagnosis) async {
    final db = await database;
    await db.insert(
      'diagnoses',
      diagnosis.toJson()
        ..['is_validated'] = diagnosis.isValidated ? 1 : 0
        ..['is_demo'] = diagnosis.isDemo ? 1 : 0,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DiagnosisResult>> getAllDiagnoses() async {
    final db = await database;
    final maps = await db.query('diagnoses', orderBy: 'timestamp DESC');
    return maps.map(_fromRow).toList();
  }

  Future<List<DiagnosisResult>> getRecentDiagnoses({int limit = 5}) async {
    final db = await database;
    final maps = await db.query(
      'diagnoses',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map(_fromRow).toList();
  }

  Future<void> updateDiagnosisLabel(String id, String confirmedLabel) async {
    final db = await database;
    await db.update(
      'diagnoses',
      {
        'farmer_confirmed_label': confirmedLabel,
        'is_validated': 1,
        'is_uploaded': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Confirmed scans the server does not have yet.
  Future<List<DiagnosisResult>> getPendingUploads() async {
    final db = await database;
    final maps = await db.query(
      'diagnoses',
      where: 'is_validated = 1 AND is_uploaded = 0 AND is_demo = 0',
      orderBy: 'timestamp',
    );
    return maps.map(_fromRow).toList();
  }

  Future<void> markUploaded(String id) async {
    final db = await database;
    await db.update('diagnoses', {'is_uploaded': 1},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteDiagnosis(String id) async {
    final db = await database;
    await db.delete('diagnoses', where: 'id = ?', whereArgs: [id]);
  }

  // Statistics
  Future<Map<String, int>> getDiseaseStatistics() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT predicted_disease, COUNT(*) as count 
      FROM diagnoses 
      WHERE is_demo = 0
      GROUP BY predicted_disease 
      ORDER BY count DESC
    ''');

    return Map.fromEntries(
      result.map((e) => MapEntry(
            e['predicted_disease'] as String,
            e['count'] as int,
          )),
    );
  }

  // Save image to local storage
  Future<String> saveImage(File imageFile) async {
    final directory = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${directory.path}/images');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedImage = await imageFile.copy('${imagesDir.path}/$fileName');
    return savedImage.path;
  }
}
