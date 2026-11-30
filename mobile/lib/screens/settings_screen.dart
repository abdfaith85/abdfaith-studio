import 'package:flutter/material.dart';

import '../services/settings_service.dart';

/// شاشة الإعدادات: عنوان خادم الاستوديو + مفتاح المزوّد، محفوظان
/// في التخزين الآمن فقط — لا يُكتب أي مفتاح في الكود أبدًا.
/// Settings: studio server URL + provider API key, kept only in
/// secure storage. No key is ever hard-coded.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = SettingsService();
  final _urlController = TextEditingController();
  final _keyController = TextEditingController();
  bool _loading = true;
  bool _hasKey = false;
  bool _obscureKey = true;
  String? _savedMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final url = await _settings.getServerUrl();
    final hasKey = await _settings.hasApiKey;
    if (!mounted) return;
    setState(() {
      _urlController.text = url;
      _hasKey = hasKey;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(() => _savedMessage = 'أدخل عنوان الخادم أولًا.');
      return;
    }
    await _settings.setServerUrl(url);
    final key = _keyController.text.trim();
    if (key.isNotEmpty) {
      await _settings.setApiKey(key);
      _keyController.clear();
    }
    if (!mounted) return;
    setState(() {
      _savedMessage = 'تم الحفظ. أعد تحميل شاشة «الرئيسية» لتطبيق الإعدادات.';
    });
    await _load();
  }

  Future<void> _clearKey() async {
    await _settings.clearApiKey();
    if (!mounted) return;
    setState(() => _savedMessage = 'تم حذف المفتاح — سيعمل التطبيق في الوضع التجريبي.');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'الاتصال بخادم الاستوديو',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'شغّل خادم الويب أولًا (npm start)، ثم أدخل عنوانه هنا. '
                  'من هاتف حقيقي لا يعمل localhost — استخدم عنوان IP للحاسوب على نفس الشبكة، مثل http://192.168.1.5:3000.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _urlController,
                  textDirection: TextDirection.ltr,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'عنوان الخادم',
                    hintText: 'http://localhost:3000',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'مفتاح المزوّد (اختياري)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'بدون مفتاح يعمل التطبيق في الوضع التجريبي: تقدّم حقيقي ومعاينة نصية، دون أي تكلفة. '
                  'مع مفتاح، يتصل الخادم بالمزوّد للحصول على صورة / فيديو حقيقي. '
                  'المفتاح يُحفظ في التخزين الآمن للهاتف فقط، ولا يُرسل إلا إلى خادمك أنت.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _keyController,
                  textDirection: TextDirection.ltr,
                  obscureText: _obscureKey,
                  decoration: InputDecoration(
                    labelText: _hasKey
                        ? 'مفتاح محفوظ — أدخل مفتاحًا جديدًا لتغييره'
                        : 'مفتاح المزوّد',
                    hintText: 'اتركه فارغًا للوضع التجريبي',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureKey
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                      onPressed: () =>
                          setState(() => _obscureKey = !_obscureKey),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _save,
                  child: const Text('حفظ الإعدادات'),
                ),
                if (_hasKey) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _clearKey,
                    child: const Text('حذف المفتاح المحفوظ'),
                  ),
                ],
                if (_savedMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(_savedMessage!),
                ],
                const SizedBox(height: 24),
                const Text(
                  'عن التطبيق',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'استوديو عبد فيث v0.1.0 — تطبيق جوال أصلي (Flutter) لنفس استوديو الويب: '
                  '10 قوالب، طابور مهام، وضع تجريبي، ورصيد يومي. '
                  'لا يُبنى نموذج ذكاء اصطناعي هنا، ولا يُنسخ أي تطبيق آخر.',
                ),
              ],
            ),
    );
  }
}
