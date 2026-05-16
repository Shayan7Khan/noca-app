import 'package:hive_flutter/hive_flutter.dart';

class HiveServices {
  Future<void> initializeHive() async {
    await Hive.initFlutter();
  }

  Future<Box> openBox(String boxName) async {
    return await Hive.openBox(boxName);
  }

  Future<void> closeBox(Box box) async {
    await box.close();
  }

  Future<void> putData(Box box, String key, dynamic value) async {
    await box.put(key, value);
  }

  dynamic getData(Box box, String key) {
    return box.get(key);
  }

  Future<void> deleteData(Box box, String key) async {
    await box.delete(key);
  }

  Future<void> clearBox(Box box) async {
    await box.clear();
  }

  Future<bool> containsKey(Box box, String key) async {
    return box.containsKey(key);
  }
}
