import 'dart:async';

import 'package:mixafy/entities/artist.dart';
import 'package:mixafy/entities/mix.dart';
import 'package:mixafy/entities/selectable_item.dart';
import 'package:mixafy/entities/spotify_playlist.dart';
import 'package:mixafy/entities/time_range.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;
  static Database? _database;

  // The playlists table also holds artists. The type tells them apart.
  static const _playlistType = 'playlist';
  static const _artistType = 'artist';

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = await getDatabasesPath();
    final dbPath = join(path, 'mixafy.db');

    return await openDatabase(
      dbPath,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
  CREATE TABLE mixes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mixName TEXT UNIQUE,
    userId TEXT,
    timeRange TEXT,
    includeSavedTracks INTEGER DEFAULT 0
  )
''');

        await db.execute('''
  CREATE TABLE playlists (
    id TEXT PRIMARY KEY,
    name TEXT,
    description TEXT,
    imageUrl TEXT,
    type TEXT NOT NULL DEFAULT '$_playlistType'
  )
''');

        await db.execute('''
  CREATE TABLE mix_playlists (
    mixId INTEGER,
    playlistId TEXT,
    FOREIGN KEY (mixId) REFERENCES mixes(id) ON DELETE CASCADE,
    FOREIGN KEY (playlistId) REFERENCES playlists(id) ON DELETE CASCADE,
    PRIMARY KEY (mixId, playlistId)
  )
''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE mixes ADD COLUMN includeSavedTracks INTEGER DEFAULT 0');
        }
        if (oldVersion < 3) {
          await db.execute(
              "ALTER TABLE playlists ADD COLUMN type TEXT NOT NULL DEFAULT '$_playlistType'");
          // Older versions saved artists as playlists. Artists never had a
          // description, and Spotify's artist photos share this prefix.
          await db.update('playlists', {'type': _artistType},
              where: "description IS NULL AND imageUrl LIKE '%/ab676161%'");
        }
      },
    );
  }

  Future<void> saveMix(Mix mix) async {
    final db = await database;
    final mixId = await db.insert(
      'mixes',
      {
        'mixName': mix.mixName,
        'userId': mix.userId,
        'timeRange': mix.timeRange.toJson(),
        'includeSavedTracks': mix.includeSavedTracks ? 1 : 0
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    for (var item in mix.items) {
      final row = {
        'id': item.id,
        'name': item.name,
        'description': item.description,
        'imageUrl': item.imageUrl,
        'type': item is Artist ? _artistType : _playlistType,
      };
      // Other mixes can use the same item, so update it instead of replacing it.
      final updated = await db
          .update('playlists', row, where: 'id = ?', whereArgs: [item.id]);
      if (updated == 0) await db.insert('playlists', row);

      await db.insert(
        'mix_playlists',
        {'mixId': mixId, 'playlistId': item.id},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<List<Mix>> loadAllMixes() async {
    final db = await database;
    final List<Map<String, dynamic>> mixRows = await db.query('mixes');
    List<Mix> mixes = [];

    for (var mixRow in mixRows) {
      final mixId = mixRow['id'];
      final playlistRows = await db.rawQuery('''
      SELECT p.* FROM playlists p
      JOIN mix_playlists mp ON p.id = mp.playlistId
      WHERE mp.mixId = ?
    ''', [mixId]);

      final items = playlistRows.map(_itemFromRow).toList();

      mixes.add(Mix(
        mixName: mixRow['mixName'],
        userId: mixRow['userId'],
        timeRange: TimeRange.fromJson(mixRow['timeRange']),
        items: items,
        includeSavedTracks: (mixRow['includeSavedTracks'] ?? 0) == 1,
      ));
    }

    return mixes;
  }

  SelectableItem _itemFromRow(Map<String, dynamic> row) =>
      row['type'] == _artistType
          ? Artist(row['id'],
              name: row['name'], imageUrl: row['imageUrl'], spotifyUrl: null)
          : SpotifyPlaylist.fromJson(row);

  Future<bool> deleteMix(String mixName) async {
    final db = await database;
    final deleted =
        await db.delete('mixes', where: 'mixName = ?', whereArgs: [mixName]);
    return deleted == 1;
  }
}
