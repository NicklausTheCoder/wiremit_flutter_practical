import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../domain/liveness.dart';
import '../../domain/models.dart';

extension ActivityStatusView on ActivityStatus {
  String get label => switch (this) {
    ActivityStatus.pending => 'Pending',
    ActivityStatus.paid => 'Paid',
    ActivityStatus.failed => 'Failed',
    ActivityStatus.cancelled => 'Cancelled',
  };

  WmTone get tone => switch (this) {
    ActivityStatus.pending => WmTone.warning,
    ActivityStatus.paid => WmTone.success,
    ActivityStatus.failed => WmTone.error,
    ActivityStatus.cancelled => WmTone.neutral,
  };
}

extension ActivityCategoryView on ActivityCategory {
  IconData get icon => switch (this) {
    ActivityCategory.transfer => Icons.north_east_outlined,
    ActivityCategory.airtime => Icons.phone_android_outlined,
    ActivityCategory.utilities => Icons.bolt_outlined,
    ActivityCategory.schoolFees => Icons.school_outlined,
    ActivityCategory.cardPayment => Icons.credit_card_outlined,
    ActivityCategory.topUp => Icons.south_west_outlined,
  };

  bool get isPerson => this == ActivityCategory.transfer;
}

extension WalletStatusView on WalletStatus {
  String get label => switch (this) {
    WalletStatus.notAdded => 'Not in wallet',
    WalletStatus.inAppleWallet => 'In Apple Wallet',
    WalletStatus.inGoogleWallet => 'In Google Wallet',
  };

  WmTone get tone =>
      this == WalletStatus.notAdded ? WmTone.neutral : WmTone.success;
}

extension WalletProviderView on WalletProvider {
  String get displayName => switch (this) {
    WalletProvider.apple => 'Apple Wallet',
    WalletProvider.google => 'Google Wallet',
  };

  WalletPlatform get platform => switch (this) {
    WalletProvider.apple => WalletPlatform.apple,
    WalletProvider.google => WalletPlatform.google,
  };

  static WalletProvider of(BuildContext context) =>
      Theme.of(context).platform == TargetPlatform.iOS
      ? WalletProvider.apple
      : WalletProvider.google;
}

extension IdentityStatusView on IdentityStatus {
  String get label => switch (this) {
    IdentityStatus.notStarted => 'Not started',
    IdentityStatus.inReview => 'In review',
    IdentityStatus.verified => 'Verified',
  };

  WmTone get tone => switch (this) {
    IdentityStatus.notStarted => WmTone.neutral,
    IdentityStatus.inReview => WmTone.warning,
    IdentityStatus.verified => WmTone.success,
  };
}

extension LivenessCheckView on LivenessCheck {
  String get prompt => switch (this) {
    LivenessCheck.lookStraight => 'Look straight at the camera',
    LivenessCheck.blink => 'Blink slowly',
    LivenessCheck.turnLeft => 'Turn your head slowly to the left',
    LivenessCheck.turnRight => 'Turn your head slowly to the right',
    LivenessCheck.smile => 'Smile',
  };

  String get short => switch (this) {
    LivenessCheck.lookStraight => 'Look straight',
    LivenessCheck.blink => 'Blink',
    LivenessCheck.turnLeft => 'Turn left',
    LivenessCheck.turnRight => 'Turn right',
    LivenessCheck.smile => 'Smile',
  };
}

String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}
