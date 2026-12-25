import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mixafy/entities/spotify_song.dart';
import 'package:mixafy/spotify_auth.dart';
import 'package:spotify_sdk/spotify_sdk.dart';

/// Starts the Spotify app on this phone. The Web API cannot do it: a closed
/// app is not in the device list.
abstract class SpotifyWaker {
  /// Whether this platform can start Spotify.
  bool get isSupported;

  /// Starts Spotify without playing. Throws if Spotify cannot be started.
  Future<void> wake();

  /// Plays [song] on this phone. Requires a successful [wake].
  Future<void> play(SpotifySong song);

  /// Releases the connection. Playback continues.
  Future<void> release();
}

/// Uses the App Remote SDK, which binds to Spotify's background service.
class AppRemoteSpotifyWaker implements SpotifyWaker {
  // Long enough for the user to accept Spotify's approval screen.
  static const _connectTimeout = Duration(seconds: 30);
  static const _commandTimeout = Duration(seconds: 5);

  // On iOS, waking Spotify needs a switch to its app. Not implemented yet.
  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> wake() async {
    await SpotifySdk.connectToSpotifyRemote(
      clientId: clientId,
      redirectUrl: redirectUri,
    ).timeout(_connectTimeout);
  }

  @override
  Future<void> play(SpotifySong song) async {
    await SpotifySdk.play(spotifyUri: song.id).timeout(_commandTimeout);
  }

  @override
  Future<void> release() async {
    try {
      await SpotifySdk.disconnect().timeout(_commandTimeout);
    } catch (e) {
      debugPrint("Could not disconnect from Spotify: $e");
    }
  }
}
