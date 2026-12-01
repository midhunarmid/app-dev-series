/*
 * Session 8 exercise: write tests for an existing ViewModel.
 * The code below works. Your job is to prove it, in src/test, with:
 *   - a hand-written fake CartRepository (no mocking library needed)
 *   - runTest and a test dispatcher for the coroutine scope
 *   - one behaviour per test, named after what the user sees
 * Aim for: loads, failure, discount, quantity change, removing an item, a bad code.
 */
package cart

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class CartItem(val sku: String, val name: String, val priceMinor: Long, val qty: Int)

interface CartRepository {
    suspend fun load(): List<CartItem>
    /** Percent off for a valid code, or null if the code is unknown. */
    suspend fun discountFor(code: String): Int?
}

sealed interface CartState {
    data object Loading : CartState
    data class Ready(
        val items: List<CartItem>,
        val discountPercent: Int = 0,
        val message: String? = null,
    ) : CartState {
        val subtotalMinor: Long get() = items.sumOf { it.priceMinor * it.qty }
        val totalMinor: Long get() = subtotalMinor * (100 - discountPercent) / 100
    }
    data class Error(val message: String) : CartState
}

/** A plain class with a StateFlow: the same shape as an Android ViewModel or a Flutter notifier. */
class CartViewModel(private val repo: CartRepository, private val scope: CoroutineScope) {
    private val _state = MutableStateFlow<CartState>(CartState.Loading)
    val state: StateFlow<CartState> = _state.asStateFlow()

    fun load() = scope.launch {
        _state.value = CartState.Loading
        _state.value = try {
            CartState.Ready(repo.load())
        } catch (e: kotlinx.coroutines.CancellationException) {
            throw e
        } catch (e: Exception) {
            CartState.Error("Couldn't load your cart")
        }
    }

    fun changeQuantity(sku: String, qty: Int) = _state.update { s ->
        if (s !is CartState.Ready) return@update s
        val items = if (qty <= 0) s.items.filterNot { it.sku == sku }
        else s.items.map { if (it.sku == sku) it.copy(qty = qty) else it }
        s.copy(items = items, message = null)
    }

    fun applyCode(code: String) = scope.launch {
        val percent = repo.discountFor(code.trim().uppercase())
        _state.update { s ->
            if (s !is CartState.Ready) s
            else if (percent == null) s.copy(message = "That code isn't valid")
            else s.copy(discountPercent = percent, message = "$percent% off applied")
        }
    }
}
