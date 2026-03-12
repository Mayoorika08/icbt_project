import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/models/event.dart';
import 'package:campus_events/services/event_service.dart';

/// ============================================================
/// TEST PART 10: Search & Filter Logic Tests
/// ============================================================
/// Tests EventService.searchEvents() static method.

void main() {
  final testEvents = [
    Event(id: '1', title: 'AI Workshop', description: 'Learn AI basics',
        location: 'Lab 101', category: 'Workshop'),
    Event(id: '2', title: 'Basketball Tournament', description: 'Inter-college sports',
        location: 'Sports Complex', category: 'Sports'),
    Event(id: '3', title: 'Career Fair', description: 'Meet top companies',
        location: 'Exhibition Hall', category: 'Career'),
    Event(id: '4', title: 'Music Festival', description: 'Live music and dance',
        location: 'Campus Green', category: 'Cultural'),
    Event(id: '5', title: 'Advanced AI Seminar', description: 'Deep learning talks',
        location: 'Auditorium', category: 'Academic'),
    Event(id: '6', title: 'Yoga Day', description: 'Relaxation and wellness on campus',
        location: 'Campus Lawn', category: 'Social'),
  ];

  group('Search & Filter', () {
    // 8.1 Empty query returns all
    test('empty query with All returns all events', () {
      final results = EventService.searchEvents(testEvents, '', 'All');
      expect(results.length, 6);
    });

    // 8.2 Blank query returns all
    test('blank query with null category returns all', () {
      final results = EventService.searchEvents(testEvents, '   ', null);
      expect(results.length, 6);
    });

    // 8.3 Search by title
    test('search by title keyword', () {
      final results = EventService.searchEvents(testEvents, 'Workshop', 'All');
      expect(results.length, 1);
      expect(results.first.title, 'AI Workshop');
    });

    // 8.4 Case insensitive
    test('search is case insensitive', () {
      final results =
          EventService.searchEvents(testEvents, 'basketball', 'All');
      expect(results.length, 1);
      expect(results.first.title, 'Basketball Tournament');
    });

    // 8.5 Search matches description
    test('search matches description', () {
      final results =
          EventService.searchEvents(testEvents, 'deep learning', 'All');
      expect(results.length, 1);
      expect(results.first.title, 'Advanced AI Seminar');
    });

    // 8.6 Search matches location
    test('search matches location', () {
      final results = EventService.searchEvents(testEvents, 'Campus', 'All');
      expect(results.length, 2); // Campus Green + Campus Lawn
    });

    // 8.7 Filter by category only
    test('category filter returns matching', () {
      final results = EventService.searchEvents(testEvents, '', 'Sports');
      expect(results.length, 1);
      expect(results.first.category, 'Sports');
    });

    // 8.8 Filter by Workshop
    test('Workshop category filter', () {
      final results = EventService.searchEvents(testEvents, '', 'Workshop');
      expect(results.length, 1);
      expect(results.first.title, 'AI Workshop');
    });

    // 8.9 Combined query + category
    test('combined query and category narrows results', () {
      // "AI" in title matches Workshop + Academic, but Academic filter → only Seminar
      final results = EventService.searchEvents(testEvents, 'AI', 'Academic');
      expect(results.length, 1);
      expect(results.first.title, 'Advanced AI Seminar');
    });

    // 8.10 No matches
    test('no matches returns empty', () {
      final results =
          EventService.searchEvents(testEvents, 'zzzznotfound', 'All');
      expect(results, isEmpty);
    });

    // 8.11 Non-existent category
    test('non-existent category returns empty', () {
      final results =
          EventService.searchEvents(testEvents, '', 'NonExistent');
      expect(results, isEmpty);
    });

    // 8.12 Category filter case insensitive
    test('category filter is case insensitive', () {
      final results = EventService.searchEvents(testEvents, '', 'sports');
      expect(results.length, 1);
    });

    // 8.13 Empty event list
    test('search on empty list returns empty', () {
      final results = EventService.searchEvents([], 'test', 'All');
      expect(results, isEmpty);
    });
  });
}
