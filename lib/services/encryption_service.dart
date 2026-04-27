import 'dart:convert';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Always-on AES-256-GCM encryption service for LLM payloads.
///
/// Encrypts all outgoing prompts and decrypts all incoming responses so that
/// plaintext never leaks into local logs, crash reports, or on-device caches.
/// The 256-bit key is auto-generated on first use and persisted in
/// [FlutterSecureStorage] (Keychain on iOS, Keystore on Android).
class EncryptionService {
  static const String _keyStorageKey = 'e2e_encryption_key';
  static const int _keyLength = 32; // 256 bits

  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  // ---- Singleton ----
  static EncryptionService? _instance;

  /// Returns the shared instance. Call [initializeInstance] first.
  static EncryptionService get instance {
    if (_instance == null) {
      throw StateError(
        'EncryptionService.initializeInstance() must be called before accessing instance.',
      );
    }
    return _instance!;
  }

  /// Whether the singleton has been initialised.
  static bool get isInitialized => _instance != null && _instance!.isReady;

  /// Create and initialise the singleton. Safe to call multiple times.
  static Future<EncryptionService> initializeInstance() async {
    if (_instance != null && _instance!.isReady) return _instance!;
    final svc = EncryptionService._();
    await svc.initialize();
    _instance = svc;
    return svc;
  }

  EncryptionService._();

  encrypt.Key? _key;

  /// Initialise the service by loading (or generating) the encryption key.
  /// Must be called once before [encryptPayload] / [decryptPayload].
  Future<void> initialize() async {
    final storedKey = await _readKey();
    if (storedKey != null) {
      _key = encrypt.Key(base64Decode(storedKey));
    } else {
      _key = encrypt.Key.fromSecureRandom(_keyLength);
      await _writeKey(base64Encode(_key!.bytes));
    }
  }

  /// Whether the service has been initialised and is ready.
  bool get isReady => _key != null;

  /// Encrypts [plaintext] using AES-256-GCM.
  ///
  /// Returns a base64 string that concatenates the 12-byte IV and the
  /// ciphertext (including the GCM authentication tag).
  String encryptPayload(String plaintext) {
    _requireReady();
    final iv = encrypt.IV.fromSecureRandom(12); // 96-bit IV recommended for GCM
    final encrypter = encrypt.Encrypter(
      encrypt.AES(_key!, mode: encrypt.AESMode.gcm),
    );
    final encrypted = encrypter.encrypt(plaintext, iv: iv);

    // Prepend IV so decryption can recover it.
    final combined = Uint8List(_ivLength + encrypted.bytes.length);
    combined.setRange(0, _ivLength, iv.bytes);
    combined.setRange(_ivLength, combined.length, encrypted.bytes);

    return base64Encode(combined);
  }

  /// Decrypts a payload previously produced by [encryptPayload].
  String decryptPayload(String ciphertext) {
    _requireReady();
    final combined = base64Decode(ciphertext);
    if (combined.length < _ivLength) {
      throw const FormatException('Ciphertext too short to contain IV');
    }

    final iv = encrypt.IV(Uint8List.fromList(combined.sublist(0, _ivLength)));
    final encrypted = encrypt.Encrypted(
      Uint8List.fromList(combined.sublist(_ivLength)),
    );

    final encrypter = encrypt.Encrypter(
      encrypt.AES(_key!, mode: encrypt.AESMode.gcm),
    );
    return encrypter.decrypt(encrypted, iv: iv);
  }

  void _requireReady() {
    if (_key == null) {
      throw StateError(
        'EncryptionService must be initialized before use. Call initialize() first.',
      );
    }
  }

  static const int _ivLength = 12;

  // ---- Secure-storage helpers (mirrors pattern in LLMConfigService) ----

  static Future<String?> _readKey() async {
    if (kIsWeb) {
      // Web doesn't have a secure keychain; fall back to in-memory only.
      return null;
    }
    try {
      return await _secure.read(key: _keyStorageKey);
    } catch (e) {
      debugPrint('EncryptionService: failed to read key: $e');
      return null;
    }
  }

  static Future<void> _writeKey(String base64Key) async {
    if (kIsWeb) return; // nothing durable on web
    try {
      await _secure.write(key: _keyStorageKey, value: base64Key);
    } catch (e) {
      debugPrint('EncryptionService: failed to write key: $e');
    }
  }
}
