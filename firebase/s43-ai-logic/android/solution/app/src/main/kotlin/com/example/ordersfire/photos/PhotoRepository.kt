package com.example.ordersfire.photos

import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.storage.FirebaseStorage
import com.google.firebase.storage.storageMetadata
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.tasks.await

sealed interface UploadState {
    data class Progress(val fraction: Float) : UploadState
    data class Done(val path: String) : UploadState
}

/** The owner is in the path, so rules check it without a database read. */
fun photoPath(uid: String, orderId: String, photoId: String) = "users/$uid/orders/$orderId/$photoId.jpg"

/** Order photos (session 37): upload first, then link. */
class PhotoRepository(private val storage: FirebaseStorage, private val db: FirebaseFirestore) {
    private val cache = mutableMapOf<String, ByteArray>()

    fun newPhotoId(): String = db.collection("orders").document().id // random: never overwrite

    /** Progress as a Flow: callbackFlow again (sessions 14 and 33). */
    fun upload(path: String, bytes: ByteArray): Flow<UploadState> = callbackFlow {
        val ref = storage.reference.child(path)
        val task = ref.putBytes(bytes, storageMetadata { contentType = "image/jpeg" })
        task.addOnProgressListener {
            if (it.totalByteCount > 0) {
                trySend(UploadState.Progress(it.bytesTransferred.toFloat() / it.totalByteCount))
            }
        }.addOnSuccessListener {
            trySend(UploadState.Done(ref.path.trimStart('/'))); close()
        }.addOnFailureListener { close(it) }
        awaitClose { if (task.isInProgress) task.cancel() } // leave the screen, stop the upload
    }

    /** arrayUnion: no read first. The rules let owners add, never remove. */
    suspend fun link(orderId: String, path: String) {
        db.collection("orders").document(orderId).update(
            mapOf("photoPaths" to FieldValue.arrayUnion(path), "updatedAt" to FieldValue.serverTimestamp()),
        ).await()
    }

    /** Private photos: rules are checked on every download. Cached by path. */
    suspend fun bytes(path: String): ByteArray = cache.getOrPut(path) {
        storage.reference.child(path).getBytes(2L * 1024 * 1024).await()
    }
}
