// File: lib/screens/safety_tips_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class SafetyTipsScreen extends StatefulWidget {
  const SafetyTipsScreen({super.key});
  @override
  State<SafetyTipsScreen> createState() => _SafetyTipsScreenState();
}

class _SafetyTipsScreenState extends State<SafetyTipsScreen> {
  late Future<List<SafetyTip>> _future;
  @override
  void initState() { super.initState(); _future = ApiService.fetchSafetyTips(); }

  static const _tips = [
    {'icon': Icons.report_problem_outlined, 'color': 0xFFFF3B5C,
     'title': 'Report Immediately',
     'body': 'Report issues as soon as you notice them. Quick reporting helps officials respond faster and prevents accidents.'},
    {'icon': Icons.camera_alt_outlined,     'color': 0xFF0A84FF,
     'title': 'Include Photos',
     'body': 'Attach a photo to your report whenever possible. Visual evidence helps officials understand the severity of the issue.'},
    {'icon': Icons.location_on_outlined,    'color': 0xFF00E5A0,
     'title': 'Be Specific with Location',
     'body': 'Provide exact landmarks such as "near the school gate" or "corner of Rizal St." to help responders find the issue quickly.'},
    {'icon': Icons.sync_outlined,           'color': 0xFFFFAB00,
     'title': 'Follow Up',
     'body': 'Check your report status regularly. If an issue remains unresolved, re-submit with updated information.'},
    {'icon': Icons.people_outline,          'color': 0xFF00D4FF,
     'title': 'Community Cooperation',
     'body': 'Encourage neighbors to use Safe Sphere. More reports increase the priority of recurring issues.'},
  ];

  @override
  Widget build(BuildContext context) {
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
        title: Text('Safety Tips',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 16)),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFF0D2137)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Hero banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF001030), Color(0xFF002060)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF0A84FF).withOpacity(0.2)),
            ),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A84FF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF0A84FF).withOpacity(0.3)),
                ),
                child: const Icon(Icons.shield_outlined, color: Color(0xFF0A84FF), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Stay Safe', style: GoogleFonts.montserrat(
                  fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 3),
                Text('Follow these tips to help keep your community safe and well-maintained.',
                  style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF5A7FA0), height: 1.5)),
              ])),
            ]),
          ),
          const SizedBox(height: 22),

          _sectionLabel('Reporting Tips'),
          const SizedBox(height: 10),

          // Static tips
          ..._tips.map((t) {
            final color = Color(t['color'] as int);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF060F1A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.15)),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.2)),
                  ),
                  child: Icon(t['icon'] as IconData, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t['title'] as String, style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white)),
                  const SizedBox(height: 5),
                  Text(t['body'] as String, style: GoogleFonts.montserrat(
                    fontSize: 12, color: const Color(0xFF3A5A78), height: 1.55)),
                ])),
              ]),
            );
          }),

          const SizedBox(height: 22),
          _sectionLabel('Live Updates from API'),
          const SizedBox(height: 10),

          FutureBuilder<List<SafetyTip>>(
            future: _future,
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF060F1A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF0D2137)),
                  ),
                  child: Center(child: SizedBox(width: 24, height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: const Color(0xFF0A84FF),
                      backgroundColor: const Color(0xFF0D2137)))),
                );
              }
              if (snap.hasError) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3B5C).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFF3B5C).withOpacity(0.15)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.cloud_off_rounded, color: Color(0xFFFF3B5C), size: 18),
                    const SizedBox(width: 10),
                    Text('Could not load live data.',
                      style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFFFF3B5C))),
                  ]),
                );
              }
              return Column(
                children: snap.data!.take(5).map((t) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF060F1A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF0D2137)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.article_outlined, color: Color(0xFF00D4FF), size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.title, style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w700, fontSize: 12, color: Colors.white),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text(t.body, style: GoogleFonts.montserrat(
                        fontSize: 11, color: const Color(0xFF3A5A78)),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    ])),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFF1A3A5C), size: 18),
                  ]),
                )).toList(),
              );
            },
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String t) => Text(t.toUpperCase(),
    style: GoogleFonts.montserrat(fontSize: 10, fontWeight: FontWeight.w700,
      color: const Color(0xFF3A5A78), letterSpacing: 1.2));
}