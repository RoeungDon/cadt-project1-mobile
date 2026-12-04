import 'json.dart';

class RepairModel {
  final int id;
  final String title;
  final String? description;
  final String priority;
  final String status;
  final double? materialsUsd;
  final double? laborUsd;
  final double? costUsd;
  final String? paidBy;
  final String? chargeMode;
  final String? approval;
  final String? declineReason;
  final String? photoUrl;
  final String? afterPhotoUrl;
  final String? staffNote;
  final bool charged;
  final String? createdAt;

  const RepairModel({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.status,
    this.materialsUsd,
    this.laborUsd,
    this.costUsd,
    this.paidBy,
    this.chargeMode,
    this.approval,
    this.declineReason,
    this.photoUrl,
    this.afterPhotoUrl,
    this.staffNote,
    required this.charged,
    this.createdAt,
  });

  bool get isUrgent => priority == 'urgent';
  bool get tenantPays => paidBy == 'tenant' && (costUsd ?? 0) > 0;
  bool get waitingForMe => approval == 'pending';
  bool get canCancel => status == 'open' && !charged;

  factory RepairModel.fromJson(Map<String, dynamic> j) => RepairModel(
        id: asInt(j['id']),
        title: asStr(j['title']) ?? '',
        description: asStr(j['description']),
        priority: asStr(j['priority']) ?? 'normal',
        status: asStr(j['status']) ?? 'open',
        materialsUsd: asDoubleOrNull(j['materials_usd']),
        laborUsd: asDoubleOrNull(j['labor_usd']),
        costUsd: asDoubleOrNull(j['cost_usd']),
        paidBy: asStr(j['paid_by']),
        chargeMode: asStr(j['charge_mode']),
        approval: asStr(j['approval']),
        declineReason: asStr(j['decline_reason']),
        photoUrl: asStr(j['photo_url']),
        afterPhotoUrl: asStr(j['after_photo_url']),
        staffNote: asStr(j['staff_note']),
        charged: asBool(j['charged']),
        createdAt: asStr(j['created_at']),
      );
}
