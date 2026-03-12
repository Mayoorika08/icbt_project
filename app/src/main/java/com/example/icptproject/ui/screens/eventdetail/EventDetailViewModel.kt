package com.example.icptproject.ui.screens.eventdetail

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.icptproject.data.model.Event
import com.example.icptproject.data.repository.EventRepository
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

/**
 * UI state for the Event Detail screen.
 */
data class EventDetailUiState(
    val isLoading: Boolean = false,
    val error: String? = null,
    val event: Event? = null,
    val isRegistered: Boolean = false,
    val isRegistering: Boolean = false,
    val isCancelling: Boolean = false,
    val registrationMessage: String? = null,
    val showConfirmation: Boolean = false,
    val isPastEvent: Boolean = false,
    val hasSubmittedFeedback: Boolean = false
)

/**
 * ViewModel for the Event Detail screen.
 * Manages event data loading and registration actions.
 */
class EventDetailViewModel : ViewModel() {
    
    private val _uiState = MutableStateFlow(EventDetailUiState())
    val uiState: StateFlow<EventDetailUiState> = _uiState.asStateFlow()
    
    /**
     * Load event details by ID.
     */
    fun loadEvent(eventId: String) {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }
            
            try {
                // Simulate network delay
                delay(500)

                // Load event from shared repository
                val event = EventRepository.getById(eventId)
                    ?: Event(
                        id = eventId,
                        title = "Unknown Event",
                        description = "Event details not found.",
                        date = "-", time = "-", location = "-",
                        category = "General", organizerName = "Unknown",
                        capacity = 0, registeredCount = 0
                    )
                
                _uiState.update { 
                    it.copy(
                        isLoading = false,
                        event = event,
                        isPastEvent = event.isPastEvent,
                        error = null
                    )
                }
            } catch (e: Exception) {
                _uiState.update { 
                    it.copy(
                        isLoading = false,
                        error = e.message ?: "Failed to load event"
                    )
                }
            }
        }
    }
    
    /**
     * Register for the current event.
     */
    fun registerForEvent() {
        viewModelScope.launch {
            _uiState.update { it.copy(isRegistering = true, registrationMessage = null) }
            
            try {
                // Simulate network delay
                delay(1000)
                
                // Update registration count
                val currentEvent = _uiState.value.event
                if (currentEvent != null) {
                    val updatedEvent = currentEvent.copy(
                        registeredCount = currentEvent.registeredCount + 1
                    )
                    _uiState.update { 
                        it.copy(
                            isRegistering = false,
                            isRegistered = true,
                            event = updatedEvent,
                            registrationMessage = "Successfully registered!",
                            showConfirmation = true
                        )
                    }
                }
            } catch (e: Exception) {
                _uiState.update { 
                    it.copy(
                        isRegistering = false,
                        registrationMessage = "Failed to register: ${e.message}"
                    )
                }
            }
        }
    }
    
    /**
     * Cancel registration for the current event.
     */
    fun cancelRegistration() {
        viewModelScope.launch {
            _uiState.update { it.copy(isCancelling = true, registrationMessage = null) }
            
            try {
                // Simulate network delay
                delay(1000)
                
                // Update registration count
                val currentEvent = _uiState.value.event
                if (currentEvent != null) {
                    val updatedEvent = currentEvent.copy(
                        registeredCount = (currentEvent.registeredCount - 1).coerceAtLeast(0)
                    )
                    _uiState.update { 
                        it.copy(
                            isCancelling = false,
                            isRegistered = false,
                            event = updatedEvent,
                            registrationMessage = "Registration cancelled"
                        )
                    }
                }
            } catch (e: Exception) {
                _uiState.update { 
                    it.copy(
                        isCancelling = false,
                        registrationMessage = "Failed to cancel: ${e.message}"
                    )
                }
            }
        }
    }
    
    /**
     * Dismiss the confirmation dialog.
     */
    fun dismissConfirmation() {
        _uiState.update { it.copy(showConfirmation = false) }
    }
}
