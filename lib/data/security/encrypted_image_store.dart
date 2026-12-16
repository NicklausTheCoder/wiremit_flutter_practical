import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/storage/key_value_store.dart';

class EncryptedImageStore {
  EncryptedImageStore({
    required KeyValueStore keys,
    Future<Directory> Function()? baseDirectory,
  }) : _keys = keys,
       _baseDirectory = baseDirectory ?? getApplicationSupportDirectory;

  static const _keyName = 'identity_image_key_v1';

  final KeyValueStore _keys;
  final Future<Directory> Function() _baseDirectory;
  final AesGcm _algorithm = AesGcm.with256bits();

  Future<SecretKey> _key() async {
    final saved = await _keys.read(_keyName);
    if (saved != null) return SecretKey(base64Decode(saved));
    final key = await _algorithm.newSecretKey();
    await _keys.write(_keyName, base64Encode(await key.extractBytes()));
    return key;
  }

  Future<Directory> _dir() async {
    final base = await _baseDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}identity');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<String> save(String name, Uint8List bytes) async {
    final box = await _algorithm.encrypt(bytes, secretKey: await _key());
    final file = File(
      '${(await _dir()).path}${Platform.pathSeparator}$name.enc',
    );
    await file.writeAsBytes(box.concatenation(), flush: true);
    return file.path;
  }

  Future<Uint8List> read(String path) async {
    final data = await File(path).readAsBytes();
    final box = SecretBox.fromConcatenation(
      data,
      nonceLength: _algorithm.nonceLength,
      macLength: _algorithm.macAlgorithm.macLength,
    );
    final clear = await _algorithm.decrypt(box, secretKey: await _key());
    return Uint8List.fromList(clear);
  }

  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  Future<void> deleteAll() async {
    final dir = await _dir();
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
