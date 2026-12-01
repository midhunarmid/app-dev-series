package com.example.orders.ui.search

import com.example.orders.data.SearchRepository
import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Test

/** Shorter queries are slower: the exact shape of the session 14 warm-up race. */
private class SlowShortQueries : SearchRepository {
    val searched = mutableListOf<String>()
    override suspend fun search(query: String): List<Order> {
        searched += query
        delay(if (query.length < 3) 2_000 else 200)
        return sampleOrders.filter { it.title.contains(query, ignoreCase = true) }
    }
}

@OptIn(ExperimentalCoroutinesApi::class)
class SearchViewModelTest {
    @After fun tearDown() = Dispatchers.resetMain()

    private fun TestScope.subject(repo: SearchRepository): SearchViewModel {
        // Virtual time: debounce and delay don't really wait.
        Dispatchers.setMain(StandardTestDispatcher(testScheduler))
        val vm = SearchViewModel(repo)
        backgroundScope.launch { vm.results.collect {} }
        return vm
    }

    @Test fun typingFastSearchesOnce() = runTest {
        val repo = SlowShortQueries()
        val vm = subject(repo)
        listOf("c", "ch", "cha", "chai").forEach(vm::onQueryChange)
        advanceUntilIdle()
        assertEquals(listOf("chai"), repo.searched)
        assertEquals(sampleOrders.filter { it.title.contains("chai", true) }, (vm.results.value as SearchUi.Results).orders)
    }

    @Test fun slowOlderSearchCannotOverwriteNewerOne() = runTest {
        val repo = SlowShortQueries()
        val vm = subject(repo)
        vm.onQueryChange("te")
        advanceTimeBy(400)              // debounce passed: the slow "te" search is running
        vm.onQueryChange("tea")
        advanceUntilIdle()
        assertEquals(listOf("te", "tea"), repo.searched)
        // flatMapLatest cancelled "te", so the screen shows "tea" results.
        val shown = (vm.results.value as SearchUi.Results).orders
        assertEquals(sampleOrders.filter { it.title.contains("tea", true) }, shown)
    }

    @Test fun oneLetterIsIdle() = runTest {
        val vm = subject(SlowShortQueries())
        vm.onQueryChange("c")
        advanceUntilIdle()
        assertEquals(SearchUi.Idle, vm.results.value)
    }
}
