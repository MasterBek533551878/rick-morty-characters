import 'package:hive/hive.dart';

class CacheManager {
  Future<void> clearCharactersCache() async {
    // Полный кэш персонажей/страниц можно чистить смело:
    // избранное у нас хранит снапшоты и не пропадёт.
    await Hive.box('characters').clear();
    await Hive.box('pages').clear();

    // meta не трогаем полностью, потому что там theme_mode.
    final meta = Hive.box('meta');
    final keys = meta.keys.toList();
    for (final k in keys) {
      if (k == 'theme_mode') continue;
      await meta.delete(k);
    }
  }
}
