package com.example.ordersfire.orders

import com.example.ordersfire.auth.SessionUser
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.flowOf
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
class OrdersViewModelTest {
    private val alice = SessionUser("alice", isAnonymous = false, email = "alice@example.com")
    private val order = Order("o1", "alice", "A-1", OrderStatus.PLACED, emptyList(), 500, "EUR")

    private class FakeSource(val result: (String, OrderStatus?) -> Flow<OrdersView>) : OrdersSource {
        val asked = mutableListOf<Pair<String, OrderStatus?>>()
        override fun watchMine(uid: String, status: OrderStatus?): Flow<OrdersView> {
            asked += uid to status
            return result(uid, status)
        }
    }

    @Before fun setUp() = Dispatchers.setMain(UnconfinedTestDispatcher())
    @After fun tearDown() = Dispatchers.resetMain()

    @Test fun `guests are asked to sign in, and nothing is queried`() = runTest {
        val source = FakeSource { _, _ -> error("should not query") }
        val vm = OrdersViewModel(source, flowOf(SessionUser("g", isAnonymous = true, email = null)))
        backgroundScope.launch(UnconfinedTestDispatcher(testScheduler)) { vm.state.collect {} }
        assertEquals(OrdersUi.SignedOut, vm.state.value)
        assertTrue(source.asked.isEmpty())
    }

    @Test fun `signed-in users see their orders, and the filter re-queries`() = runTest {
        val source = FakeSource { _, _ -> flowOf(OrdersView(listOf(order))) }
        val vm = OrdersViewModel(source, MutableStateFlow(alice))
        backgroundScope.launch(UnconfinedTestDispatcher(testScheduler)) { vm.state.collect {} }
        assertEquals(OrdersUi.Loaded(OrdersView(listOf(order))), vm.state.value)

        vm.filter.value = OrderStatus.ON_HOLD
        assertEquals("alice" to OrderStatus.ON_HOLD, source.asked.last())
    }

    @Test fun `permission errors become UI state, not crashes`() = runTest {
        val source = FakeSource { _, _ -> flow { throw IllegalStateException("PERMISSION_DENIED") } }
        val vm = OrdersViewModel(source, flowOf(alice))
        backgroundScope.launch(UnconfinedTestDispatcher(testScheduler)) { vm.state.collect {} }
        assertTrue(vm.state.value is OrdersUi.Failed)
    }
}