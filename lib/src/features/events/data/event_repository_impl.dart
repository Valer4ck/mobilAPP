import 'package:drift/drift.dart';
import '../domain/event.dart';
import '../domain/event_repository.dart';
import 'app_database.dart' hide Event;

class EventRepositoryImpl implements EventRepository {
  final AppDatabase db;

  EventRepositoryImpl(this.db);

  @override
  Future<List<Event>> getAllEvents() async {
    final dbEvents = await db.getAllEvents();

    // Превращаем данные из БД (EventData) в нашу сущность (Event)
    return dbEvents.map((e) => Event(
      id: e.id,
      title: e.title,
      description: e.description,
      date: e.date,
    )).toList();
  }

  @override
  Future<void> addEvent(Event event) async {
    await db.insertEvent(EventsCompanion.insert(
      title: event.title,
      description: event.description,
      date: event.date,
    ));
  }

  @override
  Future<void> deleteEvent(int id) async {
    await db.deleteEvent(id);
  }
}