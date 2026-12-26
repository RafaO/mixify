import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mixafy/api_service.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:mixafy/songs_mixer.dart';
import 'package:mixafy/spotify_auth.dart';
import 'package:mixafy/spotify_helper.dart';
import 'package:mixafy/token_manager.dart';

typedef Reply = (int, Object);

/// Answers requests from [replies], in order. The last one repeats.
class FakeSpotify implements HttpClientAdapter {
  final List<Reply> replies;
  final requests = <RequestOptions>[];
  final bodies = <Map<String, String>>[];
  bool offline = false;

  FakeSpotify(this.replies);

  Dio get dio => Dio()..httpClientAdapter = this;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (offline) {
      throw DioException.connectionError(
          requestOptions: options, reason: 'offline');
    }
    requests.add(options);
    final bytes = await requestStream?.expand((b) => b).toList() ?? [];
    bodies.add(Uri.splitQueryString(utf8.decode(bytes)));
    final (status, body) = replies[requests.length <= replies.length
        ? requests.length - 1
        : replies.length - 1];
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType]
    });
  }

  @override
  void close({bool force = false}) {}
}

Reply tokens(String access, {String? refresh}) => (
      200,
      {
        'access_token': access,
        'expires_in': 3600,
        if (refresh != null) 'refresh_token': refresh,
      }
    );
const Reply invalidGrant = (400, {'error': 'invalid_grant'});
const Reply unauthorized = (
  401,
  {
    'error': {'status': 401, 'message': 'The access token expired'}
  }
);
const Reply noDevices = (200, {'devices': []});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();

  setUpAll(() => dotenv.testLoad(fileInput: 'spotify_client_id=client'));

  void save({Duration expiresIn = const Duration(hours: 1)}) =>
      FlutterSecureStorage.setMockInitialValues({
        'spotifySession': jsonEncode(SpotifySession(
          accessToken: 'old',
          refreshToken: 'refresh1',
          expiresAt: DateTime.now().add(expiresIn),
        ).toJson())
      });

  TokenManager manager(FakeSpotify accounts) =>
      TokenManager(auth: SpotifyAuth(dio: accounts.dio));

  group('login', () {
    test('sends a valid PKCE request without a client secret', () async {
      final accounts = FakeSpotify([tokens('a', refresh: 'r')]);
      late Uri page;
      final session = await SpotifyAuth(
        dio: accounts.dio,
        openLoginPage: (url) async {
          page = Uri.parse(url);
          return 'mixafy://callback?code=c&state=${page.queryParameters['state']}';
        },
      ).login();

      expect(session.accessToken, 'a');
      expect(session.refreshToken, 'r');
      expect(page.queryParameters, isNot(contains('show_dialog')));
      final body = accounts.bodies.single;
      expect(body['code'], 'c');
      expect(body, isNot(contains('client_secret')));
      expect(
          accounts.requests.single.headers, isNot(contains('Authorization')));
      final verifier = body['code_verifier']!;
      expect(verifier.length, inInclusiveRange(43, 128));
      expect(
          page.queryParameters['code_challenge'],
          base64UrlEncode(sha256.convert(ascii.encode(verifier)).bytes)
              .replaceAll('=', ''));
    });

    Future<SpotifyLoginException> failure(OpenLoginPage open) async {
      final accounts = FakeSpotify([tokens('a', refresh: 'r')]);
      try {
        await SpotifyAuth(dio: accounts.dio, openLoginPage: open).login();
      } on SpotifyLoginException catch (e) {
        expect(accounts.requests, isEmpty);
        return e;
      }
      fail('login should fail');
    }

    test('rejects a response from another login', () async {
      final e = await failure((_) async => 'mixafy://callback?code=c&state=x');
      expect(e.cancelled, isFalse);
    });

    test('recognises when the user cancels or denies access', () async {
      final closed =
          await failure((_) async => throw PlatformException(code: 'CANCELED'));
      final denied = await failure((url) async =>
          'mixafy://callback?error=access_denied&state=${Uri.parse(url).queryParameters['state']}');
      expect(closed.cancelled, isTrue);
      expect(denied.cancelled, isTrue);
    });
  });

  group('session', () {
    test('uses the saved token while it is valid', () async {
      save();
      final accounts = FakeSpotify([invalidGrant]);
      expect(await manager(accounts).getAccessToken(), 'old');
      expect(accounts.requests, isEmpty);
    });

    test('renews an expired token and keeps the refresh token', () async {
      save(expiresIn: Duration.zero);
      final accounts = FakeSpotify([tokens('new')]);
      expect(await manager(accounts).getAccessToken(), 'new');
      expect(accounts.bodies.single['refresh_token'], 'refresh1');

      final saved = jsonDecode((await storage.read(key: 'spotifySession'))!);
      expect(saved['accessToken'], 'new');
      expect(saved['refreshToken'], 'refresh1');
    });

    test('stores a replaced refresh token', () async {
      save(expiresIn: Duration.zero);
      await manager(FakeSpotify([tokens('new', refresh: 'refresh2')]))
          .getAccessToken();
      final saved = jsonDecode((await storage.read(key: 'spotifySession'))!);
      expect(saved['refreshToken'], 'refresh2');
    });

    test('renews once for requests at the same time', () async {
      save(expiresIn: Duration.zero);
      final accounts = FakeSpotify([tokens('new'), invalidGrant]);
      final m = manager(accounts);
      expect(await Future.wait([m.getAccessToken(), m.getAccessToken()]),
          ['new', 'new']);
      expect(accounts.requests, hasLength(1));
    });

    test('ends when Spotify rejects the refresh token', () async {
      save(expiresIn: Duration.zero);
      final m = manager(FakeSpotify([invalidGrant]));
      await expectLater(
          m.getAccessToken(), throwsA(isA<SessionExpiredException>()));
      expect(await m.hasSession(), isFalse);
      expect(await storage.read(key: 'spotifySession'), isNull);
    });

    test('survives network and server errors', () async {
      save(expiresIn: Duration.zero);
      final accounts = FakeSpotify([(503, {}), tokens('new')])..offline = true;
      final m = manager(accounts);
      await expectLater(m.getAccessToken(), throwsA(isA<DioException>()));
      accounts.offline = false;
      await expectLater(m.getAccessToken(), throwsA(isA<DioException>()));
      expect(await m.hasSession(), isTrue);
      expect(await m.getAccessToken(), 'new');
    });

    test('asks users of old versions to log in and removes the old token',
        () async {
      FlutterSecureStorage.setMockInitialValues(
          {'spotifyToken': 'x', 'spotifyTokenTimestamp': '1'});
      expect(await manager(FakeSpotify([])).hasSession(), isFalse);
      expect(await storage.readAll(), isEmpty);
    });
  });

  group('requests', () {
    late int logouts;
    setUp(() => logouts = 0);

    APIService service(FakeSpotify api, FakeSpotify accounts) => APIService(
          onUnauthorised: () => logouts++,
          tokenManager: manager(accounts),
          songsMixer: SongsMixer(),
          dio: api.dio,
        );

    test('renews a rejected token and repeats the request', () async {
      save();
      final api = FakeSpotify([unauthorized, noDevices]);
      expect(await service(api, FakeSpotify([tokens('new')])).getDevices(),
          isEmpty);
      expect(api.requests, hasLength(2));
      expect(api.requests.last.headers['Authorization'], 'Bearer new');
      expect(logouts, 0);
    });

    test('goes to login once when a new token is rejected too', () async {
      save();
      final api = FakeSpotify([unauthorized]);
      await expectLater(service(api, FakeSpotify([tokens('new')])).getDevices(),
          throwsA(predicate((Object e) => isSessionExpired(e))));
      expect(api.requests, hasLength(2));
      expect(logouts, 1);
    });

    test('goes to login when the session expired', () async {
      save(expiresIn: Duration.zero);
      final api = FakeSpotify([noDevices]);
      await expectLater(service(api, FakeSpotify([invalidGrant])).getDevices(),
          throwsA(predicate((Object e) => isSessionExpired(e))));
      expect(api.requests, isEmpty);
      expect(logouts, 1);
    });

    test('stays logged in when renewal fails offline', () async {
      save(expiresIn: Duration.zero);
      final accounts = FakeSpotify([])..offline = true;
      await expectLater(
          service(FakeSpotify([noDevices]), accounts).getDevices(),
          throwsA(predicate((Object e) =>
              !isSessionExpired(e) &&
              describePlaybackError(
                      e, lookupAppLocalizations(const Locale('en')))
                  .contains('internet'))));
      expect(logouts, 0);
    });
  });
}
