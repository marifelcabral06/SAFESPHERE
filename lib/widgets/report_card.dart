// File: lib/widgets/report_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/report.dart';

class ReportCard extends StatelessWidget {
  final Report report;
  final VoidCallback onTap;
  const ReportCard({super.key, required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF060F1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF0D2137)),
        ),
        child: Row(children: [
          // Icon box
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: report.categoryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: report.categoryColor.withOpacity(0.25)),
            ),
            child: Icon(report.categoryIcon, color: report.categoryColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Category chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: report.categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(report.category,
                  style: GoogleFonts.montserrat(fontSize: 9, fontWeight: FontWeight.w700,
                    color: report.categoryColor)),
              ),
              const SizedBox(height: 5),
              Text(report.title,
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white),
                maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 11, color: Color(0xFF3A5A78)),
                const SizedBox(width: 2),
                Expanded(child: Text(report.location,
                  style: GoogleFonts.montserrat(fontSize: 10, color: const Color(0xFF3A5A78)),
                  overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 7),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: report.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: report.statusColor.withOpacity(0.3)),
                  ),
                  child: Text(report.statusLabel,
                    style: GoogleFonts.montserrat(fontSize: 9, fontWeight: FontWeight.w700,
                      color: report.statusColor)),
                ),
                Text(DateFormat('MMM d, yyyy').format(report.createdAt),
                  style: GoogleFonts.montserrat(fontSize: 9, color: const Color(0xFF2A4A68))),
              ]),
            ]),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF1A3A5C), size: 20),
        ]),
      ),
    );
  }
}