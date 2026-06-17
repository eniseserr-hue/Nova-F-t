import 'package:hive/hive.dart';

class LocalStore {
  static const appBoxName = 'nova_fit_app';

  LocalStore._(this.box);

  final Box<dynamic> box;

  static Future<LocalStore> open() async {
    final box = await Hive.openBox<dynamic>(appBoxName);
    return LocalStore._(box);
  }

  T? get<T>(String key) => box.get(key) as T?;

  Future<void> put(String key, Object? value) => box.put(key, value);

  Future<void> delete(String key) => box.delete(key);

  Future<void> clear() => box.clear();
}
