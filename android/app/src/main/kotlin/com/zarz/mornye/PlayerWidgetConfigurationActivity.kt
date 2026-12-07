package com.zarz.mornye

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowInsets
import android.view.animation.PathInterpolator
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.Switch
import android.widget.TextView
import org.json.JSONObject

/** Bottom sheet that styles one player widget, previewing the real widget live. */
class PlayerWidgetConfigurationActivity : Activity() {
    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID
    // [Mornye Absolute Red] El configurador arranca en el estilo terminal.
    private var theme = "dark"
    private var showArtist = true
    private var cover: Bitmap? = null
    private lateinit var state: JSONObject
    private lateinit var sheet: View
    private lateinit var preview: FrameLayout
    private val tiles = mutableListOf<Pair<String, LinearLayout>>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)
        widgetId = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) { finish(); return }
        val prefs = PlayerWidgetProvider.preferences(this)
        theme = prefs.getString("theme_$widgetId", "dark") ?: "dark"
        showArtist = prefs.getBoolean("artist_$widgetId", true)
        state = PlayerWidgetProvider.state(this)
        cover = PlayerWidgetProvider.cover(this, state)

        setContentView(R.layout.widget_player_configure)
        sheet = findViewById(R.id.config_sheet)
        preview = findViewById(R.id.config_preview)
        // [Mornye Absolute Red] Todos los textos de esta pantalla en Quantico.
        useQuantico(sheet)
        val bottomPadding = sheet.paddingBottom
        sheet.setOnApplyWindowInsetsListener { view, insets ->
            val bottom = if (android.os.Build.VERSION.SDK_INT >= 30) {
                insets.getInsets(WindowInsets.Type.systemBars()).bottom
            } else {
                @Suppress("DEPRECATION") insets.systemWindowInsetBottom
            }
            view.setPadding(view.paddingLeft, view.paddingTop, view.paddingRight, bottomPadding + bottom)
            insets
        }
        findViewById<View>(R.id.config_scrim).setOnClickListener { finish() }

        val themes = findViewById<LinearLayout>(R.id.config_themes)
        // [Mornye Absolute Red] Cuatro estilos (se suma "Cristal"): van de a
        // dos por fila para que las muestras no se aprieten.
        var row: LinearLayout? = null
        listOf(
            "artwork" to R.string.player_widget_artwork,
            "light" to R.string.player_widget_light,
            "dark" to R.string.player_widget_dark,
            PlayerWidgetGlass.THEME to R.string.player_widget_glass,
        ).forEachIndexed { index, (key, label) ->
            val column = index % 2
            val current = if (column == 0 || row == null) {
                LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }.also {
                    themes.addView(it, LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT,
                    ).apply { if (index > 0) topMargin = dp(12) })
                    row = it
                }
            } else row!!
            val tile = themeTile(key, getString(label))
            current.addView(tile, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                if (column > 0) marginStart = dp(12)
            })
            tiles += key to tile
        }

        val artist = findViewById<Switch>(R.id.config_artist)
        artist.isChecked = showArtist
        artist.setOnCheckedChangeListener { _, checked -> showArtist = checked; refresh() }
        findViewById<View>(R.id.config_artist_row).setOnClickListener { artist.toggle() }

        // [Mornye Absolute Red] El botón "Guardar" usa la máscara blanca del
        // botón del widget: se tiñe (aro, halo y texto) con el color del tema
        // elegido en la app.
        val accent = ArWidgetTheme.colors(this).accent
        findViewById<TextView>(R.id.config_save).apply {
            background = background?.mutate()?.apply { setTint(accent) }
            setTextColor(accent)
        }
        findViewById<View>(R.id.config_save).setOnClickListener {
            prefs.edit().putString("theme_$widgetId", theme).putBoolean("artist_$widgetId", showArtist).apply()
            val app = applicationContext
            val id = widgetId
            PlayerWidgetProvider.widgetExecutor.execute {
                PlayerWidgetProvider.update(app, intArrayOf(id))
            }
            setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
            finish()
        }
        refresh()

        // Emphasized-decelerate entrance, as Material 3 sheets do.
        sheet.alpha = 0f
        sheet.post {
            sheet.translationY = sheet.height.toFloat()
            sheet.alpha = 1f
            sheet.animate().translationY(0f).setDuration(400)
                .setInterpolator(PathInterpolator(0.05f, 0.7f, 0.1f, 1f)).start()
        }
    }

    override fun onDestroy() {
        cover?.recycle()
        cover = null
        super.onDestroy()
    }

    private fun refresh() {
        val width = (resources.displayMetrics.widthPixels / resources.displayMetrics.density).toInt() - 48
        val views = PlayerWidgetProvider.render(this, state, cover, theme, showArtist, width, 148)
        preview.removeAllViews()
        preview.addView(InertFrame(this).apply { addView(views.apply(this@PlayerWidgetConfigurationActivity, this)) })
        for ((key, tile) in tiles) select(tile, key == theme)
    }

    /** A swatch drawn from the theme's real palette, with its label below. */
    private fun themeTile(key: String, label: String): LinearLayout {
        val colors = PlayerWidgetProvider.palette(this, key, PlayerWidgetProvider.seed(state))
        val swatch = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            setPadding(dp(12), 0, dp(12), 0)
            addView(block(colors.tonal, 28, 28, 8), LinearLayout.LayoutParams(dp(28), dp(28)))
            addView(LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                addView(block(colors.onContainer, 36, 6, 3), LinearLayout.LayoutParams(dp(36), dp(6)))
                addView(block(colors.primary, 24, 12, 6), LinearLayout.LayoutParams(dp(24), dp(12)).apply { topMargin = dp(6) })
            }, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
                marginStart = dp(8)
            })
            tag = colors.container
        }
        return LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            isClickable = true
            contentDescription = label
            addView(swatch, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(76)))
            addView(TextView(context).apply {
                text = label
                textSize = 13f
                gravity = Gravity.CENTER
            }, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
                topMargin = dp(8)
            })
            setOnClickListener {
                if (theme != key) { theme = key; refresh() }
            }
        }
    }

    /** Selection morphs the swatch from a rounded square to a rounder, outlined one. */
    private fun select(tile: LinearLayout, selected: Boolean) {
        val swatch = tile.getChildAt(0)
        // [Mornye Absolute Red] La selección se marca con el color del tema.
        val accent = ArWidgetTheme.colors(this).accent
        swatch.background = GradientDrawable().apply {
            setColor(swatch.tag as Int)
            // [Mornye Absolute Red] Casi recto; la selección se marca con el aro
            // del color del tema.
            cornerRadius = dp(8).toFloat()
            setStroke(dp(if (selected) 2 else 1), if (selected) accent else getColor(R.color.widgetTrack))
        }
        (tile.getChildAt(1) as TextView).apply {
            setTextColor(if (selected) accent else getColor(R.color.widgetTextSecondary))
            typeface = ArWidgetText.typeface(this@PlayerWidgetConfigurationActivity, selected)
        }
        tile.isSelected = selected
    }

    private fun block(color: Int, width: Int, height: Int, radius: Int) = View(this).apply {
        background = GradientDrawable().apply {
            setColor(color)
            cornerRadius = dp(radius).toFloat()
            setSize(dp(width), dp(height))
        }
    }

    /** [Mornye Absolute Red] Aplica Quantico a [view] y a todos sus hijos. */
    private fun useQuantico(view: View) {
        if (view is TextView) view.typeface = ArWidgetText.typeface(this, view.typeface?.isBold == true)
        if (view is ViewGroup) for (index in 0 until view.childCount) useQuantico(view.getChildAt(index))
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

    /** The preview shows the real widget but must not trigger its playback intents. */
    private class InertFrame(context: Context) : FrameLayout(context) {
        override fun onInterceptTouchEvent(event: MotionEvent) = true
    }
}
