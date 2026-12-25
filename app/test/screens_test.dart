import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mixafy/api_service.dart';
import 'package:mixafy/auth_view.dart';
import 'package:mixafy/entities/artist.dart';
import 'package:mixafy/entities/mix.dart';
import 'package:mixafy/entities/spotify_playlist.dart';
import 'package:mixafy/entities/time_range.dart';
import 'package:mixafy/items_grid.dart';
import 'package:mixafy/items_selector.dart';
import 'package:mixafy/mix_list_screen.dart';
import 'package:mixafy/theme.dart';

SpotifyPlaylist playlist(String name) => SpotifyPlaylist(
    id: name, name: name, description: null, imageUrl: null, spotifyUrl: null);

class FakeApi implements APIService {
  bool fails = false;

  @override
  Future<List<SpotifyPlaylist>> fetchPlaylists() async {
    if (fails) throw Exception('offline');
    return [playlist('Road trip'), playlist('Gym')];
  }

  // New objects every time, like the real service.
  @override
  Future<List<Artist>> getUserSavedArtists() async =>
      [Artist('id', name: 'Artist', imageUrl: null, spotifyUrl: null)];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> show(WidgetTester tester, Widget screen,
      {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ));
    await tester.pumpAndSettle();
  }

  bool canPlay(WidgetTester tester) =>
      tester
          .widget<ButtonStyleButton>(find.ancestor(
              of: find.text('Play on Spotify'),
              matching: find.bySubtype<ButtonStyleButton>()))
          .onPressed !=
      null;

  testWidgets('adds and removes music, and only plays a mix with sources',
      (tester) async {
    await show(tester, ItemsGrid(apiService: FakeApi()));
    expect(canPlay(tester), isFalse);

    await tester.tap(find.text('Add music'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Road trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done · 1 selected'));
    await tester.pumpAndSettle();
    expect(find.text('1 source · added within 1 month'), findsOneWidget);
    expect(canPlay(tester), isTrue);

    await tester.ensureVisible(find.byTooltip('Remove Road trip'));
    await tester.tap(find.byTooltip('Remove Road trip'));
    await tester.pumpAndSettle();
    expect(canPlay(tester), isFalse);
  });

  testWidgets('can play only liked songs', (tester) async {
    await show(tester, ItemsGrid(apiService: FakeApi()));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(canPlay(tester), isTrue);
  });

  testWidgets('keeps an artist selected when the list loads again',
      (tester) async {
    await show(
        tester,
        ItemsSelector(
          apiService: FakeApi(),
          alreadySelectedItems: [
            Artist('id', name: 'Artist', imageUrl: null, spotifyUrl: null)
          ],
          onSelectionChanged: (_) {},
        ));
    await tester.tap(find.text('Artists'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  testWidgets('searches, and can load again after an error', (tester) async {
    final api = FakeApi()..fails = true;
    await show(
        tester,
        ItemsSelector(
            apiService: api,
            alreadySelectedItems: const [],
            onSelectionChanged: (_) {}));
    api.fails = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Gym'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'road');
    await tester.pumpAndSettle();
    expect(find.text('Road trip'), findsOneWidget);
    expect(find.text('Gym'), findsNothing);
  });

  testWidgets('opens a saved mix', (tester) async {
    final mix = Mix(
        mixName: 'Friday',
        userId: 'me',
        items: [playlist('Gym')],
        includeSavedTracks: true,
        timeRange: TimeRange.forever());
    Mix? opened;
    await show(
        tester, MixListScreen(mixes: [mix], onMixSelected: (m) => opened = m));
    expect(find.text('Liked songs, Gym'), findsOneWidget);
    await tester.tap(find.text('Friday'));
    expect(opened, same(mix));
  });

  testWidgets('fits a small phone with large text', (tester) async {
    // A layout overflow fails the test.
    await show(tester, AuthView(onButtonPressed: () async {}), textScale: 2);
    await show(tester, ItemsGrid(apiService: FakeApi()), textScale: 2);
    await show(
        tester,
        ItemsSelector(
            apiService: FakeApi(),
            alreadySelectedItems: const [],
            onSelectionChanged: (_) {}),
        textScale: 2);
  });
}
