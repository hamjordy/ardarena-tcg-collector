import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'collector_screen.dart';

const _supabaseUrl = 'https://xnxpzaaccasemqiytlih.supabase.co';
const _supabasePublishableKey = 'sb_publishable_pjq_DrRTVYnX0SKsZ22r3A_V_w0Hcwa';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: _supabaseUrl, publishableKey: _supabasePublishableKey);
  // Anonymous Auth provides a user JWT without requiring an account.
  try {
    if (Supabase.instance.client.auth.currentSession == null) {
      await Supabase.instance.client.auth.signInAnonymously();
    }
  } catch (error) {
    debugPrint('CardArena anonymous sign-in unavailable: $error');
  }
  runApp(const CardArenaCollectorApp());
}

class CardArenaCollectorApp extends StatelessWidget {
  const CardArenaCollectorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CardArena TCG Collector',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF9B6BFF),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF080B18),
    ),
    home: const CardArenaSplashScreen(),
  );
}

/// Animated branded entry screen shown before the collector dashboard.
class CardArenaSplashScreen extends StatefulWidget {
  const CardArenaSplashScreen({super.key});

  @override
  State<CardArenaSplashScreen> createState() => _CardArenaSplashScreenState();
}

class _CardArenaSplashScreenState extends State<CardArenaSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    Future<void>.delayed(const Duration(milliseconds: 2900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => const CollectorScreen(),
          transitionDuration: const Duration(milliseconds: 650),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            child: child,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AnimatedBuilder(
      animation: _glowController,
      builder: (context, _) {
        final pulse = 0.72 + (_glowController.value * 0.28);
        final rotation = (_glowController.value - 0.5) * 0.12;
        return Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.18),
                  radius: 1.12,
                  colors: [
                    Color(0xFF1D2452),
                    Color(0xFF10132D),
                    Color(0xFF050713),
                  ],
                  stops: [0, 0.48, 1],
                ),
              ),
            ),
            Positioned(
              top: -150,
              left: -100,
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6D42FF).withValues(alpha: 0.20 * pulse),
                      blurRadius: 110,
                      spreadRadius: 35,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -180,
              right: -100,
              child: Container(
                width: 390,
                height: 390,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF22BFFF).withValues(alpha: 0.16 * pulse),
                      blurRadius: 120,
                      spreadRadius: 30,
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: rotation,
                    child: Transform.scale(
                      scale: 0.96 + (_glowController.value * 0.04),
                      child: Container(
                        width: 190,
                        height: 190,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(42),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF56D8FF),
                              Color(0xFF9A5BFF),
                              Color(0xFFFFD66B),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7652FF).withValues(alpha: 0.42 * pulse),
                              blurRadius: 42,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(37),
                          child: Image.asset(
                            'assets/cardarena_icon.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 34),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: Color(0xFFF4F6FF),
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3.2,
                      ),
                      children: [
                        TextSpan(text: 'CARD'),
                        TextSpan(
                          text: 'ARENA',
                          style: TextStyle(color: Color(0xFF59D2FF)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'TCG COLLECTOR',
                    style: TextStyle(
                      color: Color(0xFF57D4FF),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 5.2,
                    ),
                  ),
                  const SizedBox(height: 42),
                  SizedBox(
                    width: 150,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        value: null,
                        backgroundColor: Colors.white.withValues(alpha: 0.10),
                        color: const Color(0xFF55D4FF),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'YOUR COLLECTION. YOUR ARENA.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 28,
              left: 0,
              right: 0,
              child: Text(
                'CARD COLLECTION EXPERIENCE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.28),
                  fontSize: 8,
                  letterSpacing: 2.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
