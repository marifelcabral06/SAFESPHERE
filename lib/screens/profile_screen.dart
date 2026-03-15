// File: lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../store/report_store.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final bool standalone;
  const ProfileScreen({super.key, this.standalone = true});

  @override
  Widget build(BuildContext context) {
    final store = ReportStore();

    final body = SingleChildScrollView(
      child: Column(children: [

        // ── HEADER ─────────────────────────────────────────
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF001030), Color(0xFF002060), Color(0xFF0A3080)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 52, 24, 28),
          child: Column(children: [
            // Avatar
            Stack(children: [
              Container(
                width: 78, height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0A84FF).withOpacity(0.12),
                  border: Border.all(color: const Color(0xFF0A84FF).withOpacity(0.4), width: 2),
                ),
                child: const Icon(Icons.person_rounded, size: 40, color: Color(0xFF0A84FF)),
              ),
              Positioned(bottom: 0, right: 0,
                child: Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A84FF),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF001030), width: 2),
                  ),
                  child: const Icon(Icons.edit_rounded, size: 12, color: Colors.white),
                )),
            ]),
            const SizedBox(height: 14),
            Text('Resident User',
              style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 3),
            Text('resident@safesphere.ph',
              style: GoogleFonts.montserrat(fontSize: 12, color: Colors.white38)),
            const SizedBox(height: 20),

            // Stats row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _statItem('Total', store.reports.length),
                  _divider(),
                  _statItem('Resolved', store.resolvedCount),
                  _divider(),
                  _statItem('Pending', store.pendingCount),
                  _divider(),
                  _statItem('In Progress', store.inProgressCount),
                ],
              ),
            ),
          ]),
        ),

        // ── SETTINGS SECTIONS ───────────────────────────────
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            _sectionLabel('Account Settings'),
            _settingsGroup([
              _SettingItem(icon: Icons.person_outline_rounded,     label: 'Edit Profile',      sub: 'Update your personal information'),
              _SettingItem(icon: Icons.notifications_outlined,     label: 'Notifications',     sub: 'Manage notification preferences'),
              _SettingItem(icon: Icons.lock_outline_rounded,       label: 'Change Password',   sub: 'Update your account password'),
            ]),

            const SizedBox(height: 20),
            _sectionLabel('About'),
            _settingsGroup([
              _SettingItem(icon: Icons.info_outline_rounded,       label: 'About Safe Sphere', sub: 'Version 2.0.0'),
              _SettingItem(icon: Icons.shield_outlined,            label: 'Privacy Policy',    sub: 'Read our privacy policy'),
              _SettingItem(icon: Icons.help_outline_rounded,       label: 'Help & Support',    sub: 'Get help using the app'),
            ]),

            const SizedBox(height: 20),

            // Sign out button
            GestureDetector(
              onTap: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B5C).withOpacity(0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFF3B5C).withOpacity(0.22)),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.logout_rounded, color: Color(0xFFFF3B5C), size: 18),
                  const SizedBox(width: 10),
                  Text('Sign Out',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w700,
                      color: const Color(0xFFFF3B5C), fontSize: 14)),
                ]),
              ),
            ),

            const SizedBox(height: 10),
            Center(
              child: Text('Safe Sphere v2.0.0 · Holy Angel University',
                style: GoogleFonts.montserrat(fontSize: 10, color: Colors.white12)),
            ),
            const SizedBox(height: 30),
          ]),
        ),
      ]),
    );

    if (!standalone) return body;
    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      body: body,
    );
  }

  static Widget _statItem(String label, int value) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('$value',
        style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF0A84FF))),
      const SizedBox(height: 2),
      Text(label,
        style: GoogleFonts.montserrat(fontSize: 9, color: Colors.white38, fontWeight: FontWeight.w500)),
    ],
  );

  static Widget _divider() => Container(
    width: 1, height: 30, color: Colors.white.withOpacity(0.08));

  static Widget _sectionLabel(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(t.toUpperCase(),
      style: GoogleFonts.montserrat(
        fontSize: 10, fontWeight: FontWeight.w700,
        color: const Color(0xFF3A5A78), letterSpacing: 1.2)),
  );

  static Widget _settingsGroup(List<_SettingItem> items) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF060F1A),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF0D2137)),
    ),
    child: Column(
      children: List.generate(items.length, (i) {
        final item = items[i];
        final isLast = i == items.length - 1;
        return Container(
          decoration: BoxDecoration(
            border: isLast ? null : const Border(
              bottom: BorderSide(color: Color(0xFF0D2137))),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(i == 0 ? 14 : 0),
                topRight: Radius.circular(i == 0 ? 14 : 0),
                bottomLeft: Radius.circular(isLast ? 14 : 0),
                bottomRight: Radius.circular(isLast ? 14 : 0),
              ),
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A84FF).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.icon, color: const Color(0xFF0A84FF), size: 18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.label,
                      style: GoogleFonts.montserrat(fontWeight: FontWeight.w600,
                        fontSize: 13, color: Colors.white)),
                    const SizedBox(height: 1),
                    Text(item.sub,
                      style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF3A5A78))),
                  ])),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFF1A3A5C), size: 18),
                ]),
              ),
            ),
          ),
        );
      }),
    ),
  );
}

class _SettingItem {
  final IconData icon;
  final String label, sub;
  const _SettingItem({required this.icon, required this.label, required this.sub});
}