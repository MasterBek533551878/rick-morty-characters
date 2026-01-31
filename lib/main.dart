import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Боксы под будущее ТЗ
  await Hive.openBox('characters'); // id -> Map json
  await Hive.openBox('pages');      // page -> List<int> ids
  await Hive.openBox('meta');       // theme_mode, total_pages, last_cache_at
  await Hive.openBox('favorites');  // id -> true

  runApp(const AppBootstrap());
}
