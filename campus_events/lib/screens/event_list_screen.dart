import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/routes.dart';
import '../providers/event_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';
import '../widgets/search_filter_bar.dart';

/// Main event list screen with search and category filtering.
/// Displays a scrollable list of event cards with a FAB for creating new events.
/// Uses Consumer to reactively rebuild when EventProvider state changes.
class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      // Floating action button for event creation
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.createEvent),
        icon: const Icon(Icons.add),
        label: const Text('New Event'),
      ),
      body: SafeArea(
        child: Consumer<EventProvider>(
          builder: (context, eventProvider, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: title + subtitle
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Campus Events',
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text("Discover what's happening on campus",
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: theme.colorScheme.outline)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Search and filter bar
                SearchFilterBar(
                  searchQuery: eventProvider.searchQuery,
                  selectedCategory: eventProvider.selectedCategory,
                  onSearchChanged: eventProvider.updateSearch,
                  onCategoryChanged: eventProvider.updateCategory,
                ),

                // Event count
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    '${eventProvider.filteredEvents.length} events found',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                ),

                // Event list
                Expanded(
                  child: _buildContent(eventProvider),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(EventProvider provider) {
    if (provider.isLoading) {
      return const LoadingIndicator(message: 'Loading events...');
    }

    if (provider.error != null) {
      return ErrorMessage(
        message: provider.error!,
        onRetry: provider.loadEvents,
      );
    }

    if (provider.filteredEvents.isEmpty) {
      return const EmptyState(
        message: 'No events found',
        icon: Icons.event_busy,
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadEvents,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: provider.filteredEvents.length,
        itemBuilder: (context, index) {
          final event = provider.filteredEvents[index];
          return EventCard(
            event: event,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.eventDetail,
                arguments: event.id,
              );
            },
          );
        },
      ),
    );
  }
}
