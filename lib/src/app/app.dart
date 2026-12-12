import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project/src/app/routes.dart';

import 'package:project/src/features/auth/application/auth_bloc.dart';
import 'package:project/src/features/home/application/home_cubit.dart';

import '../di/injection.dart';
import '../features/events/application/event_cubit.dart';
import 'package:project/src/features/auth/presentation/login_page.dart';
import 'package:project/src/features/auth/presentation/register_page.dart';
import 'package:project/src/features/home/presentation/home_page.dart';
import 'package:project/src/features/profile/presentation/profile_page.dart';
import 'package:project/src/features/detail/presentation/detail_page.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_cubit.dart';
import '../features/loading/loading_page.dart';

class EventPlannerApp extends StatelessWidget {
  const EventPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => HomeCubit()),
        BlocProvider(create: (_) => getIt<EventCubit>()..loadEvents()),
        BlocProvider(create: (_) => getIt<ThemeCubit>()),
      ],
      // ОБОРАЧИВАЕМ MaterialApp в BlocBuilder, чтобы он слушал изменения темы
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Планировщик мероприятий',

            // Подключаем наши кастомные темы
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode, // Передаем текущее состояние из Cubit

            initialRoute: Routes.loading,
            routes: {
              Routes.loading: (_) => const LoadingPage(),
              Routes.login: (_) => const LoginPage(),
              Routes.register: (_) => const RegisterPage(),
              Routes.home: (_) => const HomePage(),
              Routes.profile: (_) => const ProfilePage(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == Routes.detail) {
                final args = settings.arguments as Map<String, dynamic>? ?? {};
                return MaterialPageRoute(
                  builder: (_) => DetailPage(
                    title: args['title'] as String? ?? 'Детали',
                    description: args['description'] as String? ?? '',
                    imagePath: args['imagePath'] as String?,
                  ),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}