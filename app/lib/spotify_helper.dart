import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mixafy/api_service.dart';
import 'package:mixafy/entities/selectable_item.dart';
import 'package:mixafy/entities/spotify_device.dart';
import 'package:mixafy/entities/spotify_song.dart';
import 'package:mixafy/entities/time_range.dart';
import 'package:mixafy/spotify_auth.dart';
import 'package:mixafy/spotify_waker.dart';

class Result<T> {
  final T? data;
  final String? error;

  Result.success({this.data}) : error = null;

  Result.failure(this.error) : data = null;

  bool get isSuccess => error == null;
}

/// Turns a failed request into a message for the user.
String describePlaybackError(Object error) {
  const fallback = 'There was a problem playing your mix';
  if (error is! DioException) return fallback;

  final response = error.response;
  if (response == null) {
    return "We couldn't reach Spotify. Please check your internet connection.";
  }
  final data = response.data;
  final details = data is Map ? data['error'] : null;
  final message = details is Map ? details['message'] : null;
  return message == null
      ? '$fallback (error ${response.statusCode})'
      : '$fallback: $message (error ${response.statusCode})';
}

/// Whether the app went back to login because of [error].
bool isSessionExpired(Object error) =>
    error is DioException &&
    (error.error is SessionExpiredException ||
        error.response?.statusCode == 401);

bool isPremiumRequired(Object error) {
  if (error is! DioException || error.response?.statusCode != 403) return false;
  final data = error.response?.data;
  final details = data is Map ? data['error'] : null;
  return details is Map && details['reason'] == 'PREMIUM_REQUIRED';
}

class SpotifyHelper {
  final APIService _apiService;
  final SpotifyWaker _waker;
  final Duration _pollInterval;

  /// How many times to look for this phone after waking Spotify, first without
  /// playing, then after playing a song.
  static const _silentPolls = 6;
  static const _activePolls = 20;

  SpotifyHelper({
    required APIService apiService,
    SpotifyWaker? waker,
    Duration pollInterval = const Duration(milliseconds: 500),
  })  : _apiService = apiService,
        _waker = waker ?? AppRemoteSpotifyWaker(),
        _pollInterval = pollInterval;

  Future<Result<void>> playMix(
    List<SelectableItem> items,
    TimeRange timeRange,
    bool includeSavedTracks,
  ) async {
    Map<String, double> playlistPercentages = {};

    final double percentagePerItem =
        1.0 / (includeSavedTracks ? items.length + 1 : items.length);

    for (var item in items) {
      playlistPercentages[item.id] = percentagePerItem;
    }

    if (includeSavedTracks) {
      playlistPercentages["saved_tracks"] = percentagePerItem;
    }

    final listOfSongs = await _apiService.fetchAndMixAllSongsFromItems(
      includeSavedTracks,
      items,
      playlistPercentages,
      timeRange,
    );

    if (listOfSongs.isEmpty) {
      debugPrint("No songs found in the playlists.");
      return Result.failure(
        "It seems we couldn't find songs matching your criteria."
        " Please, review them and try again.",
      );
    }

    // Shuffle the list of songs
    listOfSongs.shuffle(Random());

    try {
      final device = await _findDevice(listOfSongs.first);
      if (device == null) {
        debugPrint("No device found.");
        return Result.failure(
          "We couldn't reach Spotify. Please open the Spotify app and try again.",
        );
      }
      await _startPlayback(device.id, listOfSongs);
    } finally {
      if (_waker.isSupported) await _waker.release();
    }
    debugPrint("Mix successfully played.");
    return Result.success();
  }

  /// Returns the active device. If there is none, wakes Spotify on this phone.
  /// Falls back to an idle device, which also accepts songs.
  Future<SpotifyDevice?> _findDevice(SpotifySong firstSong) async {
    var devices = await _apiService.getDevices();
    if (_active(devices) case final device?) return device;

    if (_waker.isSupported) {
      final awake = await _attempt('wake Spotify', _waker.wake);

      // Spotify usually lists this phone as idle once it runs. Sending the mix
      // there avoids playing the first song twice.
      for (var i = 0; i < (awake ? _silentPolls : 1); i++) {
        await Future.delayed(_pollInterval);
        devices = await _apiService.getDevices();
        final device = _active(devices) ?? _onlySmartphone(devices);
        if (device != null) return device;
      }

      // Playing a song makes this phone the active device.
      if (awake &&
          await _attempt('play a song', () => _waker.play(firstSong))) {
        for (var i = 0; i < _activePolls; i++) {
          await Future.delayed(_pollInterval);
          devices = await _apiService.getDevices();
          if (_active(devices) case final device?) return device;
        }
      }
    }

    return devices.where((d) => d.isSmartphone).firstOrNull ??
        devices.firstOrNull;
  }

  SpotifyDevice? _active(List<SpotifyDevice> devices) =>
      devices.where((d) => d.isActive).firstOrNull;

  /// With several idle phones we cannot tell which one is this phone.
  SpotifyDevice? _onlySmartphone(List<SpotifyDevice> devices) =>
      devices.where((d) => d.isSmartphone).singleOrNull;

  Future<bool> _attempt(String action, Future<void> Function() run) async {
    try {
      await run();
      return true;
    } catch (e) {
      debugPrint("Could not $action: $e");
      return false;
    }
  }

  Future<void> _startPlayback(
    String deviceId,
    List<SpotifySong> listOfSongs,
  ) async {
    bool useQueue = false;

    if (!useQueue) {
      await _apiService.play(deviceId, songs: listOfSongs);
    } else {
      // Step 3: Add songs to the queue and handle playback
      bool isFirstSong = true;

      for (SpotifySong song in listOfSongs) {
        debugPrint("adding song to queue");
        await _apiService.addSongToQueue(song.id, deviceId);

        if (isFirstSong) {
          debugPrint("First song is: ${song.name}");
          isFirstSong = false;

          // Ensure the player is paused before starting
          try {
            await _apiService.pause(deviceId);
          } on DioException catch (e) {
            if (e.response?.statusCode == 403) {
              debugPrint("Player is already paused.");
            }
          }

          // Ensure the correct song starts playing
          SpotifySong? currentTrack;
          while ((currentTrack = await _apiService.currentTrack()) != null &&
              currentTrack?.id != song.id) {
            debugPrint(
              "Skipping to next song. Current: ${currentTrack?.name}, Expected: ${song.name}",
            );
            await _apiService.skipToNextSong(deviceId);
          }

          // Play the song
          debugPrint("playing");
          await _apiService.play(deviceId);
        }
      }
    }
  }

  /// Fetches the popular tracks of a given artist
  Future<Result<List<SpotifySong>>> getPopularTracksFromArtist(
    String artistId,
  ) async {
    try {
      final response = await _apiService.getPopularTracks(artistId);
      return Result.success(data: response);
    } catch (e) {
      return Result.failure("Failed to fetch popular tracks: \${e.toString()}");
    }
  }
}
