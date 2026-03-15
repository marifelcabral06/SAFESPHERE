// File: lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../store/report_store.dart';
import '../models/report.dart';
import 'user_dashboard.dart';
import 'create_report_screen.dart';
import 'community_news_screen.dart';
import 'safety_tips_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = ReportStore();
  int _tab = 0;

  @override
  void initState() { super.initState(); _store.addListener(_r); }
  void _r() => setState(() {});
  @override
  void dispose() { _store.removeListener(_r); super.dispose(); }

  // ✅ FIXED: Single _navIcon function using Image.asset with colorBlendMode
Widget _navIcon(String asset, bool selected) {
  return Opacity(
    opacity: selected ? 1.0 : 0.35,
    child: Image.asset(
      asset,
      width: 24,
      height: 24,
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    final screens = [
      _HomeTab(store: _store),
      const UserDashboard(standalone: false),
      const CommunityNewsScreen(standalone: false),
      const ProfileScreen(standalone: false),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      body: screens[_tab],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF060F1A),
          border: Border(top: BorderSide(color: Color(0xFF0D2137), width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Colors.transparent,
          indicatorColor: AppTheme.primary.withOpacity(0.12),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: _navIcon('assets/icons/ic_tips.png', false),
              selectedIcon: _navIcon('assets/icons/ic_tips.png', true),
              label: 'Home'),
            NavigationDestination(
              icon: _navIcon('assets/icons/ic_report.png', false),
              selectedIcon: _navIcon('assets/icons/ic_report.png', true),
              label: 'Reports'),
            NavigationDestination(
              icon: _navIcon('assets/icons/ic_news.png', false),
              selectedIcon: _navIcon('assets/icons/ic_news.png', true),
              label: 'News'),
            NavigationDestination(
              icon: _navIcon('assets/icons/ic_profile.png', false),
              selectedIcon: _navIcon('assets/icons/ic_profile.png', true),
              label: 'Profile'),
          ],
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppTheme.primary : const Color(0xFF3A5A78));
          }),
        ),
      ),
      floatingActionButton: _tab == 1
        ? FloatingActionButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateReportScreen())),
            backgroundColor: AppTheme.primary,
            elevation: 4,
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          )
        : null,
    );
  }
}

// ═══════════════════════════════════════
// HOME TAB
// ═══════════════════════════════════════
class _HomeTab extends StatelessWidget {
  final ReportStore store;
  const _HomeTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final recent = store.reports.take(3).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      body: CustomScrollView(
        slivers: [
          // ── APP BAR with gradient overlay, no wrong image ──
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF060F1A),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Color(0xFF3A5A78), size: 20),
                onPressed: () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen())),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
              title: Text('Safe Sphere',
                style: GoogleFonts.montserrat(
                  fontSize: 18, fontWeight: FontWeight.w800,
                  color: Colors.white, letterSpacing: 0.3)),
              background: Stack(fit: StackFit.expand, children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF001030), Color(0xFF002060), Color(0xFF0A3080)],
                    ),
                  ),
                ),
                CustomPaint(painter: _MeshPainter()),
                Positioned(
                  bottom: 0, left: 0, right: 0, height: 60,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter, end: Alignment.topCenter,
                        colors: [Color(0xFF030912), Colors.transparent]),
                    ),
                  ),
                ),
              ]),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // ── Welcome banner ──────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primary.withOpacity(0.15), AppTheme.primary.withOpacity(0.05)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                  ),
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                      ),
                      child: const Icon(Icons.shield_outlined, color: AppTheme.primary, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Welcome, Resident!',
                        style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text('Keep your community safe by reporting issues.',
                        style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF5A7FA0))),
                    ])),
                  ]),
                ),
                const SizedBox(height: 24),

                // ── Community Overview ──────────────────────
                _sectionTitle('Community Overview'),
                const SizedBox(height: 10),
                Row(children: [
                  _StatCard(label: 'Pending', count: store.pendingCount,
                    color: const Color(0xFFFFAB00), icon: Icons.hourglass_top_rounded),
                  const SizedBox(width: 10),
                  _StatCard(label: 'In Progress', count: store.inProgressCount,
                    color: const Color(0xFF00D4FF), icon: Icons.sync_rounded),
                  const SizedBox(width: 10),
                  _StatCard(label: 'Resolved', count: store.resolvedCount,
                    color: const Color(0xFF00E5A0), icon: Icons.check_circle_rounded),
                ]),
                const SizedBox(height: 24),

                // ── Quick Actions ───────────────────────────
                _sectionTitle('Quick Actions'),
                const SizedBox(height: 10),
                Row(children: [
                  _QuickCard(
                    label: 'Report Issue',
                    icon: Icons.add_circle_outline_rounded,
                    color: AppTheme.primary,
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CreateReportScreen())),
                  ),
                  const SizedBox(width: 10),
                  _QuickCard(
                    label: 'Safety Tips',
                    icon: Icons.lightbulb_outline_rounded,
                    color: const Color(0xFFFFAB00),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SafetyTipsScreen())),
                  ),
                  const SizedBox(width: 10),
                  _QuickCard(
                    label: 'Community',
                    icon: Icons.newspaper_rounded,
                    color: const Color(0xFF00D4FF),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CommunityNewsScreen())),
                  ),
                ]),
                const SizedBox(height: 24),

                // ── Issue Categories ────────────────────────
                _sectionTitle('Issue Categories'),
                const SizedBox(height: 10),
              ]),
            ),
          ),

          // Category horizontal scroll
          SliverToBoxAdapter(
            child: SizedBox(
              height: 140,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: const [
                  _CatCard(label: 'Streetlight', asset: 'assets/images/broken_streetlight.png', color: Color(0xFFFFAB00), icon: Icons.light_mode_outlined),
                  _CatCard(label: 'Pothole',     asset: 'assets/images/pothole.png',             color: Color(0xFF8D6E63), icon: Icons.warning_amber_rounded),
                  _CatCard(label: 'Garbage',     asset: 'assets/images/garbage.png',             color: Color(0xFF00E5A0), icon: Icons.delete_outline_rounded),
                  _CatCard(label: 'Sidewalk',    asset: 'assets/images/sidewalk.png',            color: Color(0xFF0A84FF), icon: Icons.directions_walk_rounded),
                  _CatCard(label: 'Flooding',    asset: 'assets/images/flooding.png',            color: Color(0xFF00D4FF), icon: Icons.water_drop_outlined),
                  _CatCard(label: 'Community',   asset: 'assets/images/community.png',           color: Color(0xFF9C6FFF), icon: Icons.people_outline_rounded),
                ],
              ),
            ),
          ),

          // Recent Reports header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Recent Reports'),
                  GestureDetector(
                    onTap: () {},
                    child: Text('See All',
                      style: GoogleFonts.montserrat(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),

          // Recent report cards
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _RecentCard(report: recent[i]),
              childCount: recent.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  static Widget _sectionTitle(String t) => Text(t,
    style: GoogleFonts.montserrat(fontSize: 13, fontWeight: FontWeight.w700,
      color: Colors.white, letterSpacing: 0.2));
}

// ── Stat Card ───────────────────────────────
class _StatCard extends StatelessWidget {
  final String label; final int count; final Color color; final IconData icon;
  const _StatCard({required this.label, required this.count, required this.color, required this.icon});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF060F1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text('$count', style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.montserrat(fontSize: 9, fontWeight: FontWeight.w600,
          color: const Color(0xFF3A5A78)), textAlign: TextAlign.center),
      ]),
    ),
  );
}

// ── Quick Action Card ───────────────────────
class _QuickCard extends StatelessWidget {
  final String label; final IconData icon; final Color color; final VoidCallback onTap;
  const _QuickCard({required this.label, required this.icon, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF060F1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF0D2137)),
        ),
        child: Column(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1), shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.montserrat(fontSize: 10, fontWeight: FontWeight.w600,
            color: const Color(0xFF5A7FA0)), textAlign: TextAlign.center),
        ]),
      ),
    ),
  );
}

// ── Category Card ───────────────────────────
class _CatCard extends StatelessWidget {
  final String label, asset; final Color color; final IconData icon;
  const _CatCard({required this.label, required this.asset, required this.color, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    width: 105, margin: const EdgeInsets.only(right: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(fit: StackFit.expand, children: [
      Image(image: AssetImage(asset), fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(color: color.withOpacity(0.08))),
      Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withOpacity(0.82)],
            stops: const [0.35, 1.0],
          ),
        ),
      ),
      Positioned(bottom: 0, left: 0, right: 0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10)),
          ]),
        ),
      ),
    ]),
  );
}

// ── Recent Report Card ──────────────────────
class _RecentCard extends StatelessWidget {
  final Report report;
  const _RecentCard({required this.report});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF060F1A),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF0D2137)),
    ),
    child: Row(children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: report.categoryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: report.categoryColor.withOpacity(0.25)),
        ),
        child: Icon(report.categoryIcon, color: report.categoryColor, size: 22),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(report.title,
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white),
          maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 3),
        Row(children: [
          const Icon(Icons.location_on_outlined, size: 11, color: Color(0xFF3A5A78)),
          const SizedBox(width: 3),
          Expanded(child: Text(report.location,
            style: GoogleFonts.montserrat(fontSize: 10, color: const Color(0xFF3A5A78)),
            overflow: TextOverflow.ellipsis)),
        ]),
      ])),
      const SizedBox(width: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: report.statusColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: report.statusColor.withOpacity(0.3)),
        ),
        child: Text(report.statusLabel,
          style: GoogleFonts.montserrat(fontSize: 9, fontWeight: FontWeight.w700, color: report.statusColor)),
      ),
    ]),
  );
}

// ── Mesh painter for hero ───────────────────
class _MeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withOpacity(0.04)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }
  @override bool shouldRepaint(_) => false;
}