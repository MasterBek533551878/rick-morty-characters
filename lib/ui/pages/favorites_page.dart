import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/characters_repository.dart';
import '../../models/character.dart';
import '../../state/favorites_notifier.dart';
import '../widgets/character_card.dart';
import 'character_details_page.dart';

enum FavSort { name, status }

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  FavSort sort = FavSort.name;

  List<Character> _sorted(List<Character> items) {
    final copy = [...items];
    switch (sort) {
      case FavSort.name:
        copy.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case FavSort.status:
        copy.sort((a, b) => a.status.toLowerCase().compareTo(b.status.toLowerCase()));
        break;
    }
    return copy;
  }

  void _openDetails(Character c) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CharacterDetailsPage(character: c)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesNotifier>();
    final repo = context.read<CharactersRepository>();

    final ids = fav.ids;

    final items = <Character>[];
    for (final id in ids) {
      final snap = fav.getCharacter(id);
      if (snap != null) {
        items.add(snap);
      } else {
        final fromCache = repo.getCachedByIds([id]);
        if (fromCache.isNotEmpty) items.add(fromCache.first);
      }
    }

    final characters = _sorted(items);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              const Text('Сортировка:'),
              const SizedBox(width: 12),
              DropdownButton<FavSort>(
                value: sort,
                onChanged: (v) => setState(() => sort = v ?? sort),
                items: const [
                  DropdownMenuItem(value: FavSort.name, child: Text('по имени')),
                  DropdownMenuItem(value: FavSort.status, child: Text('по статусу')),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: characters.isEmpty
              ? const Center(child: Text('Пока пусто. Добавь персонажей в избранное ⭐'))
              : ListView.builder(
                  itemCount: characters.length,
                  itemBuilder: (context, i) {
                    final c = characters[i];
                    return Dismissible(
                      key: ValueKey('fav_${c.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete_outline),
                      ),
                      onDismissed: (_) => context.read<FavoritesNotifier>().remove(c.id),
                      child: CharacterCard(
                        character: c,
                        isFavorite: true,
                        onToggleFavorite: () => context.read<FavoritesNotifier>().toggle(c),
                        onTap: () => _openDetails(c),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
