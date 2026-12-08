abstract class LocalDatabase {
  Future<void> save(String storeName, String key, Map<String, Object?> data);
  Future<void> saveAll(
    String storeName,
    Map<String, Map<String, Object?>> items,
  );
  Future<Map<String, Object?>?> get(String storeName, String key);
  Future<List<Map<String, Object?>>> getAll(
    String storeName, {
    String? sortField,
    bool descending = false,
  });

  /// Returns records whose [searchField] contains [query] (matched verbatim,
  /// so callers must normalize casing on both sides), capped at [limit] and
  /// optionally sorted by [sortField]. An empty [query] returns the first
  /// [limit] records. Note: matching scans the store and is not index-backed.
  Future<List<Map<String, Object?>>> search(
    String storeName, {
    required String searchField,
    required String query,
    int? limit,
    String? sortField,
  });

  /// Atomically replaces the entire store contents with [items] in a single
  /// transaction, so readers never observe a partially written store.
  Future<void> replaceAll(
    String storeName,
    Map<String, Map<String, Object?>> items,
  );

  Future<void> delete(String storeName, String key);
  Future<void> clear(String storeName);
  Future<int> count(String storeName);
  Future<bool> exists(String storeName, String key);
  Future<void> close();
}
