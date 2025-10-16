import 'package:hive/hive.dart';
import '../models/translation.dart';

class StorageService {
  static const String boxName = 'translations';

  Future<void> init() async {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TranslationAdapter());
    }
    await Hive.openBox<Translation>(boxName);
  }

  Box<Translation> get _box => Hive.box<Translation>(boxName);

  Future<void> save(Translation t) async {
    final key = _buildKey(t.query, t.fromLang, t.toLang);
    await _box.put(key, t);
  }

  Translation? get(String query, String from, String to) {
    final key = _buildKey(query, from, to);
    return _box.get(key);
  }

  Iterable<Translation> all() => _box.values;//returns all the values in the database(box)

  String _buildKey(String query, String from, String to) =>
      '${from.trim().toLowerCase()}|${to.trim().toLowerCase()}|${query.trim().toLowerCase()}';
}

