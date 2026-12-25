import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mixafy/spotify_auth.dart';

/// Keeps the Spotify session and renews the access token without the user.
class TokenManager {
  static const _sessionKey = 'spotifySession';

  // Used by versions up to 1.8.0, which had no refresh token.
  static const _oldKeys = ['spotifyToken', 'spotifyTokenTimestamp'];

  // Renew a bit early, so that the token does not expire during a request.
  static const _expiryMargin = Duration(minutes: 1);

  final SpotifyAuth _auth;
  final FlutterSecureStorage _storage;

  SpotifySession? _session;
  late final Future<void> _loaded = _load();
  Future<String>? _refreshing;

  TokenManager({SpotifyAuth? auth, FlutterSecureStorage? storage})
      : _auth = auth ?? SpotifyAuth(),
        _storage = storage ?? const FlutterSecureStorage();

  Future<void> _load() async {
    try {
      final json = await _storage.read(key: _sessionKey);
      if (json != null) _session = SpotifySession.fromJson(jsonDecode(json));
      for (final key in _oldKeys) {
        await _storage.delete(key: key);
      }
    } catch (e) {
      // For example, a backup restored on another phone cannot be decrypted.
      debugPrint('Could not read the saved session: ${e.runtimeType}');
    }
  }

  Future<bool> hasSession() async {
    await _loaded;
    return _session != null;
  }

  Future<void> login() async {
    await _loaded;
    await _save(await _auth.login());
  }

  /// Returns a valid access token. Pass the token that Spotify rejected as
  /// [rejectedToken] to get a different one.
  ///
  /// Throws [SessionExpiredException] if the user must log in again.
  Future<String> getAccessToken({String? rejectedToken}) async {
    await _loaded;
    final session = _session;
    if (session == null) throw SessionExpiredException();

    final isFresh =
        DateTime.now().isBefore(session.expiresAt.subtract(_expiryMargin));
    if (isFresh && session.accessToken != rejectedToken) {
      return session.accessToken;
    }
    // Requests at the same time share one renewal, because Spotify can replace
    // the refresh token when it is used.
    return _refreshing ??=
        _refresh(session).whenComplete(() => _refreshing = null);
  }

  Future<String> _refresh(SpotifySession session) async {
    try {
      final renewed = await _auth.refresh(session.refreshToken);
      await _save(renewed);
      return renewed.accessToken;
    } on SessionExpiredException {
      await clear();
      rethrow;
    }
  }

  Future<void> _save(SpotifySession session) async {
    _session = session;
    try {
      await _storage.write(
          key: _sessionKey, value: jsonEncode(session.toJson()));
    } catch (e) {
      // The session still works until the app closes.
      debugPrint('Could not save the session: ${e.runtimeType}');
    }
  }

  Future<void> clear() async {
    _session = null;
    try {
      await _storage.delete(key: _sessionKey);
    } catch (e) {
      debugPrint('Could not delete the session: ${e.runtimeType}');
    }
  }
}
