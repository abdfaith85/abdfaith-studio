import 'dart:async';

import 'package:flutter/material.dart';

import '../models/job.dart';
import '../models/template.dart';
import '../services/api_client.dart';

/// شاشة الإنشاء: الوصف + اختيار القالب + نوع النتيجة (صورة/فيديو)
/// + النسبة + المدة، ثم «إنشاء» مع شريط تقدّم ومعاينة.
/// Create: prompt + template picker + generate + progress + preview.
/// Mirrors the web one-screen flow (prompt → template → preview).
class CreateScreen extends StatefulWidget {
  final ApiClient api;
  final StudioTemplate? template;

  const CreateScreen({super.key, required this.api, this.template});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final _promptController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<StudioTemplate> _templates = StudioTemplate.bundled;
  StudioTemplate? _selected;
  String _kind = 'image';
  String _aspect = '1:1';
  int _durationSeconds = 10;

  StudioJob? _job;
  Timer? _pollTimer;
  bool _generating = false;
  String? _error;

  static const List<String> _aspects = ['1:1', '9:16', '16:9', '3:4'];
  static const List<int> _durations = [10, 15, 30];

  @override
  void initState() {
    super.initState();
    _selected = widget.template;
    if (_selected != null) _applyTemplate(_selected!);
    _loadTemplates();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    final templates = await widget.api.fetchTemplates();
    if (!mounted) return;
    setState(() => _templates = templates);
  }

  void _applyTemplate(StudioTemplate template) {
    setState(() {
      _selected = template;
      _kind = template.kind;
      _aspect = template.aspect;
      if (template.durationSeconds > 0) {
        _durationSeconds = template.durationSeconds;
      }
      _promptController.text =
          StudioTemplate.starterPromptsAr[template.id] ?? '';
    });
  }

  void _startPolling(String jobId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      try {
        final job = await widget.api.fetchJob(jobId);
        if (!mounted) return;
        setState(() => _job = job);
        if (job.isDone) _pollTimer?.cancel();
      } catch (_) {
        // الاستطلاع أفضل جهد — يبقى آخر تقدّم ظاهرًا.
      }
    });
  }

  Future<void> _generate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _generating = true;
      _error = null;
      _job = null;
    });
    try {
      final job = await widget.api.generateJob(
        prompt: _promptController.text.trim(),
        templateId: _selected?.id,
        kind: _kind,
        aspect: _aspect,
        durationSeconds: _kind == 'video' ? _durationSeconds : 0,
      );
      if (!mounted) return;
      setState(() {
        _job = job;
        _generating = false;
      });
      if (!job.isDone) _startPolling(job.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _generating = false;
      });
    }
  }

  Future<void> _remake() async {
    final job = _job;
    if (job == null) return;
    setState(() {
      _generating = true;
      _error = null;
    });
    try {
      final fresh = await widget.api.remakeJob(
        job.id,
        newPrompt: _promptController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _job = fresh;
        _generating = false;
      });
      if (!fresh.isDone) _startPolling(fresh.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _generating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'اكتب وصفًا واحدًا، اختر قالبًا، واضغط «إنشاء».',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _promptController,
              maxLines: 5,
              maxLength: 500,
              textDirection: TextDirection.rtl,
              decoration: const InputDecoration(
                labelText: 'الوصف',
                hintText: 'مثال: صورة إعلان لكوب قهوة على طاولة خشبية…',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if ((value ?? '').trim().length < 10) {
                  return 'اكتب وصفًا أطول قليلًا — ١٠ أحرف على الأقل.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<StudioTemplate>(
              value: _selected,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'القالب',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<StudioTemplate>(
                  value: null,
                  child: Text('بدون قالب'),
                ),
                ..._templates.map(
                  (t) => DropdownMenuItem<StudioTemplate>(
                    value: t,
                    child: Text('${t.nameAr} — ${t.isVideo ? 'فيديو' : 'صورة'}'),
                  ),
                ),
              ],
              onChanged: (t) {
                if (t != null) _applyTemplate(t);
                setState(() => _selected = t);
              },
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'image', label: Text('صورة')),
                ButtonSegment(value: 'video', label: Text('فيديو قصير')),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _aspect,
              decoration: const InputDecoration(
                labelText: 'النسبة',
                border: OutlineInputBorder(),
              ),
              items: _aspects
                  .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                  .toList(),
              onChanged: (v) => setState(() => _aspect = v ?? '1:1'),
            ),
            if (_kind == 'video') ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _durationSeconds,
                decoration: const InputDecoration(
                  labelText: 'المدة (ثوانٍ)',
                  border: OutlineInputBorder(),
                ),
                items: _durations
                    .map((d) => DropdownMenuItem(value: d, child: Text('$d ث')))
                    .toList(),
                onChanged: (v) => setState(() => _durationSeconds = v ?? 10),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _generating ? null : _generate,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(_generating ? 'جارٍ الإنشاء…' : '✦ إنشاء المعاينة'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (_job != null) ...[
              const SizedBox(height: 20),
              _buildPreview(_job!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(StudioJob job) {
    final template = _selected;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${template?.nameAr ?? (job.isVideo ? 'فيديو قصير' : 'صورة')}${job.demo ? ' (تجريبي)' : ''}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('الحالة: ${job.statusAr}'),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: job.progress / 100),
            const SizedBox(height: 8),
            Text(job.prompt),
            if (job.isReady && job.resultLabel != null) ...[
              const SizedBox(height: 8),
              Text(job.resultLabel!),
            ],
            if (job.isReady && job.resultUrl != null) ...[
              const SizedBox(height: 12),
              job.isVideo
                  ? const Text('الفيديو جاهز — افتح الرابط من شاشة «مكتبتي».')
                  : Image.network(job.resultUrl!, fit: BoxFit.cover),
            ],
            if (job.isReady && job.resultNote != null) ...[
              const SizedBox(height: 8),
              Text(job.resultNote!, style: Theme.of(context).textTheme.bodySmall),
            ],
            if (job.status == 'failed' && job.error != null) ...[
              const SizedBox(height: 8),
              Text(job.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (job.isReady) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _generating ? null : _remake,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('أعد صياغة هذا الفيديو'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
