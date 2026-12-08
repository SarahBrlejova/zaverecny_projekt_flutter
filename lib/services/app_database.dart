import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasePath = await getDatabasesPath();

    _database = await openDatabase(
      path.join(databasePath, 'prevozy.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transports (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            patientName TEXT NOT NULL,
            phone TEXT NOT NULL,
            fromAddress TEXT NOT NULL,
            fromLatitude REAL NOT NULL,
            fromLongitude REAL NOT NULL,
            toAddress TEXT NOT NULL,
            toLatitude REAL NOT NULL,
            toLongitude REAL NOT NULL,
            time TEXT NOT NULL,
            direction TEXT NOT NULL,
            mobility TEXT NOT NULL,
            note TEXT NOT NULL,
            status TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE stops (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            time TEXT NOT NULL,
            address TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            km REAL NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE shifts (
            date TEXT PRIMARY KEY,
            startTime TEXT NOT NULL,
            startKm INTEGER NOT NULL,
            endTime TEXT,
            endKm INTEGER,
            routeKm REAL
          )
        ''');
      },
    );

    return _database!;
  }
}
