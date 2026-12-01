import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the learner data (as one JSON string) on the device, encrypted.
///
/// AES-256-GCM. The key is generated on the device and kept in the platform keystore (Android
/// Keystore, iOS Keychain) through flutter_secure_storage, the same place the session tokens
/// live. The encrypted blob sits in ordinary app preferences, so a copy of the app's files or a
/// device backup holds nothing readable.
///
/// Defensive: a storage failure must never crash a child's session. Reads fall back to null.
/// If the key is unavailable, nothing is written (never a readable copy), and the next sign-in
/// restores what the server has. Data saved before encryption existed is read once and then
/// rewritten encrypted on the next save.
class LocalStore {
  static const _key = 'rwk.v1';
  static const _prefix = 'enc1:';
  static const _keyName = 'learner_data_key';

  final Future<List<int>> Function() _loadKey;
  final AesGcm _cipher = AesGcm.with256bits();

  LocalStore({Future<List<int>> Function()? keyProvider}) : _loadKey = keyProvider ?? _keystoreKey;

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<List<int>> _keystoreKey() async {
    final existing = await _secure.read(key: _keyName);
    if (existing != null) return base64Decode(existing);
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    await _secure.write(key: _keyName, value: base64Encode(bytes));
    return bytes;
  }

  Future<String?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      if (!raw.startsWith(_prefix)) return raw; // saved before encryption existed
      final plain = await _decrypt(raw);
      if (plain == null) await prefs.remove(_key); // key lost or data damaged: the server has the copy
      return plain;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      try {
        await prefs.setString(_key, await _encrypt(json));
      } catch (_) {
        await prefs.remove(_key);
      }
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }

  Future<String> _encrypt(String plain) async {
    final key = SecretKey(await _loadKey());
    final box = await _cipher.encrypt(utf8.encode(plain), secretKey: key);
    return _prefix + base64Encode(box.concatenation());
  }

  Future<String?> _decrypt(String stored) async {
    try {
      final key = SecretKey(await _loadKey());
      final bytes = base64Decode(stored.substring(_prefix.length));
      final box = SecretBox.fromConcatenation(
        bytes,
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      );
      return utf8.decode(await _cipher.decrypt(box, secretKey: key));
    } catch (_) {
      return null;
    }
  }
}
