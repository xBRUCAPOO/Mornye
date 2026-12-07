// [Mornye Absolute Red] Pruebas del guardado diferido de las letras
// encontradas en internet (ver DeferredPlayerLyrics): no se escribe el
// archivo de la canción que está sonando, porque eso cortaba la reproducción.

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mornye/services/player_lyrics_persistence.dart';

MediaItem _item(String source) =>
    MediaItem(id: source, title: 'Song', extras: {'source': source});

void main() {
  late List<(String, String)> writes;
  late BaseAudioHandler handler;
  late DeferredPlayerLyrics deferred;

  setUp(() {
    writes = [];
    handler = BaseAudioHandler();
    deferred = DeferredPlayerLyrics(
      write: (source, lyrics) async => writes.add((source, lyrics)),
      settle: Duration.zero,
    );
  });

  tearDown(() => handler.mediaItem.close());

  test('sin reproductor, guarda enseguida', () async {
    await deferred.save('/music/a.flac', 'letra');
    expect(writes, [('/music/a.flac', 'letra')]);
  });

  test('otra canción que no suena se guarda enseguida', () async {
    deferred.bind(handler);
    handler.mediaItem.add(_item('/music/a.flac'));
    await pumpEventQueue();

    await deferred.save('/music/b.flac', 'letra b');
    expect(writes, [('/music/b.flac', 'letra b')]);
  });

  test('la canción que suena se guarda al pasar a otra', () async {
    deferred.bind(handler);
    handler.mediaItem.add(_item('/music/a.flac'));
    await pumpEventQueue();

    await deferred.save('/music/a.flac', 'letra a');
    expect(writes, isEmpty);

    handler.mediaItem.add(_item('/music/b.flac'));
    await pumpEventQueue();
    expect(writes, [('/music/a.flac', 'letra a')]);
  });

  test('se guarda también cuando se detiene el reproductor', () async {
    deferred.bind(handler);
    handler.mediaItem.add(_item('/music/a.flac'));
    await pumpEventQueue();

    await deferred.save('/music/a.flac', 'letra a');
    handler.mediaItem.add(null);
    await pumpEventQueue();
    expect(writes, [('/music/a.flac', 'letra a')]);
  });

  test('un guardado manual descarta el pendiente', () async {
    deferred.bind(handler);
    handler.mediaItem.add(_item('/music/a.flac'));
    await pumpEventQueue();

    await deferred.save('/music/a.flac', 'letra vieja');
    deferred.discard('/music/a.flac');
    handler.mediaItem.add(_item('/music/b.flac'));
    await pumpEventQueue();
    expect(writes, isEmpty);
  });

  test('un origen que no se puede editar falla en el momento', () async {
    await expectLater(
      deferred.save('relative/song.flac', 'letra'),
      throwsUnsupportedError,
    );
    expect(writes, isEmpty);
  });
}
