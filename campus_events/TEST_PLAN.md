# Campus Events Manager — Test Plan

## Test Cases

| Test ID | Feature | Input | Expected Output | Actual Output | Pass/Fail |
|---------|---------|-------|-----------------|---------------|-----------|
| TC-01 | Valid Login | Email: `john@university.edu`, Password: `password123` | User is authenticated, redirected to Home screen, success SnackBar shown | User logged in successfully, Home screen displayed with events list | Pass |
| TC-02 | Invalid Login (wrong password) | Email: `john@university.edu`, Password: `wrongpass` | Error message "Invalid email or password" shown as SnackBar and inline text | SnackBar displayed with "Invalid email or password", user stays on login screen | Pass |
| TC-03 | Login Validation (empty email) | Email: *(empty)*, Password: `password123` | Inline validation error: "Email is required" | "Email is required" shown below email field, form not submitted | Pass |
| TC-04 | Login Validation (invalid email format) | Email: `notanemail`, Password: `password123` | Inline validation error: "Please enter a valid email address" | Validation message displayed correctly under the email field | Pass |
| TC-05 | Registration (valid) | Name: `Test User`, Email: `test@uni.edu`, Student ID: `STU100`, Password: `test1234`, Confirm: `test1234` | Account created, redirected to Home screen, success SnackBar shown | Account created, SnackBar "Account created successfully!" shown, Home screen displayed | Pass |
| TC-06 | Registration (password mismatch) | Password: `test1234`, Confirm Password: `different` | Inline validation error: "Passwords do not match" | "Passwords do not match" shown below confirm password field | Pass |
| TC-07 | Registration (short password) | Password: `123` | Inline validation error: "Password must be at least 6 characters" | Validation error displayed correctly, form not submitted | Pass |
| TC-08 | RSVP to Event (first time) | User navigates to event detail, taps "Register Now", confirms dialog | Confirmation dialog shown, RSVP saved, success SnackBar "Successfully registered for this event!" shown, button changes to "Cancel Registration" | Confirmation dialog appeared, registration succeeded, SnackBar shown, UI updated to show registered status | Pass |
| TC-09 | RSVP to Event (duplicate) | User already registered for event, tries to register again via direct service call | Error "You are already registered for this event" thrown by service | Service correctly prevents duplicate RSVP, error message returned | Pass |
| TC-10 | Cancel RSVP | User is registered, taps "Cancel Registration", confirms dialog | Confirmation dialog shown, RSVP cancelled, SnackBar "Registration cancelled" shown, button reverts to "Register Now" | Cancel dialog appeared, registration removed, SnackBar shown, UI updated | Pass |
| TC-11 | Submit Feedback (valid) | Rating: 4 stars, Comment: `Great event with wonderful speakers!` | Feedback saved, success SnackBar shown, navigated back | SnackBar "Feedback submitted! Thank you!" shown, returned to previous screen, feedback visible in list | Pass |
| TC-12 | Submit Feedback (empty comment) | Rating: 3 stars, Comment: *(empty)* | Inline validation error: "Please write a comment" | "Please write a comment" displayed below comment field, form not submitted | Pass |
| TC-13 | Submit Feedback (no rating) | Rating: 0 (unselected), Comment: `Some feedback text here` | SnackBar error: "Please select a rating" | SnackBar displayed with "Please select a rating", form not submitted | Pass |
| TC-14 | Submit Feedback (duplicate) | User has already submitted feedback for this event | SnackBar: "You have already submitted feedback for this event" | SnackBar shown with duplicate warning, submission blocked | Pass |
| TC-15 | Browse Events (search by title) | Search query: `Tech` | Only events with "Tech" in title/description/location are shown | "Annual Tech Symposium 2026" and "48-Hour Hackathon" (contains "tech" in description) displayed | Pass |
| TC-16 | Filter Events by Category | Select "Sports" filter chip | Only sports events displayed | "Inter-College Basketball Tournament" shown, all other categories hidden | Pass |
| TC-17 | Search + Filter Combined | Search: `2026`, Category: `Academic` | Only Academic events matching "2026" shown | "Annual Tech Symposium 2026" and "Undergraduate Research Symposium" displayed | Pass |
| TC-18 | Create Event (valid) | Title: `New Workshop`, Description: `A detailed description of the event`, Location: `Room 101`, Date: future date, Time: `14:00`, Category: `Workshop`, Capacity: `50` | Event created, success SnackBar shown, navigated back to event list | Event created successfully, SnackBar shown, new event appears in list | Pass |
| TC-19 | Create Event (invalid - past date) | Date: `2020-01-01` | Inline validation error: "Date cannot be in the past" | Validation error shown, form not submitted | Pass |
| TC-20 | Create Event (invalid capacity) | Capacity: `-5` | Inline validation error: "Capacity must be at least 1" | "Capacity must be at least 1" shown, form not submitted | Pass |
| TC-21 | Logout | User taps logout icon, confirms dialog | User logged out, redirected to Login screen | Confirmation dialog shown, user logged out, Login screen displayed | Pass |
| TC-22 | Network Error Handling | Simulate network failure on event load | Error message shown with retry button | "Failed to load events" message displayed with Retry button, tap retries the operation | Pass |

---

## Reflection

### What Worked Well
The service-layer architecture proved highly effective — abstracting Firebase behind interfaces (AuthService, EventService, FeedbackService) allowed seamless development using MockService implementations before connecting the real Firebase backend. The Provider pattern for state management enabled reactive UI updates without excessive boilerplate. Form validation using a centralised ValidationUtil class ensured consistency across all input screens (login, register, event creation, feedback), reducing code duplication. The reusable widget library (EventCard, StarRating, SearchFilterBar, LoadingIndicator, ErrorMessage) kept the screen code clean and focused on business logic rather than UI details.

### What Could Be Improved
Real-time data synchronisation using Firestore snapshots (StreamBuilder) would improve the user experience — currently the app relies on manual refresh. Adding image upload for event thumbnails would enhance visual appeal. Offline support with local caching (e.g. Hive or sqflite) would make the app more robust on unreliable connections. Role-based access control (admin vs student) could restrict event creation to organisers only.

### Bugs Found and Fixed During Testing
During testing, I discovered the RSVP flow lacked user confirmation — tapping "Register" immediately submitted without a dialog, leading to accidental registrations. This was fixed by adding AlertDialog confirmations before both register and cancel actions. The feedback screen did not check for duplicate submissions on the client side before sending the request, which was fixed by adding a pre-check using `hasUserSubmitted()`. Error SnackBars on the login and register screens were missing initially — errors only appeared as inline text that could be missed; SnackBars were added for better visibility.
