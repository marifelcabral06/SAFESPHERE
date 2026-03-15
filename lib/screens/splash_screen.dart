// File: lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _splitCtrl;
  late final AnimationController _contentCtrl;
  late final AnimationController _exitCtrl;
  late final Animation<double> _topPanel;
  late final Animation<double> _botPanel;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _textFade;
  late final Animation<double> _textY;
  late final Animation<double> _exitOpacity;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _splitCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _topPanel  = Tween<double>(begin: 0, end: -1)
        .animate(CurvedAnimation(parent: _splitCtrl, curve: Curves.easeInOutQuart));
    _botPanel  = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _splitCtrl, curve: Curves.easeInOutQuart));

    _contentCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _logoFade  = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _contentCtrl, curve: const Interval(0.0, 0.55, curve: Curves.easeOut)));
    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
        CurvedAnimation(parent: _contentCtrl, curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack)));
    _textFade  = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _contentCtrl, curve: const Interval(0.5, 1.0, curve: Curves.easeOut)));
    _textY     = Tween<double>(begin: 14, end: 0).animate(
        CurvedAnimation(parent: _contentCtrl, curve: const Interval(0.5, 1.0, curve: Curves.easeOut)));

    _exitCtrl    = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _exitOpacity = Tween<double>(begin: 1, end: 0)
        .animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn));

    _play();
  }

  Future<void> _play() async {
    await Future.delayed(const Duration(milliseconds: 250));
    await _splitCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 150));
    await _contentCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1600));
    await _exitCtrl.forward();
    if (!mounted) return;
    Navigator.pushReplacement(context, PageRouteBuilder(
      pageBuilder: (_, __, ___) => const LoginScreen(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 380),
    ));
  }

  @override
  void dispose() {
    _splitCtrl.dispose(); _contentCtrl.dispose(); _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final half = size.height / 2;

    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      body: FadeTransition(
        opacity: _exitOpacity,
        child: Stack(children: [

          // TOP panel — slides up
          AnimatedBuilder(
            animation: _topPanel,
            builder: (_, __) => Transform.translate(
              offset: Offset(0, _topPanel.value * half),
              child: Container(width: size.width, height: half + 1,
                color: const Color(0xFF030912)),
            ),
          ),

          // BOTTOM panel — slides down
          AnimatedBuilder(
            animation: _botPanel,
            builder: (_, __) => Align(
              alignment: Alignment.bottomCenter,
              child: Transform.translate(
                offset: Offset(0, _botPanel.value * half),
                child: Container(width: size.width, height: half + 1,
                  color: const Color(0xFF030912)),
              ),
            ),
          ),

          // LOGO — no white box, no circle, pure transparent image
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AnimatedBuilder(
                animation: _contentCtrl,
                builder: (_, __) => FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: SizedBox(
                      width: 120, height: 120,
                      child: Image.asset(
                        'assets/images/safe_sphere_logo.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              AnimatedBuilder(
                animation: _contentCtrl,
                builder: (_, __) => Transform.translate(
                  offset: Offset(0, _textY.value),
                  child: FadeTransition(
                    opacity: _textFade,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('Your world. Safer.',
                        style: GoogleFonts.montserrat(
                          fontSize: 28, fontWeight: FontWeight.w800,
                          color: Colors.white, letterSpacing: 0.3)),
                      const SizedBox(height: 6),
                      Text( '',
                        style: GoogleFonts.montserrat(
                          fontSize: 13, color: Colors.white38,
                          fontWeight: FontWeight.w400)),
                    ]),
                  ),
                ),
              ),
            ]),
          ),

          // Tiny spinner at bottom
          AnimatedBuilder(
            animation: _contentCtrl,
            builder: (_, __) => Align(
              alignment: Alignment.bottomCenter,
              child: FadeTransition(
                opacity: _textFade,
                child: const Padding(
                  padding: EdgeInsets.only(bottom: 50),
                  child: SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5, color: Colors.white24)),
                ),
              ),
            ),
          ),

        ]),
      ),
    );
  }
}