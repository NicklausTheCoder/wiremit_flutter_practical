import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

enum DeviceAuthResult { success, cancelled, unavailable }

abstract interface class DeviceAuthenticator {
  Future<DeviceAuthResult> authenticate(String reason);
}

class LocalDeviceAuthenticator implements DeviceAuthenticator {
  LocalDeviceAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<DeviceAuthResult> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) {
        return DeviceAuthResult.unavailable;
      }
      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
      return ok ? DeviceAuthResult.success : DeviceAuthResult.cancelled;
    } on PlatformException {
      return DeviceAuthResult.unavailable;
    }
  }
}

final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>(
  (ref) => LocalDeviceAuthenticator(),
);
