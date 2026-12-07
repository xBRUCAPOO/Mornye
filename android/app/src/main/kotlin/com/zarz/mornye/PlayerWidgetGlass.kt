package com.zarz.mornye

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Shader
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.UUID

/**
 * [Mornye Absolute Red] Estilo "Cristal" del widget del reproductor.
 *
 * Qué es: un panel translúcido con la portada, el título y el artista; la
 * barra de progreso con el tiempo transcurrido y el que falta; y la fila
 * favorito · anterior · reproducir/pausar · siguiente · salida de audio.
 * Se elige en la hoja de configuración del widget, junto a Portada, Claro y
 * Oscuro.
 *
 * Android no deja difuminar el fondo de pantalla detrás de un widget: el
 * "vidrio" es una capa gris translúcida con brillo y borde, y el fondo se ve
 * a través sin desenfoque.
 *
 * Los dos tiempos los cuenta el propio launcher (Chronometer). La barra se
 * corre una vez por segundo solo mientras algo suena, hay un widget Cristal
 * y la pantalla está encendida (ver [Ticker]); cada vez le pregunta a la app
 * la posición real, así un salto en la canción se ve enseguida.
 */
object PlayerWidgetGlass {
    const val THEME = "glass"

    /**
     * Marca de este proceso. El estado guardado de un proceso anterior (la
     * app se cerró sonando) no debe hacer correr los tiempos.
     */
    val SESSION: String = UUID.randomUUID().toString()

    /** Con menos alto (dp) se oculta la barra de progreso. */
    private const val PROGRESS_MIN_HEIGHT = 140

    /** Con menos ancho (dp) se ocultan favorito, salida de audio y el ecualizador. */
    private const val SIDES_MIN_WIDTH = 250
    private const val PROGRESS_MAX = 1000
    private const val TICK_MS = 1000L
    private const val DISABLED_ALPHA = 97
    private const val MUTED_ALPHA = 153

    /** Último estado recibido; solo se usa en el hilo de los widgets. */
    private var latest: JSONObject? = null

    fun isGlass(theme: String?) = theme == THEME

    /** Colores para la muestra del estilo en la hoja de configuración. */
    fun palette(context: Context) = PlayerWidgetProvider.Companion.Palette(
        container = context.getColor(R.color.glassFill),
        onContainer = context.getColor(R.color.glassText),
        onContainerVariant = context.getColor(R.color.glassTextMuted),
        primary = context.getColor(R.color.glassText),
        onPrimary = context.getColor(R.color.glassFill),
        tonal = context.getColor(R.color.glassTrack),
        onTonal = context.getColor(R.color.glassText),
    )

    fun render(
        context: Context, state: JSONObject, cover: Bitmap?, showArtist: Boolean,
        width: Int, height: Int, ownedBitmaps: MutableList<Bitmap>? = null,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_player_glass)
        val active = state.optBoolean("canPlay")
        val playing = state.optBoolean("playing")
        val sides = width >= SIDES_MIN_WIDTH
        setText(context, views, state, showArtist)

        val art = if (cover != null) roundedCover(cover) else placeholder(context)
        ownedBitmaps?.add(art)
        views.setImageViewBitmap(R.id.player_widget_art, art)

        views.setViewVisibility(R.id.player_widget_glass_wave, if (sides) View.VISIBLE else View.GONE)
        views.setInt(R.id.player_widget_glass_wave, "setImageAlpha", if (playing) 255 else MUTED_ALPHA)
        views.setViewVisibility(
            R.id.player_widget_glass_progress_row,
            if (height >= PROGRESS_MIN_HEIGHT) View.VISIBLE else View.GONE,
        )
        bindProgress(views, state)

        // Favorito: la misma estrella de la notificación. Blanca si la
        // canción ya está en favoritos; tenue si no.
        val canFavorite = active && state.optBoolean("canFavorite")
        val loved = canFavorite && state.optBoolean("favorite")
        views.setViewVisibility(
            R.id.player_widget_glass_favorite,
            when {
                !sides -> View.GONE
                canFavorite -> View.VISIBLE
                else -> View.INVISIBLE
            },
        )
        views.setInt(R.id.player_widget_glass_favorite_icon, "setImageAlpha", if (loved) 255 else MUTED_ALPHA)
        views.setContentDescription(
            R.id.player_widget_glass_favorite,
            context.getString(if (loved) R.string.player_widget_unfavorite else R.string.player_widget_favorite),
        )
        views.setOnClickPendingIntent(
            R.id.player_widget_glass_favorite, PlayerWidgetProvider.commandIntent(context, "favorite"),
        )

        button(
            views, R.id.player_widget_previous, R.id.player_widget_previous_icon,
            active && state.optBoolean("canPrevious"), PlayerWidgetProvider.commandIntent(context, "previous"),
        )
        views.setImageViewResource(
            R.id.player_widget_play_icon,
            if (playing) R.drawable.ic_widget_pause else R.drawable.ic_widget_play,
        )
        button(
            views, R.id.player_widget_play, R.id.player_widget_play_icon,
            active, PlayerWidgetProvider.commandIntent(context, "toggle"),
        )
        views.setContentDescription(
            R.id.player_widget_play,
            context.getString(if (playing) R.string.player_widget_pause else R.string.player_widget_play),
        )
        button(
            views, R.id.player_widget_next, R.id.player_widget_next_icon,
            active && state.optBoolean("canNext"), PlayerWidgetProvider.commandIntent(context, "next"),
        )

        // Salida de audio: el selector del sistema (Android 14+) o los
        // ajustes de Bluetooth, sin abrir la app.
        views.setViewVisibility(R.id.player_widget_glass_output, if (sides) View.VISIBLE else View.GONE)
        views.setOnClickPendingIntent(R.id.player_widget_glass_output, outputIntent(context))

        views.setOnClickPendingIntent(R.id.player_widget_root, PlayerWidgetProvider.launchIntent(context, "open"))
        return views
    }

    /** Solo el texto y el progreso: para una línea de la letra o un salto. */
    fun textViews(context: Context, state: JSONObject, showArtist: Boolean): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_player_glass)
        setText(context, views, state, showArtist)
        bindProgress(views, state)
        return views
    }

    private fun setText(context: Context, views: RemoteViews, state: JSONObject, showArtist: Boolean) {
        val title = state.optString("title").ifEmpty { context.getString(R.string.player_widget_name) }
        val artist = if (state.optBoolean("canPlay")) {
            state.optString("artist")
        } else {
            context.getString(R.string.player_widget_empty)
        }
        views.setTextViewText(R.id.player_widget_title, title)
        views.setTextViewText(R.id.player_widget_artist, artist)
        views.setViewVisibility(R.id.player_widget_artist, if (showArtist) View.VISIBLE else View.GONE)
    }

    private fun button(views: RemoteViews, root: Int, icon: Int, enabled: Boolean, intent: PendingIntent) {
        views.setInt(icon, "setImageAlpha", if (enabled) 255 else DISABLED_ALPHA)
        views.setBoolean(root, "setEnabled", enabled)
        views.setOnClickPendingIntent(root, intent)
    }

    private fun outputIntent(context: Context): PendingIntent = PendingIntent.getActivity(
        context, 8300,
        Intent(context, AudioOutputActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** Si el estado es de este proceso y dice que algo suena. */
    private fun live(state: JSONObject) =
        state.optBoolean("playing") && state.optString("session") == SESSION

    /** Posición en milisegundos, contando lo que sonó desde que llegó. */
    private fun currentPosition(state: JSONObject, live: Boolean): Long {
        var position = state.optLong("positionMs").coerceAtLeast(0)
        val at = state.optLong("positionAt")
        if (live && at > 0) {
            val speed = state.optDouble("speed", 1.0).takeIf { !it.isNaN() }?.coerceIn(0.25, 4.0) ?: 1.0
            position += ((System.currentTimeMillis() - at).coerceAtLeast(0) * speed).toLong()
        }
        val duration = state.optLong("durationMs")
        return if (duration > 0) position.coerceAtMost(duration) else position
    }

    private fun bindProgress(views: RemoteViews, state: JSONObject) {
        val live = live(state)
        val duration = state.optLong("durationMs").coerceAtLeast(0)
        val position = currentPosition(state, live)
        val now = SystemClock.elapsedRealtime()
        views.setChronometer(R.id.player_widget_glass_elapsed, now - position, null, live)
        views.setProgressBar(
            R.id.player_widget_glass_progress, PROGRESS_MAX,
            if (duration > 0) (position * PROGRESS_MAX / duration).toInt() else 0, false,
        )
        if (duration > 0 && Build.VERSION.SDK_INT >= 24) {
            views.setChronometerCountDown(R.id.player_widget_glass_remaining, true)
            views.setChronometer(R.id.player_widget_glass_remaining, now + (duration - position), "−%s", live)
            views.setViewVisibility(R.id.player_widget_glass_remaining, View.VISIBLE)
        } else {
            views.setViewVisibility(R.id.player_widget_glass_remaining, View.INVISIBLE)
        }
    }

    private fun roundedCover(source: Bitmap): Bitmap {
        val size = minOf(source.width, source.height, 256).coerceAtLeast(1)
        val scaled = if (source.width == size && source.height == size) {
            source
        } else {
            Bitmap.createScaledBitmap(source, size, size, true)
        }
        val result = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val radius = size * 0.14f
        Canvas(result).drawRoundRect(0f, 0f, size.toFloat(), size.toFloat(), radius, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = BitmapShader(scaled, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
        })
        if (scaled !== source) scaled.recycle()
        return result
    }

    private fun placeholder(context: Context): Bitmap {
        val size = 256
        val result = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(result)
        val radius = size * 0.14f
        canvas.drawRoundRect(0f, 0f, size.toFloat(), size.toFloat(), radius, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = context.getColor(R.color.glassTrack)
        })
        val icon = context.getDrawable(R.drawable.ic_widget_music)!!.mutate()
        icon.setTint(context.getColor(R.color.glassText))
        icon.setBounds(80, 80, 176, 176)
        icon.draw(canvas)
        return result
    }

    /** Widgets con el estilo Cristal. */
    private fun glassIds(context: Context): List<Int> {
        val prefs = PlayerWidgetProvider.preferences(context)
        return AppWidgetManager.getInstance(context)
            .getAppWidgetIds(ComponentName(context, PlayerWidgetProvider::class.java))
            .filter { isGlass(prefs.getString("theme_$it", "dark")) }
    }

    /**
     * Arranca o para la barra según [state]. Se llama en el hilo de los
     * widgets después de dibujarlos.
     */
    fun sync(context: Context, state: JSONObject) {
        latest = state
        if (live(state) && state.optLong("durationMs") > 0 && glassIds(context).isNotEmpty()) {
            Ticker.start(context)
        } else {
            Ticker.stop()
        }
    }

    /** Corre la barra de los widgets Cristal con la posición [fresh] de la app. */
    private fun tick(context: Context, fresh: Map<*, *>?) {
        val base = latest ?: return Ticker.stop()
        val ids = glassIds(context)
        if (ids.isEmpty() || !live(base)) return Ticker.stop()
        // Una copia: el estado recibido no se toca, solo se le pone la posición
        // que la app dice ahora.
        val state = JSONObject(base.toString())
        (fresh?.get("positionMs") as? Number)?.let {
            state.put("positionMs", it.toLong())
            state.put("positionAt", System.currentTimeMillis())
        }
        (fresh?.get("durationMs") as? Number)?.toLong()?.takeIf { it > 0 }?.let { state.put("durationMs", it) }
        latest = state
        val manager = AppWidgetManager.getInstance(context)
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_player_glass)
            bindProgress(views, state)
            manager.partiallyUpdateAppWidget(id, views)
        }
    }

    /**
     * Una vez por segundo, con la pantalla encendida, pide la posición a la
     * app y corre la barra. Con la pantalla apagada no hace nada.
     */
    private object Ticker : Runnable {
        private val main = Handler(Looper.getMainLooper())
        private var app: Context? = null
        private var running = false

        fun start(context: Context) {
            val appContext = context.applicationContext
            main.post {
                app = appContext
                if (!running) {
                    running = true
                    main.postDelayed(this, TICK_MS)
                }
            }
        }

        fun stop() {
            main.post {
                running = false
                main.removeCallbacks(this)
            }
        }

        override fun run() {
            val context = app ?: return
            if (!running) return
            val power = context.getSystemService(Context.POWER_SERVICE) as PowerManager
            if (power.isInteractive) {
                PlayerWidgetBridge.position { fresh ->
                    PlayerWidgetProvider.widgetExecutor.execute {
                        try {
                            tick(context, fresh)
                        } catch (error: Exception) {
                            Log.w("PlayerWidgetGlass", "No se pudo mover la barra", error)
                        }
                    }
                }
            }
            main.postDelayed(this, TICK_MS)
        }
    }
}
