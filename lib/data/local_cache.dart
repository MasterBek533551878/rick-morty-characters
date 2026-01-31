import 'package:hive/hive.dart';
import '../models/character.dart';

class LocalCache {
  Box get _characters => Hive.box('characters'); // id -> Map json
  Box get _pages => Hive.box('pages'); // key -> List<int>
  Box get _meta => Hive.box('meta');

  String _prefix(String nameFilter) {
    final name = nameFilter.trim().toLowerCase();
    return name.isEmpty ? 'default' : 'name=$name';
  }

  String _pageKey(String nameFilter, int page) => '${_prefix(nameFilter)}:page:$page';
  String _totalKey(String nameFilter) => '${_prefix(nameFilter)}:total_pages';
  String _lastKey(String nameFilter) => '${_prefix(nameFilter)}:last_cache_at';

  Future<void> savePage({
    required int page,
    required int totalPages,
    required List<Character> characters,
    String nameFilter = '',
  }) async {
    for (final c in characters) {
      await _characters.put(c.id, c.toJson());
    }

    await _pages.put(_pageKey(nameFilter, page), characters.map((e) => e.id).toList(growable: false));
    await _meta.put(_totalKey(nameFilter), totalPages);
    await _meta.put(_lastKey(nameFilter), DateTime.now().toIso8601String());

    // backward compatibility (если кто-то уже кэшировал старой схемой int->ids)
    if (nameFilter.trim().isEmpty) {
      await _pages.put(page, characters.map((e) => e.id).toList(growable: false));
      await _meta.put('total_pages', totalPages);
      await _meta.put('last_cache_at', DateTime.now().toIso8601String());
    }
  }

  List<int>? getPageIds({
    required int page,
    String nameFilter = '',
  }) {
    final v = _pages.get(_pageKey(nameFilter, page));
    if (v is List) return v.whereType<int>().toList();

    // backward compatibility
    if (nameFilter.trim().isEmpty) {
      final old = _pages.get(page);
      if (old is List) return old.whereType<int>().toList();
    }
    return null;
  }

  int? getTotalPages({String nameFilter = ''}) {
    final v = _meta.get(_totalKey(nameFilter));
    if (v is int) return v;
    if (v is num) return v.toInt();

    // backward compatibility
    if (nameFilter.trim().isEmpty) {
      final old = _meta.get('total_pages');
      if (old is int) return old;
      if (old is num) return old.toInt();
    }
    return null;
  }

  String? getLastCacheAt({String nameFilter = ''}) {
    final v = _meta.get(_lastKey(nameFilter));
    if (v is String) return v;

    if (nameFilter.trim().isEmpty) {
      final old = _meta.get('last_cache_at');
      if (old is String) return old;
    }
    return null;
  }

  List<int> getCachedPages({String nameFilter = ''}) {
    final prefix = '${_prefix(nameFilter)}:page:';
    final out = <int>{};

    for (final k in _pages.keys) {
      if (k is String && k.startsWith(prefix)) {
        final tail = k.substring(prefix.length);
        final page = int.tryParse(tail);
        if (page != null) out.add(page);
      }
      // backward
      if (nameFilter.trim().isEmpty && k is int) out.add(k);
    }

    final sorted = out.toList()..sort();
    return sorted;
  }

  List<Character> getCharactersByIds(List<int> ids) {
    final out = <Character>[];
    for (final id in ids) {
      final raw = _characters.get(id);
      if (raw is Map) {
        out.add(Character.fromJson(raw.cast<String, dynamic>()));
      }
    }
    return out;
  }
}
