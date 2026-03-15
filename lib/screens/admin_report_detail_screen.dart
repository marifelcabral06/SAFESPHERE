// File: lib/screens/admin_report_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/report.dart';
import '../store/report_store.dart';

class AdminReportDetailScreen extends StatefulWidget {
  final Report report;
  const AdminReportDetailScreen({super.key, required this.report});
  @override
  State<AdminReportDetailScreen> createState() => _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  final _store = ReportStore();
  late ReportStatus _status;

  @override
  void initState() { super.initState(); _status = widget.report.status; }

  void _save() {
    _store.updateStatus(widget.report.id, _status);
    widget.report.status = _status;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Status updated to ${widget.report.statusLabel}',
        style: GoogleFonts.montserrat(fontSize: 13)),
      backgroundColor: const Color(0xFF00E5A0),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
    setState(() {});
  }

  void _delete() => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF060F1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFF0D2137)),
      ),
      title: Text('Delete Report', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: Colors.white)),
      content: Text('This cannot be undone. The report will be permanently removed.',
        style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF3A5A78))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: GoogleFonts.montserrat(color: const Color(0xFF3A5A78)))),
        ElevatedButton(
          onPressed: () {
            _store.deleteReport(widget.report.id);
            Navigator.pop(context);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF3B5C),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: Text('Delete', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, color: Colors.white))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final statusDefs = [
      {'status': ReportStatus.pending,    'label': 'Pending',     'color': const Color(0xFFFFAB00), 'icon': Icons.hourglass_top_rounded},
      {'status': ReportStatus.inProgress, 'label': 'In Progress', 'color': const Color(0xFF00D4FF), 'icon': Icons.sync_rounded},
      {'status': ReportStatus.resolved,   'label': 'Resolved',    'color': const Color(0xFF00E5A0), 'icon': Icons.check_circle_rounded},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      appBar: AppBar(
        backgroundColor: const Color(0xFF060F1A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Report Details',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF3B5C), size: 20),
            onPressed: _delete),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFF0D2137)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Report header card ──────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.report.categoryColor.withOpacity(0.12),
                  const Color(0xFF060F1A),
                ],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: widget.report.categoryColor.withOpacity(0.2)),
            ),
            padding: const EdgeInsets.all(18),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: widget.report.categoryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: widget.report.categoryColor.withOpacity(0.3)),
                ),
                child: Icon(widget.report.categoryIcon, color: widget.report.categoryColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: widget.report.categoryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(widget.report.category, style: GoogleFonts.montserrat(
                    fontSize: 10, fontWeight: FontWeight.w700, color: widget.report.categoryColor)),
                ),
                const SizedBox(height: 6),
                Text(widget.report.title, style: GoogleFonts.montserrat(
                  fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 8),
                _infoRow(Icons.location_on_outlined, widget.report.location),
                const SizedBox(height: 4),
                _infoRow(Icons.calendar_today_outlined,
                  DateFormat('MMM d, yyyy · h:mm a').format(widget.report.createdAt)),
                const SizedBox(height: 4),
                _infoRow(Icons.person_outline_rounded, widget.report.submittedBy),
              ])),
            ]),
          ),
          const SizedBox(height: 16),

          // ── Description ─────────────────────────
          _sectionCard('Description',
            Text(widget.report.description,
              style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF5A7FA0), height: 1.7))),
          const SizedBox(height: 16),

          // ── Update Status ───────────────────────
          Text('UPDATE STATUS', style: GoogleFonts.montserrat(
            fontSize: 10, fontWeight: FontWeight.w700,
            color: const Color(0xFF3A5A78), letterSpacing: 1.2)),
          const SizedBox(height: 10),

          ...statusDefs.map((s) {
            final st     = s['status'] as ReportStatus;
            final label  = s['label'] as String;
            final color  = s['color'] as Color;
            final icon   = s['icon'] as IconData;
            final active = _status == st;
            return GestureDetector(
              onTap: () => setState(() => _status = st),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: active ? color.withOpacity(0.08) : const Color(0xFF060F1A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active ? color : const Color(0xFF0D2137),
                    width: active ? 1.5 : 1),
                ),
                child: Row(children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: active ? color.withOpacity(0.12) : const Color(0xFF0D2137).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: active ? color : const Color(0xFF3A5A78), size: 18),
                  ),
                  const SizedBox(width: 14),
                  Text(label, style: GoogleFonts.montserrat(
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14, color: active ? color : const Color(0xFF3A5A78))),
                  const Spacer(),
                  if (active)
                    Container(
                      width: 22, height: 22,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      child: const Icon(Icons.check_rounded, color: Colors.white, size: 14)),
                ]),
              ),
            );
          }),

          const SizedBox(height: 20),

          // Save button
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A84FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.save_rounded, size: 18, color: Colors.white),
                const SizedBox(width: 10),
                Text('Save Status', style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
              ]),
            ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) => Row(children: [
    Icon(icon, size: 12, color: const Color(0xFF3A5A78)),
    const SizedBox(width: 6),
    Expanded(child: Text(text, style: GoogleFonts.montserrat(
      fontSize: 11, color: const Color(0xFF3A5A78)))),
  ]);

  Widget _sectionCard(String title, Widget child) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF060F1A),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF0D2137)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.montserrat(
        fontSize: 10, fontWeight: FontWeight.w700,
        color: const Color(0xFF3A5A78), letterSpacing: 0.5)),
      const SizedBox(height: 10),
      child,
    ]),
  );
}