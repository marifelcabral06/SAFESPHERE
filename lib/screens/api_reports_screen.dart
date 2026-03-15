import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../models/report.dart';

class ApiReportsScreen extends StatefulWidget {
  const ApiReportsScreen({super.key});
  @override
  State<ApiReportsScreen> createState() => _ApiReportsScreenState();
}

class _ApiReportsScreenState extends State<ApiReportsScreen> {
  late Future<List<Report>> _future;
  @override
  void initState() { super.initState(); _future = ApiService.fetchApiReports(limit: 15); }
  void _retry() => setState(() => _future = ApiService.fetchApiReports(limit: 15));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('API Reports', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
        actions: [IconButton(icon: const Icon(Icons.refresh_outlined), onPressed: _retry)],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppTheme.surface,
            child: Row(children: [
              const Icon(Icons.api_outlined, color: AppTheme.accent, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text('GET https://jsonplaceholder.typicode.com/posts',
                style: GoogleFonts.montserrat(fontSize: 11, color: AppTheme.accent, fontWeight: FontWeight.w600))),
            ]),
          ),
          Expanded(
            child: FutureBuilder<List<Report>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary, backgroundColor: AppTheme.border),
                    const SizedBox(height: 14),
                    Text('Loading from REST API...', style: GoogleFonts.montserrat(color: AppTheme.textSecondary)),
                  ]));
                }
                if (snap.hasError) {
                  return Center(child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.cloud_off_outlined, size: 64, color: AppTheme.border),
                      const SizedBox(height: 16),
                      Text('Connection Error', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary)),
                      const SizedBox(height: 8),
                      Text('${snap.error}', style: GoogleFonts.montserrat(fontSize: 12, color: AppTheme.textSecondary), textAlign: TextAlign.center),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(onPressed: _retry, icon: const Icon(Icons.refresh_outlined), label: const Text('Retry')),
                    ]),
                  ));
                }
                final reports = snap.data!;
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 20),
                  itemCount: reports.length,
                  itemBuilder: (_, i) {
                    final r = reports[i];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(color: r.categoryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: r.categoryColor.withOpacity(0.25))),
                          child: Icon(r.categoryIcon, color: r.categoryColor, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(5), border: Border.all(color: AppTheme.accent.withOpacity(0.2))),
                              child: Text('API', style: GoogleFonts.montserrat(fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.accent))),
                            const SizedBox(width: 6),
                            Text(r.category, style: GoogleFonts.montserrat(fontSize: 10, color: AppTheme.textSecondary)),
                          ]),
                          const SizedBox(height: 4),
                          Text(r.title, style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text(r.description, style: GoogleFonts.montserrat(fontSize: 11, color: AppTheme.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Row(children: [
                            const Icon(Icons.location_on_outlined, size: 10, color: AppTheme.textSecondary),
                            const SizedBox(width: 3),
                            Text(r.location, style: GoogleFonts.montserrat(fontSize: 9, color: AppTheme.textSecondary.withOpacity(0.6))),
                          ]),
                        ])),
                      ]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}