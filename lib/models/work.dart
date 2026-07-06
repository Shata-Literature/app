class Work {
  final int id;
  final int holderId;
  final String title;
  final String? background;
  final String? coverUrl;
  final String? category;
  final List<String>? tags;
  final String status;
  final String submissionMode;
  final int viewCount;
  final int atomCount;
  final int memberCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? myRole;

  Work({
    required this.id, required this.holderId, required this.title,
    this.background, this.coverUrl, this.category, this.tags,
    required this.status, required this.submissionMode,
    required this.viewCount, required this.atomCount,
    required this.memberCount, required this.createdAt,
    required this.updatedAt, this.myRole,
  });

  factory Work.fromJson(Map<String, dynamic> json) => Work(
    id: json['id'], holderId: json['holder_id'],
    title: json['title'], background: json['background'],
    coverUrl: json['cover_url'], category: json['category'],
    tags: json['tags'] is List ? List<String>.from(json['tags']) : null,
    status: json['status'], submissionMode: json['submission_mode'] ?? 'public',
    viewCount: json['view_count'] ?? 0, atomCount: json['atom_count'] ?? 0,
    memberCount: json['member_count'] ?? 0,
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
    myRole: json['my_role'],
  );
}
