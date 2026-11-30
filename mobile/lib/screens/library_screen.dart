import 'package:flutter/material.dart';

import '../models/job.dart';
import '../services/api_client.dart';

/// شاشة المكتبة: النتائج والطابور والسجل (GET /api/queue).
/// Library: results, queue and history — newest first.
class LibraryScreen extends StatefulWidget {
  final ApiClient api;

  const LibraryScreen({super.key, required this.api});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<StudioJob> _jobs = [];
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
      final jobs = await widget.api.fetchQueue();
      if (!mounted) return;
      setState(() {
        _jobs = jobs;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'تعذّر تحميل الطابور. تأكد من تشغيل الخادم (npm start).';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتبتي — الطابور والنتائج'),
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
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [Text(_error!)],
                  )
                : _jobs.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: const [
                          Text('لا توجد مهام بعد — أنشئ أول صورة أو فيديو من شاشة «إنشاء».'),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _jobs.length,
                        itemBuilder: (context, i) => _JobTile(
                          job: _jobs[i],
                          onRemake: () => _remake(_jobs[i]),
                        ),
                      ),
      ),
    );
  }

  Future<void> _remake(StudioJob job) async {
    try {
      await widget.api.remakeJob(job.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أُعيد إنشاء المهمة — تابع تقدّمها هنا.')),
      );
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }
}

class _JobTile extends StatelessWidget {
  final StudioJob job;
  final VoidCallback onRemake;

  const _JobTile({required this.job, required this.onRemake});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(job.isVideo ? Icons.videocam_rounded : Icons.image_rounded),
        title: Text(
          job.prompt,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${job.statusAr} · ${job.progress}%${job.demo ? ' · تجريبي' : ''}'),
            if (job.progress < 100 && !job.isDone)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(value: job.progress / 100),
              ),
            if (job.isReady && job.resultLabel != null)
              Text(job.resultLabel!),
            if (job.isReady && job.resultUrl != null)
              Text(
                job.resultUrl!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (job.status == 'failed' && job.error != null)
              Text(job.error!),
          ],
        ),
        trailing: job.isReady
            ? IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'أعد صياغة هذا الفيديو',
                onPressed: onRemake,
              )
            : null,
        isThreeLine: true,
      ),
    );
  }
}
