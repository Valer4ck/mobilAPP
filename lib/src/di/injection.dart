import 'package:get_it/get_it.dart';
import '../features/events/data/app_database.dart';
import '../features/events/data/event_repository_impl.dart';
import '../features/events/domain/event_repository.dart';
import '../features/events/application/event_cubit.dart';
import '../core/theme/theme_cubit.dart';

final getIt = GetIt.instance;

void setupDI() {
  // База данных (Singleton - создается 1 раз)
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());
  // ThemeCubit (Singleton или Factory)
  getIt.registerLazySingleton<ThemeCubit>(() => ThemeCubit());

  // Репозиторий (LazySingleton)
  getIt.registerLazySingleton<EventRepository>(
        () => EventRepositoryImpl(getIt<AppDatabase>()),
  );

  // Cubit (Factory - новый экземпляр для каждого экрана)
  getIt.registerFactory<EventCubit>(
        () => EventCubit(getIt<EventRepository>()),
  );

}