import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mind_spark_app/models/llm_config.dart';

/// Persistence for LLM configuration.
/// API keys are held in [FlutterSecureStorage] (Keychain/Keystore). Non-sensitive
/// fields (provider, baseUrl, model, enabled) are kept in SharedPreferences.
class LLMConfigService {
  static const String _nonSecretKey = 'llm_config_nosecret';
  static const String _nonSecretKeyPrefix = 'llm_config_nosecret_';
  static const String _enabledKey = 'llm_enabled';
  static const String _providerKey = 'llm_provider';

  static const String _secureKeyForCurrent = 'llm_api_key_current';
  static String _secureKeyForProvider(int idx) => 'llm_api_key_p$idx';

  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  static Future<LLMConfig?> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = prefs.getString(_nonSecretKey);
    if (payload == null) return null;
    try {
      final json = jsonDecode(payload) as Map<String, dynamic>;
      final apiKey = await _readSecret(_secureKeyForCurrent);
      return LLMConfig.fromJson({...json, 'apiKey': apiKey ?? ''});
    } catch (e) {
      debugPrint('Failed to load LLM config: $e');
      return null;
    }
  }

  static Future<void> saveConfig(LLMConfig config) async {
    final prefs = await SharedPreferences.getInstance();

    final nonSecret = config.toJson()..remove('apiKey');
    await prefs.setString(_nonSecretKey, jsonEncode(nonSecret));
    await prefs.setBool(_enabledKey, config.enabled);
    await prefs.setInt(_providerKey, config.provider.index);
    await prefs.setString(
      '$_nonSecretKeyPrefix${config.provider.index}',
      jsonEncode(nonSecret),
    );

    await _writeSecret(_secureKeyForCurrent, config.apiKey);
    await _writeSecret(_secureKeyForProvider(config.provider.index), config.apiKey);
  }

  static Future<LLMConfig?> loadConfigForProvider(LLMProvider provider) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = prefs.getString('$_nonSecretKeyPrefix${provider.index}');
    if (payload == null) return null;
    try {
      final json = jsonDecode(payload) as Map<String, dynamic>;
      final apiKey = await _readSecret(_secureKeyForProvider(provider.index));
      return LLMConfig.fromJson({...json, 'apiKey': apiKey ?? ''});
    } catch (e) {
      debugPrint('Failed to load per-provider LLM config: $e');
      return null;
    }
  }

  static Future<void> deleteConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nonSecretKey);
    await prefs.remove(_enabledKey);
    await prefs.remove(_providerKey);
    try {
      await _secure.delete(key: _secureKeyForCurrent);
    } catch (_) {}
  }

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true;
  }

  static Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    final config = await loadConfig();
    if (config != null) await saveConfig(config.copyWith(enabled: enabled));
  }

  static Future<LLMProvider?> getCurrentProvider() async {
    final prefs = await SharedPreferences.getInstance();
    final idx = prefs.getInt(_providerKey);
    if (idx == null) return null;
    if (idx >= 0 && idx < LLMProvider.values.length) {
      return LLMProvider.values[idx];
    }
    return null;
  }

  static Future<LLMConfig> getDefaultConfig() async {
    final enabled = await isEnabled();
    return LLMConfig(
      provider: LLMProvider.openRouter,
      apiKey: '',
      baseUrl: LLMProvider.openRouter.baseUrl,
      model: LLMProvider.openRouter.defaultModel,
      enabled: enabled,
    );
  }

  static Future<LLMConfig> getCurrentConfig() async =>
      (await loadConfig()) ?? await getDefaultConfig();

  static Future<String?> _readSecret(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    }
    try {
      return await _secure.read(key: key);
    } catch (e) {
      debugPrint('Secure storage read failed ($key): $e');
      return null;
    }
  }

  static Future<void> _writeSecret(String key, String value) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      if (value.isEmpty) {
        await prefs.remove(key);
      } else {
        await prefs.setString(key, value);
      }
      return;
    }
    try {
      if (value.isEmpty) {
        await _secure.delete(key: key);
      } else {
        await _secure.write(key: key, value: value);
      }
    } catch (e) {
      debugPrint('Secure storage write failed ($key): $e');
    }
  }
}
