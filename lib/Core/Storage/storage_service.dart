import 'package:hive/hive.dart';

/// Typed wrapper around Hive boxes. Replaces the global `box` and `lanBox`
/// variables previously exposed by `shared/data_store.dart`.
///
/// All reads/writes to local storage should go through this service
/// so the underlying storage mechanism can be swapped or mocked.
class StorageService {
  final Box _appBox;
  final Box _lanBox;

  StorageService({
    required Box appBox,
    required Box lanBox,
  })  : _appBox = appBox,
        _lanBox = lanBox;

  // ---------------------------------------------------------------------------
  // App box (encrypted) — sensitive data: tokens, user info, settings
  // ---------------------------------------------------------------------------

  /// Read a string from the encrypted app box.
  String? getString(String key) => _appBox.get(key) as String?;

  /// Write a string to the encrypted app box.
  Future<void> putString(String key, String value) => _appBox.put(key, value);

  /// Read a bool from the encrypted app box.
  bool getBool(String key, {bool defaultValue = false}) =>
      _appBox.get(key, defaultValue: defaultValue) as bool;

  /// Write a bool to the encrypted app box.
  Future<void> putBool(String key, bool value) => _appBox.put(key, value);

  /// Read a dynamic value from the encrypted app box.
  dynamic get(String key) => _appBox.get(key);

  /// Write a dynamic value to the encrypted app box.
  Future<void> put(String key, dynamic value) => _appBox.put(key, value);

  /// Remove a single key from the encrypted app box.
  Future<void> remove(String key) => _appBox.delete(key);

  /// Clear all data in the encrypted app box.
  Future<int> clearAll() => _appBox.clear();

  // ---------------------------------------------------------------------------
  // Language box — non-sensitive language/locale preferences
  // ---------------------------------------------------------------------------

  /// Read a value from the language box.
  dynamic getLanguage(String key) => _lanBox.get(key);

  /// Write a value to the language box.
  Future<void> putLanguage(String key, dynamic value) =>
      _lanBox.put(key, value);
}
