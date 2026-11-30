/// نموذج المهمة — يطابق كائن المهمة الذي يعيده الخادم
/// (`server/index.js`: id, prompt, templateId, kind, aspect,
/// durationSeconds, status, progress, demo, createdAt, result, error).
/// Job model — mirrors the server job object.
class StudioJob {
  final String id;
  final String prompt;
  final String? templateId;
  final String kind; // 'image' أو 'video'
  final String aspect;
  final int durationSeconds;
  final String status; // queued | processing | ready | failed
  final int progress; // 0..100
  final bool demo;
  final String createdAt;
  final Map<String, dynamic>? result; // {url?, label?, note?}
  final String? error;

  const StudioJob({
    required this.id,
    required this.prompt,
    required this.templateId,
    required this.kind,
    required this.aspect,
    required this.durationSeconds,
    required this.status,
    required this.progress,
    required this.demo,
    required this.createdAt,
    required this.result,
    required this.error,
  });

  factory StudioJob.fromJson(Map<String, dynamic> json) {
    return StudioJob(
      id: json['id'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      templateId: json['templateId'] as String?,
      kind: json['kind'] as String? ?? 'image',
      aspect: json['aspect'] as String? ?? '1:1',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'queued',
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      demo: json['demo'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
      result: (json['result'] as Map<String, dynamic>?),
      error: json['error'] as String?,
    );
  }

  bool get isVideo => kind == 'video';
  bool get isDone => status == 'ready' || status == 'failed';
  bool get isReady => status == 'ready';
  String? get resultUrl => result?['url'] as String?;
  String? get resultLabel => result?['label'] as String?;
  String? get resultNote => result?['note'] as String?;

  /// الحالة بالعربية — نفس النصوص في `src/app.js` (STATUS_AR).
  String get statusAr {
    switch (status) {
      case 'queued':
        return 'بانتظار…';
      case 'processing':
        return 'قيد المعالجة…';
      case 'ready':
        return 'جاهز ✓';
      case 'failed':
        return 'فشل ✗';
      default:
        return status;
    }
  }

  StudioJob copyWith({String? status, int? progress}) {
    return StudioJob(
      id: id,
      prompt: prompt,
      templateId: templateId,
      kind: kind,
      aspect: aspect,
      durationSeconds: durationSeconds,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      demo: demo,
      createdAt: createdAt,
      result: result,
      error: error,
    );
  }
}
