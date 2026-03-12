package com.example.icptproject.data.repository

import com.example.icptproject.data.model.Event

/**
 * Single source of truth for mock event data.
 * In a production app this would make network/database calls.
 */
object EventRepository {

    private val events = listOf(
        // ── Upcoming events ───────────────────────────────────────────────
        Event(
            id = "1",
            title = "Campus Tech Workshop",
            description = "Join us for an exciting hands-on workshop where you'll learn about the latest technologies in mobile app development. Perfect for beginners and intermediate developers alike. Refreshments will be provided.",
            date = "March 15, 2026",
            time = "2:00 PM – 5:00 PM",
            location = "Engineering Building, Room 301",
            category = "Technology",
            organizerName = "Computer Science Club",
            capacity = 50,
            registeredCount = 35
        ),
        Event(
            id = "2",
            title = "Cultural Night 2026",
            description = "An enchanting evening celebrating the rich and diverse cultures of our campus community. Enjoy performances, food stalls, and interactive exhibits from over 20 cultural groups.",
            date = "March 20, 2026",
            time = "6:00 PM – 9:00 PM",
            location = "Main Auditorium",
            category = "Cultural",
            organizerName = "Cultural Committee",
            capacity = 200,
            registeredCount = 150
        ),
        Event(
            id = "3",
            title = "Annual Sports Day",
            description = "The annual inter-department sports competition featuring athletics, football, basketball, and more. Participate solo or as a team. Prizes for the top three departments.",
            date = "March 22, 2026",
            time = "8:00 AM – 6:00 PM",
            location = "Campus Sports Ground",
            category = "Sports",
            organizerName = "Sports Committee",
            capacity = 300,
            registeredCount = 280
        ),
        Event(
            id = "4",
            title = "Career Fair 2026",
            description = "Meet top recruiters from over 50 leading companies across technology, finance, healthcare, and more. Bring your resume, dress professionally, and seize the opportunity of a lifetime.",
            date = "March 25, 2026",
            time = "10:00 AM – 4:00 PM",
            location = "Business School Lobby",
            category = "Career",
            organizerName = "Placement Cell",
            capacity = 500,
            registeredCount = 200
        ),
        Event(
            id = "5",
            title = "AI & Machine Learning Seminar",
            description = "Industry veterans discuss the real-world applications of Artificial Intelligence and Machine Learning. Q&A session included. Certificate of participation will be issued.",
            date = "March 28, 2026",
            time = "11:00 AM – 1:00 PM",
            location = "Seminar Hall, Block A",
            category = "Technology",
            organizerName = "AI Research Club",
            capacity = 100,
            registeredCount = 90
        ),
        Event(
            id = "6",
            title = "Photography Contest",
            description = "Show off your photography skills! This year's theme is 'Campus Life'. Submit up to three photos. Winners will be displayed in the campus gallery and awarded exciting prizes.",
            date = "April 2, 2026",
            time = "All Day",
            location = "Online Submission + Gallery",
            category = "Arts",
            organizerName = "Photography Club",
            capacity = 100,
            registeredCount = 45
        ),

        // ── Past / Ended events ───────────────────────────────────────────
        Event(
            id = "7",
            title = "Freshers' Welcome Bash",
            description = "A grand welcome party for all new students. Meet seniors, make friends, enjoy live music and food. The perfect start to your campus journey!",
            date = "February 20, 2026",
            time = "5:00 PM – 9:00 PM",
            location = "Open Air Theatre",
            category = "Cultural",
            organizerName = "Student Council",
            capacity = 400,
            registeredCount = 400
        ),
        Event(
            id = "8",
            title = "Winter Hackathon",
            description = "A 24-hour hackathon where teams built innovative solutions to real-world problems. Over 30 teams competed for prizes worth ₹1,00,000.",
            date = "March 1, 2026",
            time = "9:00 AM – 9:00 AM",
            location = "Innovation Lab, Block C",
            category = "Technology",
            organizerName = "Developer Students Club",
            capacity = 150,
            registeredCount = 148
        ),
        Event(
            id = "9",
            title = "Science Exhibition",
            description = "An inter-college exhibition showcasing student projects in physics, chemistry, biology, and environmental science. Judged by faculty and industry experts.",
            date = "March 8, 2026",
            time = "10:00 AM – 4:00 PM",
            location = "Science Block, Ground Floor",
            category = "Technology",
            organizerName = "Science Association",
            capacity = 200,
            registeredCount = 175
        )
    )

    fun getAll(): List<Event> = events

    fun getById(id: String): Event? = events.find { it.id == id }
}

