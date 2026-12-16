import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wm_ui/wm_ui.dart';

import 'sample_images.dart';

enum CameraPaneStatus {
  checking,
  explain,
  denied,
  permanentlyDenied,
  starting,
  ready,
  noCamera,
}

class CameraPane extends StatefulWidget {
  const CameraPane({
    super.key,
    required this.lens,
    required this.shape,
    required this.explanation,
    this.progress,
    this.onStatusChanged,
  });

  final CameraLensDirection lens;
  final CameraFrameShape shape;
  final String explanation;
  final double? progress;
  final ValueChanged<CameraPaneStatus>? onStatusChanged;

  @override
  State<CameraPane> createState() => CameraPaneState();
}

class CameraPaneState extends State<CameraPane> with WidgetsBindingObserver {
  CameraController? _controller;
  CameraPaneStatus _status = CameraPaneStatus.checking;
  bool _torch = false;
  bool _starting = false;

  CameraPaneStatus get status => _status;
  bool get canCapture =>
      _status == CameraPaneStatus.ready || _status == CameraPaneStatus.noCamera;
  bool get hasTorch =>
      _status == CameraPaneStatus.ready &&
      widget.lens == CameraLensDirection.back;
  bool get torchOn => _torch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      final controller = _controller;
      _controller = null;
      controller?.dispose();
      if (_status == CameraPaneStatus.ready) {
        _setStatus(CameraPaneStatus.starting);
      }
    } else if (state == AppLifecycleState.resumed) {
      _check();
    }
  }

  void _setStatus(CameraPaneStatus status) {
    if (!mounted) return;
    setState(() => _status = status);
    widget.onStatusChanged?.call(status);
  }

  Future<void> _check() async {
    if (_controller != null) return;
    final permission = await Permission.camera.status;
    if (permission.isGranted) {
      await _start();
    } else if (permission.isPermanentlyDenied) {
      _setStatus(CameraPaneStatus.permanentlyDenied);
    } else if (_status == CameraPaneStatus.checking) {
      _setStatus(CameraPaneStatus.explain);
    }
  }

  Future<void> _request() async {
    final result = await Permission.camera.request();
    if (result.isGranted) {
      await _start();
    } else if (result.isPermanentlyDenied) {
      _setStatus(CameraPaneStatus.permanentlyDenied);
    } else {
      _setStatus(CameraPaneStatus.denied);
    }
  }

  Future<void> _start() async {
    if (_starting || _controller != null) return;
    _starting = true;
    _setStatus(CameraPaneStatus.starting);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _setStatus(CameraPaneStatus.noCamera);
        return;
      }
      final camera = cameras.firstWhere(
        (cam) => cam.lensDirection == widget.lens,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      _torch = false;
      _setStatus(CameraPaneStatus.ready);
    } on CameraException {
      _setStatus(CameraPaneStatus.noCamera);
    } finally {
      _starting = false;
    }
  }

  Future<void> toggleTorch() async {
    final controller = _controller;
    if (controller == null) return;
    _torch = !_torch;
    await controller.setFlashMode(_torch ? FlashMode.torch : FlashMode.off);
    if (mounted) setState(() {});
  }

  Future<Uint8List?> capture() async {
    if (_status == CameraPaneStatus.noCamera) {
      return widget.lens == CameraLensDirection.front
          ? SampleImages.selfie()
          : SampleImages.document();
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return null;
    final file = await controller.takePicture();
    final bytes = await file.readAsBytes();
    try {
      await File(file.path).delete();
    } on FileSystemException {
      return bytes;
    }
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    switch (_status) {
      case CameraPaneStatus.ready:
        final controller = _controller!;
        final size = controller.value.previewSize;
        final preview = size == null
            ? CameraPreview(controller)
            : FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: size.height,
                  height: size.width,
                  child: CameraPreview(controller),
                ),
              );
        return CameraFrame(
          shape: widget.shape,
          progress: widget.progress,
          child: ClipRect(child: preview),
        );
      case CameraPaneStatus.noCamera:
        return CameraFrame(
          shape: widget.shape,
          progress: widget.progress,
          semanticLabel: 'No camera found. A sample image will be used.',
          child: _Placeholder(
            icon: widget.lens == CameraLensDirection.front
                ? Icons.face_outlined
                : Icons.badge_outlined,
            text: 'No camera on this device. A sample image will be used.',
          ),
        );
      case CameraPaneStatus.checking:
      case CameraPaneStatus.starting:
        return CameraFrame(
          shape: widget.shape,
          progress: widget.progress,
          child: const _Placeholder(
            icon: Icons.photo_camera_outlined,
            text: 'Starting camera…',
          ),
        );
      case CameraPaneStatus.explain:
        return _PermissionPanel(
          title: 'Allow camera access',
          message: widget.explanation,
          actionLabel: 'Allow camera',
          onAction: _request,
          colors: c,
        );
      case CameraPaneStatus.denied:
        return _PermissionPanel(
          title: 'Camera access is off',
          message: 'You can allow it now, or upload a photo instead.',
          actionLabel: 'Try again',
          onAction: _request,
          colors: c,
        );
      case CameraPaneStatus.permanentlyDenied:
        return _PermissionPanel(
          title: 'Camera access is blocked',
          message:
              'Turn on camera access for Wiremit in your phone settings, then come back.',
          actionLabel: 'Open settings',
          onAction: openAppSettings,
          colors: c,
        );
    }
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2A3550), Color(0xFF111827)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: Colors.white70),
              const SizedBox(height: WmSpacing.sm),
              Text(
                text,
                textAlign: TextAlign.center,
                style: WmType.caption.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionPanel extends StatelessWidget {
  const _PermissionPanel({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.colors,
  });

  final String title;
  final String message;
  final String actionLabel;
  final Future<Object?> Function() onAction;
  final WmColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border.withValues(alpha: 0.5)),
      ),
      padding: const EdgeInsets.all(WmSpacing.xl),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_camera_outlined, size: 40, color: c.primary),
              const SizedBox(height: WmSpacing.md),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: WmType.heading.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: WmSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: WmType.caption.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: WmSpacing.lg),
              WmButton.secondary(
                label: actionLabel,
                expand: false,
                onPressed: () => onAction(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
