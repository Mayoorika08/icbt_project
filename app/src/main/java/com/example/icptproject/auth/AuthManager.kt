package com.example.icptproject.auth

import android.content.Context
import android.content.SharedPreferences
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * Authentication manager using in-memory storage backed by SharedPreferences
 * so registered accounts survive app restarts.
 *
 * Call [init] once from Activity before any other operations.
 */
object AuthManager {

    data class User(
        val id: String,
        val name: String,
        val email: String,
        val studentId: String
    )

    private val _currentUser = MutableStateFlow<User?>(null)
    val currentUser: StateFlow<User?> = _currentUser.asStateFlow()

    val isLoggedIn: Boolean
        get() = _currentUser.value != null

    // ── In-memory store ──────────────────────────────────────────────────────
    private val users = mutableListOf(
        User("1", "John Doe",   "john@example.com", "STU001"),
        User("2", "Jane Smith", "jane@example.com", "STU002"),
        User("3", "Demo User",  "demo@test.com",    "STU003")
    )

    private val passwords = mutableMapOf(
        "john@example.com" to "password123",
        "jane@example.com" to "password123",
        "demo@test.com"    to "password123"
    )

    // ── SharedPreferences ────────────────────────────────────────────────────
    private var prefs: SharedPreferences? = null

    /** Must be called once in Activity.onCreate before setContent. */
    fun init(context: Context) {
        prefs = context.applicationContext
            .getSharedPreferences("campus_events_auth", Context.MODE_PRIVATE)
        loadPersistedUsers()
        restoreSession()
    }

    private fun loadPersistedUsers() {
        val p = prefs ?: return
        val count = p.getInt("reg_user_count", 0)
        for (i in 0 until count) {
            val id        = p.getString("reg_${i}_id",        null) ?: continue
            val name      = p.getString("reg_${i}_name",      null) ?: continue
            val email     = p.getString("reg_${i}_email",     null) ?: continue
            val studentId = p.getString("reg_${i}_studentId", null) ?: continue
            val password  = p.getString("reg_${i}_password",  null) ?: continue

            if (users.none { it.email == email }) {
                users.add(User(id, name, email, studentId))
            }
            // Always restore password in memory
            passwords[email] = password
        }
    }

    private fun restoreSession() {
        val email = prefs?.getString("logged_in_email", null) ?: return
        _currentUser.value = users.find { it.email == email }
    }

    private fun persistNewUser(user: User, password: String) {
        val p = prefs ?: return
        val idx = p.getInt("reg_user_count", 0)
        p.edit()
            .putString("reg_${idx}_id",       user.id)
            .putString("reg_${idx}_name",     user.name)
            .putString("reg_${idx}_email",    user.email)
            .putString("reg_${idx}_studentId",user.studentId)
            .putString("reg_${idx}_password", password)
            .putInt("reg_user_count",          idx + 1)
            .apply()
    }

    private fun saveSession(email: String) {
        prefs?.edit()?.putString("logged_in_email", email)?.apply()
    }

    private fun clearSession() {
        prefs?.edit()?.remove("logged_in_email")?.apply()
    }

    // ── Public API ───────────────────────────────────────────────────────────

    /** Attempts to log in. Returns true on success, false on failure. */
    fun login(email: String, password: String): Boolean {
        if (password.length < 6) return false

        val normalizedEmail = email.trim().lowercase()
        val user = users.find { it.email.lowercase() == normalizedEmail } ?: return false

        val storedPassword = passwords[normalizedEmail]
        return if (storedPassword != null && storedPassword == password) {
            _currentUser.value = user
            saveSession(normalizedEmail)
            true
        } else {
            false
        }
    }

    /** Registers a new user. Returns [Result] with [User] on success. */
    fun register(
        name: String,
        email: String,
        password: String,
        studentId: String
    ): Result<User> {
        val normalizedEmail = email.trim().lowercase()

        if (users.any { it.email.lowercase() == normalizedEmail })
            return Result.failure(Exception("An account with this email already exists"))

        if (users.any { it.studentId.equals(studentId.trim(), ignoreCase = true) })
            return Result.failure(Exception("This student ID is already registered"))

        val newUser = User(
            id        = (users.size + 1).toString(),
            name      = name.trim(),
            email     = normalizedEmail,
            studentId = studentId.trim().uppercase()
        )

        users.add(newUser)
        passwords[normalizedEmail] = password
        persistNewUser(newUser, password)

        _currentUser.value = newUser
        saveSession(normalizedEmail)

        return Result.success(newUser)
    }

    /** Logs out the current user and clears the persisted session. */
    fun logout() {
        _currentUser.value = null
        clearSession()
    }
}
