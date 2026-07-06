class MaterialItem {
  final int id;
  final int workId;
  final String type;
  final String name;
  final String? summary;
  final String? detail;
  final String? coverUrl;
  final String status;
  final int creatorId;
  final Map<String, dynamic>? creatorDetail;
  final bool isPublished;
  final int? timelineId;
  final String? standardTime;
  final int? anchorId;
  final String? standardPath;
  final int? parentId;
  final String? path;
  final int? mergedTo;
  final int? referenceCount;
  final String? publishRequestStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaterialItem({
    required this.id, required this.workId, required this.type,
    required this.name, this.summary, this.detail, this.coverUrl,
    required this.status, required this.creatorId, this.creatorDetail,
    required this.isPublished, this.timelineId, this.standardTime,
    this.anchorId, this.standardPath, this.parentId, this.path,
    this.mergedTo, this.referenceCount, this.publishRequestStatus,
    required this.createdAt, required this.updatedAt,
  });

  factory MaterialItem.fromJson(Map<String, dynamic> json) => MaterialItem(
    id: json['id'], workId: json['work_id'], type: json['type'],
    name: json['name'], summary: json['summary'], detail: json['detail'],
    coverUrl: json['cover_url'], status: json['status'],
    creatorId: json['creator_id'],
    creatorDetail: json['creator_detail'] is Map ? Map<String, dynamic>.from(json['creator_detail']) : null,
    isPublished: json['is_published'] ?? false,
    timelineId: json['timeline_id'], standardTime: json['standard_time'],
    anchorId: json['anchor_id'], standardPath: json['standard_path'],
    parentId: json['parent_id'], path: json['path'],
    mergedTo: json['merged_to'], referenceCount: json['reference_count'],
    publishRequestStatus: json['publish_request_status'],
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
  );
}
