import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models.dart';
import '../../domain/repositories.dart';
import '../dto/dashboard_dto.dart';
import 'activity_generator.dart';

class MockBackend {
  WalletStatus? walletStatus;
  IdentityStatus? identityStatus;
}

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    required AssetBundle bundle,
    required bool Function() shouldFail,
    MockBackend? backend,
    DateTime Function()? clock,
    this.delay = const Duration(milliseconds: 1200),
  }) : _bundle = bundle,
       _shouldFail = shouldFail,
       _backend = backend ?? MockBackend(),
       _clock = clock ?? DateTime.now;

  static const assetPath = 'assets/mock/dashboard.json';

  final AssetBundle _bundle;
  final bool Function() _shouldFail;
  final MockBackend _backend;
  final DateTime Function() _clock;
  final Duration delay;

  List<Activity>? _activity;

  @override
  Future<DashboardData> load() async {
    await Future<void>.delayed(delay);
    if (_shouldFail()) {
      throw const DashboardLoadException('Simulated network failure');
    }
    final raw = await _bundle.loadString(assetPath);
    final dto = DashboardDto.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    final data = dto.toDomain(
      activity: _activity ??= generateActivity(),
      updatedAt: _clock(),
    );
    return data.copyWith(
      card: _backend.walletStatus == null
          ? null
          : data.card.copyWith(walletStatus: _backend.walletStatus),
      identityStatus: _backend.identityStatus,
    );
  }
}

class MockCardRepository implements CardRepository {
  MockCardRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  @override
  Future<CardSecrets> revealSecrets(String cardId) async {
    await Future<void>.delayed(delay);
    return const CardSecrets(number: '4000001234564417', cvv: '382');
  }
}

class MockWalletRepository implements WalletRepository {
  MockWalletRepository({
    required MockBackend backend,
    required bool Function() notEligible,
    this.delay = const Duration(milliseconds: 700),
    this.provisionDelay = const Duration(seconds: 2),
  }) : _backend = backend,
       _notEligible = notEligible;

  static const rejectedCode = '000000';

  final MockBackend _backend;
  final bool Function() _notEligible;
  final Duration delay;
  final Duration provisionDelay;

  @override
  Future<void> sendCode(String cardId) async {
    await Future<void>.delayed(delay);
    if (_notEligible()) throw const CardNotEligibleException();
  }

  @override
  Future<bool> verifyCode(String cardId, String code) async {
    await Future<void>.delayed(delay);
    return code != rejectedCode;
  }

  @override
  Future<WalletStatus> provision(String cardId, WalletProvider provider) async {
    await Future<void>.delayed(provisionDelay);
    final status = provider == WalletProvider.apple
        ? WalletStatus.inAppleWallet
        : WalletStatus.inGoogleWallet;
    _backend.walletStatus = status;
    return status;
  }
}

class MockIdentityRepository implements IdentityRepository {
  MockIdentityRepository({
    required MockBackend backend,
    this.delay = const Duration(milliseconds: 1500),
  }) : _backend = backend;

  final MockBackend _backend;
  final Duration delay;

  @override
  Future<void> submit(IdentitySubmission submission) async {
    await Future<void>.delayed(delay);
    _backend.identityStatus = IdentityStatus.inReview;
  }
}
