// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get ok => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get loginTagline =>
      'Combina tus playlists y artistas favoritos en un mix único.';

  @override
  String get loginButton => 'Continuar con Spotify';

  @override
  String get loginConnecting => 'Conectando…';

  @override
  String get loginPremiumNote =>
      'Para reproducir un mix necesitas Spotify Premium.';

  @override
  String get loginErrorTitle => 'No se pudo iniciar sesión';

  @override
  String get loginErrorMessage =>
      'No pudimos iniciar tu sesión en Spotify. Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get timeRangeTitle => 'Canciones añadidas';

  @override
  String timeRangeLabel(String range) {
    String _temp0 = intl.Intl.selectLogic(
      range,
      {
        'oneMonth': 'Último mes',
        'threeMonths': 'Últimos 3 meses',
        'oneYear': 'Último año',
        'other': 'Cualquier fecha',
      },
    );
    return '$_temp0';
  }

  @override
  String timeRangeDescription(String range) {
    String _temp0 = intl.Intl.selectLogic(
      range,
      {
        'oneMonth': 'añadidas en el último mes',
        'threeMonths': 'añadidas en los últimos 3 meses',
        'oneYear': 'añadidas en el último año',
        'other': 'añadidas en cualquier fecha',
      },
    );
    return '$_temp0';
  }

  @override
  String mixSummary(int count, String timeRange) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes',
      one: '1 fuente',
    );
    return '$_temp0 · $timeRange';
  }

  @override
  String savedMixTimeRange(String timeRange) {
    return 'Canciones $timeRange';
  }

  @override
  String get includeLikedSongs => 'Incluir las canciones que te gustan';

  @override
  String get likedSongs => 'Canciones que te gustan';

  @override
  String get inYourMix => 'En tu mix';

  @override
  String get emptyMixTitle => 'Empieza tu mix';

  @override
  String get emptyMixMessage =>
      'Añade playlists y artistas, y nosotros los combinamos.';

  @override
  String get addMusic => 'Añadir música';

  @override
  String removeItem(String name) {
    return 'Quitar $name';
  }

  @override
  String get playOnSpotify => 'Reproducir en Spotify';

  @override
  String get preparingMix => 'Preparando tu mix…';

  @override
  String get preparingMixNote => 'Puede tardar unos segundos';

  @override
  String get mixPlaying => 'Tu mix está sonando en Spotify. ¡Disfrútalo!';

  @override
  String get premiumRequiredTitle => 'Necesitas Premium';

  @override
  String get premiumRequiredMessage =>
      'Spotify solo permite reproducir un mix con cuentas Premium.';

  @override
  String get playErrorTitle => 'No se pudo iniciar tu mix';

  @override
  String get playErrorGeneric => 'Hubo un problema al reproducir tu mix';

  @override
  String playErrorCode(String code) {
    return 'Hubo un problema al reproducir tu mix (error $code)';
  }

  @override
  String playErrorDetails(String details, String code) {
    return 'Hubo un problema al reproducir tu mix: $details (error $code)';
  }

  @override
  String get playErrorOffline =>
      'No pudimos conectar con Spotify. Comprueba tu conexión a internet.';

  @override
  String get playErrorNoSongs =>
      'No encontramos canciones que cumplan tus criterios. Revísalos e inténtalo de nuevo.';

  @override
  String get playErrorNoDevice =>
      'No pudimos conectar con Spotify. Abre la app de Spotify e inténtalo de nuevo.';

  @override
  String get saveMixTitle => 'Guardar este mix';

  @override
  String get mixNameHint => 'Nombre del mix';

  @override
  String mixSaved(String name) {
    return '\"$name\" se ha guardado';
  }

  @override
  String get saveMixError => 'No se pudo guardar el mix';

  @override
  String get savedMixes => 'Mixes guardados';

  @override
  String get noSavedMixesTitle => 'Aún no tienes mixes guardados';

  @override
  String get noSavedMixesMessage =>
      'Crea un mix y toca el marcador para guardarlo aquí.';

  @override
  String get deleteMixTitle => '¿Eliminar este mix?';

  @override
  String deleteMixMessage(String name) {
    return '\"$name\" se eliminará de tus mixes guardados. Tus playlists de Spotify no cambiarán.';
  }

  @override
  String deleteMixTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get deleteMixError => 'No se pudo eliminar el mix';

  @override
  String get selectorTitle => 'Añadir a tu mix';

  @override
  String get playlists => 'Playlists';

  @override
  String get artists => 'Artistas';

  @override
  String get searchPlaylists => 'Busca en tus playlists';

  @override
  String get searchArtists => 'Busca en tus artistas';

  @override
  String get noPlaylists => 'Aquí aparecen las playlists que creas o sigues.';

  @override
  String get noArtists => 'Sigue a artistas en Spotify para verlos aquí.';

  @override
  String selectorDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listo · $count seleccionados',
      one: 'Listo · 1 seleccionado',
      zero: 'Listo',
    );
    return '$_temp0';
  }

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get listErrorTitle => 'No se pudo cargar esta lista';

  @override
  String get listErrorMessage =>
      'Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get noResultsTitle => 'No hay nada aquí';

  @override
  String noResults(String query) {
    return 'No hay resultados para \"$query\".';
  }
}
