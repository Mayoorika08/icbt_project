package com.example.icptproject

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import com.example.icptproject.auth.AuthManager
import com.example.icptproject.ui.screens.eventdetail.EventDetailScreen
import com.example.icptproject.ui.screens.events.EventListScreen
import com.example.icptproject.ui.screens.feedback.FeedbackScreen
import com.example.icptproject.ui.screens.login.LoginScreen
import com.example.icptproject.ui.screens.register.RegisterScreen
import com.example.icptproject.ui.theme.ICPTProjectTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Initialize AuthManager (SharedPreferences) before any composable runs
        AuthManager.init(this)

        setContent {
            ICPTProjectTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = MaterialTheme.colorScheme.background
                ) {
                    val currentUser by AuthManager.currentUser.collectAsState()
                    val navController = rememberNavController()

                    NavHost(
                        navController = navController,
                        startDestination = if (currentUser != null) "event_list" else "login"
                    ) {
                        // Login screen - shown when not authenticated
                        composable("login") {
                            LoginScreen(
                                onLoginSuccess = {
                                    navController.navigate("event_list") {
                                        popUpTo("login") { inclusive = true }
                                    }
                                },
                                onNavigateToRegister = {
                                    navController.navigate("register")
                                }
                            )
                        }

                        // Register screen - create new account
                        composable("register") {
                            RegisterScreen(
                                onRegisterSuccess = {
                                    navController.navigate("event_list") {
                                        popUpTo("login") { inclusive = true }
                                    }
                                },
                                onNavigateToLogin = {
                                    navController.popBackStack()
                                }
                            )
                        }

                        // Event list / dashboard screen
                        composable("event_list") {
                            EventListScreen(
                                navController = navController,
                                onLogout = {
                                    navController.navigate("login") {
                                        popUpTo("event_list") { inclusive = true }
                                    }
                                }
                            )
                        }

                        // Event detail screen - requires authentication
                        composable("event_detail/{eventId}") { backStackEntry ->
                            val eventId = backStackEntry.arguments?.getString("eventId") ?: "1"
                            EventDetailScreen(
                                eventId = eventId,
                                navController = navController
                            )
                        }

                        // Feedback screen - requires authentication
                        composable("feedback/{eventId}") { backStackEntry ->
                            val eventId = backStackEntry.arguments?.getString("eventId") ?: "1"
                            FeedbackScreen(
                                eventId = eventId,
                                navController = navController
                            )
                        }
                    }
                }
            }
        }
    }
}
