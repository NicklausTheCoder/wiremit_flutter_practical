import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage/key_value_store.dart';

/// Overridden in main() with the real store, and in tests with an in-memory one.
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => throw UnimplementedError('keyValueStoreProvider must be overridden'),
);
