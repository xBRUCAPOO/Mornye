import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:path/path.dart' as p;
import 'package:mornye/services/metadata_cover_resources.dart';
import 'package:mornye/services/metadata_persistence_service.dart';
import 'package:mornye/utils/artist_utils.dart';
import 'package:mornye/utils/logger.dart';

/// [Mornye Absolute Red] Ruta editable de [source]: la del archivo local, o
/// el mismo documento (`content://`) o recurso de red (`network://`).
/// Lanza [UnsupportedError] si no es un archivo de audio que se pueda editar
/// (por ejemplo, una transmisión). Se separó de [persistPlayerLyrics] para que
/// el guardado diferido avise del error en el momento, como antes.
String playerLyricsTarget(String source) {
  final uri = Uri.tryParse(source);
  final localPath = uri?.scheme == 'file' ? uri!.toFilePath() : source;
  if (!source.startsWith('content://') &&
      !source.startsWith('network://') &&
      !p.posix.isAbsolute(localPath) &&
      !p.windows.isAbsolute(localPath)) {
    throw UnsupportedError('The playing source is not an editable audio file');
  }
  return localPath;
}

/// Writes to the owning source, never to a resolved playback cache or stream.
Future<void> persistPlayerLyrics(String source, String lyrics) async {
  final localPath = playerLyricsTarget(source);
  // [Mornye Absolute Red] Un guardado directo (editor de letras, traducciones)
  // reemplaza al diferido pendiente de esa canción: si no, al cambiar de tema
  // musical se escribirían encima las letras viejas.
  DeferredPlayerLyrics.instance.discard(source);
  final covers = MetadataCoverResources();
  try {
    final result = await MetadataPersistenceService(covers: covers).save(
      MetadataSaveRequest(
        filePath: localPath,
        metadata: {'lyrics': lyrics},
        artistTagMode: artistTagModeJoined,
        preserveUnspecifiedTags: true,
      ),
    );
    if (result.failure != null) {
      throw result.error ?? StateError('Could not embed the fetched lyrics');
    }
  } finally {
    await covers.dispose();
  }
}

/// [Mornye Absolute Red] Guardado diferido de las letras encontradas en
/// internet.
///
/// Qué hace: si la canción de las letras es la que está sonando, no toca su
/// archivo hasta que suene otra (o se detenga el reproductor); las letras se
/// muestran igual al instante. Con cualquier otra canción, guarda enseguida.
///
/// Para qué: una canción de una carpeta elegida con el selector de Android
/// (SAF) se reproduce leyendo directo su archivo, y guardar las etiquetas lo
/// vacía y lo vuelve a escribir ("wt"). Hacerlo mientras suena cortaba la
/// reproducción con un error y había que volver a poner la canción.
///
/// Si la app se cierra antes de guardar, las letras se vuelven a buscar la
/// próxima vez: no se pierde nada del archivo.
class DeferredPlayerLyrics {
  DeferredPlayerLyrics({
    Future<void> Function(String source, String lyrics)? write,
    this.settle = const Duration(seconds: 15),
  }) : _write = write ?? persistPlayerLyrics;

  static final instance = DeferredPlayerLyrics();
  static final _log = AppLogger('DeferredLyrics');

  final Future<void> Function(String source, String lyrics) _write;

  /// Espera tras el cambio de canción antes de escribir: con fundido
  /// (crossfade) la canción anterior todavía suena unos segundos.
  final Duration settle;

  /// Letras por guardar, por origen de la canción.
  final _pending = <String, String>{};
  StreamSubscription<MediaItem?>? _subscription;
  String? _playing;
  Timer? _timer;
  Future<void> _writes = Future<void>.value();

  /// Sigue la canción que está sonando en [handler] (se llama al crear el
  /// reproductor, junto al widget del escritorio).
  void bind(AudioHandler handler) {
    unawaited(_subscription?.cancel());
    _subscription = handler.mediaItem.listen(
      (item) => _playingChanged(item?.extras?['source']?.toString()),
      onDone: () {
        _subscription = null;
        _playingChanged(null);
      },
    );
  }

  /// Guarda [lyrics] en [source]: ahora, o cuando deje de sonar.
  Future<void> save(String source, String lyrics) async {
    // Un origen que no se puede editar sigue fallando en el momento.
    playerLyricsTarget(source);
    if (_subscription == null || source != _playing) {
      await _write(source, lyrics);
      return;
    }
    _pending[source] = lyrics;
  }

  /// Olvida el guardado pendiente de [source] (otro guardado lo reemplaza).
  void discard(String source) => _pending.remove(source);

  void _playingChanged(String? source) {
    _playing = source;
    _timer?.cancel();
    _timer = null;
    if (_pending.keys.every((pending) => pending == source)) return;
    _timer = Timer(settle, _flush);
  }

  void _flush() {
    _timer = null;
    for (final source in _pending.keys.toList()) {
      if (source == _playing) continue;
      final lyrics = _pending.remove(source)!;
      _writes = _writes
          .then((_) => _write(source, lyrics))
          .catchError((Object error) {
            _log.w('Could not embed the deferred lyrics: $error');
          });
    }
  }
}
