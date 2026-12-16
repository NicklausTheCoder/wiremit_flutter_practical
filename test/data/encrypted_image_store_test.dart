import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/storage/key_value_store.dart';
import 'package:wiremit_app/data/security/encrypted_image_store.dart';

void main() {
  late Directory dir;
  late EncryptedImageStore store;
  final bytes = Uint8List.fromList(List.generate(256, (i) => i));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('wm_images');
    store = EncryptedImageStore(
      keys: InMemoryKeyValueStore(),
      baseDirectory: () async => dir,
    );
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('never writes the image in plain bytes', () async {
    final path = await store.save('document', bytes);
    final raw = await File(path).readAsBytes();

    expect(raw.length, bytes.length + 12 + 16);
    expect(raw.sublist(12, 12 + bytes.length), isNot(equals(bytes)));
  });

  test('decrypts back to the original bytes', () async {
    final path = await store.save('selfie', bytes);
    expect(await store.read(path), bytes);
  });

  test('deleteAll removes every saved image', () async {
    final a = await store.save('document', bytes);
    final b = await store.save('selfie', bytes);

    await store.deleteAll();

    expect(await File(a).exists(), isFalse);
    expect(await File(b).exists(), isFalse);
  });
}
