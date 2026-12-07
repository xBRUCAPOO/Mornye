package com.zarz.mornye

import android.content.Context

/**
 * [Mornye Absolute Red] Colores del tema elegido en la app (xB, Mely o
 * Personalizado) para los widgets del escritorio.
 *
 * Qué hace: guarda los colores que la app manda por el canal del widget
 * ("arTheme") cada vez que cambia el tema, y se los da a los widgets.
 * Para qué: los widgets se dibujan sin la app abierta (al reiniciar, al
 * cambiar de tamaño), así que los colores tienen que quedar guardados.
 * Sin datos guardados (app recién instalada) quedan los de colors.xml, que
 * son los del tema xB.
 */
object ArWidgetTheme {
    private const val PREFS = "ar_widget_theme"

    /** Roles de color que usan los widgets (mismos nombres que en la app). */
    class Colors(
        val background: Int, // fondo del widget
        val surface: Int, // portada vacía
        val text: Int, // título y textos principales
        val textMuted: Int, // textos secundarios
        val accent: Int, // aros, marco, artista y progreso
        val line: Int, // aro de los botones anterior/siguiente
        val lineSoft: Int, // pista vacía de la barra de progreso
    )

    private val keys = listOf("background", "surface", "text", "textMuted", "accent", "line", "lineSoft")

    @Volatile
    private var cached: Colors? = null

    private fun preferences(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** Colores actuales: los guardados por la app o, si no hay, los de colors.xml. */
    fun colors(context: Context): Colors {
        cached?.let { return it }
        val prefs = preferences(context)
        fun read(key: String, fallback: Int) =
            if (prefs.contains(key)) prefs.getInt(key, 0) else context.getColor(fallback)
        return Colors(
            background = read("background", R.color.arBlack),
            surface = read("surface", R.color.arSurface),
            text = read("text", R.color.arPaper),
            textMuted = read("textMuted", R.color.arPaperMuted),
            accent = read("accent", R.color.arRed),
            line = read("line", R.color.arRedLine),
            lineSoft = read("lineSoft", R.color.arRedContainer),
        ).also { cached = it }
    }

    /**
     * Guarda los colores que mandó la app. Devuelve true si cambió alguno,
     * para redibujar los widgets solo cuando hace falta.
     */
    fun save(context: Context, data: Map<*, *>): Boolean {
        val prefs = preferences(context)
        val editor = prefs.edit()
        var changed = false
        for (key in keys) {
            // Dart manda los colores ARGB como enteros de 64 bits: se recortan
            // a los 32 bits del color.
            val value = (data[key] as? Number)?.toLong()?.toInt() ?: continue
            if (!prefs.contains(key) || prefs.getInt(key, 0) != value) {
                editor.putInt(key, value)
                changed = true
            }
        }
        if (changed) {
            editor.commit()
            cached = null
        }
        return changed
    }
}
