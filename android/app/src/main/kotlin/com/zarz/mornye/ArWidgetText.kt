package com.zarz.mornye

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Typeface
import android.text.TextPaint
import android.text.TextUtils
import android.util.Log
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import kotlin.math.ceil

/**
 * [Mornye Absolute Red] Texto en Quantico para los widgets del escritorio.
 *
 * Android no permite usar fuentes propias en los TextView de un widget
 * (RemoteViews), así que el texto se dibuja como imagen con la misma fuente
 * que usa la app. Si algo falla, queda visible el TextView original.
 */
object ArWidgetText {
    // La fuente es la que ya empaqueta Flutter; no se duplica en res/.
    private const val FOLDER = "flutter_assets/assets/fonts"
    private var regular: Typeface? = null
    private var boldFace: Typeface? = null

    fun typeface(context: Context, bold: Boolean): Typeface {
        val cached = if (bold) boldFace else regular
        if (cached != null) return cached
        val loaded = runCatching {
            Typeface.createFromAsset(context.assets, "$FOLDER/Quantico-${if (bold) "Bold" else "Regular"}.ttf")
        }.onFailure { Log.w("ArWidgetText", "Quantico no disponible", it) }
            .getOrNull() ?: return if (bold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
        if (bold) boldFace = loaded else regular = loaded
        return loaded
    }

    /** Una línea de [text], recortada con puntos suspensivos a [maxWidthDp]. */
    private fun bitmap(
        context: Context, text: String, sp: Float, color: Int, bold: Boolean, maxWidthDp: Int,
    ): Bitmap {
        val metrics = context.resources.displayMetrics
        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG).apply {
            typeface = typeface(context, bold)
            // En sp: respeta el tamaño de letra que el usuario puso en Android.
            textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, metrics)
            this.color = color
        }
        val limit = maxWidthDp.coerceIn(24, 600) * metrics.density
        val line = TextUtils.ellipsize(text, paint, limit, TextUtils.TruncateAt.END).toString()
        val width = ceil(minOf(paint.measureText(line), limit)).toInt().coerceAtLeast(1)
        val font = paint.fontMetrics
        val height = ceil(font.descent - font.ascent).toInt().coerceAtLeast(1)
        val result = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        Canvas(result).drawText(line, 0f, -font.ascent, paint)
        return result
    }

    /**
     * Muestra [text] en la imagen [imageId] y oculta el TextView [textId].
     * Devuelve la imagen creada para que quien llama la pueda liberar.
     */
    fun show(
        context: Context, views: RemoteViews, textId: Int, imageId: Int, text: String,
        sp: Float, color: Int, bold: Boolean, maxWidthDp: Int,
    ): Bitmap? {
        views.setTextViewText(textId, text)
        val image = if (text.isEmpty()) null else runCatching {
            bitmap(context, text, sp, color, bold, maxWidthDp)
        }.onFailure { Log.w("ArWidgetText", "No se pudo dibujar el texto", it) }.getOrNull()
        if (image == null) {
            views.setViewVisibility(imageId, View.GONE)
            views.setViewVisibility(textId, View.VISIBLE)
            return null
        }
        views.setImageViewBitmap(imageId, image)
        // El lector de pantalla sigue leyendo el texto real.
        views.setContentDescription(imageId, text)
        views.setViewVisibility(imageId, View.VISIBLE)
        views.setViewVisibility(textId, View.GONE)
        return image
    }

    fun hide(views: RemoteViews, textId: Int, imageId: Int) {
        views.setViewVisibility(textId, View.GONE)
        views.setViewVisibility(imageId, View.GONE)
    }
}
