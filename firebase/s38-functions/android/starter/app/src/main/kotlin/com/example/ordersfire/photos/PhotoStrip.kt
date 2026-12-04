package com.example.ordersfire.photos

import android.graphics.BitmapFactory
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts.PickVisualMedia
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import com.example.ordersfire.orders.Order
import kotlinx.coroutines.launch

@Composable
fun PhotoStrip(order: Order, photos: PhotoRepository) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var progress by remember { mutableStateOf<Float?>(null) }
    val pick = rememberLauncherForActivityResult(PickVisualMedia()) { uri ->
        if (uri == null) return@rememberLauncherForActivityResult
        scope.launch {
            val bytes = shrink(context.contentResolver, uri)
            val path = photoPath(order.ownerId, order.id, photos.newPhotoId())
            photos.upload(path, bytes).collect { state ->
                when (state) {
                    is UploadState.Progress -> progress = state.fraction
                    is UploadState.Done -> { photos.link(order.id, state.path); progress = null }
                }
            }
        }
    }
    Column {
        Row { order.photoPaths.forEach { path -> Thumbnail(path, photos) } }
        progress?.let { LinearProgressIndicator(progress = { it }) }
        TextButton(
            onClick = { pick.launch(PickVisualMediaRequest(PickVisualMedia.ImageOnly)) },
            enabled = progress == null && order.photoPaths.size < 10,
        ) { Text("Add photo") }
    }
}

@Composable
private fun Thumbnail(path: String, photos: PhotoRepository) {
    var image by remember(path) { mutableStateOf<ImageBitmap?>(null) }
    LaunchedEffect(path) {
        val bytes = photos.bytes(path)
        image = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)?.asImageBitmap()
    }
    image?.let { Image(it, contentDescription = "Order photo", modifier = Modifier.size(88.dp)) }
}
