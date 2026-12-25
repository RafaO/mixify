import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

final String clientId = dotenv.env['spotify_client_id'] ?? '';
const redirectScheme = 'mixafy';
const redirectUri = '$redirectScheme://callback';
final String scopes = [
  "playlist-read-private",
  "user-modify-playback-state",
  "user-read-playback-state",
  "user-read-currently-playing",
  "user-follow-read",
  "user-library-read",
  "app-remote-control"
].join(' ');

/// The tokens of one login. The access token lasts one hour. The refresh token
/// gets new access tokens for up to six months.
class SpotifySession {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  SpotifySession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  /// Spotify does not always send a new refresh token. If it does not, the
  /// [previousRefreshToken] stays valid.
  factory SpotifySession.fromResponse(Map<String, dynamic> response,
          {String? previousRefreshToken}) =>
      SpotifySession(
        accessToken: response['access_token'] as String,
        refreshToken:
            (response['refresh_token'] ?? previousRefreshToken) as String,
        expiresAt: DateTime.now()
            .add(Duration(seconds: (response['expires_in'] as num).toInt())),
      );

  factory SpotifySession.fromJson(Map<String, dynamic> json) => SpotifySession(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        expiresAt:
            DateTime.fromMillisecondsSinceEpoch(json['expiresAt'] as int),
      );

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt.millisecondsSinceEpoch,
      };
}

/// The user must log in again.
class SessionExpiredException implements Exception {
  @override
  String toString() => 'The Spotify session expired';
}

/// The login did not finish. [message] never contains codes or tokens.
class SpotifyLoginException implements Exception {
  final String message;
  final bool cancelled;

  SpotifyLoginException(this.message, {this.cancelled = false});

  @override
  String toString() => 'Spotify login failed: $message';
}

/// Opens [url] in the browser and returns the URL that Spotify redirects to.
typedef OpenLoginPage = Future<String> Function(String url);

Future<String> _openInBrowser(String url) =>
    FlutterWebAuth2.authenticate(url: url, callbackUrlScheme: redirectScheme);

/// Logs in with the Authorization Code flow with PKCE, which needs no client
/// secret.
class SpotifyAuth {
  static const _tokenUrl = 'https://accounts.spotify.com/api/token';

  final Dio _dio;
  final OpenLoginPage _openLoginPage;

  SpotifyAuth({Dio? dio, OpenLoginPage? openLoginPage})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            )),
        _openLoginPage = openLoginPage ?? _openInBrowser;

  Future<SpotifySession> login() async {
    if (clientId.isEmpty) {
      throw SpotifyLoginException('the client ID is not set in .env');
    }

    final verifier = _randomString();
    final state = _randomString();
    final challenge = _base64Url(sha256.convert(ascii.encode(verifier)).bytes);
    final url = Uri.https('accounts.spotify.com', '/authorize', {
      'client_id': clientId,
      'response_type': 'code',
      'redirect_uri': redirectUri,
      'scope': scopes,
      'state': state,
      'code_challenge_method': 'S256',
      'code_challenge': challenge,
    });

    final Uri callback;
    try {
      callback = Uri.parse(await _openLoginPage(url.toString()));
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') {
        throw SpotifyLoginException('cancelled', cancelled: true);
      }
      throw SpotifyLoginException('could not open the browser (${e.code})');
    }

    final params = callback.queryParameters;
    if (params['state'] != state) {
      throw SpotifyLoginException('unexpected response');
    }
    if (params['error'] == 'access_denied') {
      throw SpotifyLoginException('access denied', cancelled: true);
    }
    final code = params['code'];
    if (code == null || code.isEmpty) {
      throw SpotifyLoginException(params['error'] ?? 'no code received');
    }

    return SpotifySession.fromResponse(await _requestToken({
      'grant_type': 'authorization_code',
      'code': code,
      'redirect_uri': redirectUri,
      'client_id': clientId,
      'code_verifier': verifier,
    }));
  }

  /// Gets a new access token without the user. Throws
  /// [SessionExpiredException] if Spotify no longer accepts [refreshToken], and
  /// [DioException] for errors that can be temporary.
  Future<SpotifySession> refresh(String refreshToken) async {
    try {
      return SpotifySession.fromResponse(
        await _requestToken({
          'grant_type': 'refresh_token',
          'refresh_token': refreshToken,
          'client_id': clientId,
        }),
        previousRefreshToken: refreshToken,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['error'] == 'invalid_grant') {
        throw SessionExpiredException();
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _requestToken(Map<String, String> data) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _tokenUrl,
      data: data,
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    return response.data!;
  }

  static String _randomString() {
    final random = Random.secure();
    return _base64Url(List.generate(48, (_) => random.nextInt(256)));
  }

  static String _base64Url(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');
}
