import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart'; // Файл сгенерируется автоматически!

// Описание таблицы в базе данных
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 50)();
  TextColumn get description => text()();
  DateTimeColumn get date => dateTime()();
}

// Сама база данных
@DriftDatabase(tables: [Events])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // CRUD операции для БД
  Future<List<Event>> getAllEvents() => select(events).get();

  Future<int> insertEvent(EventsCompanion event) => into(events).insert(event);

  Future<int> deleteEvent(int id) => (delete(events)..where((t) => t.id.equals(id))).go();
}

// Подключение к локальному файлу БД
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'event_planner.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}