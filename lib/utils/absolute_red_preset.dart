// [Mornye Absolute Red] Configuración por defecto para la estética /terminal.
// Qué hace: deja el historial en lista, las etiquetas de calidad con bits y
// kbps, y el formato visible en las canciones de un álbum.
// Para qué: que la app se vea como un registro de terminal sin tocar los
// valores originales del modelo (así los tests y las copias siguen igual).
// Se aplica UNA sola vez, en instalaciones nuevas y ya existentes; después
// manda lo que elija la persona.

import 'package:mornye/models/settings.dart';
import 'package:mornye/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Marca de "ya aplicado". Para aplicar un preset nuevo, cambiar el número.
const absoluteRedPresetKey = 'absolute_red_preset_v1';

Future<void> applyAbsoluteRedPreset(SettingsNotifier settings) async {
  // Primero se cargan (y migran) los ajustes guardados.
  await settings.ensureLoaded();
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(absoluteRedPresetKey) ?? false) return;
  settings
    ..setHistoryViewMode('list')
    ..setLibraryQualityLabelMode(AppSettings.libraryQualityLabelBitDepthBitrate)
    ..setShowAlbumTrackFormat(true);
  await prefs.setBool(absoluteRedPresetKey, true);
}
