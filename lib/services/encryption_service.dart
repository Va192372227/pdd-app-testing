import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  EncryptionService._();
  static final EncryptionService instance = EncryptionService._();

  final _storage = const FlutterSecureStorage();
  static const _keyStorageKey = 'encryption_key';
  String? _inMemoryKey;

  Future<enc.Encrypter> _getEncrypter() async {
    String? storedKey = _inMemoryKey;
    if (storedKey == null) {
      try {
        storedKey = await _storage.read(key: _keyStorageKey);
      } catch (_) {}
    }
    if (storedKey == null) {
      final random = Random.secure();
      final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
      storedKey = base64Url.encode(keyBytes);
      _inMemoryKey = storedKey;
      try {
        await _storage.write(key: _keyStorageKey, value: storedKey);
      } catch (_) {}
    }
    final key = enc.Key(base64Url.decode(storedKey));
    return enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
  }

  Future<String> encryptData(String plainText) async {
    final encrypter = await _getEncrypter();
    final iv = enc.IV.fromSecureRandom(16);
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  Future<String> decryptData(String cipherText) async {
    final encrypter = await _getEncrypter();
    final parts = cipherText.split(':');
    if (parts.length != 2) {
      final iv = enc.IV.fromLength(16);
      final encrypted = enc.Encrypted.fromBase64(cipherText);
      return encrypter.decrypt(encrypted, iv: iv);
    }
    final iv = enc.IV.fromBase64(parts[0]);
    final encrypted = enc.Encrypted.fromBase64(parts[1]);
    return encrypter.decrypt(encrypted, iv: iv);
  }

  String sha256Hash(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
