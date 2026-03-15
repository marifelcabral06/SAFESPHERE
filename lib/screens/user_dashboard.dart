// File: lib/screens/user_dashboard.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../store/report_store.dart';
import '../models/report.dart';
import '../widgets/report_card.dart';
import 'create_report_screen.dart';
import 'user_report_detail_screen.dart';

class UserDashboard extends StatefulWidget {
  final bool standalone;
  const UserDashboard({super.key, this.standalone = true});
  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final _store = ReportStore();
  final _searchCtrl = TextEditingController();
  String _query = '', _sort = 'newest', _filter = 'All';

  @override
  void initState() { super.initState(); _store.addListener(_r); }
  void _r() => setState(() {});
  @override
  void dispose() { _store.removeListener(_r); _searchCtrl.dispose(); super.dispose(); }

  List<Report> get _filtered {
    var list = _store.reports.toList();
    if (_query.isNotEmpty) list = list.where((r) =>
      r.title.toLowerCase().contains(_query.toLowerCase()) ||
      r.location.toLowerCase().contains(_query.toLowerCase())).toList();
    if (_filter == 'Pending')     list = list.where((r) => r.status == ReportStatus.pending).toList();
    if (_filter == 'In Progress') list = list.where((r) => r.status == ReportStatus.inProgress).toList();
    if (_filter == 'Resolved')    list = list.where((r) => r.status == ReportStatus.resolved).toList();
    list.sort((a, b) => _sort == 'newest'
      ? b.createdAt.compareTo(a.createdAt)
      : a.createdAt.compareTo(b.createdAt));
    return list;
  }

  static const _filters = ['All', 'Pending', 'In Progress', 'Resolved'];
  static const _filterColors = {
    'All':         Color(0xFF0A84FF),
    'Pending':     Color(0xFFFFAB00),
    'In Progress': Color(0xFF00D4FF),
    'Resolved':    Color(0xFF00E5A0),
  };

  @override
  Widget build(BuildContext context) {
    final reports = _filtered;

    final body = Column(children: [
      // ── Top bar ──────────────────────────────────
      Container(
        color: const Color(0xFF060F1A),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF030912),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF0D2137)),
              ),
              child: TextField(
                controller: _searchCtrl,
                style: GoogleFonts.montserrat(fontSize: 13, color: Colors.white),
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search reports...',
                  hintStyle: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF2A4A68)),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF2A4A68), size: 18),
                  suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF2A4A68)),
                        onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); })
                    : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Sort button
          GestureDetector(
            onTap: () => setState(() => _sort = _sort == 'newest' ? 'oldest' : 'newest'),
            child: Container(
              height: 44, width: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF030912),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF0D2137)),
              ),
              child: Icon(
                _sort == 'newest' ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                color: const Color(0xFF0A84FF), size: 18),
            ),
          ),
        ]),
      ),

      // ── Filter chips ─────────────────────────────
      Container(
        color: const Color(0xFF060F1A),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filters.map((f) {
              final active = _filter == f;
              final color = _filterColors[f]!;
              return GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: active ? color.withOpacity(0.15) : const Color(0xFF030912),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: active ? color : const Color(0xFF0D2137)),
                  ),
                  child: Text(f,
                    style: GoogleFonts.montserrat(
                      fontSize: 11, fontWeight: FontWeight.w600,
                      color: active ? color : const Color(0xFF3A5A78))),
                ),
              );
            }).toList(),
          ),
        ),
      ),

      // ── Count ────────────────────────────────────
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          Text('${reports.length} report${reports.length == 1 ? '' : 's'}',
            style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF3A5A78))),
        ]),
      ),

      // ── List ─────────────────────────────────────
      Expanded(
        child: reports.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.inbox_rounded, size: 56, color: const Color(0xFF0D2137)),
              const SizedBox(height: 12),
              Text('No reports found',
                style: GoogleFonts.montserrat(color: const Color(0xFF3A5A78), fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('Try a different filter or search term',
                style: GoogleFonts.montserrat(color: const Color(0xFF1A3A5C), fontSize: 11)),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: reports.length,
              itemBuilder: (_, i) => ReportCard(
                report: reports[i],
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => UserReportDetailScreen(report: reports[i]))),
              ),
            ),
      ),
    ]);

    if (!widget.standalone) return body;
    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      appBar: AppBar(
        backgroundColor: const Color(0xFF060F1A),
        title: Text('My Reports', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, color: Colors.white)),
        elevation: 0,
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateReportScreen())),
        backgroundColor: const Color(0xFF0A84FF),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}