package com.example.orders.ui.detail

import androidx.lifecycle.SavedStateHandle
import com.example.orders.data.InMemoryOrdersRepository
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class OrderDetailViewModelTest {
    @Before fun setUp() = Dispatchers.setMain(UnconfinedTestDispatcher())
    @After fun tearDown() = Dispatchers.resetMain()

    @Test fun loadsTheOrderNamedByTheRoute() = runTest {
        val vm = OrderDetailViewModel(SavedStateHandle(mapOf("orderId" to "1002")), InMemoryOrdersRepository())
        backgroundScope.launch(UnconfinedTestDispatcher(testScheduler)) { vm.state.collect {} }
        val state = vm.state.value
        assertTrue(state is OrderDetailUiState.Loaded)
        assertEquals("A-1002", (state as OrderDetailUiState.Loaded).order.number)
    }

    @Test fun unknownIdFromADeepLinkShowsNotFound() = runTest {
        // https://shop.example.com/order/banana must not crash
        val vm = OrderDetailViewModel(SavedStateHandle(mapOf("orderId" to "banana")), InMemoryOrdersRepository())
        backgroundScope.launch(UnconfinedTestDispatcher(testScheduler)) { vm.state.collect {} }
        assertEquals(OrderDetailUiState.NotFound("banana"), vm.state.value)
    }
}
