import 'package:flutter/material.dart';
import 'awi_models.dart';
import 'awi_colors.dart';

class AwiApp extends StatelessWidget {
  const AwiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AWI — Agentic Workforce Intelligence',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(seedColor: AwiColors.blue, brightness: Brightness.dark, surface: AwiColors.panel),
          scaffoldBackgroundColor: AwiColors.background,
        ),
        home: const AwiHome(),
      );
}

class AwiHome extends StatefulWidget {
  const AwiHome({super.key});
  @override
  State<AwiHome> createState() => _AwiHomeState();
}

class _AwiHomeState extends State<AwiHome> {
  int _index = 0;
  final List<AwiCase> _cases = List<AwiCase>.of(AwiSeed.cases);
  String _notice = 'Sample workspace · no live integrations connected';

  void _updateCase(String id, CaseStatus status) {
    final index = _cases.indexWhere((item) => item.id == id);
    if (index == -1) return;
    setState(() {
      _cases[index] = _cases[index].copyWith(status: status);
      _notice = '$id updated to ${status.label}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Overview', 'Cases', 'AI employees', 'Alerts', 'Reports', 'Settings'];
    final pages = <Widget>[
      DashboardPage(cases: _cases, onCases: () => setState(() => _index = 1)),
      CasesPage(cases: _cases, onUpdate: _updateCase),
      const EmployeesPage(),
      const AlertsPage(),
      const ReportsPage(),
      SettingsPage(onAction: (message) => setState(() => _notice = message)),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 900;
      return Scaffold(
        body: Row(children: [
          if (wide) _Sidebar(index: _index, onSelect: (value) => setState(() => _index = value)),
          Expanded(child: Column(children: [
            _Header(title: titles[_index], notice: _notice),
            Expanded(child: IndexedStack(index: _index, children: pages)),
          ])),
        ]),
        bottomNavigationBar: wide ? null : NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.work_outline), label: 'Cases'),
            NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Team'),
            NavigationDestination(icon: Icon(Icons.notifications_outlined), label: 'Alerts'),
            NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Reports'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
          ],
        ),
      );
    });
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;
  static const _items = <(IconData, String)>[
    (Icons.dashboard_outlined, 'Overview'),
    (Icons.work_outline, 'Cases'),
    (Icons.groups_outlined, 'AI employees'),
    (Icons.notifications_outlined, 'Alerts'),
    (Icons.bar_chart, 'Reports'),
    (Icons.settings_outlined, 'Settings'),
  ];
  @override
  Widget build(BuildContext context) => Container(
        width: 230,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(border: Border(right: BorderSide(color: AwiColors.line))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 18),
          const Row(children: [Icon(Icons.hub_outlined, color: AwiColors.blue, size: 27), SizedBox(width: 9), Text('AWI', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2))]),
          const Text('AGENTIC WORKFORCE INTELLIGENCE', style: TextStyle(fontSize: 8, color: AwiColors.muted)),
          const SizedBox(height: 38),
          for (var i = 0; i < _items.length; i++)
            ListTile(
              dense: true,
              selected: index == i,
              selectedTileColor: AwiColors.blue.withValues(alpha: 0.12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              leading: Icon(_items[i].$1, size: 19),
              title: Text(_items[i].$2, style: const TextStyle(fontSize: 13)),
              onTap: () => onSelect(i),
            ),
          const Spacer(),
          const Text('HOMINGO · DEMO WORKSPACE', style: TextStyle(fontSize: 9, color: AwiColors.muted)),
        ]),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.notice});
  final String title;
  final String notice;
  @override
  Widget build(BuildContext context) => Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AwiColors.line))),
        child: Row(children: [
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
            Text(notice, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AwiColors.muted)),
          ])),
          const Icon(Icons.circle, color: AwiColors.green, size: 8),
          const SizedBox(width: 7),
          const Text('DEMO MODE', style: TextStyle(fontSize: 9, color: AwiColors.green, fontWeight: FontWeight.bold)),
        ]),
      );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.cases, required this.onCases});
  final List<AwiCase> cases;
  final VoidCallback onCases;
  @override
  Widget build(BuildContext context) {
    final active = cases.where((item) => item.status != CaseStatus.closed).length;
    final approvals = cases.where((item) => item.status == CaseStatus.needsApproval).length;
    return _Page(children: [
      const _Intro(eyebrow: 'OPERATIONS INTELLIGENCE', title: 'Operations overview', subtitle: 'Automotive operations workspace. All figures below are sample data.'),
      _Metrics(values: [('Active cases', '$active', Icons.work_outline), ('Approvals needed', '$approvals', Icons.fact_check_outlined), ('AI employees', '5', Icons.groups_outlined), ('Resolved today', '08', Icons.task_alt)]),
      _SectionTitle(title: 'Priority cases', action: 'View all', onTap: onCases),
      for (final item in cases.take(3)) _CaseRow(item: item),
      const _SectionTitle(title: 'Workforce status'),
      const Card(child: ListTile(leading: Icon(Icons.circle, color: AwiColors.green, size: 9), title: Text('5 specialised employees configured'), subtitle: Text('Demo configuration · no live agents running'))),
    ]);
  }
}

class CasesPage extends StatelessWidget {
  const CasesPage({super.key, required this.cases, required this.onUpdate});
  final List<AwiCase> cases;
  final void Function(String, CaseStatus) onUpdate;
  @override
  Widget build(BuildContext context) => _Page(children: [
    const _Intro(eyebrow: 'CASE MANAGEMENT', title: 'Operational cases', subtitle: 'Investigations raised from supplier, schedule and production signals.'),
    for (final item in cases)
      Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _CaseRow(item: item),
        const SizedBox(height: 8),
        Text(item.summary, style: const TextStyle(color: AwiColors.muted, fontSize: 12, height: 1.4)),
        const SizedBox(height: 12),
        if (item.status == CaseStatus.needsApproval)
          Wrap(spacing: 8, children: [
            FilledButton.tonal(onPressed: () => onUpdate(item.id, CaseStatus.inProgress), child: const Text('Approve')),
            OutlinedButton(onPressed: () => onUpdate(item.id, CaseStatus.investigating), child: const Text('Request review')),
          ]),
        if (item.status == CaseStatus.inProgress)
          Align(alignment: Alignment.centerRight, child: FilledButton.tonal(onPressed: () => onUpdate(item.id, CaseStatus.closed), child: const Text('Mark resolved'))),
      ]))),
  ]);
}

class EmployeesPage extends StatelessWidget {
  const EmployeesPage({super.key});
  static const _employees = <(String, String, IconData)>[
    ('Operations Manager', 'Coordinates investigations and approvals', Icons.manage_accounts_outlined),
    ('Supplier Monitoring', 'Tracks supplier delivery disruption signals', Icons.local_shipping_outlined),
    ('Schedule & Reconciliation', 'Compares schedules, dispatches and receipts', Icons.calendar_month_outlined),
    ('Procurement Coordination', 'Collects evidence and prepares supplier follow-ups', Icons.shopping_cart_outlined),
    ('Production Impact', 'Maps shortages to production exposure', Icons.factory_outlined),
  ];
  @override
  Widget build(BuildContext context) => _Page(children: [
    const _Intro(eyebrow: 'AI WORKFORCE', title: 'AI employees', subtitle: 'Specialised roles with defined scopes. Consequential actions require human approval.'),
    for (final employee in _employees)
      Card(child: ListTile(leading: CircleAvatar(backgroundColor: AwiColors.blue.withValues(alpha: 0.12), child: Icon(employee.$3, color: AwiColors.blue)), title: Text(employee.$1), subtitle: Text(employee.$2), trailing: const Text('CONFIGURED', style: TextStyle(fontSize: 9, color: AwiColors.green)))),
  ]);
}

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});
  @override
  Widget build(BuildContext context) => _Page(children: const [
    _Intro(eyebrow: 'SIGNAL CENTRE', title: 'Alerts', subtitle: 'Events requiring investigation or operator attention.'),
    _Alert(title: 'Supplier delivery at risk', detail: 'Supplier SUP-104 reported a dispatch delay.', level: 'CRITICAL', icon: Icons.error_outline),
    _Alert(title: 'Goods receipt mismatch', detail: 'Received quantity differs from the expected schedule.', level: 'WARNING', icon: Icons.warning_amber_outlined),
    _Alert(title: 'Schedule reconciliation completed', detail: 'Three schedule records were matched.', level: 'INFO', icon: Icons.info_outline),
  ]);
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});
  @override
  Widget build(BuildContext context) => _Page(children: const [
    _Intro(eyebrow: 'PERFORMANCE', title: 'Reports & intelligence', subtitle: 'Sample metrics only. These are not verified business measurements.'),
    _Metrics(values: [('Investigations', '24', Icons.search), ('Resolved', '18', Icons.task_alt), ('Awaiting review', '04', Icons.pending_actions), ('Escalated', '02', Icons.trending_up)]),
    Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Connect operational systems before using reports for business decisions. Historical trends and verified performance metrics are not available in this demo.', style: TextStyle(color: AwiColors.muted, height: 1.5)))),
  ]);
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.onAction});
  final ValueChanged<String> onAction;
  @override
  Widget build(BuildContext context) => _Page(children: [
    const _Intro(eyebrow: 'WORKSPACE', title: 'Settings', subtitle: 'Workspace configuration and operational controls.'),
    Card(child: Column(children: [
      ListTile(leading: const Icon(Icons.business_outlined), title: const Text('Organisation'), subtitle: const Text('Demo Automotive Group'), onTap: () => onAction('Organisation settings are demo-only')),
      const Divider(height: 1),
      ListTile(leading: const Icon(Icons.security_outlined), title: const Text('Approval policy'), subtitle: const Text('Human approval required for consequential actions'), onTap: () => onAction('Human approval policy is enabled')),
      const Divider(height: 1),
      ListTile(leading: const Icon(Icons.storage_outlined), title: const Text('Data & integrations'), subtitle: const Text('No external systems connected'), onTap: () => onAction('External integrations are not connected yet')),
    ])),
  ]);
}

class _Page extends StatelessWidget {
  const _Page({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(22), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...children, const SizedBox(height: 24)]))));
}

class _Intro extends StatelessWidget {
  const _Intro({required this.eyebrow, required this.title, required this.subtitle});
  final String eyebrow, title, subtitle;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(eyebrow, style: const TextStyle(color: AwiColors.blue, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.bold)),
    const SizedBox(height: 7), Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
    const SizedBox(height: 6), Text(subtitle, style: const TextStyle(color: AwiColors.muted, height: 1.4)),
  ]));
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.values});
  final List<(String, String, IconData)> values;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final columns = constraints.maxWidth > 760 ? 4 : 2;
    return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: columns, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: columns == 4 ? 2.2 : 1.8, children: [
      for (final value in values)
        Card(child: Padding(padding: const EdgeInsets.all(13), child: Row(children: [Icon(value.$3, color: AwiColors.blue, size: 21), const SizedBox(width: 9), Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value.$2, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)), Text(value.$1, style: const TextStyle(fontSize: 10, color: AwiColors.muted))]))]))),
    ]);
  });
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action, this.onTap});
  final String title; final String? action; final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 10), child: Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))), if (action != null) TextButton(onPressed: onTap, child: Text(action!))]));
}

class _CaseRow extends StatelessWidget {
  const _CaseRow({required this.item});
  final AwiCase item;
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(backgroundColor: AwiColors.blue.withValues(alpha: 0.12), child: const Icon(Icons.assignment_outlined, color: AwiColors.blue, size: 19)), title: Text('${item.id} · ${item.title}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), subtitle: Text('${item.department} · ${item.priority}', style: const TextStyle(fontSize: 10, color: AwiColors.muted)), trailing: _StatusTag(item.status.label));
}

class _StatusTag extends StatelessWidget {
  const _StatusTag(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: AwiColors.amber.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)), child: Text(label, style: const TextStyle(color: AwiColors.amber, fontSize: 9)));
}

class _Alert extends StatelessWidget {
  const _Alert({required this.title, required this.detail, required this.level, required this.icon});
  final String title, detail, level; final IconData icon;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(leading: Icon(icon, color: level == 'CRITICAL' ? AwiColors.red : AwiColors.amber), title: Text(title), subtitle: Text(detail), trailing: Text(level, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: level == 'CRITICAL' ? AwiColors.red : AwiColors.amber))));
}
