import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/customer/home_screen.dart';
import 'screens/owner/owner_home_screen.dart';

void main() {
  runApp(NammaKadaiApp());
}

class NammaKadaiApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NammaKadai',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF2E7D32),
          primary: Color(0xFF2E7D32),
        ),
        useMaterial3: true,
      ),
      home: SplashScreen(), // ← Splash first
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
//  SPLASH SCREEN
// ════════════════════════════════════════════════════════════════════════════════
class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    // Start animation after a tiny delay
    Future.delayed(Duration(milliseconds: 200), () => _ctrl.forward());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _getStarted() {
    HapticFeedback.mediumImpact();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => RoleSelectScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0), // matches image background
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                // ── Image fills the top portion ──────────────────────────────
                Expanded(
                  child: Image.asset(
                    'assets/images/splash.png',
                    fit: BoxFit.contain,
                    width: double.infinity,
                  ),
                ),

                // ── Bottom section ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 40),
                  child: Column(
                    children: [
                      // Tagline
                      Text(
                        'உங்கள் ஊர் கடை — இப்போது உங்கள் கையில்',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 32),

                      // Get Started button
                      GestureDetector(
                        onTap: _getStarted,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Color(0xFF2E7D32),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF2E7D32).withOpacity(0.35),
                                blurRadius: 16,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Get Started',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded,
                                  color: Colors.white, size: 20),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 16),

                      // Location pill
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_on,
                              size: 13, color: Colors.grey.shade400),
                          SizedBox(width: 4),
                          Text(
                            'Avadi, Tamil Nadu',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade400),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
//  ROLE SELECT SCREEN  (நீங்கள் யார்?)
// ════════════════════════════════════════════════════════════════════════════════
class RoleSelectScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🛒', style: TextStyle(fontSize: 72)),
              SizedBox(height: 16),
              Text('NammaKadai',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E7D32),
                      letterSpacing: 1)),
              SizedBox(height: 8),
              Text('உங்கள் ஊர் கடை — இப்போது உங்கள் கையில்',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  textAlign: TextAlign.center),
              SizedBox(height: 56),
              Text('நீங்கள் யார்?',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87)),
              SizedBox(height: 20),

              // Customer
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => CustomerHomeScreen())),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Color(0xFF2E7D32).withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 4))
                    ],
                  ),
                  child: Row(children: [
                    Text('🛍️', style: TextStyle(fontSize: 36)),
                    SizedBox(width: 16),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Customer',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700)),
                          Text('Order groceries from nearby shops',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                        ]),
                    Spacer(),
                    Icon(Icons.arrow_forward_ios,
                        color: Colors.white70, size: 18),
                  ]),
                ),
              ),

              SizedBox(height: 16),

              // Shop Owner
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => OwnerHomeScreen())),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: Color(0xFF2E7D32).withOpacity(0.4), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                          offset: Offset(0, 4))
                    ],
                  ),
                  child: Row(children: [
                    Text('🏪', style: TextStyle(fontSize: 36)),
                    SizedBox(width: 16),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Shop Owner',
                              style: TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700)),
                          Text('Manage your store & products',
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 13)),
                        ]),
                    Spacer(),
                    Icon(Icons.arrow_forward_ios,
                        color: Color(0xFF2E7D32), size: 18),
                  ]),
                ),
              ),

              SizedBox(height: 48),
              Text('📍 Avadi, Tamil Nadu',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
