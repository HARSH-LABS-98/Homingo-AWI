import 'models.dart';

/// Clean repository interface. Phase 2 swaps SampleAwiRepository for the
/// FastAPI/LangGraph-backed implementation without touching any UI code.
abstract class AwiRepository {
  Future<DashboardSnapshot> dashboard();
  Future<List<AiEmployee>> employees();
  Future<AiEmployee> employee(String id);
  Future<List<WorkCase>> cases();
  Future<WorkCase> approveStep(String caseId, int stepIndex, bool approve, String note);
  Future<OpsAlert> acknowledgeAlert(String alertId);
  Future<List<OpsAlert>> alerts();
  Future<OpsReport> latestReport();
}

/// Sample data — labelled as sample everywhere it appears in the UI.
class SampleAwiRepository implements AwiRepository {
  final List<AiEmployee> _employees;
  final List<WorkCase> _cases;
  final List<OpsAlert> _alerts;

  SampleAwiRepository()
      : _employees = _seedEmployees(),
        _cases = _seedCases(),
        _alerts = _seedAlerts();

  Duration get _latency => const Duration(milliseconds: 450); // simulates network

  @override
  Future<DashboardSnapshot> dashboard() async {
    await Future.delayed(_latency);
    return DashboardSnapshot(
      openCases: _cases.where((c) => c.status != CaseStatus.closed).length,
      pendingApprovals: _cases.where((c) => c.status == CaseStatus.needsApproval).length,
      slaRisks: _cases.where((c) => c.slaNote != null && c.status != CaseStatus.closed).length,
      employeesOnline: _employees.where((e) => e.status != EmployeeStatus.idle).length,
      latestCases: _cases.take(4).toList(),
      latestAlerts: _alerts.take(3).toList(),
    );
  }

  @override
  Future<List<AiEmployee>> employees() async {
    await Future.delayed(_latency);
    return List.unmodifiable(_employees);
  }

  @override
  Future<AiEmployee> employee(String id) async {
    await Future.delayed(_latency);
    return _employees.firstWhere((e) => e.id == id, orElse: () => _employees.first);
  }

  @override
  Future<List<WorkCase>> cases() async {
    await Future.delayed(_latency);
    return List.unmodifiable(_cases);
  }

  @override
  Future<WorkCase> approveStep(String caseId, int stepIndex, bool approve, String note) async {
    await Future.delayed(_latency);
    final i = _cases.indexWhere((c) => c.id == caseId);
    if (i == -1) throw StateError('Unknown case $caseId');
    final c = _cases[i];
    final steps = List<CaseStep>.from(c.steps);
    if (stepIndex < 0 || stepIndex >= steps.length) throw StateError('Bad step index');
    final decided = steps[stepIndex].state == StepState.awaitingApproval;
    if (!decided) throw StateError('Step is not awaiting approval');
    steps[stepIndex] = CaseStep(
      label: steps[stepIndex].label,
      state: approve ? StepState.running : StepState.failed,
      detail: approve ? 'Approved — $note' : 'Rejected — $note',
    );
    final allDone = steps.every((s) => s.state == StepState.done);
    final anyRunning = steps.any((s) => s.state == StepState.running);
    final anyFailed = steps.any((s) => s.state == StepState.failed);
    final next = allDone
        ? CaseStatus.closed
        : anyFailed
            ? CaseStatus.blocked
            : anyRunning
                ? CaseStatus.inProgress
                : c.status;
    _cases[i] = c.copyWith(status: next, steps: steps);
    return _cases[i];
  }

  @override
  Future<List<OpsAlert>> alerts() async {
    await Future.delayed(_latency);
    return List.unmodifiable(_alerts);
  }

  @override
  Future<OpsAlert> acknowledgeAlert(String alertId) async {
    await Future.delayed(_latency);
    final i = _alerts.indexWhere((a) => a.id == alertId);
    if (i == -1) throw StateError('Unknown alert $alertId');
    _alerts[i] = _alerts[i].copyWith(acknowledged: true);
    return _alerts[i];
  }

  @override
  Future<OpsReport> latestReport() async {
    await Future.delayed(_latency);
    return OpsReport(
      title: 'Operations report — 01 Dec, 06:00 (sample data)',
      generated: DateTime(2026, 12, 1, 6),
      summary:
          'Supplier delivery risk handled overnight: Meridian Stampings delay detected 02:14, '
          'revised ETA negotiated, schedule re-sequenced for line 2, goods-receipt mismatches reconciled. '
          'One approval still pending from the procurement team.',
      metrics: const [
        ReportMetric(label: 'Disruption response time', value: 0.82, display: '41 min avg (target 50)'),
        ReportMetric(label: 'Schedule adherence', value: 0.93, display: '93%'),
        ReportMetric(label: 'Receipts reconciled', value: 0.97, display: '412 / 424'),
        ReportMetric(label: 'Cases auto-closed', value: 0.68, display: '68%'),
      ],
    );
  }
}

List<AiEmployee> _seedEmployees() {
  final now = DateTime(2026, 12, 1, 9, 12);
  return [
    AiEmployee(
      id: 'ops-manager', name: 'Atlas', role: 'Operations Manager', status: EmployeeStatus.active,
      currentFocus: 'Coordinating supplier delay response, line 2', tasksCompletedToday: 12, openCases: 3,
      tools: const [ToolPermission(name: 'Schedule API', scope: 'act'), ToolPermission(name: 'Supplier portal', scope: 'act'), ToolPermission(name: 'ERP read-only', scope: 'read')],
      activity: [ActivityEntry(time: now.subtract(const Duration(minutes: 8)), text: 'Re-sequenced line 2 after Meridian ETA change'), ActivityEntry(time: now.subtract(const Duration(minutes: 41)), text: 'Opened case C-1041 for delivery disruption')],
    ),
    AiEmployee(
      id: 'supplier-monitor', name: 'Keel', role: 'Supplier Monitoring', status: EmployeeStatus.monitoring,
      currentFocus: 'Watching 14 inbound shipments', tasksCompletedToday: 7, openCases: 1,
      tools: const [ToolPermission(name: 'Carrier feeds', scope: 'read'), ToolPermission(name: 'Weather advisories', scope: 'read'), ToolPermission(name: 'Notify ops', scope: 'act')],
      activity: [ActivityEntry(time: now.subtract(const Duration(minutes: 22)), text: 'Flagged Meridian ETA slip: +6h'), ActivityEntry(time: now.subtract(const Duration(hours: 3)), text: 'Cleared Vasudev Castings shipment')],
    ),
    AiEmployee(
      id: 'schedule-recon', name: 'Lumen', role: 'Schedule & Reconciliation', status: EmployeeStatus.active,
      currentFocus: 'Reconciling 12 goods receipts vs dispatch notes', tasksCompletedToday: 18, openCases: 2,
      tools: const [ToolPermission(name: 'WMS', scope: 'act'), ToolPermission(name: 'Dispatch notes', scope: 'read')],
      activity: [ActivityEntry(time: now.subtract(const Duration(minutes: 15)), text: 'Matched 9 of 12 receipts; 3 flagged for review')],
    ),
    AiEmployee(
      id: 'procurement', name: 'Corvin', role: 'Procurement Coordination', status: EmployeeStatus.active,
      currentFocus: 'Drafting alternate supplier quote request', tasksCompletedToday: 5, openCases: 1,
      tools: const [ToolPermission(name: 'Supplier directory', scope: 'read'), ToolPermission(name: 'RFQ drafts', scope: 'write')],
      activity: [ActivityEntry(time: now.subtract(const Duration(minutes: 55)), text: 'Awaiting approval: alternate RFQ to 3 suppliers')],
    ),
    AiEmployee(
      id: 'production-impact', name: 'Sable', role: 'Production Impact', status: EmployeeStatus.idle,
      currentFocus: 'Model refreshed 06:00, standing by', tasksCompletedToday: 2, openCases: 0,
      tools: const [ToolPermission(name: 'Line throughput model', scope: 'read'), ToolPermission(name: 'Impact reports', scope: 'write')],
      activity: [ActivityEntry(time: now.subtract(const Duration(hours: 3, minutes: 5)), text: 'Published overnight impact assessment: -2.1% shift output')],
    ),
  ];
}

List<WorkCase> _seedCases() => [
  WorkCase(
    id: 'C-1041', title: 'Meridian Stampings delivery delay — line 2 impact', department: 'Supplier Monitoring',
    status: CaseStatus.needsApproval, opened: DateTime(2026, 12, 1, 2, 14), slaNote: 'SLA risk: revised ETA 15:40, line 2 batch due 16:00',
    steps: const [
      CaseStep(label: 'Detect ETA slip from carrier feed', state: StepState.done, detail: 'Slip +6h detected 02:14'),
      CaseStep(label: 'Assess production impact', state: StepState.done, detail: '-2.1% shift output if unmitigated'),
      CaseStep(label: 'Re-sequence line 2 schedule', state: StepState.done, detail: 'Buffer absorbed first 3 batches'),
      CaseStep(label: 'Request expedited partial shipment (₹0 cost change)', state: StepState.awaitingApproval, detail: 'Needs ops manager approval'),
      CaseStep(label: 'Verify revised receipt at dock', state: StepState.pending),
    ],
  ),
  WorkCase(
    id: 'C-1042', title: 'Goods-receipt mismatch: PO 88123 (3 of 12 lines)', department: 'Schedule & Reconciliation',
    status: CaseStatus.inProgress, opened: DateTime(2026, 12, 1, 6, 40),
    steps: const [
      CaseStep(label: 'Match receipts vs dispatch notes', state: StepState.done, detail: '9 matched, 3 quantity mismatches'),
      CaseStep(label: 'Query supplier portal for correction', state: StepState.running, detail: 'Corvin drafting query'),
      CaseStep(label: 'Update WMS records', state: StepState.pending),
    ],
  ),
  WorkCase(
    id: 'C-1043', title: 'Alternate supplier RFQ — stampings, qty 4,000', department: 'Procurement Coordination',
    status: CaseStatus.needsApproval, opened: DateTime(2026, 12, 1, 8, 05),
    steps: const [
      CaseStep(label: 'Shortlist 3 alternate suppliers', state: StepState.done),
      CaseStep(label: 'Send RFQ batch', state: StepState.awaitingApproval, detail: 'Consequential outbound action — approval required'),
      CaseStep(label: 'Collect and compare quotes', state: StepState.pending),
    ],
  ),
  WorkCase(
    id: 'C-1039', title: 'Vasudev Castings shipment cleared', department: 'Supplier Monitoring',
    status: CaseStatus.closed, opened: DateTime(2026, 11, 30, 21, 30),
    steps: const [
      CaseStep(label: 'Verify carrier checkpoint', state: StepState.done),
      CaseStep(label: 'Confirm dock slot', state: StepState.done),
      CaseStep(label: 'Close case with receipt', state: StepState.done),
    ],
  ),
  WorkCase(
    id: 'C-1044', title: 'Weather advisory: NH-48 closure risk tonight', department: 'Supplier Monitoring',
    status: CaseStatus.blocked, opened: DateTime(2026, 12, 1, 9, 02), slaNote: 'Needs human input: accept reroute toll cost?',
    steps: const [
      CaseStep(label: 'Parse highway advisory feed', state: StepState.done, detail: 'Closure probable 22:00–04:00'),
      CaseStep(label: 'Propose reroute for 2 shipments', state: StepState.done, detail: 'Adds ₹2,400 toll per truck'),
      CaseStep(label: 'Reroute decision', state: StepState.awaitingApproval, detail: 'Cost decision outside agent authority'),
    ],
  ),
];

List<OpsAlert> _seedAlerts() => [
  OpsAlert(id: 'A-201', severity: Severity.critical, title: 'Meridian ETA slip vs line 2 batch', detail: 'Revised ETA 15:40 vs batch due 16:00. Case C-1041 awaiting expedite approval.', raised: DateTime(2026, 12, 1, 2, 14), acknowledged: false),
  OpsAlert(id: 'A-202', severity: Severity.warning, title: '3 goods-receipt mismatches on PO 88123', detail: 'Quantity mismatches at 3 of 12 lines. Reconciliation running in case C-1042.', raised: DateTime(2026, 12, 1, 6, 40), acknowledged: false),
  OpsAlert(id: 'A-203', severity: Severity.info, title: 'Overnight impact report published', detail: 'Sable: -2.1% shift output, mitigations applied. See reports.', raised: DateTime(2026, 12, 1, 6, 0), acknowledged: true),
  OpsAlert(id: 'A-204', severity: Severity.warning, title: 'NH-48 closure risk 22:00–04:00', detail: 'Two inbound shipments may need reroute. Cost decision blocked in C-1044.', raised: DateTime(2026, 12, 1, 9, 2), acknowledged: false),
];
