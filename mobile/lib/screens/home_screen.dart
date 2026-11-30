import 'package:flutter/material.dart';

import '../models/template.dart';
import '../services/api_client.dart';
import 'create_screen.dart';

/// الشاشة الرئيسية: معرض القوالب العشرة + الرصيد.
/// Home: the 10-template gallery + credit balance.
/// اختيار قالب يفتح شاشة الإنشاء مع الوصف الجاهز لذلك القالب.
class HomeScreen extends StatefulWidget {
  final ApiClient api;
  final VoidCallback onCreate;

  const HomeScreen({super.key, required this.api, required this.onCreate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<StudioTemplate> _templates = StudioTemplate.bundled;
  int _credits = 0;
  bool _demo = true;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final templates = await widget.api.fetchTemplates();
      final credits = await widget.api.fetchCredits();
      if (!mounted) return;
      setState(() {
        _templates = templates;
        _credits = credits.balance;
        _demo = credits.demo;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'تعذّر الاتصال بالخادم — تُعرض القوالب المضمّنة (وضع تجريبي).';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استوديو عبد فيث'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تحديث',
            onPressed: _load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeader(),
            if (_error != null) ...[
              const SizedBox(height: 12),
              _buildNotice(_error!),
            ],
            const SizedBox(height: 16),
            const Text(
              'اختر قالبًا وابدأ — من الفكرة إلى صورة أو فيديو قصير في دقائق.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'القوالب: ${_templates.length} · ${_demo ? 'وضع تجريبي (بدون مفتاح)' : 'متصل بالخادم'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.82,
                ),
                itemCount: _templates.length,
                itemBuilder: (context, i) => _TemplateCard(
                  template: _templates[i],
                  onTap: () => _openCreate(_templates[i]),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: widget.onCreate,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('إنشاء بدون قالب'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'رصيدك: $_credits',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    _demo
                        ? 'وضع تجريبي — جرّب التدفق كاملًا دون تكلفة. أضف مفتاح مزوّد في الإعدادات للحصول على نتائج حقيقية.'
                        : 'متصل بخادم الاستوديو.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotice(String message) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(message),
      ),
    );
  }

  void _openCreate(StudioTemplate template) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreateScreen(api: widget.api, template: template),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final StudioTemplate template;
  final VoidCallback onTap;

  const _TemplateCard({required this.template, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    template.isVideo
                        ? Icons.videocam_rounded
                        : Icons.image_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      template.nameAr,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                template.descriptionAr,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              Wrap(
                spacing: 6,
                children: [
                  Chip(
                    label: Text(
                      template.isVideo
                          ? 'فيديو · ${template.durationSeconds} ث'
                          : 'صورة',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text('${template.aspect} · ${template.credits} رصيد'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
