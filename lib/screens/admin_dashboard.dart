import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../store/report_store.dart';
import '../models/report.dart';
import '../widgets/report_card.dart';
import '../services/api_service.dart';
import 'admin_report_detail_screen.dart';
import 'login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  final _store = ReportStore();
  final _searchCtrl = TextEditingController();
  String _query = '';
  late TabController _tabs;

  @override
  void initState() { super.initState(); _store.addListener(_r); _tabs = TabController(length: 2, vsync: this); }
  void _r() => setState(() {});
  @override
  void dispose() { _store.removeListener(_r); _searchCtrl.dispose(); _tabs.dispose(); super.dispose(); }

  List<Report> get _filtered {
    var list = _store.reports.toList();
    if (_query.isNotEmpty) list = list.where((r) => r.title.toLowerCase().contains(_query.toLowerCase()) || r.location.toLowerCase().contains(_query.toLowerCase())).toList();
    return list;
  }

  void _fetchApi() async {
    showDialog(context: context, barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppTheme.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary, backgroundColor: AppTheme.border),
            const SizedBox(height: 16),
            Text('Fetching from REST API...', style: GoogleFonts.montserrat(fontSize: 13, color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Text('jsonplaceholder.typicode.com/posts', style: GoogleFonts.montserrat(fontSize: 10, color: AppTheme.textSecondary)),
          ])),
      ));
    try {
      final reports = await ApiService.fetchApiReports(limit: 3);
      Navigator.pop(context);
      for (final r in reports) { _store.addReport(r); }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${reports.length} reports loaded from API!', style: GoogleFonts.montserrat()),
        backgroundColor: AppTheme.success));
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('API Error: $e', style: GoogleFonts.montserrat()), backgroundColor: AppTheme.danger));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Row(children: [
          const Icon(Icons.admin_panel_settings_outlined, size: 20, color: AppTheme.primary),
          const SizedBox(width: 8),
          Text('Admin Panel', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 16)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.cloud_download_outlined, color: AppTheme.accent), onPressed: _fetchApi, tooltip: 'Fetch from API'),
          IconButton(icon: const Icon(Icons.logout_outlined, color: AppTheme.textSecondary), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()))),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
            child: TabBar(
              controller: _tabs,
              indicatorColor: AppTheme.primary,
              indicatorWeight: 2,
              labelStyle: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: GoogleFonts.montserrat(fontWeight: FontWeight.w400, fontSize: 13),
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.textSecondary,
              tabs: const [Tab(text: 'Reports'), Tab(text: 'Analytics')],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          Column(children: [
            Container(
              color: AppTheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: TextField(
                controller: _searchCtrl,
                style: GoogleFonts.montserrat(color: AppTheme.textPrimary, fontSize: 14),
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(hintText: 'Search by title or location...', prefixIcon: Icon(Icons.search_outlined, color: AppTheme.textSecondary)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(alignment: Alignment.centerLeft,
                child: Text('${_filtered.length} report(s)', style: GoogleFonts.montserrat(fontSize: 11, color: AppTheme.textSecondary))),
            ),
            Expanded(
              child: _filtered.isEmpty
                ? Center(child: Text('No reports found.', style: GoogleFonts.montserrat(color: AppTheme.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => ReportCard(report: _filtered[i],
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminReportDetailScreen(report: _filtered[i])))),
                  ),
            ),
          ]),
          _AnalyticsTab(store: _store),
        ],
      ),
    );
  }
}

class _AnalyticsTab extends StatelessWidget {
  final ReportStore store;
  const _AnalyticsTab({required this.store});
  @override
  Widget build(BuildContext context) {
    final total = store.reports.length;
    final resolved = store.resolvedCount;
    final cats = <String, int>{};
    for (final r in store.reports) { cats[r.category] = (cats[r.category] ?? 0) + 1; }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(children: [
            _bigStat('Total', total, Icons.bar_chart_outlined, AppTheme.primary),
            const SizedBox(width: 10),
            _bigStat('Resolved', resolved, Icons.check_circle_outline, AppTheme.success),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            _bigStat('Pending', store.pendingCount, Icons.hourglass_empty_outlined, AppTheme.warning),
            const SizedBox(width: 10),
            _bigStat('In Progress', store.inProgressCount, Icons.sync_outlined, AppTheme.info),
          ]),
          const SizedBox(height: 16),
          _card('Resolution Rate', Column(children: [
            ClipRRect(borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total > 0 ? resolved / total : 0, minHeight: 12,
                backgroundColor: AppTheme.border,
                valueColor: const AlwaysStoppedAnimation(AppTheme.success),
              )),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft,
              child: Text('${total > 0 ? (resolved / total * 100).toStringAsFixed(0) : 0}% resolved',
                style: GoogleFonts.montserrat(fontSize: 12, color: AppTheme.textSecondary))),
          ])),
          const SizedBox(height: 12),
          _card('Reports by Category', Column(
            children: cats.entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                SizedBox(width: 90, child: Text(e.key, style: GoogleFonts.montserrat(fontSize: 11, color: AppTheme.textSecondary))),
                Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: total > 0 ? (e.value / total).clamp(0.0, 1.0) : 0, minHeight: 10,
                    backgroundColor: AppTheme.border, valueColor: const AlwaysStoppedAnimation(AppTheme.primary)))),
                const SizedBox(width: 8),
                Text('${e.value}', style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              ]),
            )).toList(),
          )),
        ],
      ),
    );
  }

  Widget _bigStat(String label, int count, IconData icon, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.surfaceCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text('$count', style: GoogleFonts.montserrat(fontSize: 28, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: GoogleFonts.montserrat(fontSize: 11, color: AppTheme.textSecondary)),
      ]),
    ),
  );

  Widget _card(String title, Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF060F1A),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF0D2137)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white)),
      const SizedBox(height: 12),
      child,
    ]),
  );
}