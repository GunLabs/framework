/// Abstract interface for async persistent key-value storage.
///
/// Implemented by [SecureStorageService] (encrypted, async).
/// **Not** implemented by [SpService] — SpService reads are synchronous and
/// cannot conform to this interface without a wrapper.
///
/// Use this interface when callers should be decoupled from the concrete
/// secure-storage implementation and need to be tested with a fake.
///
/// Usage example:
/// ```dart
/// class TokenRepository {
///   TokenRepository(this._storage);
///   final StorageService _storage;
///
///   Future<void> saveToken(String token) =>
///       _storage.setString('access_token', token);
///
///   Future<String?> loadToken() => _storage.getString('access_token');
/// }
/// ```
abstract interface class StorageService {
  /// Writes [value] for [key]. Returns `true` on success.
  Future<bool> setString(String key, String value);

  /// Reads the value for [key], or `null` if not present.
  Future<String?> getString(String key);

  /// Removes the entry for [key].
  Future<void> remove(String key);

  /// Returns `true` if [key] has a stored value.
  Future<bool> exists(String key);
}
