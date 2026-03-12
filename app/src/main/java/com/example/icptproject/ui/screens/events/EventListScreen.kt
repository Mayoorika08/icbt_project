package com.example.icptproject.ui.screens.events

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.automirrored.filled.Logout
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import com.example.icptproject.auth.AuthManager
import com.example.icptproject.data.model.Event
import com.example.icptproject.ui.components.ErrorMessage
import com.example.icptproject.ui.components.LoadingIndicator

private val CampusPrimary   = Color(0xFF1565C0)
private val CampusSecondary = Color(0xFF42A5F5)

private fun categoryColor(category: String): Color = when (category) {
    "Technology" -> Color(0xFF1565C0)
    "Cultural"   -> Color(0xFF6A1B9A)
    "Sports"     -> Color(0xFFE65100)
    "Career"     -> Color(0xFF00695C)
    "Arts"       -> Color(0xFFC62828)
    else         -> Color(0xFF455A64)
}

/**
 * Dashboard / Event List screen with Upcoming / Ended tabs.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EventListScreen(
    navController: NavController,
    onLogout: () -> Unit,
    viewModel: EventListViewModel = viewModel()
) {
    val uiState     by viewModel.uiState.collectAsState()
    val currentUser by AuthManager.currentUser.collectAsState()

    var showLogoutDialog  by remember { mutableStateOf(false) }
    // 0 = Upcoming (default), 1 = Ended
    var selectedTabIndex  by remember { mutableIntStateOf(0) }

    // Derive lists from loaded events
    val upcomingEvents = uiState.events.filter { !it.isPastEvent }
    val endedEvents    = uiState.events.filter {  it.isPastEvent }
    val displayedEvents = if (selectedTabIndex == 0) upcomingEvents else endedEvents

    BackHandler { showLogoutDialog = true }

    // ── Logout dialog ────────────────────────────────────────────────────────
    if (showLogoutDialog) {
        AlertDialog(
            onDismissRequest = { showLogoutDialog = false },
            title = { Text("Sign Out?") },
            text  = { Text("Do you want to sign out from Campus Events?") },
            confirmButton = {
                TextButton(onClick = {
                    showLogoutDialog = false
                    AuthManager.logout()
                    onLogout()
                }) { Text("Sign Out", color = Color(0xFFD32F2F)) }
            },
            dismissButton = {
                TextButton(onClick = { showLogoutDialog = false }) { Text("Stay") }
            }
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Campus Events", fontWeight = FontWeight.Bold) },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = CampusPrimary,
                    titleContentColor = Color.White,
                    actionIconContentColor = Color.White
                ),
                actions = {
                    IconButton(onClick = { showLogoutDialog = true }) {
                        Icon(Icons.AutoMirrored.Filled.Logout, contentDescription = "Sign Out")
                    }
                }
            )
        }
    ) { paddingValues ->
        when {
            uiState.isLoading -> LoadingIndicator(
                message = "Loading events…",
                modifier = Modifier.padding(paddingValues)
            )

            uiState.error != null -> ErrorMessage(
                message = uiState.error!!,
                onRetry = viewModel::loadEvents,
                modifier = Modifier.padding(paddingValues)
            )

            else -> Column(
                modifier = Modifier
                    .fillMaxSize()
                    .background(Color(0xFFF5F7FA))
                    .padding(paddingValues)
            ) {
                // ── Welcome banner ─────────────────────────────────────────
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(
                            Brush.horizontalGradient(listOf(CampusPrimary, CampusSecondary))
                        )
                        .padding(horizontal = 20.dp, vertical = 18.dp)
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Box(
                            modifier = Modifier
                                .size(46.dp)
                                .clip(CircleShape)
                                .background(Color.White.copy(alpha = 0.25f)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                Icons.Default.Person,
                                contentDescription = null,
                                tint = Color.White,
                                modifier = Modifier.size(26.dp)
                            )
                        }
                        Spacer(modifier = Modifier.width(12.dp))
                        Column {
                            Text(
                                text = "Hello, ${currentUser?.name ?: "Student"}! 👋",
                                color = Color.White,
                                fontWeight = FontWeight.Bold,
                                fontSize = 17.sp
                            )
                            Text(
                                text = "Discover events happening around campus",
                                color = Color.White.copy(alpha = 0.85f),
                                fontSize = 12.sp
                            )
                        }
                    }
                }

                // ── Tab row ────────────────────────────────────────────────
                TabRow(
                    selectedTabIndex = selectedTabIndex,
                    containerColor = Color.White,
                    contentColor = CampusPrimary,
                    divider = { HorizontalDivider(color = Color(0xFFE0E0E0)) }
                ) {
                    Tab(
                        selected = selectedTabIndex == 0,
                        onClick  = { selectedTabIndex = 0 },
                        text = {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.Center
                            ) {
                                Icon(
                                    Icons.Default.EventAvailable,
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(
                                    "Upcoming",
                                    fontWeight = if (selectedTabIndex == 0) FontWeight.Bold
                                                 else FontWeight.Normal
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                // count badge
                                Surface(
                                    shape = CircleShape,
                                    color = if (selectedTabIndex == 0) CampusPrimary
                                            else Color(0xFFBDBDBD)
                                ) {
                                    Text(
                                        text = "${upcomingEvents.size}",
                                        color = Color.White,
                                        fontSize = 11.sp,
                                        fontWeight = FontWeight.Bold,
                                        modifier = Modifier.padding(horizontal = 7.dp, vertical = 2.dp)
                                    )
                                }
                            }
                        }
                    )
                    Tab(
                        selected = selectedTabIndex == 1,
                        onClick  = { selectedTabIndex = 1 },
                        text = {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.Center
                            ) {
                                Icon(
                                    Icons.Default.EventBusy,
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(
                                    "Ended",
                                    fontWeight = if (selectedTabIndex == 1) FontWeight.Bold
                                                 else FontWeight.Normal
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Surface(
                                    shape = CircleShape,
                                    color = if (selectedTabIndex == 1) CampusPrimary
                                            else Color(0xFFBDBDBD)
                                ) {
                                    Text(
                                        text = "${endedEvents.size}",
                                        color = Color.White,
                                        fontSize = 11.sp,
                                        fontWeight = FontWeight.Bold,
                                        modifier = Modifier.padding(horizontal = 7.dp, vertical = 2.dp)
                                    )
                                }
                            }
                        }
                    )
                }

                // ── Events list ────────────────────────────────────────────
                if (displayedEvents.isEmpty()) {
                    Box(
                        modifier = Modifier.fillMaxSize(),
                        contentAlignment = Alignment.Center
                    ) {
                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                            Icon(
                                if (selectedTabIndex == 0) Icons.Default.EventAvailable
                                else Icons.Default.EventBusy,
                                contentDescription = null,
                                modifier = Modifier.size(64.dp),
                                tint = Color(0xFFBDBDBD)
                            )
                            Spacer(modifier = Modifier.height(12.dp))
                            Text(
                                text = if (selectedTabIndex == 0) "No upcoming events"
                                       else "No ended events",
                                style = MaterialTheme.typography.titleMedium,
                                color = Color(0xFF9E9E9E)
                            )
                        }
                    }
                } else {
                    LazyColumn(
                        modifier = Modifier.fillMaxSize(),
                        contentPadding = PaddingValues(top = 8.dp, bottom = 16.dp)
                    ) {
                        items(displayedEvents) { event ->
                            EventCard(
                                event = event,
                                isPast = event.isPastEvent,
                                onClick = { navController.navigate("event_detail/${event.id}") }
                            )
                        }
                    }
                }
            }
        }
    }
}

// ── Event Card ────────────────────────────────────────────────────────────────

@Composable
private fun EventCard(event: Event, isPast: Boolean, onClick: () -> Unit) {
    val catColor  = categoryColor(event.category)
    val fillRatio = (event.registeredCount.toFloat() / event.capacity.toFloat()).coerceIn(0f, 1f)

    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 6.dp)
            .clickable(onClick = onClick),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(
            containerColor = if (isPast) Color(0xFFF9F9F9) else Color.White
        ),
        elevation = CardDefaults.cardElevation(defaultElevation = if (isPast) 1.dp else 3.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            // Top row: category chip + status badge
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Surface(
                    shape = RoundedCornerShape(20.dp),
                    color = catColor.copy(alpha = if (isPast) 0.07f else 0.12f)
                ) {
                    Text(
                        text = event.category,
                        color = catColor.copy(alpha = if (isPast) 0.6f else 1f),
                        fontSize = 11.sp,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                    )
                }

                when {
                    isPast -> Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = Color(0xFFEEEEEE)
                    ) {
                        Text(
                            text = "ENDED",
                            color = Color(0xFF757575),
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                        )
                    }
                    event.isFull -> Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = Color(0xFFFFEBEE)
                    ) {
                        Text(
                            text = "FULL",
                            color = Color(0xFFD32F2F),
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(8.dp))

            // Title
            Text(
                text = event.title,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                color = if (isPast) Color(0xFF757575) else Color(0xFF1C1B1F),
                maxLines = 2,
                overflow = TextOverflow.Ellipsis
            )

            Spacer(modifier = Modifier.height(8.dp))

            // Date & time
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Default.CalendarToday,
                    contentDescription = null,
                    modifier = Modifier.size(14.dp),
                    tint = if (isPast) Color(0xFFBDBDBD) else catColor
                )
                Spacer(modifier = Modifier.width(6.dp))
                Text(
                    text = "${event.date}  •  ${event.time}",
                    style = MaterialTheme.typography.bodySmall,
                    color = if (isPast) Color(0xFFAAAAAA) else Color(0xFF555555)
                )
            }

            Spacer(modifier = Modifier.height(4.dp))

            // Location
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Default.LocationOn,
                    contentDescription = null,
                    modifier = Modifier.size(14.dp),
                    tint = if (isPast) Color(0xFFBDBDBD) else catColor
                )
                Spacer(modifier = Modifier.width(6.dp))
                Text(
                    text = event.location,
                    style = MaterialTheme.typography.bodySmall,
                    color = if (isPast) Color(0xFFAAAAAA) else Color(0xFF555555),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Spacer(modifier = Modifier.height(12.dp))

            // Capacity bar
            Column {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = "👥 ${event.registeredCount}/${event.capacity} registered",
                        style = MaterialTheme.typography.labelSmall,
                        color = if (isPast) Color(0xFFBDBDBD) else Color(0xFF666666)
                    )
                    if (!isPast) {
                        Text(
                            text = if (event.isFull) "No spots left"
                                   else "${event.availableSpots} spots left",
                            style = MaterialTheme.typography.labelSmall,
                            color = if (event.isFull) Color(0xFFD32F2F) else Color(0xFF2E7D32),
                            fontWeight = FontWeight.Medium
                        )
                    }
                }
                Spacer(modifier = Modifier.height(4.dp))
                LinearProgressIndicator(
                    progress = { fillRatio },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(6.dp)
                        .clip(RoundedCornerShape(3.dp)),
                    color = if (isPast) Color(0xFFBDBDBD)
                            else if (event.isFull) Color(0xFFD32F2F)
                            else catColor,
                    trackColor = if (isPast) Color(0xFFEEEEEE) else catColor.copy(alpha = 0.12f)
                )
            }

            Spacer(modifier = Modifier.height(12.dp))

            // Footer
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "by ${event.organizerName}",
                    style = MaterialTheme.typography.labelSmall,
                    color = if (isPast) Color(0xFFBDBDBD) else Color(0xFF888888),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f)
                )
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(
                        text = "View Details",
                        color = if (isPast) Color(0xFFBDBDBD) else CampusPrimary,
                        fontSize = 12.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                    Icon(
                        Icons.AutoMirrored.Filled.ArrowForward,
                        contentDescription = null,
                        tint = if (isPast) Color(0xFFBDBDBD) else CampusPrimary,
                        modifier = Modifier.size(14.dp)
                    )
                }
            }
        }
    }
}

