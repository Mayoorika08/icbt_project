import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../utils/validation_util.dart';

/// Screen for creating a new campus event.
/// Includes full form validation on all fields:
/// - Title, description, location (required text)
/// - Date (yyyy-MM-dd format, cannot be in past)
/// - Time (HH:mm format)
/// - Capacity (numeric, 1–10000 range)
/// - Category (dropdown selection)
class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  String _selectedCategory = 'Academic';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _capacityCtrl.dispose();
    super.dispose();
  }

  /// Opens a date picker and fills the date field in yyyy-MM-dd format.
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      _dateCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  /// Opens a time picker and fills the time field in HH:mm format.
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) {
      _timeCtrl.text =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    }
  }

  /// Validates the form and submits the new event.
  /// Shows a SnackBar on success or error, and navigates back on success.
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final auth = context.read<AuthProvider>();
      final eventProvider = context.read<EventProvider>();

      // Create event via provider (which delegates to service layer)
      final success = await eventProvider.createEvent(
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        date: _dateCtrl.text.trim(),
        time: _timeCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        category: _selectedCategory,
        capacity: int.parse(_capacityCtrl.text.trim()),
        organizerName: auth.currentUser?.name ?? 'Unknown',
      );

      if (mounted) {
        if (success) {
          // Show success feedback and return to event list
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Event created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          // Show error from the provider
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(eventProvider.error ?? 'Failed to create event'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Catch any unexpected errors and show feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString().replaceFirst("Exception: ", "")}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Filter out 'All' from categories — it's only for filtering, not creation
    final categories =
        Constants.eventCategories.where((c) => c != 'All').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Create Event')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New Campus Event',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Fill in the details below to create a new event.',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 24),

              // ── Event Title ──
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Event Title',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) => ValidationUtil.validateEventTitle(v ?? ''),
              ),
              const SizedBox(height: 16),

              // ── Description ──
              TextFormField(
                controller: _descriptionCtrl,
                maxLines: 4,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the event...',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description),
                  ),
                ),
                validator: (v) =>
                    ValidationUtil.validateEventDescription(v ?? ''),
              ),
              const SizedBox(height: 16),

              // ── Location ──
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (v) =>
                    ValidationUtil.validateEventLocation(v ?? ''),
              ),
              const SizedBox(height: 16),

              // ── Date (with picker) ──
              TextFormField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Date (yyyy-MM-dd)',
                  prefixIcon: Icon(Icons.calendar_today),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                validator: (v) => ValidationUtil.validateEventDate(v ?? ''),
              ),
              const SizedBox(height: 16),

              // ── Time (with picker) ──
              TextFormField(
                controller: _timeCtrl,
                readOnly: true,
                onTap: _pickTime,
                decoration: const InputDecoration(
                  labelText: 'Time (HH:mm)',
                  prefixIcon: Icon(Icons.access_time),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                validator: (v) => ValidationUtil.validateEventTime(v ?? ''),
              ),
              const SizedBox(height: 16),

              // ── Category Dropdown ──
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category),
                ),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // ── Capacity (numeric input with range validation) ──
              TextFormField(
                controller: _capacityCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                  prefixIcon: Icon(Icons.people),
                  hintText: 'e.g. 100',
                ),
                validator: (v) => ValidationUtil.validateCapacity(v ?? ''),
              ),
              const SizedBox(height: 24),

              // ── Submit Button ──
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _handleSubmit,
                icon: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(_isSubmitting ? 'Creating...' : 'Create Event'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
