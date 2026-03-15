// File: lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';
import 'admin_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  bool _isAdmin = false;
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  late final AnimationController _ac;
  late final Animation<double> _fade;
  late final Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    _ac    = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade  = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _slide = Tween<double>(begin: 32, end: 0)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic));
    _ac.forward();
  }

  @override
  void dispose() {
    _ac.dispose(); _userCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() { _error = null; _loading = true; });
    await Future.delayed(const Duration(milliseconds: 500));
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();
    if (u.isEmpty || p.isEmpty) {
      setState(() { _error = 'Please fill in all fields.'; _loading = false; }); return;
    }
    if (_isAdmin) {
      if (u == 'admin' && p == 'admin123') {
        if (mounted) Navigator.pushReplacement(context, _route(const AdminDashboard()));
      } else { setState(() { _error = 'Invalid admin credentials.'; _loading = false; }); }
    } else {
      if (u == 'resident' && p == 'resident123') {
        if (mounted) Navigator.pushReplacement(context, _route(const HomeScreen()));
      } else { setState(() { _error = 'Incorrect username or password.'; _loading = false; }); }
    }
  }

  PageRoute _route(Widget page) => PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    transitionDuration: const Duration(milliseconds: 350),
  );

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final isWide  = screenW > 500;

    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      resizeToAvoidBottomInset: true,
      body: Stack(children: [

        // ── dot grid bg ──────────────────────────
        CustomPaint(painter: _DotPainter(), child: const SizedBox.expand()),

        // ── top-left glow ────────────────────────
        Positioned(top: -200, left: -150,
          child: Container(
            width: 450, height: 450,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                const Color(0xFF0A84FF).withOpacity(0.13),
                Colors.transparent,
              ]),
            ),
          ),
        ),

        // ── bottom-right glow ────────────────────
        Positioned(bottom: -160, right: -120,
          child: Container(
            width: 380, height: 380,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                const Color(0xFF00D4FF).withOpacity(0.07),
                Colors.transparent,
              ]),
            ),
          ),
        ),

        // ── content ──────────────────────────────
        SafeArea(
          child: AnimatedBuilder(
            animation: _ac,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, _slide.value),
              child: FadeTransition(opacity: _fade, child: child),
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? ((screenW - 420) / 2).clamp(24.0, 200.0) : 24,
                  vertical: 32,
                ),
                child: Column(children: [

                  // ── LOGO — no container, no background ──
                  SizedBox(
                    width: 84, height: 84,
                    child: Image.asset(
                      'assets/images/safe_sphere_logo.png',
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text('Safe Sphere',
                    style: GoogleFonts.montserrat(
                      fontSize: 26, fontWeight: FontWeight.w800,
                      color: Colors.white, letterSpacing: 0.2)),
                  const SizedBox(height: 4),
                  Text('Your world. Safer.',
                    style: GoogleFonts.montserrat(
                      fontSize: 13, color: Colors.white30)),
                  const SizedBox(height: 38),

                  // ── LOGIN CARD ───────────────────────────
                  Container(
                    width: isWide ? 420 : double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF060F1A),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF0D2137)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.55),
                          blurRadius: 52, offset: const Offset(0, 18)),
                        BoxShadow(
                          color: const Color(0xFF0A84FF).withOpacity(0.04),
                          blurRadius: 52),
                      ],
                    ),
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text('Sign In',
                          style: GoogleFonts.montserrat(
                            fontSize: 20, fontWeight: FontWeight.w800,
                            color: Colors.white)),
                        const SizedBox(height: 2),
                        Text('Enter your credentials to continue',
                          style: GoogleFonts.montserrat(
                            fontSize: 12, color: const Color(0xFF3A5A78))),
                        const SizedBox(height: 22),

                        // ── Role toggle ──────────────────────
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF030912),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: const Color(0xFF0D2137)),
                          ),
                          child: Row(children: [
                            _roleBtn('Resident', !_isAdmin, Icons.person_outline_rounded),
                            _roleBtn('Admin', _isAdmin, Icons.admin_panel_settings_outlined),
                          ]),
                        ),
                        const SizedBox(height: 22),

                        // ── Username ─────────────────────────
                        _label('Username'),
                        const SizedBox(height: 7),
                        _field(
                          ctrl: _userCtrl,
                          hint: _isAdmin ? 'admin' : 'resident',
                          icon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 16),

                        // ── Password ─────────────────────────
                        _label('Password'),
                        const SizedBox(height: 7),
                        _field(
                          ctrl: _passCtrl,
                          hint: '••••••••',
                          icon: Icons.lock_outline_rounded,
                          obscure: _obscure,
                          onSubmit: (_) => _login(),
                          trailing: GestureDetector(
                            onTap: () => setState(() => _obscure = !_obscure),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 14),
                              child: Icon(
                                _obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                                color: const Color(0xFF3A5A78), size: 18),
                            ),
                          ),
                        ),

                        // ── Error msg ────────────────────────
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF3B5C).withOpacity(0.07),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: const Color(0xFFFF3B5C).withOpacity(0.22)),
                            ),
                            child: Row(children: [
                              const Icon(Icons.error_outline_rounded,
                                color: Color(0xFFFF3B5C), size: 15),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_error!,
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  color: const Color(0xFFFF3B5C)))),
                            ]),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // ── Login button ─────────────────────
                        SizedBox(
                          width: double.infinity, height: 52,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0A84FF),
                              disabledBackgroundColor:
                                const Color(0xFF0A84FF).withOpacity(0.35),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13)),
                              elevation: 0,
                            ),
                            child: _loading
                              ? const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                              : Text('Login',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 15, fontWeight: FontWeight.w700,
                                    color: Colors.white, letterSpacing: 0.3)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Demo hint ────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.02),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF0D2137)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.info_outline_rounded,
                          size: 12, color: Color(0xFF1A3A5C)),
                        const SizedBox(width: 8),
                        Text(
                          'resident / resident123   ·   admin / admin123',
                          style: GoogleFonts.montserrat(
                            fontSize: 10.5, color: const Color(0xFF1A3A5C))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _roleBtn(String label, bool active, IconData icon) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() { _isAdmin = label == 'Admin'; _error = null; }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 190),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF0A84FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active ? [BoxShadow(
            color: const Color(0xFF0A84FF).withOpacity(0.28),
            blurRadius: 12, offset: const Offset(0, 3))] : [],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 15,
            color: active ? Colors.white : const Color(0xFF3A5A78)),
          const SizedBox(width: 7),
          Text(label, style: GoogleFonts.montserrat(
            fontSize: 13, fontWeight: FontWeight.w700,
            color: active ? Colors.white : const Color(0xFF3A5A78))),
        ]),
      ),
    ),
  );

  Widget _label(String t) => Text(t,
    style: GoogleFonts.montserrat(
      fontSize: 11, fontWeight: FontWeight.w600,
      color: const Color(0xFF3A5A78), letterSpacing: 0.3));

  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    bool obscure = false,
    void Function(String)? onSubmit,
    Widget? trailing,
  }) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF030912),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF0D2137)),
    ),
    child: TextField(
      controller: ctrl,
      obscureText: obscure,
      onSubmitted: onSubmit,
      style: GoogleFonts.montserrat(
        fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.montserrat(
          fontSize: 14, color: const Color(0xFF1A3A5C)),
        prefixIcon: Icon(icon, color: const Color(0xFF3A5A78), size: 18),
        suffixIcon: trailing,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 16),
      ),
    ),
  );
}

class _DotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF0A84FF).withOpacity(0.055);
    const step = 38.0;
    for (double x = step; x < size.width; x += step) {
      for (double y = step; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, p);
      }
    }
  }
  @override bool shouldRepaint(_) => false;
}