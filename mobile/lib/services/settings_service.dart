import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// إعدادات التطبيق المحفوظة في التخزين الآمن.
/// مفتاح المزوّد وعنوان الخادم لا يُكتبان أبدًا في الكود — يدخلهما
/// المستخدم في شاشة الإعدادات ويُحفظان هنا فقط.
/// App settings in secure storage (Keychain on iOS, Keystore on Android).
/// No key is ever hard-coded: the user enters it in Settings.
class SettingsService {
  static const _storage = FlutterSecureStorage();

  static const _keyServerUrl = 'server_url';
  static const _keyApiKey = 'provider_api_key';

  /// عنوان خادم الاستوديو الافتراضي (الخادم المحلي عند التشغيل على الحاسوب).
  /// ملاحظة: من هاتف حقيقي لا يعمل `localhost` — استخدم عنوان IP للحاسوب
  /// على نفس الشبكة، مثل `http://192.168.1.5:3000`.
  static const String defaultServerUrl = 'http://localhost:3000';

  Future<String> getServerUrl() async {
    final value = await _storage.read(key: _keyServerUrl);
    if (value == null || value.trim().isEmpty) return defaultServerUrl;
    return value.trim().replaceAll(RegExp(r'/$'), '');
  }

  Future<void> setServerUrl(String url) async {
    await _storage.write(key: _keyServerUrl, value: url.trim());
  }

  /// مفتاح المزوّد — اختياري. بدونه يعمل التطبيق في الوضع التجريبي.
  /// يُرسل إلى خادم الاستوديو فقط، ولا يُخزَّن إلا في التخزين الآمن.
  Future<String?> getApiKey() async => _storage.read(key: _keyApiKey);

  Future<void> setApiKey(String key) async {
    await _storage.write(key: _keyApiKey, value: key.trim());
  }

  Future<void> clearApiKey() async => _storage.delete(key: _keyApiKey);

  Future<bool> get hasApiKey async {
    final key = await getApiKey();
    return key != null && key.isNotEmpty;
  }
}
