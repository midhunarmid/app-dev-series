package com.example.ordersfire.photos

import android.content.ContentResolver
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream

const val MAX_SIDE = 1600

/** The size to decode at: the long side at most [max], never upscaled. */
fun targetSize(width: Int, height: Int, max: Int = MAX_SIDE): Pair<Int, Int> {
    val scale = minOf(1f, max.toFloat() / maxOf(width, height))
    return (width * scale).toInt() to (height * scale).toInt()
}

/**
 * Shrink the photo before it leaves the phone (session 37): decode small, re-encode
 * as JPEG 80. Re-encoding also drops EXIF metadata, including the GPS location.
 */
suspend fun shrink(resolver: ContentResolver, uri: Uri): ByteArray = withContext(Dispatchers.Default) {
    val bitmap = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
        val source = ImageDecoder.createSource(resolver, uri)
        ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
            val (w, h) = targetSize(info.size.width, info.size.height)
            decoder.setTargetSize(w, h)
        }
    } else {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri).use { BitmapFactory.decodeStream(it, null, bounds) }
        val (w, h) = targetSize(bounds.outWidth, bounds.outHeight)
        val sample = maxOf(1, bounds.outWidth / maxOf(1, w))
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val decoded = resolver.openInputStream(uri).use { BitmapFactory.decodeStream(it, null, options) }!!
        Bitmap.createScaledBitmap(decoded, w, h, true)
    }
    ByteArrayOutputStream().use { out ->
        bitmap.compress(Bitmap.CompressFormat.JPEG, 80, out)
        out.toByteArray()
    }
}
