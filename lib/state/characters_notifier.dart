import 'package:flutter/foundation.dart';
import '../data/characters_repository.dart';
import '../models/character.dart';

class CharactersNotifier extends ChangeNotifier {
  final CharactersRepository repo;

  CharactersNotifier(this.repo);

  final List<Character> items = [];
  bool isLoading = false;
  String? error;

  bool fromCache = false;
  String? lastCacheAt;

  String nameFilter = '';

  int _nextPage = 1;
  bool hasNext = true;

  Future<void> setNameFilter(String value) async {
    final v = value.trim();
    if (v == nameFilter) return;
    nameFilter = v;
    await loadFirst();
  }

  Future<void> loadFirst() async {
    items.clear();
    error = null;
    fromCache = false;

    _nextPage = 1;
    hasNext = true;

    // ✅ сначала показываем то, что уже есть в кэше (для текущего фильтра)
    await _hydrateFromCache();

    notifyListeners();

    // потом пробуем подгрузить дальше (сеть или кэш)
    await loadNext();
  }

  Future<void> _hydrateFromCache() async {
    final pages = repo.getCachedPages(nameFilter: nameFilter);
    if (pages.isEmpty) {
      lastCacheAt = repo.getLastCacheAt(nameFilter: nameFilter);
      return;
    }

    final existing = <int>{};
    for (final p in pages) {
      final ids = repo.getPageIds(page: p, nameFilter: nameFilter);
      if (ids == null) continue;

      final list = repo.getCachedByIds(ids);
      for (final c in list) {
        if (existing.add(c.id)) items.add(c);
      }
    }

    final maxPage = pages.isEmpty ? 0 : pages.last;
    _nextPage = maxPage + 1;

    final total = repo.getTotalPages(nameFilter: nameFilter);
    if (total != null && maxPage >= total) {
      hasNext = false;
    }

    lastCacheAt = repo.getLastCacheAt(nameFilter: nameFilter);
  }

  Future<void> loadNext() async {
    if (isLoading || !hasNext) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final page = await repo.getPage(page: _nextPage, nameFilter: nameFilter);

      if (page.notFound) {
        // поиск ничего не нашёл
        items.clear();
        hasNext = false;
        fromCache = false;
        lastCacheAt = page.lastCacheAt;
        error = 'Ничего не найдено.';
        return;
      }

      final existing = items.map((e) => e.id).toSet();
      for (final c in page.items) {
        if (!existing.contains(c.id)) items.add(c);
      }

      _nextPage += 1;
      hasNext = page.hasNext;
      fromCache = page.fromCache;
      lastCacheAt = page.lastCacheAt;
    } catch (_) {
      // если нет ни сети ни кэша для этой страницы
      if (nameFilter.isNotEmpty) {
        error = 'Поиск недоступен оффлайн (нет кэша).';
      } else {
        error = 'Не удалось загрузить данные (возможен оффлайн и пустой кэш).';
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
