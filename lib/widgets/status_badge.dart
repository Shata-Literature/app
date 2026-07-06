import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final String type; // atom, material, work, reference, user
  const StatusBadge({super.key, required this.status, this.type = 'atom'});

  static const _labels = {
    'atom': {
      'draft': ('草稿', Colors.grey), 'pending_confirmations': ('待确认', Colors.orange),
      'pending_holder': ('待审核', Colors.blue), 'approved': ('已通过', Colors.green),
      'rejected': ('已驳回', Colors.red), 'confirmation_failed': ('引用失败', Colors.red),
      'removed': ('已删除', Colors.grey),
    },
    'material': {
      'draft': ('草稿', Colors.grey), 'pending_holder': ('待审核', Colors.blue),
      'approved': ('已通过', Colors.green), 'rejected': ('已驳回', Colors.red),
      'removed': ('已删除', Colors.grey), 'merged': ('已合并', Colors.purple),
    },
    'work': {
      'draft': ('草稿', Colors.grey), 'pending_platform': ('待审核', Colors.orange),
      'approved': ('已上架', Colors.green), 'rejected': ('已驳回', Colors.red),
      'removed': ('已下架', Colors.grey),
    },
    'reference': {
      'pending': ('待审核', Colors.orange), 'approved': ('已通过', Colors.green), 'rejected': ('已拒绝', Colors.red),
    },
    'user': {
      'active': ('活跃', Colors.green), 'muted': ('禁言', Colors.orange),
      'banned': ('封禁', Colors.red), 'deleted': ('已注销', Colors.grey),
    },
  };

  (String, Color) get _info {
    final m = _labels[type] ?? _labels['atom']!;
    return m[status] ?? (status, Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = _info;
    return Chip(
      label: Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      backgroundColor: color.withAlpha(25), side: BorderSide.none,
      padding: EdgeInsets.zero, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
