import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/profile.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'aura_profiles.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profiles(
            id TEXT PRIMARY KEY,
            name TEXT,
            icon TEXT,
            ringtoneVolume REAL,
            notificationVolume REAL,
            mediaVolume REAL,
            alarmVolume REAL,
            ringerMode INTEGER,
            dndEnabled INTEGER
          )
        ''');
        
        // Insert some default profiles
        await _insertDefaultProfiles(db);
      },
    );
  }

  Future<void> _insertDefaultProfiles(Database db) async {
    final defaults = [
      Profile(name: 'General', icon: 'volume-high', ringtoneVolume: 0.7, notificationVolume: 0.7, mediaVolume: 0.5, alarmVolume: 0.8, ringerMode: AudioProfileMode.normal),
      Profile(name: 'Office', icon: 'briefcase', ringtoneVolume: 0.3, notificationVolume: 0.2, mediaVolume: 0.0, alarmVolume: 0.5, ringerMode: AudioProfileMode.vibrate),
      Profile(name: 'Silent', icon: 'bell-slash', ringtoneVolume: 0.0, notificationVolume: 0.0, mediaVolume: 0.0, alarmVolume: 0.0, ringerMode: AudioProfileMode.silent, dndEnabled: true),
      Profile(name: 'Outdoor', icon: 'sun', ringtoneVolume: 1.0, notificationVolume: 1.0, mediaVolume: 0.8, alarmVolume: 1.0, ringerMode: AudioProfileMode.normal),
    ];

    for (var profile in defaults) {
      await db.insert('profiles', profile.toMap());
    }
  }

  Future<List<Profile>> getProfiles() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('profiles');
    return List.generate(maps.length, (i) => Profile.fromMap(maps[i]));
  }

  Future<void> insertProfile(Profile profile) async {
    final db = await database;
    await db.insert('profiles', profile.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateProfile(Profile profile) async {
    final db = await database;
    await db.update('profiles', profile.toMap(), where: 'id = ?', whereArgs: [profile.id]);
  }

  Future<void> deleteProfile(String id) async {
    final db = await database;
    await db.delete('profiles', where: 'id = ?', whereArgs: [id]);
  }
}
