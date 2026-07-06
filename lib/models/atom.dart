class NarrativeAtom {
  final int id;
  final int workId;
  final int authorId;
  final int mainMaterialId;
  final int? initiatorMaterialId;
  final int timeMaterialId;
  final int spaceMaterialId;
  final String summary;
  final String? detail;
  final String status;
  final bool isMultiPerspective;
  final String? rejectReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? creatorDetail;
  final Map<String, dynamic>? mainMaterialDetail;
  final List<AtomReference>? references;
  final List<Map<String, dynamic>>? participants;
  final List<Map<String, dynamic>>? materialRefs;
  final List<Map<String, dynamic>>? linkedAtoms;

  NarrativeAtom({
    required this.id, required this.workId, required this.authorId,
    required this.mainMaterialId, this.initiatorMaterialId,
    required this.timeMaterialId, required this.spaceMaterialId,
    required this.summary, this.detail, required this.status,
    required this.isMultiPerspective, this.rejectReason,
    required this.createdAt, required this.updatedAt,
    this.creatorDetail, this.mainMaterialDetail, this.references,
    this.participants, this.materialRefs, this.linkedAtoms,
  });

  factory NarrativeAtom.fromJson(Map<String, dynamic> json) => NarrativeAtom(
    id: json['id'], workId: json['work_id'], authorId: json['creator_id'] ?? json['author_id'],
    mainMaterialId: json['main_material_id'],
    initiatorMaterialId: json['initiator_material_id'],
    timeMaterialId: json['time_material_id'],
    spaceMaterialId: json['space_material_id'],
    summary: json['summary'] ?? '', detail: json['detail'],
    status: json['status'], isMultiPerspective: json['is_multi_perspective'] ?? false,
    rejectReason: json['reject_reason'],
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
    creatorDetail: json['creator_detail'] is Map ? Map<String, dynamic>.from(json['creator_detail']) : null,
    mainMaterialDetail: json['main_material_detail'] is Map ? Map<String, dynamic>.from(json['main_material_detail']) : null,
    references: json['references'] is List ? (json['references'] as List).map((r) => AtomReference.fromJson(r)).toList() : null,
    participants: json['participants'] is List ? List<Map<String, dynamic>>.from(json['participants']) : null,
    materialRefs: json['material_refs'] is List ? List<Map<String, dynamic>>.from(json['material_refs']) : null,
    linkedAtoms: json['linked_atoms'] is List ? List<Map<String, dynamic>>.from(json['linked_atoms']) : null,
  );
}

class AtomReference {
  final int id;
  final int atomId;
  final String targetType;
  final int targetId;
  final String roleType;
  final String? roleLabel;
  final String status;
  final bool isKey;
  final String? rejectReason;

  AtomReference({
    required this.id, required this.atomId, required this.targetType,
    required this.targetId, required this.roleType, this.roleLabel,
    required this.status, required this.isKey, this.rejectReason,
  });

  factory AtomReference.fromJson(Map<String, dynamic> json) => AtomReference(
    id: json['id'], atomId: json['atom_id'],
    targetType: json['target_type'], targetId: json['target_id'],
    roleType: json['role_type'], roleLabel: json['role_label'],
    status: json['status'], isKey: json['is_key'] ?? false,
    rejectReason: json['reject_reason'],
  );
}
