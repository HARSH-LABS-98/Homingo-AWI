/// Domain models for the AWI frontend phase.
/// Kept intentionally small; backend contracts will refine them in phase 2.

class AiEmployee {
  final String id;
  final String name;
  final String role;
  final EmployeeStatus status;
  final String currentFocus;
  final int tasksCompletedToday;
  final int openCases;
  final List<ToolPermission> tools;
  final List<ActivityEntry> activity;

  const AiEmployee({
    required this.id,
    required this.name,
    required this.role,
    required this.status,
    required this.currentFocus,
    required this.tasksCompletedToday,
    required this.openCases,
    required this.tools,
    required this.activity,
  });

  AiEmployee copyWith({EmployeeStatus? status, String? currentFocus, int? tasksCompletedToday, int? openCases}) =>
      AiEmployee(
        id: id, name: name, role: role,
        status: status ?? this.status,
        currentFocus: currentFocus ?? this.currentFocus,
        tasksCompletedToday: tasksCompletedToday ?? this.tasksCompletedToday,
        openCases: openCases ?? this.openCases,
        tools: tools, activity: activity,
      );
}

enum EmployeeStatus { active, monitoring, idle }

extension EmployeeStatusX on EmployeeStatus {
  String get label => switch (this) { EmployeeStatus.active => 'Active', EmployeeStatus.monitoring => 'Monitoring', EmployeeStatus.idle => 'Idle' };
}

class ToolPermission {
  final String name;
  final String scope; // read / write / act
  const ToolPermission({required this.name, required this.scope});
}

class ActivityEntry {
  final DateTime time;
  final String text;
  const ActivityEntry({required this.time, required this.text});
}

enum CaseStatus { needsApproval, inProgress, blocked, closed }

extension CaseStatusX on CaseStatus {
  String get label => switch (this) {
    CaseStatus.needsApproval => 'Needs approval',
    CaseStatus.inProgress => 'In progress',
    CaseStatus.blocked => 'Blocked',
    CaseStatus.closed => 'Closed',
  };
}

class WorkCase {
  final String id;
  final String title;
  final String department;
  final CaseStatus status;
  final DateTime opened;
  final String? slaNote; // e.g. "SLA risk: supplier ETA in 6h"
  final List<CaseStep> steps;

  const WorkCase({
    required this.id, required this.title, required this.department,
    required this.status, required this.opened, this.slaNote, required this.steps,
  });

  WorkCase copyWith({CaseStatus? status, List<CaseStep>? steps}) => WorkCase(
    id: id, title: title, department: department, status: status ?? this.status,
    opened: opened, slaNote: slaNote, steps: steps ?? this.steps,
  );
}

class CaseStep {
  final String label;
  final StepState state;
  final String? detail;
  const CaseStep({required this.label, required this.state, this.detail});
}

enum StepState { done, awaitingApproval, running, pending, failed }

class OpsAlert {
  final String id;
  final Severity severity;
  final String title;
  final String detail;
  final DateTime raised;
  final bool acknowledged;

  const OpsAlert({required this.id, required this.severity, required this.title, required this.detail, required this.raised, required this.acknowledged});

  OpsAlert copyWith({bool? acknowledged}) => OpsAlert(
    id: id, severity: severity, title: title, detail: detail, raised: raised,
    acknowledged: acknowledged ?? this.acknowledged,
  );
}

enum Severity { critical, warning, info }

extension SeverityX on Severity {
  String get label => switch (this) { Severity.critical => 'Critical', Severity.warning => 'Warning', Severity.info => 'Info' };
}

class OpsReport {
  final String title;
  final DateTime generated;
  final String summary;
  final List<ReportMetric> metrics;

  const OpsReport({required this.title, required this.generated, required this.summary, required this.metrics});
}

class ReportMetric {
  final String label;
  final double value; // 0..1 for bars
  final String display;
  const ReportMetric({required this.label, required this.value, required this.display});
}

class DashboardSnapshot {
  final int openCases;
  final int pendingApprovals;
  final int slaRisks;
  final int employeesOnline;
  final List<WorkCase> latestCases;
  final List<OpsAlert> latestAlerts;
  const DashboardSnapshot({
    required this.openCases, required this.pendingApprovals,
    required this.slaRisks, required this.employeesOnline,
    required this.latestCases, required this.latestAlerts,
  });
}
