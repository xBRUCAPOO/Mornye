// [Mornye Absolute Red] Estado del tema elegido (xB / Mely / Personalizado).
// Qué hace: expone la elección y las opciones, y las guarda en el teléfono.
// Para qué: el selector de Apariencia y el constructor del tema leen y
// escriben acá. En main.dart se carga antes de abrir la app (sin parpadeo de
// tema); sin esa carga (por ejemplo en los tests) arranca en xB.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mornye/theme/ar_theme_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Valor inicial, cargado en main.dart antes de `runApp`.
final initialArThemeProvider = Provider<ArThemeSettings>(
  (ref) => const ArThemeSettings(),
);

final arThemeProvider = NotifierProvider<ArThemeNotifier, ArThemeSettings>(
  ArThemeNotifier.new,
);

class ArThemeNotifier extends Notifier<ArThemeSettings> {
  /// Última escritura en curso: las escrituras se encadenan para que dos
  /// cambios seguidos (por ejemplo, al arrastrar el selector de color) no se
  /// pisen.
  Future<void> _saveChain = Future<void>.value();
  ArThemeSettings? _persisted;

  @override
  ArThemeSettings build() {
    final initial = ref.read(initialArThemeProvider);
    _persisted = initial;
    return initial;
  }

  Future<void> _save() => _saveChain = _saveChain.then((_) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted) return;
      final snapshot = state;
      await saveArThemeSettings(prefs, snapshot, _persisted);
      _persisted = snapshot;
    } catch (e) {
      debugPrint('Error saving Absolute Red theme: $e');
    }
  });

  /// Elige el tema.
  Future<void> setTheme(ArThemeId id) {
    state = state.copyWith(id: id);
    return _save();
  }

  /// Cambia el color del tema Personalizado. Con [persist] en falso solo
  /// actualiza la pantalla (se usa mientras se arrastra el selector).
  Future<void> setCustomAccent(Color color, {bool persist = true}) {
    state = state.copyWith(customAccent: color.toARGB32());
    return persist ? _save() : Future<void>.value();
  }

  /// Activa o desactiva una opción del tema elegido.
  Future<void> setOption(ArOption option, bool value) {
    state = state.withOption(option, value);
    return _save();
  }

  /// Devuelve las opciones del tema elegido a sus valores de fábrica.
  Future<void> resetOptions() {
    state = state.withoutOptions(state.id);
    return _save();
  }
}
