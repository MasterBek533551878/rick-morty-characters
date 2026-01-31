import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/character.dart';

class FavoritesNotifier extends ChangeNotifier {
  final Box _box = Hive.box('favorites'); // id -> Map json (или legacy bool)

  bool isFavorite(int id) => _box.containsKey(id);

  List<int> get ids => _box.keys.whereType<int>().toList();

  Character? getCharacter(int id) {
    final v = _box.get(id);
    if (v is Map) {
      return Character.fromJson(v.cast<String, dynamic>());
    }
    return null; // legacy bool или нет данных
  }

  Future<void> toggle(Character character) async {
    final id = character.id;

    if (isFavorite(id)) {
      await _box.delete(id);
    } else {
      await _box.put(id, character.toJson()); // ✅ сохраняем снапшот
    }

    notifyListeners();
  }

  Future<void> remove(int id) async {
    await _box.delete(id);
    notifyListeners();
  }
}
