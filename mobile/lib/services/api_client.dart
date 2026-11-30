import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/job.dart';
import '../models/template.dart';
import 'settings_service.dart';

/// عميل API — يتحدث إلى خادم استوديو الويب نفسه (نفس نقاط النهاية
/// في `server/index.js`)، ويسقط إلى الوضع التجريبي المحلي عند تعذّر
/// الوصول إلى الخادم، تمامًا كما يفعل `src/api.js` في الويب.
///
/// API client — talks to the same web-studio server endpoints:
///   GET  /api/templates   GET  /api/credits   GET  /api/queue
///   GET  /api/jobs/:id    POST /api/generate  POST /api/remake/:id
/// Falls back to a local Demo Mode simulation when the server is
/// unreachable, mirroring `src/api.js` on the web.
class ApiClient {
  final SettingsService _settings;
  final http.Client _http;

  ApiClient({SettingsService? settings, http.Client? httpClient})
      : _settings = settings ?? SettingsService(),
        _http = httpClient ?? http.Client();

  // ----- الوضع التجريبي المحلي (بدون خادم) -----
  final Map<String, StudioJob> _demoJobs = {};
  int _demoCredits = 10;
  final Map<String, Timer> _demoTimers = {};

  String _base(String serverUrl) => serverUrl.replaceAll(RegExp(r'/$'), '');

  Future<Map<String, String>> _headers() async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final apiKey = await _settings.getApiKey();
    if (apiKey != null && apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer $apiKey';
    }
    return headers;
  }

  dynamic _decode(http.Response res) {
    try {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  /// القوالب: من الخادم أولًا، والقوالب المضمّنة احتياطًا دون اتصال.
  Future<List<StudioTemplate>> fetchTemplates() async {
    final base = _base(await _settings.getServerUrl());
    try {
      final res = await _http
          .get(Uri.parse('$base/api/templates'), headers: await _headers())
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = _decode(res);
        final list = (data['templates'] as List?) ?? [];
        if (list.isNotEmpty) {
          return list
              .map((e) => StudioTemplate.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // دون اتصال: نسقط إلى القوالب المضمّنة.
    }
    return StudioTemplate.bundled;
  }

  /// الرصيد: من الخادم، أو الرصيد التجريبي المحلي دون اتصال.
  Future<({int balance, int freeDaily, bool demo})> fetchCredits() async {
    final base = _base(await _settings.getServerUrl());
    try {
      final res = await _http
          .get(Uri.parse('$base/api/credits'), headers: await _headers())
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final credits = (_decode(res)['credits'] as Map?) ?? {};
        return (
          balance: (credits['balance'] as num?)?.toInt() ?? 0,
          freeDaily: (credits['freeDaily'] as num?)?.toInt() ?? 10,
          demo: credits['demo'] as bool? ?? false,
        );
      }
    } catch (_) {
      // دون اتصال: رصيد تجريبي محلي.
    }
    return (balance: _demoCredits, freeDaily: 10, demo: true);
  }

  /// إنشاء مهمة جديدة. يرمي [ApiException] عند 400 (وصف قصير) أو 402
  /// (رصيد غير كافٍ)، ويسقط إلى الوضع التجريبي عند تعذّر الاتصال.
  Future<StudioJob> generateJob({
    required String prompt,
    String? templateId,
    required String kind,
    required String aspect,
    required int durationSeconds,
  }) async {
    final base = _base(await _settings.getServerUrl());
    try {
      final res = await _http
          .post(
            Uri.parse('$base/api/generate'),
            headers: await _headers(),
            body: jsonEncode({
              'prompt': prompt,
              'templateId': templateId,
              'kind': kind,
              'aspect': aspect,
              'durationSeconds': durationSeconds,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final data = _decode(res);
      if (res.statusCode == 201) {
        return StudioJob.fromJson(data['job'] as Map<String, dynamic>);
      }
      if (res.statusCode == 402) {
        throw ApiException(
          'رصيدك لا يكفي لهذا الإنشاء.',
          statusCode: 402,
        );
      }
      throw ApiException(
        (data['error'] as String?) ?? 'حدث خطأ أثناء الإنشاء.',
        statusCode: res.statusCode,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      // الخادم غير متاح: الوضع التجريبي المحلي.
      return _demoGenerate(
        prompt: prompt,
        templateId: templateId,
        kind: kind,
        aspect: aspect,
        durationSeconds: durationSeconds,
      );
    }
  }

  Future<StudioJob> fetchJob(String id) async {
    if (id.startsWith('demo-')) {
      return _demoJobs[id] ??
          (throw ApiException('المهمة غير موجودة.', statusCode: 404));
    }
    final base = _base(await _settings.getServerUrl());
    final res = await _http
        .get(Uri.parse('$base/api/jobs/$id'), headers: await _headers())
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      return StudioJob.fromJson(
        (_decode(res)['job'] as Map<String, dynamic>),
      );
    }
    throw ApiException('المهمة غير موجودة.', statusCode: res.statusCode);
  }

  Future<List<StudioJob>> fetchQueue() async {
    final base = _base(await _settings.getServerUrl());
    try {
      final res = await _http
          .get(Uri.parse('$base/api/queue'), headers: await _headers())
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final list = (_decode(res)['jobs'] as List?) ?? [];
        return list
            .map((e) => StudioJob.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // دون اتصال: مهام تجريبية محلية فقط.
    }
    final demo = _demoJobs.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return demo;
  }

  /// إعادة صياغة مهمة جاهزة — نفس `POST /api/remake/:id` في الويب.
  Future<StudioJob> remakeJob(String id, {String? newPrompt}) async {
    if (id.startsWith('demo-')) {
      final old = _demoJobs[id];
      if (old == null) {
        throw ApiException('المهمة غير موجودة.', statusCode: 404);
      }
      return _demoGenerate(
        prompt: newPrompt ?? old.prompt,
        templateId: old.templateId,
        kind: old.kind,
        aspect: old.aspect,
        durationSeconds: old.durationSeconds,
      );
    }
    final base = _base(await _settings.getServerUrl());
    final res = await _http
        .post(Uri.parse('$base/api/remake/$id'), headers: await _headers())
        .timeout(const Duration(seconds: 15));
    final data = _decode(res);
    if (res.statusCode == 201) {
      return StudioJob.fromJson(data['job'] as Map<String, dynamic>);
    }
    throw ApiException(
      (data['error'] as String?) ?? 'تعذّرت إعادة الصياغة.',
      statusCode: res.statusCode,
    );
  }

  // ----- محاكاة تجريبية محلية (تطابق src/api.js) -----

  StudioJob _demoGenerate({
    required String prompt,
    String? templateId,
    required String kind,
    required String aspect,
    required int durationSeconds,
  }) {
    final cost = kind == 'video' ? 5 : 1;
    if (_demoCredits < cost) {
      throw ApiException(
        'رصيدك التجريبي لا يكفي. أعد تشغيل التطبيق لإعادة تعيينه.',
        statusCode: 402,
      );
    }
    _demoCredits -= cost;
    final id = 'demo-${DateTime.now().millisecondsSinceEpoch}';
    final job = StudioJob(
      id: id,
      prompt: prompt,
      templateId: templateId,
      kind: kind,
      aspect: aspect,
      durationSeconds: durationSeconds,
      status: 'queued',
      progress: 0,
      demo: true,
      createdAt: DateTime.now().toIso8601String(),
      result: null,
      error: null,
    );
    _demoJobs[id] = job;
    // تقدّم حقيقي بالتدريج حتى «جاهز»، كما في الوضع التجريبي للويب.
    _demoTimers[id] = Timer.periodic(const Duration(milliseconds: 600), (t) {
      final current = _demoJobs[id];
      if (current == null) {
        t.cancel();
        return;
      }
      final next = (current.progress + 20).clamp(0, 100);
      final done = next >= 100;
      _demoJobs[id] = StudioJob(
        id: current.id,
        prompt: current.prompt,
        templateId: current.templateId,
        kind: current.kind,
        aspect: current.aspect,
        durationSeconds: current.durationSeconds,
        status: done ? 'ready' : 'processing',
        progress: next,
        demo: true,
        createdAt: current.createdAt,
        result: done
            ? const {
                'label': 'معاينة تجريبية — Demo preview',
                'note':
                    'هذه معاينة نصية فقط. اتصل بالخادم مع مفتاح مزوّد للحصول على صورة / فيديو حقيقي.',
              }
            : null,
        error: null,
      );
      if (done) t.cancel();
    });
    return job;
  }

  void dispose() {
    for (final t in _demoTimers.values) {
      t.cancel();
    }
    _demoTimers.clear();
  }
}

/// خطأ من الخادم أو من العميل، مع رمز الحالة عند توفره.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
