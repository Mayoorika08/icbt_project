import 'package:flutter/material.dart';
import '../models/event.dart';

/// Reusable event card widget matching the Campus Events design.
/// Shows category chip, spots left, title, date/time, location,
/// and a registration progress bar with count.
class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;

  const EventCard({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = event.capacity > 0
        ? event.registeredCount / event.capacity
        : 0.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Category chip + spots left
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _categoryColor(event.category).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _categoryColor(event.category).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      event.category,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: _categoryColor(event.category),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    event.isFull
                        ? 'FULL'
                        : '${event.availableSpots} spots left',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: event.isFull
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Row 2: Event title
              Text(
                event.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Row 3: Date + Time
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 15, color: Colors.grey.shade600),
                  const SizedBox(width: 5),
                  Text(event.date,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.grey.shade700)),
                  const SizedBox(width: 14),
                  Icon(Icons.access_time_outlined,
                      size: 15, color: Colors.grey.shade600),
                  const SizedBox(width: 5),
                  Text(event.time,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.grey.shade700)),
                ],
              ),
              const SizedBox(height: 4),

              // Row 4: Location
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 15, color: Colors.grey.shade600),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      event.location,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.grey.shade700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Row 5: Registration progress bar
              Row(
                children: [
                  Icon(Icons.people_outline,
                      size: 15, color: Colors.grey.shade600),
                  const SizedBox(width: 5),
                  Text(
                    '${event.registeredCount}/${event.capacity} registered',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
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
            ],
          ),
        ),
      ),
    );
  }

  /// Returns a distinct color for each event category.
  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'academic':
        return const Color(0xFF1565C0);
      case 'sports':
        return const Color(0xFF2E7D32);
      case 'cultural':
        return const Color(0xFF6A1B9A);
      case 'workshop':
        return const Color(0xFFE65100);
      case 'social':
        return const Color(0xFF00838F);
      case 'career':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFF455A64);
    }
  }
}
