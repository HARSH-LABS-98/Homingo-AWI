enum CaseStatus { investigating, needsApproval, inProgress, closed }

extension CaseStatusLabel on CaseStatus {
  String get label => switch (this) {
        CaseStatus.investigating => 'Investigating',
        CaseStatus.needsApproval => 'Needs approval',
        CaseStatus.inProgress => 'In progress',
        CaseStatus.closed => 'Closed',
      };
}

class AwiCase {
  const AwiCase({required this.id, required this.title, required this.department, required this.priority, required this.summary, required this.status});
  final String id;
  final String title;
  final String department;
  final String priority;
  final String summary;
  final CaseStatus status;

  AwiCase copyWith({CaseStatus? status}) => AwiCase(
        id: id,
        title: title,
        department: department,
        priority: priority,
        summary: summary,
        status: status ?? this.status,
      );
}

abstract final class AwiSeed {
  static const cases = <AwiCase>[
    AwiCase(id: 'AWI-1042', title: 'Supplier delivery disruption', department: 'Supplier Monitoring', priority: 'Critical', summary: 'Supplier SUP-104 reported a dispatch delay. Production exposure requires review.', status: CaseStatus.needsApproval),
    AwiCase(id: 'AWI-1038', title: 'Goods receipt mismatch', department: 'Schedule & Reconciliation', priority: 'High', summary: 'Received quantity differs from the expected schedule. Reconciliation is underway.', status: CaseStatus.investigating),
    AwiCase(id: 'AWI-1031', title: 'Production impact assessment', department: 'Production Impact', priority: 'Medium', summary: 'A shortage signal is being mapped against the production schedule.', status: CaseStatus.inProgress),
  ];
}
