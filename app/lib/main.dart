import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mixafy/api_service.dart';
import 'package:mixafy/auth_view.dart';
import 'package:mixafy/items_grid.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:mixafy/songs_mixer.dart';
import 'package:mixafy/spotify_auth.dart';
import 'package:mixafy/theme.dart';
import 'package:mixafy/token_manager.dart';
import 'package:mixafy/utils.dart';

import 'firebase_options.dart';

Future main() async {
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kReleaseMode) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  } else {
    // In debug/dev, print errors to console
    FlutterError.onError = FlutterError.dumpErrorToConsole;
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('Error: $error\n$stack');
      return true;
    };
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mixafy',
      theme: buildAppTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MyHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _tokenManager = TokenManager();
  late final APIService _apiService;

  /// Null until the saved session is loaded.
  bool? _authenticated;
  bool _isLoggingIn = false;

  @override
  void initState() {
    super.initState();
    _apiService = APIService(
      onUnauthorised: _onUnauthorised,
      tokenManager: _tokenManager,
      songsMixer: SongsMixer(),
    );
    _tokenManager.hasSession().then((hasSession) {
      if (mounted) setState(() => _authenticated = hasSession);
    });
  }

  void _onUnauthorised() {
    // Several requests can fail at the same time.
    if (!mounted || _authenticated == false) return;
    setState(() => _authenticated = false);
    Navigator.popUntil(context, ModalRoute.withName('/'));
  }

  Future<void> _login() async {
    if (_isLoggingIn) return;
    _isLoggingIn = true;
    try {
      await _tokenManager.login();
      if (mounted) setState(() => _authenticated = true);
    } catch (e, s) {
      debugPrint("Login failed: $e");
      if (e is SpotifyLoginException && e.cancelled) return;
      FirebaseCrashlytics.instance.recordError(e, s);
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showMixafyDialog(
          context: context,
          title: l10n.loginErrorTitle,
          message: l10n.loginErrorMessage,
        );
      }
    } finally {
      _isLoggingIn = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (_authenticated) {
      null => const Scaffold(),
      true => ItemsGrid(apiService: _apiService),
      false => AuthView(onButtonPressed: _login),
    };
  }
}
