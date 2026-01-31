import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/character.dart';
import '../../state/characters_notifier.dart';
import '../../state/favorites_notifier.dart';
import '../widgets/character_card.dart';
import 'character_details_page.dart';

class CharactersPage extends StatefulWidget {
  const CharactersPage({super.key});

  @override
  State<CharactersPage> createState() => _CharactersPageState();
}

class _CharactersPageState extends State<CharactersPage> {
  late final ScrollController _c;
  late final TextEditingController _t;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _t = TextEditingController();
    _c = ScrollController()
      ..addListener(() {
        if (_c.position.pixels > _c.position.maxScrollExtent - 300) {
          context.read<CharactersNotifier>().loadNext();
        }
      });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _t.dispose();
    _c.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      context.read<CharactersNotifier>().setNameFilter(v);
    });
  }

  void _openDetails(Character c) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CharacterDetailsPage(character: c)),
    );
  }

  Widget _skeletonList() {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: 8,
      itemBuilder: (_, __) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        color: Colors.grey.withOpacity(0.18),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 12,
                        width: 160,
                        color: Colors.grey.withOpacity(0.18),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 10,
                        width: 220,
                        color: Colors.grey.withOpacity(0.18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _errorBlock(BuildContext context, CharactersNotifier chars) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            chars.error ?? 'Ошибка',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            chars.nameFilter.isEmpty
                ? 'Проверь интернет или обнови страницу.'
                : 'Попробуй другое имя (например: rick, morty, summer).',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.read<CharactersNotifier>().loadFirst(),
            child: const Text('Обновить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chars = context.watch<CharactersNotifier>();
    final fav = context.watch<FavoritesNotifier>();

    // держим input синхронно со state
    if (_t.text != chars.nameFilter) {
      _t.value = _t.value.copyWith(
        text: chars.nameFilter,
        selection: TextSelection.collapsed(offset: chars.nameFilter.length),
      );
    }

    final showSkeleton = chars.items.isEmpty && chars.isLoading && chars.error == null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            controller: _t,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Поиск по имени (например: rick)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: chars.nameFilter.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Очистить',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _t.clear();
                        context.read<CharactersNotifier>().setNameFilter('');
                      },
                    ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),

        if (chars.fromCache || (chars.lastCacheAt != null && chars.items.isNotEmpty))
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Text(
                chars.fromCache
                    ? 'Оффлайн/кэш: данные загружены из памяти'
                    : 'Кэш доступен (последнее сохранение: ${chars.lastCacheAt})',
              ),
            ),
          ),

        Expanded(
          child: showSkeleton
              ? _skeletonList()
              : RefreshIndicator(
                  onRefresh: () => context.read<CharactersNotifier>().loadFirst(),
                  child: ListView.builder(
                    controller: _c,
                    itemCount: chars.items.length + 1,
                    itemBuilder: (context, i) {
                      if (i == chars.items.length) {
                        if (chars.isLoading) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (chars.error != null) {
                          return _errorBlock(context, chars);
                        }

                        // небольшой хвост, чтобы приятнее скроллилось
                        return const SizedBox(height: 80);
                      }

                      final c = chars.items[i];
                      return CharacterCard(
                        character: c,
                        isFavorite: fav.isFavorite(c.id),
                        onToggleFavorite: () => context.read<FavoritesNotifier>().toggle(c),
                        onTap: () => _openDetails(c),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
