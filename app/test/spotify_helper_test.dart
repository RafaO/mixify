import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mixafy/api_service.dart';
import 'package:mixafy/entities/selectable_item.dart';
import 'package:mixafy/entities/spotify_device.dart';
import 'package:mixafy/entities/spotify_song.dart';
import 'package:mixafy/entities/time_range.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:mixafy/spotify_helper.dart';
import 'package:mixafy/spotify_waker.dart';

SpotifyDevice device(String id,
        {bool active = false, String type = 'Smartphone'}) =>
    SpotifyDevice(id, name: id, type: type, isActive: active);

DioException httpError(int status, [Object? data]) {
  final options = RequestOptions();
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: data),
  );
}

class FakeApi implements APIService {
  /// One entry per request. The last entry repeats.
  final List<List<SpotifyDevice>> deviceLists;
  final Object? devicesError;
  final Object? playError;
  final List<SpotifySong> mix;
  int deviceRequests = 0;
  String? playedOn;
  List<SpotifySong>? playedSongs;

  FakeApi(this.deviceLists,
      {this.devicesError, this.playError, List<SpotifySong>? mix})
      : mix =
            mix ?? [for (var i = 0; i < 5; i++) SpotifySong('$i', name: '$i')];

  @override
  Future<List<SpotifyDevice>> getDevices() async {
    if (devicesError != null) throw devicesError!;
    final index = deviceRequests++;
    return deviceLists[
        index < deviceLists.length ? index : deviceLists.length - 1];
  }

  @override
  Future<List<SpotifySong>> fetchAndMixAllSongsFromItems(
          bool includeSavedTracks,
          List<SelectableItem> items,
          Map<String, double> itemsPercentage,
          TimeRange timeRange) async =>
      mix;

  @override
  Future<void> play(String deviceId, {List<SpotifySong>? songs}) async {
    if (playError != null) throw playError!;
    playedOn = deviceId;
    playedSongs = songs;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeWaker implements SpotifyWaker {
  @override
  final bool isSupported;
  final Object? error;
  bool woken = false;
  SpotifySong? played;
  bool released = false;

  FakeWaker({this.isSupported = true, this.error});

  @override
  Future<void> wake() async {
    woken = true;
    if (error != null) throw error!;
  }

  @override
  Future<void> play(SpotifySong song) async => played = song;

  @override
  Future<void> release() async => released = true;
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<Result<void>> play(FakeApi api, FakeWaker waker) => SpotifyHelper(
          apiService: api,
          l10n: l10n,
          waker: waker,
          pollInterval: Duration.zero)
      .playMix([], TimeRange.oneMonth(), true);

  test('plays on the active device without waking Spotify', () async {
    final api = FakeApi([
      [device('idle'), device('active', active: true)]
    ]);
    final waker = FakeWaker();
    expect((await play(api, waker)).isSuccess, isTrue);
    expect(api.playedOn, 'active');
    expect(waker.woken, isFalse);
  });

  test('wakes a closed Spotify and sends the mix without playing a song first',
      () async {
    final api = FakeApi([
      [],
      [],
      [device('phone')]
    ]);
    final waker = FakeWaker();
    expect((await play(api, waker)).isSuccess, isTrue);
    expect(api.playedOn, 'phone');
    expect(waker.woken, isTrue);
    expect(waker.played, isNull);
    expect(waker.released, isTrue);
  });

  test('plays the first song when several idle phones are listed', () async {
    final phones = [device('other'), device('this')];
    final api = FakeApi([
      ...List.filled(7, phones),
      [device('other'), device('this', active: true)]
    ]);
    final waker = FakeWaker();
    await play(api, waker);
    expect(api.playedOn, 'this');
    expect(waker.played, same(api.playedSongs!.first));
  });

  test('plays the first song when the phone does not appear by itself',
      () async {
    final api = FakeApi([
      ...List.filled(7, <SpotifyDevice>[]),
      [device('phone', active: true)]
    ]);
    final waker = FakeWaker();
    expect((await play(api, waker)).isSuccess, isTrue);
    expect(api.playedOn, 'phone');
    expect(api.playedSongs, hasLength(5));
    expect(waker.played, same(api.playedSongs!.first));
    expect(waker.released, isTrue);
  });

  test('prefers this phone over an idle computer', () async {
    final laptop = device('laptop', type: 'Computer');
    final api = FakeApi([
      [laptop],
      [laptop, device('phone')]
    ]);
    await play(api, FakeWaker());
    expect(api.playedOn, 'phone');
  });

  test('uses an idle phone when Spotify cannot be woken', () async {
    for (final waker in [
      FakeWaker(error: Exception('x')),
      FakeWaker(isSupported: false)
    ]) {
      final api = FakeApi([
        [device('laptop', type: 'Computer'), device('phone')]
      ]);
      expect((await play(api, waker)).isSuccess, isTrue);
      expect(api.playedOn, 'phone');
    }
  });

  test('fails with a message when no device appears', () async {
    final api = FakeApi([[]]);
    final waker = FakeWaker();
    final result = await play(api, waker);
    expect(result.error, contains('open the Spotify app'));
    expect(api.deviceRequests, 27);
    expect(api.playedOn, isNull);
    expect(waker.released, isTrue);
  });

  test('does not wake Spotify when the mix is empty', () async {
    final waker = FakeWaker();
    final result = await play(FakeApi([[]], mix: []), waker);
    expect(result.isSuccess, isFalse);
    expect(waker.woken, isFalse);
  });

  test('does not hide request errors', () async {
    await expectLater(
        play(FakeApi([[]], devicesError: httpError(403)), FakeWaker()),
        throwsA(isA<DioException>()));

    final waker = FakeWaker();
    final api = FakeApi([
      [device('a', active: true)]
    ], playError: httpError(500));
    await expectLater(play(api, waker), throwsA(isA<DioException>()));
    expect(waker.released, isTrue);
  });

  test('describes errors', () {
    final scope = httpError(403, {
      'error': {'status': 403, 'message': 'Insufficient client scope'}
    });
    final premium = httpError(403, {
      'error': {'reason': 'PREMIUM_REQUIRED'}
    });
    expect(describePlaybackError(scope, l10n),
        contains('Insufficient client scope'));
    expect(isPremiumRequired(scope), isFalse);
    expect(isPremiumRequired(premium), isTrue);
    expect(isPremiumRequired(httpError(403, 'plain text')), isFalse);
    expect(describePlaybackError(httpError(502, ''), l10n), contains('502'));
    expect(
        describePlaybackError(
            DioException(requestOptions: RequestOptions()), l10n),
        contains('internet'));
  });
}
