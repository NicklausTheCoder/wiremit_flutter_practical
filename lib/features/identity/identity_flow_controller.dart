import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';
import '../dashboard/dashboard_controller.dart';

class CapturedImage {
  const CapturedImage({
    required this.path,
    required this.preview,
    this.isPdf = false,
    this.fileName,
  });

  final String path;
  final Uint8List preview;
  final bool isPdf;
  final String? fileName;
}

class IdentityFlowState {
  const IdentityFlowState({
    this.documentType = DocumentType.passport,
    this.document,
    this.selfie,
    this.submitting = false,
  });

  final DocumentType documentType;
  final CapturedImage? document;
  final CapturedImage? selfie;
  final bool submitting;

  bool get readyToSubmit => document != null && selfie != null;

  IdentityFlowState copyWith({
    DocumentType? documentType,
    CapturedImage? document,
    CapturedImage? selfie,
    bool clearDocument = false,
    bool clearSelfie = false,
    bool? submitting,
  }) => IdentityFlowState(
    documentType: documentType ?? this.documentType,
    document: clearDocument ? null : document ?? this.document,
    selfie: clearSelfie ? null : selfie ?? this.selfie,
    submitting: submitting ?? this.submitting,
  );
}

class IdentityFlowController extends Notifier<IdentityFlowState> {
  @override
  IdentityFlowState build() => const IdentityFlowState();

  void setDocumentType(DocumentType type) =>
      state = state.copyWith(documentType: type);

  Future<void> saveDocument(
    Uint8List bytes, {
    bool isPdf = false,
    String? fileName,
  }) async {
    await _discard(state.document);
    final path = await ref
        .read(encryptedImageStoreProvider)
        .save('document', bytes);
    state = state.copyWith(
      document: CapturedImage(
        path: path,
        preview: bytes,
        isPdf: isPdf,
        fileName: fileName,
      ),
    );
  }

  Future<void> saveSelfie(Uint8List bytes) async {
    await _discard(state.selfie);
    final path = await ref
        .read(encryptedImageStoreProvider)
        .save('selfie', bytes);
    state = state.copyWith(
      selfie: CapturedImage(path: path, preview: bytes),
    );
  }

  Future<void> retakeDocument() async {
    await _discard(state.document);
    state = state.copyWith(clearDocument: true);
  }

  Future<void> retakeSelfie() async {
    await _discard(state.selfie);
    state = state.copyWith(clearSelfie: true);
  }

  Future<void> submit() async {
    final document = state.document;
    final selfie = state.selfie;
    if (document == null || selfie == null) return;
    state = state.copyWith(submitting: true);
    try {
      await ref
          .read(identityRepositoryProvider)
          .submit(
            IdentitySubmission(
              documentType: state.documentType,
              documentRef: document.path,
              selfieRef: selfie.path,
            ),
          );
      ref
          .read(dashboardControllerProvider.notifier)
          .setIdentityStatus(IdentityStatus.inReview);
    } finally {
      await ref.read(encryptedImageStoreProvider).deleteAll();
      state = const IdentityFlowState();
    }
  }

  Future<void> abandon() async {
    await ref.read(encryptedImageStoreProvider).deleteAll();
    state = const IdentityFlowState();
  }

  Future<void> _discard(CapturedImage? image) async {
    if (image == null) return;
    await ref.read(encryptedImageStoreProvider).delete(image.path);
  }
}

final identityFlowProvider =
    NotifierProvider<IdentityFlowController, IdentityFlowState>(
      IdentityFlowController.new,
    );
