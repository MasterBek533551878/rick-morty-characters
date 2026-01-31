import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/characters_repository.dart';
import '../data/local_cache.dart';
import '../data/rm_api.dart';
import '../state/characters_notifier.dart';
import '../state/favorites_notifier.dart';
import '../state/theme_notifier.dart';
import '../ui/home_scaffold.dart';

class AppBootstrap extends StatelessWidget {
  const AppBootstrap({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = CharactersRepository(api: RmApi(), cache: LocalCache());

    return MultiProvider(
      providers: [
        Provider<CharactersRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
        ChangeNotifierProvider(create: (_) => FavoritesNotifier()),
        ChangeNotifierProvider(create: (_) => CharactersNotifier(repo)..loadFirst()),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (context, theme, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Rick & Morty',
            themeMode: theme.mode,
            theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
            darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
            home: const HomeScaffold(),
          );
        },
      ),
    );
  }
}
