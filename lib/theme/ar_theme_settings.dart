// [Mornye Absolute Red] Elección de tema y opciones de apariencia.
// Qué hace: define los 3 temas (xB, Mely, Personalizado), el color del tema
// Personalizado y los interruptores que cada tema puede activar o desactivar.
// Para qué: el resto de la app solo consulta este modelo; no hay valores
// sueltos repartidos por los widgets. Vive aparte de `ThemeSettings` para no
// tocar la copia de seguridad ni los ajustes originales.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Claves de SharedPreferences (propias de Absolute Red).
const String kArThemeKey = 'ar_theme_id';
const String kArCustomAccentKey = 'ar_custom_accent';
const String kArOptionsKey = 'ar_options_v1';

/// Los tres temas de la app.
enum ArThemeId {
  /// Terminal negro y rojo (el tema original de Absolute Red).
  xb,

  /// Azules muy oscuros con #020181 como color principal; ambiente calmado.
  mely,

  /// Fondo casi negro teñido con el color que elija el usuario.
  custom,
}

/// Interruptores disponibles en los tres temas. Cada tema trae sus valores
/// por defecto ([arOptionDefault]) y el usuario los cambia desde Apariencia.
enum ArOption {
  /// Botones, tarjetas y chips de esquinas casi rectas en lugar de redondos.
  squareButtons,

  /// Transiciones suaves y tranquilas entre pantallas.
  softAnimations,

  /// Modo ligero: sin animaciones, ondas ni capas de pantalla (móviles viejos).
  lightMode,

  /// Capa de terminal: líneas de barrido, grano y viñeta.
  screenEffects,

  /// Animación de arranque.
  bootSplash,

  /// Letras de canciones con la tipografía del tema.
  lyricsThemeFont,

  /// Fondo negro puro (#000000) en vez de casi negro teñido.
  pureBlack,

  /// Títulos de pantalla en MAYÚSCULAS.
  uppercaseTitles,

  /// Títulos y textos con las tipografías del tema (apagado: tipografía
  /// original de la app).
  themeFonts,
}

/// Valor de fábrica de cada opción según el tema.
bool arOptionDefault(ArThemeId id, ArOption option) {
  switch (option) {
    case ArOption.squareButtons:
      return id == ArThemeId.xb;
    case ArOption.softAnimations:
      return id == ArThemeId.mely;
    case ArOption.lightMode:
      return false;
    case ArOption.screenEffects:
      return id == ArThemeId.xb;
    case ArOption.bootSplash:
      return id == ArThemeId.xb;
    case ArOption.lyricsThemeFont:
      return true;
    case ArOption.pureBlack:
      return false;
    case ArOption.uppercaseTitles:
      return id == ArThemeId.xb;
    case ArOption.themeFonts:
      return true;
  }
}

/// Color de partida del tema Personalizado (violeta).
const int kArDefaultCustomAccent = 0xFF8A5CFF;

/// Colores rápidos del selector del tema Personalizado (ARGB).
const List<int> kArAccentPresets = <int>[
  0xFF8A5CFF, // violeta
  0xFF2E7DFF, // azul
  0xFF12B5CB, // cian
  0xFF1FBF75, // verde
  0xFFE8B923, // ámbar
  0xFFFF7A2F, // naranja
  0xFFE01B1B, // rojo
  0xFFFF4F9A, // rosa
  0xFFB7B7C9, // plata
];

ArThemeId arThemeIdFromString(String? value) => ArThemeId.values.firstWhere(
  (id) => id.name == value,
  orElse: () => ArThemeId.xb,
);

@immutable
class ArThemeSettings {
  const ArThemeSettings({
    this.id = ArThemeId.xb,
    this.customAccent = kArDefaultCustomAccent,
    this.overrides = const <String, bool>{},
  });

  /// Tema elegido.
  final ArThemeId id;

  /// Color del tema Personalizado (ARGB).
  final int customAccent;

  /// Opciones cambiadas por el usuario, con la forma `tema.opción` → valor.
  /// Lo que no está acá usa el valor de fábrica del tema.
  final Map<String, bool> overrides;

  static String _key(ArThemeId id, ArOption option) =>
      '${id.name}.${option.name}';

  /// Valor de [option] en el tema [forTheme] (por defecto, el elegido).
  bool option(ArOption option, {ArThemeId? forTheme}) {
    final theme = forTheme ?? id;
    return overrides[_key(theme, option)] ?? arOptionDefault(theme, option);
  }

  /// Opciones activas del tema elegido, ya resueltas.
  Set<ArOption> get activeOptions => {
    for (final option in ArOption.values)
      if (this.option(option)) option,
  };

  ArThemeSettings copyWith({
    ArThemeId? id,
    int? customAccent,
    Map<String, bool>? overrides,
  }) => ArThemeSettings(
    id: id ?? this.id,
    customAccent: customAccent ?? this.customAccent,
    overrides: overrides ?? this.overrides,
  );

  /// Cambia una opción del tema [forTheme] (por defecto, el elegido).
  ArThemeSettings withOption(
    ArOption option,
    bool value, {
    ArThemeId? forTheme,
  }) => copyWith(
    overrides: {...overrides, _key(forTheme ?? id, option): value},
  );

  /// Vuelve las opciones del tema [forTheme] a sus valores de fábrica.
  ArThemeSettings withoutOptions(ArThemeId forTheme) => copyWith(
    overrides: {
      for (final entry in overrides.entries)
        if (!entry.key.startsWith('${forTheme.name}.')) entry.key: entry.value,
    },
  );

  /// Identifica el tema construido para no reconstruirlo sin necesidad.
  String get cacheKey {
    final options = activeOptions.map((o) => o.index).toList()..sort();
    return '${id.name}|${id == ArThemeId.custom ? customAccent : 0}|$options';
  }

  @override
  bool operator ==(Object other) =>
      other is ArThemeSettings &&
      other.id == id &&
      other.customAccent == customAccent &&
      mapEquals(other.overrides, overrides);

  @override
  int get hashCode =>
      Object.hash(id, customAccent, Object.hashAllUnordered(overrides.entries));
}

/// Lee la elección guardada. Nunca lanza: ante datos dañados usa lo de fábrica.
ArThemeSettings loadArThemeSettings(SharedPreferences prefs) {
  var overrides = const <String, bool>{};
  try {
    final raw = prefs.getString(kArOptionsKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        overrides = {
          for (final entry in decoded.entries)
            if (entry.key is String && entry.value is bool)
              entry.key as String: entry.value as bool,
        };
      }
    }
  } catch (_) {
    overrides = const <String, bool>{};
  }
  return ArThemeSettings(
    id: arThemeIdFromString(prefs.getString(kArThemeKey)),
    customAccent: prefs.getInt(kArCustomAccentKey) ?? kArDefaultCustomAccent,
    overrides: overrides,
  );
}

/// Guarda solo lo que cambió respecto de [previous].
Future<void> saveArThemeSettings(
  SharedPreferences prefs,
  ArThemeSettings next,
  ArThemeSettings? previous,
) async {
  final writes = <Future<bool>>[];
  if (previous == null || previous.id != next.id) {
    writes.add(prefs.setString(kArThemeKey, next.id.name));
  }
  if (previous == null || previous.customAccent != next.customAccent) {
    writes.add(prefs.setInt(kArCustomAccentKey, next.customAccent));
  }
  if (previous == null || !mapEquals(previous.overrides, next.overrides)) {
    writes.add(prefs.setString(kArOptionsKey, jsonEncode(next.overrides)));
  }
  if (writes.isNotEmpty) await Future.wait(writes);
}
