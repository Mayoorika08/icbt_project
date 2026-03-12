import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../models/event.dart';
import '../utils/date_util.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';

/// Detailed view of a single event with RSVP and feedback options.
/// Layout matches the Campus Events design:
/// - Category chip → title → organizer → info card → progress bar → description
/// - Bottom sticky button: Register / Cancel / Give Feedback
class EventDetailScreen extends StatefulWidget {
  final String eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().loadEventById(widget.eventId);
    });
  }

  /// Shows a confirmation dialog then registers the user for the event.
  Future<void> _confirmAndRegister(
      EventProvider eventProvider, AuthProvider authProvider, Event event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Registration'),
        content: Text('Register for "${event.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Register')),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final userId = authProvider.currentUser?.uid ?? '';
    final userName = authProvider.currentUser?.name ?? '';
    final success =
        await eventProvider.registerForEvent(userId, userName, event.id);

    if (!mounted) return;

    if (success) {
      authProvider.updateUserEvents(event.id, add: true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully registered for this event!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(eventProvider.error ?? 'Registration failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Shows a confirmation dialog then cancels the user's registration.
  Future<void> _confirmAndCancel(
      EventProvider eventProvider, AuthProvider authProvider, Event event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Registration'),
        content: Text(
            'Are you sure you want to cancel your registration for "${event.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Cancel Registration')),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final userId = authProvider.currentUser?.uid ?? '';
    final success = await eventProvider.cancelRegistration(userId, event.id);

    if (!mounted) return;

    if (success) {
      authProvider.updateUserEvents(event.id, add: false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration cancelled'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(eventProvider.error ?? 'Failed to cancel registration'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer2<EventProvider, AuthProvider>(
      builder: (context, eventProvider, authProvider, _) {
        final event = eventProvider.selectedEvent;
        final userId = authProvider.currentUser?.uid ?? '';
        final isRegistered =
            event != null && eventProvider.isUserRegistered(userId, event.id);
        final isPast = event != null && DateUtil.isPastEvent(event.date);

        return Scaffold(
          backgroundColor: const Color(0xFFF7F7FA),
          appBar: AppBar(
            title: const Text('Event Details'),
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          // ── Bottom action button ──
          bottomNavigationBar: event == null
              ? null
              : _buildBottomBar(
                  theme, event, isRegistered, isPast, eventProvider, authProvider),

          // ── Scrollable body ──
          body: _buildBody(eventProvider, event, isRegistered, isPast, theme),
        );
      },
    );
  }

  /// Sticky bottom bar with Register / Cancel / Feedback buttons.
  Widget _buildBottomBar(ThemeData theme, Event event, bool isRegistered,
      bool isPast, EventProvider eventProvider, AuthProvider authProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Not registered: "Register for Event"
          if (!isRegistered && !isPast)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: event.isFull
                    ? null
                    : () => _confirmAndRegister(
                          eventProvider, authProvider, event),
                icon: const Icon(Icons.how_to_reg, size: 20),
                label: Text(
                  event.isFull ? 'Event Full' : 'Register for Event',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
              ),
            ),

          // Registered: Cancel + Feedback
          if (isRegistered) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () =>
                    _confirmAndCancel(eventProvider, authProvider, event),
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Cancel Registration'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                    context, AppRoutes.feedback,
                    arguments: event.id),
                icon: const Icon(Icons.rate_review, size: 20),
                label: const Text('Give Feedback',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],

          // Past event and not registered: just feedback
          if (!isRegistered && isPast)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                    context, AppRoutes.feedback,
                    arguments: event.id),
                icon: const Icon(Icons.rate_review, size: 20),
                label: const Text('Leave Feedback',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(EventProvider eventProvider, Event? event,
      bool isRegistered, bool isPast, ThemeData theme) {
    if (eventProvider.isLoading) {
      return const LoadingIndicator(message: 'Loading event...');
    }
    if (eventProvider.error != null) {
      return ErrorMessage(message: eventProvider.error!);
    }
    if (event == null) {
      return const ErrorMessage(message: 'Event not found');
    }

    final progress =
        event.capacity > 0 ? event.registeredCount / event.capacity : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.4)),
            ),
            child: Text(
              event.category,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Event title
          Text(
            event.title,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),

          // Organizer
          Text(
            'Organized by ${event.organizerName}',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),

          // ── Info Card with left accent border ──
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border(
                left: BorderSide(
                    color: theme.colorScheme.primary, width: 4),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              children: [
                _DetailRow(
                    Icons.calendar_today_outlined, 'Date', event.date),
                const SizedBox(height: 14),
                _DetailRow(
                    Icons.access_time_outlined, 'Time', event.time),
                const SizedBox(height: 14),
                _DetailRow(
                    Icons.location_on_outlined, 'Location', event.location),
                const SizedBox(height: 14),
                _DetailRow(Icons.people_outline, 'Capacity',
                    '${event.registeredCount}/${event.capacity} registered'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Spots remaining + progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              color: event.isFull
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            event.isFull
                ? 'Event is FULL'
                : '${event.availableSpots} spots remaining',
            style: TextStyle(
              color: event.isFull
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),

          // About section
          Text('About This Event',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(event.description,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey.shade700, height: 1.5)),

          // Registered / Past badges
          if (isRegistered || isPast) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              children: [
                if (isRegistered)
                  Chip(
                    avatar: const Icon(Icons.check_circle,
                        size: 18, color: Colors.green),
                    label: const Text('Registered'),
                    backgroundColor: Colors.green.shade50,
                    side: BorderSide(color: Colors.green.shade200),
                  ),
                if (isPast)
                  Chip(
                    label: const Text('Past Event'),
                    backgroundColor: Colors.orange.shade50,
                    side: BorderSide(color: Colors.orange.shade200),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Row displaying an icon, label, and value for the info card.
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  )),
              const SizedBox(height: 1),
              Text(value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
        ),
      ],
    );
  }
}
