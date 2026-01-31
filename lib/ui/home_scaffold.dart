import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/cache_manager.dart';
import '../state/characters_notifier.dart';
import '../state/theme_notifier.dart';
import 'pages/characters_page.dart';
import 'pages/favorites_page.dart';

enum _MenuAction { clearCache }

class HomeScaffold extends StatefulWidget {
  const HomeScaffold({super.key});

  @override
  State<HomeScaffold> createState() => _HomeScaffoldState();
}

class _HomeScaffoldState extends State<HomeScaffold> {
  int index = 0;

  final pages = const [
    CharactersPage(),
    FavoritesPage(),
  ];

  Future<void> _onMenu(_MenuAction action) async {
    switch (action) {
      case _MenuAction.clearCache:
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Очистить кэш?'),
            content: const Text(
              'Будут удалены сохранённые страницы и данные персонажей.\n'
              'Избранное не пропадёт (оно хранит снапшоты).',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Очистить'),
              ),
            ],
          ),
        );

        if (ok != true) return;

        await CacheManager().clearCharactersCache();

        if (!mounted) return;

        // Перезагрузка списка персонажей
        await context.read<CharactersNotifier>().loadFirst();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Кэш очищен')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(index == 0 ? 'Персонажи' : 'Избранное'),
        actions: [
          IconButton(
            tooltip: 'Тема',
            onPressed: () => context.read<ThemeNotifier>().toggle(),
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          PopupMenuButton<_MenuAction>(
            onSelected: _onMenu,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _MenuAction.clearCache,
                child: Text('Очистить кэш'),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (v) => setState(() => index = v),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_outlined),
            label: 'Персонажи',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star_border),
            label: 'Избранное',
          ),
        ],
      ),
    );
  }
}
