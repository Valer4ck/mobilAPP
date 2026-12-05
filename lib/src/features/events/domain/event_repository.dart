import 'event.dart';

abstract class EventRepository {
  Future<List<Event>> getAllEvents();
  Future<void> addEvent(Event event);
  Future<void> deleteEvent(int id);
}