import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dev/debug_settings.dart';
import '../core/providers.dart';
import '../domain/repositories.dart';
import 'mock/mock_backend.dart';
import 'security/encrypted_image_store.dart';

final mockBackendProvider = Provider<MockBackend>((ref) => MockBackend());

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => MockDashboardRepository(
    bundle: rootBundle,
    backend: ref.watch(mockBackendProvider),
    shouldFail: () => ref.read(debugSettingsProvider).failDashboard,
  ),
);

final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => MockCardRepository(),
);

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => MockWalletRepository(
    backend: ref.watch(mockBackendProvider),
    notEligible: () => ref.read(debugSettingsProvider).cardNotEligible,
  ),
);

final identityRepositoryProvider = Provider<IdentityRepository>(
  (ref) => MockIdentityRepository(backend: ref.watch(mockBackendProvider)),
);

final encryptedImageStoreProvider = Provider<EncryptedImageStore>(
  (ref) => EncryptedImageStore(keys: ref.watch(keyValueStoreProvider)),
);
