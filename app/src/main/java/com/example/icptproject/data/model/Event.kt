package com.example.icptproject.data.model

/**
 * Data class representing an event.
 */
data class Event(
    val id: String,
    val title: String,
    val description: String,
    val date: String,
    val time: String,
    val location: String,
    val category: String,
    val organizerName: String,
    val capacity: Int,
    val registeredCount: Int
) {
    val isFull: Boolean
        get() = registeredCount >= capacity

    val availableSpots: Int
        get() = (capacity - registeredCount).coerceAtLeast(0)

    /**
     * Returns true when the event date is strictly before today.
     * Parses the "MMMM d, yyyy" format (e.g. "March 15, 2026").
     * Falls back to false for any unparseable value.
     */
    val isPastEvent: Boolean
        get() = try {
            val sdf = java.text.SimpleDateFormat("MMMM d, yyyy", java.util.Locale.ENGLISH)
            sdf.isLenient = false
            val eventDate = sdf.parse(date) ?: return false
            eventDate.before(java.util.Date())
        } catch (_: Exception) {
            false
        }
}
