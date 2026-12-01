package cart

import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs

/** A fake, not a mock: real behaviour, simplified. Easy to read, hard to over-specify. */
class FakeCartRepository(
    private val items: List<CartItem> = listOf(
        CartItem("TEA", "Assam tea", priceMinor = 34_900, qty = 1),
        CartItem("MUG", "Ceramic mug", priceMinor = 24_950, qty = 2),
    ),
    private val fail: Boolean = false,
    private val codes: Map<String, Int> = mapOf("WELCOME10" to 10),
) : CartRepository {
    override suspend fun load(): List<CartItem> = if (fail) error("offline") else items
    override suspend fun discountFor(code: String): Int? = codes[code]
}

@OptIn(ExperimentalCoroutinesApi::class)
class CartViewModelTest {

    /** Arrange: a loaded ViewModel. Shared setup is a function, not hidden state. */
    private fun TestScope.loadedCart(repo: CartRepository = FakeCartRepository()): CartViewModel {
        val vm = CartViewModel(repo, this)
        vm.load()
        advanceUntilIdle()
        return vm
    }

    private val CartViewModel.ready get() = assertIs<CartState.Ready>(state.value)

    @Test fun showsItemsAndTotalOnceLoaded() = runTest {
        val vm = loadedCart()
        assertEquals(2, vm.ready.items.size)
        assertEquals(34_900L + 2 * 24_950L, vm.ready.totalMinor)
    }

    @Test fun showsAnErrorWhenTheCartCannotLoad() = runTest {
        val vm = loadedCart(FakeCartRepository(fail = true))
        assertEquals(CartState.Error("Couldn't load your cart"), vm.state.value)
    }

    @Test fun aValidCodeTakesAPercentageOffTheTotal() = runTest {
        val vm = loadedCart()
        vm.applyCode(" welcome10 ") // act
        advanceUntilIdle()
        assertEquals(10, vm.ready.discountPercent) // assert
        assertEquals((34_900L + 49_900L) * 90 / 100, vm.ready.totalMinor)
    }

    @Test fun anUnknownCodeExplainsItselfAndChangesNothing() = runTest {
        val vm = loadedCart()
        vm.applyCode("NOPE")
        advanceUntilIdle()
        assertEquals("That code isn't valid", vm.ready.message)
        assertEquals(0, vm.ready.discountPercent)
    }

    @Test fun changingQuantityUpdatesTheTotal() = runTest {
        val vm = loadedCart()
        vm.changeQuantity("MUG", 1)
        assertEquals(34_900L + 24_950L, vm.ready.totalMinor)
    }

    @Test fun quantityZeroRemovesTheItem() = runTest {
        val vm = loadedCart()
        vm.changeQuantity("TEA", 0)
        assertEquals(listOf("MUG"), vm.ready.items.map { it.sku })
    }
}
