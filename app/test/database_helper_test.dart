import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mixafy/database_helper.dart';
import 'package:mixafy/entities/artist.dart';
import 'package:mixafy/entities/mix.dart';
import 'package:mixafy/entities/spotify_playlist.dart';
import 'package:mixafy/entities/time_range.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const artistPhoto = 'https://i.scdn.co/image/ab6761610000e5eb00';
const playlistCover = 'https://i.scdn.co/image/ab67706c0000da8400';

/// A database as version 1.8.0 created it.
Future<void> createOldDatabase(String path) async {
  final db = await openDatabase(path, version: 2, onCreate: (db, _) async {
    await db.execute('CREATE TABLE mixes (id INTEGER PRIMARY KEY AUTOINCREMENT,'
        ' mixName TEXT UNIQUE, userId TEXT, timeRange TEXT,'
        ' includeSavedTracks INTEGER DEFAULT 0)');
    await db.execute('CREATE TABLE playlists (id TEXT PRIMARY KEY, name TEXT,'
        ' description TEXT, imageUrl TEXT)');
    await db.execute('CREATE TABLE mix_playlists (mixId INTEGER,'
        ' playlistId TEXT, PRIMARY KEY (mixId, playlistId))');
  });
  await db.insert('mixes',
      {'id': 1, 'mixName': 'Old', 'userId': 'me', 'timeRange': 'oneYear'});
  for (final (id, description, image) in [
    ('artist', null, artistPhoto),
    ('playlist', '', playlistCover),
    ('plain', null, null),
  ]) {
    await db.insert('playlists', {
      'id': id,
      'name': id,
      'description': description,
      'imageUrl': image,
    });
    await db.insert('mix_playlists', {'mixId': 1, 'playlistId': id});
  }
  await db.close();
}

void main() {
  late Directory directory;

  // DatabaseHelper keeps one database open, so the tests share it.
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    directory = await Directory.systemTemp.createTemp('mixafy_test');
    await databaseFactory.setDatabasesPath(directory.path);
    await createOldDatabase(join(directory.path, 'mixafy.db'));
  });

  tearDownAll(() async {
    await (await DatabaseHelper().database).close();
    await directory.delete(recursive: true);
  });

  test('keeps old mixes and recognises their artists', () async {
    final mix = (await DatabaseHelper().loadAllMixes()).single;
    expect(mix.mixName, 'Old');
    expect({
      for (final item in mix.items) item.id: item is Artist
    }, {
      'artist': true,
      'playlist': false,
      'plain': false,
    });
  });

  test('loads artists and playlists as they were saved', () async {
    final db = DatabaseHelper();
    await db.saveMix(Mix(
      mixName: 'New',
      userId: 'me',
      items: [
        // Already in the database with the wrong type.
        Artist('plain', name: 'Singer', imageUrl: null, spotifyUrl: null),
        SpotifyPlaylist(
            id: 'p',
            name: 'P',
            description: null,
            imageUrl: null,
            spotifyUrl: null),
      ],
      includeSavedTracks: false,
      timeRange: TimeRange.oneMonth(),
    ));

    final mixes = {for (final m in await db.loadAllMixes()) m.mixName: m};
    final items = {for (final item in mixes['New']!.items) item.id: item};
    expect(items['plain'], isA<Artist>());
    expect(items['plain']!.name, 'Singer');
    expect(items['p'], isA<SpotifyPlaylist>());
    expect(mixes['Old']!.items, hasLength(3));
  });
}
