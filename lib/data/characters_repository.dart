import '../models/character.dart';
import 'local_cache.dart';
import 'rm_api.dart';

class PageData {
  final List<Character> items;
  final int totalPages;
  final bool hasNext;
  final bool fromCache;
  final bool notFound;
  final String? lastCacheAt;

  PageData({
    required this.items,
    required this.totalPages,
    required this.hasNext,
    required this.fromCache,
    required this.notFound,
    required this.lastCacheAt,
  });
}

class CharactersRepository {
  final RmApi api;
  final LocalCache cache;

  CharactersRepository({required this.api, required this.cache});

  Future<PageData> getPage({
    required int page,
    String nameFilter = '',
  }) async {
    try {
      final remote = await api.fetchCharactersPage(page: page, nameFilter: nameFilter);

      if (remote.notFound) {
        return PageData(
          items: const [],
          totalPages: 0,
          hasNext: false,
          fromCache: false,
          notFound: true,
          lastCacheAt: cache.getLastCacheAt(nameFilter: nameFilter),
        );
      }

      await cache.savePage(
        page: page,
        totalPages: remote.totalPages,
        characters: remote.results,
        nameFilter: nameFilter,
      );

      return PageData(
        items: remote.results,
        totalPages: remote.totalPages,
        hasNext: remote.hasNext,
        fromCache: false,
        notFound: false,
        lastCacheAt: cache.getLastCacheAt(nameFilter: nameFilter),
      );
    } catch (_) {
      // offline fallback
      final ids = cache.getPageIds(page: page, nameFilter: nameFilter);
      if (ids == null) rethrow;

      final items = cache.getCharactersByIds(ids);
      final total = cache.getTotalPages(nameFilter: nameFilter) ?? page;
      final hasNext = cache.getPageIds(page: page + 1, nameFilter: nameFilter) != null;

      return PageData(
        items: items,
        totalPages: total,
        hasNext: hasNext,
        fromCache: true,
        notFound: false,
        lastCacheAt: cache.getLastCacheAt(nameFilter: nameFilter),
      );
    }
  }

  List<Character> getCachedByIds(List<int> ids) => cache.getCharactersByIds(ids);

  List<int> getCachedPages({String nameFilter = ''}) => cache.getCachedPages(nameFilter: nameFilter);

  String? getLastCacheAt({String nameFilter = ''}) => cache.getLastCacheAt(nameFilter: nameFilter);

  int? getTotalPages({String nameFilter = ''}) => cache.getTotalPages(nameFilter: nameFilter);

  List<int>? getPageIds({required int page, String nameFilter = ''}) =>
      cache.getPageIds(page: page, nameFilter: nameFilter);
}
