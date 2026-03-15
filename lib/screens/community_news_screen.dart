// File: lib/screens/community_news_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class CommunityNewsScreen extends StatefulWidget {
  final bool standalone;
  const CommunityNewsScreen({super.key, this.standalone = true});
  @override
  State<CommunityNewsScreen> createState() => _CommunityNewsScreenState();
}

class _CommunityNewsScreenState extends State<CommunityNewsScreen> {
  late Future<List<SafetyTip>> _future;
  @override
  void initState() { super.initState(); _future = ApiService.fetchSafetyTips(); }
  void _retry() => setState(() => _future = ApiService.fetchSafetyTips());

  @override
  Widget build(BuildContext context) {
    final body = Column(children: [
      // Header
      Container(
        color: const Color(0xFF060F1A),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Community News',
              style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            GestureDetector(
              onTap: _retry,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A84FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF0A84FF).withOpacity(0.2)),
                ),
                child: Row(children: [
                  const Icon(Icons.refresh_rounded, size: 14, color: Color(0xFF0A84FF)),
                  const SizedBox(width: 6),
                  Text('Refresh', style: GoogleFonts.montserrat(fontSize: 11,
                    fontWeight: FontWeight.w600, color: const Color(0xFF0A84FF))),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Container(width: 8, height: 8,
              decoration: const BoxDecoration(color: Color(0xFF00E5A0), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text('Live via jsonplaceholder.typicode.com',
              style: GoogleFonts.montserrat(fontSize: 10, color: const Color(0xFF3A5A78))),
          ]),
        ]),
      ),
      const Divider(height: 1, color: Color(0xFF0D2137)),

      Expanded(
        child: FutureBuilder<List<SafetyTip>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(width: 32, height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: const Color(0xFF0A84FF),
                    backgroundColor: const Color(0xFF0D2137))),
                const SizedBox(height: 14),
                Text('Loading from API...',
                  style: GoogleFonts.montserrat(color: const Color(0xFF3A5A78), fontSize: 13)),
              ]));
            }
            if (snap.hasError) {
              return Center(child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.cloud_off_rounded, size: 56, color: Color(0xFF0D2137)),
                  const SizedBox(height: 14),
                  Text('Could not load news', style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 6),
                  Text('Check your connection and try again.',
                    style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF3A5A78)),
                    textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text('Try Again', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A84FF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ]),
              ));
            }
            final items = snap.data!;
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final item = items[i];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF060F1A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF0D2137)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A84FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF0A84FF).withOpacity(0.2)),
                      ),
                      child: const Icon(Icons.article_outlined, color: Color(0xFF0A84FF), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.title,
                        style: GoogleFonts.montserrat(fontWeight: FontWeight.w700,
                          fontSize: 13, color: Colors.white),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 5),
                      Text(item.body,
                        style: GoogleFonts.montserrat(fontSize: 12,
                          color: const Color(0xFF3A5A78), height: 1.5),
                        maxLines: 3, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D4FF).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('API Source',
                          style: GoogleFonts.montserrat(fontSize: 9,
                            fontWeight: FontWeight.w700, color: const Color(0xFF00D4FF))),
                      ),
                    ])),
                  ]),
                );
              },
            );
          },
        ),
      ),
    ]);

    if (!widget.standalone) return body;
    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      appBar: AppBar(
        backgroundColor: const Color(0xFF060F1A),
        title: Text('Community News', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, color: Colors.white)),
        elevation: 0,
      ),
      body: body,
    );
  }
}