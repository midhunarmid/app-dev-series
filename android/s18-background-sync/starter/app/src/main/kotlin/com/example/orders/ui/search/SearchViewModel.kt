package com.example.orders.ui.search

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.orders.data.SearchRepository
import com.example.orders.model.Order
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.FlowPreview
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.debounce
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject

sealed interface SearchUi {
    data object Idle : SearchUi
    data object Loading : SearchUi
    data class Results(val orders: List<Order>) : SearchUi
    data object Error : SearchUi
}

/**
 * Session 14, "The warm-up, fixed": search as a pipeline.
 *  - debounce: wait until typing pauses
 *  - distinctUntilChanged: don't search the same text twice
 *  - flatMapLatest: a new query CANCELS the old search, so a slow "ca" can't overwrite "cat"
 *  - catch: errors become state, not crashes
 */
@OptIn(FlowPreview::class, ExperimentalCoroutinesApi::class)
@HiltViewModel
class SearchViewModel @Inject constructor(private val repo: SearchRepository) : ViewModel() {

    private val query = MutableStateFlow("")
    val currentQuery: StateFlow<String> = query

    fun onQueryChange(q: String) {
        query.value = q
    }

    val results: StateFlow<SearchUi> = query
        .debounce(300)
        .map { it.trim() }
        .distinctUntilChanged()
        .flatMapLatest { q ->
            if (q.length < 2) {
                flowOf(SearchUi.Idle)
            } else {
                flow<SearchUi> {
                    emit(SearchUi.Loading)
                    emit(SearchUi.Results(repo.search(q)))
                }.catch { emit(SearchUi.Error) }
            }
        }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), SearchUi.Idle)
}
