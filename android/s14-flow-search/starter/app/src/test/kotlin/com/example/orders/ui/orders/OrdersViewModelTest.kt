package com.example.orders.ui.orders

import androidx.lifecycle.SavedStateHandle
import com.example.orders.data.InMemoryOrdersRepository
import com.example.orders.model.sampleOrders
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/**
 * Testing a StateFlow that uses WhileSubscribed: keep a collector running in
 * backgroundScope (so the upstream is active), then assert on state.value.
 * StateFlow conflates, so counting individual emissions is fragile.
 */
@OptIn(ExperimentalCoroutinesApi::class)
class OrdersViewModelTest {
    @Before fun setUp() = Dispatchers.setMain(UnconfinedTestDispatcher())
    @After fun tearDown() = Dispatchers.resetMain()

    private fun TestScope.vm(saved: SavedStateHandle = SavedStateHandle()): OrdersViewModel {
        val vm = OrdersViewModel(saved, InMemoryOrdersRepository(sampleOrders))
        backgroundScope.launch(UnconfinedTestDispatcher(testScheduler)) { vm.state.collect {} }
        return vm
    }

    @Test fun loadsAllOrders() = runTest {
        val vm = vm()
        assertEquals(sampleOrders.size, vm.state.value.rows.size)
    }

    @Test fun queryFiltersRows() = runTest {
        val vm = vm()
        vm.onQueryChange("mug")
        val rows = vm.state.value.rows
        assertTrue(rows.isNotEmpty())
        assertTrue(rows.all { it.order.title.contains("mug", ignoreCase = true) })
    }

    @Test fun queryIsRestoredFromSavedState() = runTest {
        // Simulates process death: a new ViewModel receives the old saved state.
        val vm = vm(SavedStateHandle(mapOf("query" to "chai")))
        assertEquals("chai", vm.state.value.query)
        assertTrue(vm.state.value.rows.all { it.order.title.contains("chai", ignoreCase = true) })
    }

    @Test fun favouriteStaysWithItsOrderAfterFiltering() = runTest {
        val vm = vm()
        vm.onToggleFavourite("1002")
        vm.onQueryChange("mug")
        assertTrue(vm.state.value.rows.single { it.order.id == "1002" }.isFavourite)
    }

    @Test fun messageIsShownOnceThenCleared() = runTest {
        val vm = vm()
        vm.onToggleFavourite("1001")
        assertEquals("Saved to favourites", vm.state.value.message)
        vm.onMessageShown()
        assertNull(vm.state.value.message)
    }
}
