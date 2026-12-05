import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../profile/presentation/profile_page.dart';
import '../../home/application/home_cubit.dart';
// Импортируем EventCubit и сущность Event из нашего нового слоя
import '../../events/application/event_cubit.dart';
import '../../events/domain/event.dart';
import '../../../app/routes.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Логика нижней панели навигации осталась без изменений (HomeCubit)
    return BlocBuilder<HomeCubit, int>(
      builder: (context, selectedIndex) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'ПЛАНИРОВЩИК МЕРОПРИЯТИЙ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: Colors.lightGreen,
            foregroundColor: Colors.black,
          ),
          body: IndexedStack(
            index: selectedIndex,
            children: const [
              _HomeTab(), // Главная вкладка с базой данных
              ProfilePage(embedded: true),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            backgroundColor: Colors.lightGreen.shade50,
            indicatorColor: Colors.lightGreen.shade200,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              context.read<HomeCubit>().selectTab(index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Главная',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Профиль',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width > 600;
    final isDesktop = kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
    final verticalPadding = isDesktop ? 32.0 : 16.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: verticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Верхний баннер (остался без изменений)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black, width: 2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Center(
              child: Text(
                'Event Planner — приложение для планирования мероприятий',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(height: verticalPadding),

          // 2. Горизонтальный список картинок (остался без изменений)
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/event${index + 1}.png',
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 150,
                      height: 150,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image, size: 40),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: verticalPadding),

          // 3. НОВОЕ: Работа с базой данных через EventCubit
          BlocBuilder<EventCubit, EventState>(
            builder: (context, state) {
              // Обработка загрузки
              if (state is EventLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              // Обработка ошибки
              if (state is EventError) {
                return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
              }

              // Получаем список событий (если загружено)
              final events = state is EventLoaded ? state.events : <Event>[];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Кнопка для проверки Data Layer
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightGreen,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить тестовое событие в БД'),
                    onPressed: () {
                      // Вызываем метод Cubit, который сохранит данные через Repository в Drift
                      context.read<EventCubit>().addEvent(
                        Event(
                          title: 'Новое событие ${DateTime.now().second}',
                          description: 'Сохранено в локальной БД Drift',
                          date: DateTime.now(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Если событий нет, показываем заглушку
                  if (events.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'В базе данных пока нет событий.\nНажмите кнопку выше, чтобы добавить.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  // Если события есть, выводим их в ListView или GridView
                  else if (isWide)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.8,
                      ),
                      itemCount: events.length,
                      itemBuilder: (context, index) => _buildEventCard(context, events[index]),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: events.length,
                      separatorBuilder: (_, _) => SizedBox(height: isDesktop ? 16 : 8),
                      itemBuilder: (context, index) => _buildEventCard(context, events[index]),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // Виджет карточки для события из базы данных
  Widget _buildEventCard(BuildContext context, Event event) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black12),
      ),
      child: ListTile(
        leading: Icon(Icons.event, color: Colors.lightGreen.shade700),
        title: Text(
          event.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          event.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () {
            if (event.id != null) {
              // Теперь context определен, ошибка исчезнет
              context.read<EventCubit>().deleteEvent(event.id!);
            }
          },
        ),
        onTap: () {
          // И здесь context тоже работает
          Navigator.pushNamed(
            context,
            Routes.detail,
            arguments: {
              'title': event.title,
              'description': event.description,
              'imagePath': 'assets/images/event1.png',
            },
          );
        },
      ),
    );
  }
}