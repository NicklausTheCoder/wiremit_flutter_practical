import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/navigation/routes.dart';
import '../../core/validation/validators.dart';
import '../../domain/models.dart';
import 'camera_pane.dart';
import 'identity_flow_controller.dart';
import 'liveness_screen.dart';

class DocumentScreen extends ConsumerStatefulWidget {
  const DocumentScreen({super.key});

  @override
  ConsumerState<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends ConsumerState<DocumentScreen> {
  final _camera = GlobalKey<CameraPaneState>();
  bool _busy = false;
  String? _error;

  Future<void> _capture() async {
    final pane = _camera.currentState;
    if (pane == null || !pane.canCapture || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bytes = await pane.capture();
      if (bytes == null) return;
      HapticFeedback.lightImpact();
      await ref.read(identityFlowProvider.notifier).saveDocument(bytes);
    } on CameraException {
      _error = 'We couldn\'t take the photo. Try again or upload a file.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _upload() async {
    setState(() => _error = null);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: Validators.allowedUploadExtensions.toList(),
      withData: true,
    );
    final file = result?.files.single;
    if (file == null) return;
    final error = Validators.upload(fileName: file.name, sizeBytes: file.size);
    final bytes = file.bytes;
    if (error != null || bytes == null) {
      setState(() => _error = error ?? 'We couldn\'t read that file.');
      return;
    }
    setState(() => _busy = true);
    await ref
        .read(identityFlowProvider.notifier)
        .saveDocument(
          bytes,
          isPdf: Validators.isPdf(file.name),
          fileName: file.name,
        );
    if (mounted) setState(() => _busy = false);
  }

  Future<bool> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop verifying?'),
        content: const Text(
          'Any photos you\'ve taken will be deleted from this phone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (leave ?? false) {
      await ref.read(identityFlowProvider.notifier).abandon();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final flow = ref.watch(identityFlowProvider);
    final notifier = ref.read(identityFlowProvider.notifier);
    final document = flow.document;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmLeave()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Verify identity')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              WmSpacing.screen,
              0,
              WmSpacing.screen,
              WmSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepIndicator(
                  total: 3,
                  current: 1,
                  label: 'Identity document',
                ),
                const SizedBox(height: WmSpacing.lg),
                WmSegmentedControl<DocumentType>(
                  segments: [
                    for (final t in DocumentType.values) WmSegment(t, t.label),
                  ],
                  selected: flow.documentType,
                  onChanged: document == null ? notifier.setDocumentType : null,
                ),
                const SizedBox(height: WmSpacing.lg),
                Expanded(
                  child: document == null
                      ? CameraPane(
                          key: _camera,
                          lens: CameraLensDirection.back,
                          shape: CameraFrameShape.document,
                          explanation:
                              'We use your camera to photograph your '
                              '${flow.documentType.label.toLowerCase()}. '
                              'The photo is encrypted on this phone and '
                              'deleted once you submit.',
                          onStatusChanged: (_) => setState(() {}),
                        )
                      : _DocumentPreview(image: document),
                ),
                const SizedBox(height: WmSpacing.md),
                if (_error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: WmType.caption.copyWith(color: c.error),
                    ),
                  )
                else if (document == null) ...[
                  Text(
                    'Fit the ${flow.documentType.pageName.toLowerCase()} '
                    'inside the frame',
                    textAlign: TextAlign.center,
                    style: WmType.caption.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  const Wrap(
                    alignment: WrapAlignment.center,
                    spacing: WmSpacing.sm,
                    runSpacing: WmSpacing.sm,
                    children: [
                      StatusChip(label: 'No glare', tone: WmTone.neutral),
                      StatusChip(
                        label: 'All corners visible',
                        tone: WmTone.neutral,
                      ),
                      StatusChip(label: 'In focus', tone: WmTone.neutral),
                    ],
                  ),
                ],
                const SizedBox(height: WmSpacing.lg),
                if (document == null)
                  _CaptureBar(
                    busy: _busy,
                    canCapture: _camera.currentState?.canCapture ?? false,
                    hasTorch: _camera.currentState?.hasTorch ?? false,
                    torchOn: _camera.currentState?.torchOn ?? false,
                    onCapture: _capture,
                    onUpload: _upload,
                    onTorch: () async {
                      await _camera.currentState?.toggleTorch();
                      if (mounted) setState(() {});
                    },
                  )
                else ...[
                  WmButton(
                    label: 'Continue',
                    onPressed: () => Navigator.of(
                      context,
                    ).push(wmRoute(context, (_) => const LivenessScreen())),
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  WmButton.secondary(
                    label: 'Retake',
                    onPressed: notifier.retakeDocument,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CaptureBar extends StatelessWidget {
  const _CaptureBar({
    required this.busy,
    required this.canCapture,
    required this.hasTorch,
    required this.torchOn,
    required this.onCapture,
    required this.onUpload,
    required this.onTorch,
  });

  final bool busy;
  final bool canCapture;
  final bool hasTorch;
  final bool torchOn;
  final VoidCallback onCapture;
  final VoidCallback onUpload;
  final VoidCallback onTorch;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: WmButton.text(label: 'Upload a file', onPressed: onUpload),
          ),
        ),
        Semantics(
          button: true,
          enabled: canCapture && !busy,
          label: 'Take photo',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: canCapture && !busy ? onCapture : null,
            child: Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.textPrimary, width: 3),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: canCapture && !busy
                      ? c.primary
                      : c.border.withValues(alpha: 0.4),
                ),
                child: busy
                    ? Padding(
                        padding: const EdgeInsets.all(18),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.onPrimary,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: hasTorch
                ? IconButton(
                    tooltip: torchOn ? 'Turn torch off' : 'Turn torch on',
                    icon: Icon(
                      torchOn
                          ? Icons.flashlight_on_outlined
                          : Icons.flashlight_off_outlined,
                    ),
                    onPressed: onTorch,
                  )
                : const SizedBox(width: WmSpacing.touchTarget),
          ),
        ),
      ],
    );
  }
}

class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({required this.image});

  final CapturedImage image;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: image.isPdf
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 48,
                    color: c.primary,
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  Text(
                    image.fileName ?? 'Document.pdf',
                    style: WmType.body.copyWith(color: c.textPrimary),
                  ),
                ],
              ),
            )
          : Semantics(
              image: true,
              label: 'Photo of your document',
              child: Image.memory(image.preview, fit: BoxFit.contain),
            ),
    );
  }
}
