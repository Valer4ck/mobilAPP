import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/event.dart';
import '../domain/event_repository.dart';

abstract class EventState {}
class EventInitial extends EventState {}
class EventLoading extends EventState {}
class EventLoaded extends EventState {
  final List<Event> events;
  EventLoaded(this.events);
}
class EventError extends EventState {
  final String message;
  EventError(this.message);
}

class EventCubit extends Cubit<EventState> {
  final EventRepository repository;

  EventCubit(this.repository) : super(EventInitial());

  Future<void> loadEvents() async {
    emit(EventLoading());
    try {
      final events = await repository.getAllEvents();
      emit(EventLoaded(events));
    } catch (e) {
      emit(EventError('Ошибка при загрузке событий: $e'));
    }
  }

  Future<void> addEvent(Event event) async {
    try {
      await repository.addEvent(event);
      await loadEvents(); // Перезагружаем список после добавления
    } catch (e) {
      emit(EventError('Не удалось добавить событие'));
    }
  }

  Future<void> deleteEvent(int id) async {
    try {
      await repository.deleteEvent(id);
      await loadEvents(); // Обновляем список после удаления
    } catch (e) {
      emit(EventError('Не удалось удалить событие'));
    }
  }
}

