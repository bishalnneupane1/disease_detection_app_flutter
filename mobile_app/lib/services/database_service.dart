import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'crop_disease.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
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
        environmental_metadata TEXT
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
      diagnosis.toJson()..['is_validated'] = diagnosis.isValidated ? 1 : 0,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DiagnosisResult>> getAllDiagnoses() async {
    final db = await database;
    final maps = await db.query('diagnoses', orderBy: 'timestamp DESC');
    return maps
        .map((e) => DiagnosisResult.fromJson({
              ...e,
              'is_validated': e['is_validated'] == 1,
            }))
        .toList();
  }

  Future<List<DiagnosisResult>> getRecentDiagnoses({int limit = 5}) async {
    final db = await database;
    final maps = await db.query(
      'diagnoses',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps
        .map((e) => DiagnosisResult.fromJson({
              ...e,
              'is_validated': e['is_validated'] == 1,
            }))
        .toList();
  }

  Future<void> updateDiagnosisLabel(String id, String confirmedLabel) async {
    final db = await database;
    await db.update(
      'diagnoses',
      {
        'farmer_confirmed_label': confirmedLabel,
        'is_validated': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteDiagnosis(String id) async {
    final db = await database;
    await db.delete('diagnoses', where: 'id = ?', whereArgs: [id]);
  }

  // Get unvalidated diagnoses for research contribution
  Future<List<DiagnosisResult>> getUnvalidatedDiagnoses() async {
    final db = await database;
    final maps = await db.query(
      'diagnoses',
      where: 'is_validated = ?',
      whereArgs: [0],
      orderBy: 'timestamp DESC',
    );
    return maps
        .map((e) => DiagnosisResult.fromJson({
              ...e,
              'is_validated': false,
            }))
        .toList();
  }

  // Statistics
  Future<Map<String, int>> getDiseaseStatistics() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT predicted_disease, COUNT(*) as count 
      FROM diagnoses 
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

  Future<int> getTotalDiagnoses() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM diagnoses');
    return result.first['count'] as int;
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
