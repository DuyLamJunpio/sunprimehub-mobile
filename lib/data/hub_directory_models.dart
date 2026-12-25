part of 'hub_repository.dart';

class CustomerSummary {
  const CustomerSummary({
    required this.name,
    required this.taxCode,
    required this.caseCount,
    this.phone,
  });

  final String name, taxCode;
  final int caseCount;
  final String? phone;
}

enum ApprovalStatus {
  pending('Chờ duyệt'),
  approved('Đã duyệt'),
  rejected('Từ chối');

  const ApprovalStatus(this.label);
  final String label;
}

enum ApprovalDecision {
  approve('Duyệt', ApprovalStatus.approved),
  reject('Từ chối', ApprovalStatus.rejected);

  const ApprovalDecision(this.label, this.status);
  final String label;
  final ApprovalStatus status;
}

class ApprovalSummary {
  const ApprovalSummary({
    required this.id,
    required this.amount,
    required this.caseCode,
    required this.requester,
    required this.status,
    this.canApprove = false,
    this.canReject = false,
  });

  final int id, amount;
  final String caseCode, requester;
  final ApprovalStatus status;
  final bool canApprove, canReject;
}

class DebtSummary {
  const DebtSummary({
    required this.caseCode,
    required this.customerName,
    required this.remaining,
    required this.overdue,
  });

  final String caseCode, customerName;
  final int remaining, overdue;
}

class DebtOverview {
  const DebtOverview({
    required this.totalRemaining,
    required this.totalOverdue,
    required this.items,
  });

  final int totalRemaining, totalOverdue;
  final List<DebtSummary> items;
}
