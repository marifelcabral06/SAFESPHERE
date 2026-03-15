// File: lib/screens/user_report_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/report.dart';
import 'create_report_screen.dart';

class UserReportDetailScreen extends StatelessWidget {
  final Report report;
  const UserReportDetailScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      body: CustomScrollView(slivers: [

        // ── Header ──────────────────────────────────
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: const Color(0xFF060F1A),
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Color(0xFF0A84FF), size: 20),
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => CreateReportScreen(existing: report))),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
            title: Text(report.category,
              style: GoogleFonts.montserrat(fontSize: 13, fontWeight: FontWeight.w700,
                color: report.categoryColor)),
            background: Stack(fit: StackFit.expand, children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      report.categoryColor.withOpacity(0.2),
                      const Color(0xFF060F1A),
                    ],
                    begin: Alignment.topLeft, end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Center(child: Icon(report.categoryIcon,
                color: report.categoryColor.withOpacity(0.1), size: 120)),
              Positioned(bottom: 40, left: 16,
                child: Icon(report.categoryIcon, color: report.categoryColor.withOpacity(0.6), size: 52)),
            ]),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // Status + category chips
              Wrap(spacing: 8, children: [
                _chip(report.category, report.categoryColor),
                _chip(report.statusLabel, report.statusColor),
              ]),
              const SizedBox(height: 14),

              // Title
              Text(report.title,
                style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 12),

              // Meta info
              _infoRow(Icons.location_on_outlined, report.location),
              const SizedBox(height: 6),
              _infoRow(Icons.calendar_today_outlined,
                DateFormat('MMMM d, yyyy · h:mm a').format(report.createdAt)),
              const SizedBox(height: 6),
              _infoRow(Icons.person_outline_rounded, 'Submitted by ${report.submittedBy}'),
              const SizedBox(height: 20),

              // Description card
              _sectionCard('Description',
                Text(report.description,
                  style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF5A7FA0), height: 1.7))),
              const SizedBox(height: 14),

              // Status timeline
              _sectionCard('Status Timeline', _Timeline(status: report.status)),
              const SizedBox(height: 14),

              // Info note
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D4FF).withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF00D4FF).withOpacity(0.15)),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded, color: Color(0xFF00D4FF), size: 16),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    'Barangay officials will review and respond to your report.',
                    style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF00D4FF)))),
                ]),
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.3))),
    child: Text(label, style: GoogleFonts.montserrat(
      fontSize: 11, fontWeight: FontWeight.w700, color: color)),
  );

  Widget _infoRow(IconData icon, String text) => Row(children: [
    Icon(icon, size: 13, color: const Color(0xFF3A5A78)),
    const SizedBox(width: 7),
    Expanded(child: Text(text,
      style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF3A5A78)))),
  ]);

  Widget _sectionCard(String title, Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF060F1A),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF0D2137)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.montserrat(
        fontSize: 11, fontWeight: FontWeight.w700,
        color: const Color(0xFF3A5A78), letterSpacing: 0.5)),
      const SizedBox(height: 12),
      child,
    ]),
  );
}

class _Timeline extends StatelessWidget {
  final ReportStatus status;
  const _Timeline({required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = [
      {'label': 'Submitted',   'done': true},
      {'label': 'Under Review','done': status != ReportStatus.pending},
      {'label': 'In Progress', 'done': status == ReportStatus.inProgress || status == ReportStatus.resolved},
      {'label': 'Resolved',    'done': status == ReportStatus.resolved},
    ];
    return Column(
      children: List.generate(steps.length, (i) {
        final done = steps[i]['done'] as bool;
        final isLast = i == steps.length - 1;
        final color = done ? const Color(0xFF00E5A0) : const Color(0xFF0D2137);
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(
                color: done ? const Color(0xFF00E5A0).withOpacity(0.15) : const Color(0xFF060F1A),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: done ? const Icon(Icons.check_rounded, size: 12, color: Color(0xFF00E5A0)) : null,
            ),
            if (!isLast) Container(width: 2, height: 24,
              color: done ? const Color(0xFF00E5A0).withOpacity(0.3) : const Color(0xFF0D2137)),
          ]),
          const SizedBox(width: 14),
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(steps[i]['label'] as String,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                color: done ? Colors.white : const Color(0xFF3A5A78))),
          ),
        ]);
      }),
    );
  }
}