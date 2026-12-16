import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

abstract final class SecureScreen {
  static const _channel = MethodChannel('wiremit/secure_screen');

  static Future<void> set(bool secure) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('setSecure', secure);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}

class PrivacyShield extends StatefulWidget {
  const PrivacyShield({
    super.key,
    required this.enabled,
    required this.child,
    required this.cover,
    this.onBackgrounded,
  });

  final bool enabled;
  final Widget child;
  final Widget cover;
  final VoidCallback? onBackgrounded;

  @override
  State<PrivacyShield> createState() => _PrivacyShieldState();
}

class _PrivacyShieldState extends State<PrivacyShield> {
  late final AppLifecycleListener _listener;
  bool _obscured = false;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) SecureScreen.set(true);
    _listener = AppLifecycleListener(onStateChange: _onLifecycle);
  }

  void _onLifecycle(AppLifecycleState state) {
    final away = state != AppLifecycleState.resumed;
    if (away && widget.enabled) widget.onBackgrounded?.call();
    if (away != _obscured && mounted) setState(() => _obscured = away);
  }

  @override
  void didUpdateWidget(PrivacyShield oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) SecureScreen.set(widget.enabled);
  }

  @override
  void dispose() {
    _listener.dispose();
    if (widget.enabled) SecureScreen.set(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_obscured && widget.enabled) Positioned.fill(child: widget.cover),
      ],
    );
  }
}
