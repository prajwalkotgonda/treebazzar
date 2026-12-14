import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/tree_bazzar_provider.dart';
import 'admin/super_admin_dashboard_screen.dart';
import 'role_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _badgeSlideAnimation;
  late Animation<double> _badgeFadeAnimation;
  late Animation<double> _pulseAnimation;

  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // Main entrance animation (1800ms)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // Ambient breathing pulse for logo glow (1400ms)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.60, curve: Curves.easeOut),
      ),
    );

    _badgeSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.40, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _badgeFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.40, 0.85, curve: Curves.easeIn),
      ),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _mainController.forward();

    // Auto-navigate after a smooth 2.2 seconds total presentation
    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 350), () {
          _navigateToNextScreen();
        });
      }
    });
  }

  void _navigateToNextScreen() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);

    Widget destinationScreen;

    if (provider.hasRegisteredSeller && provider.savedSellerPhone != null) {
      // Restore seller session in background without trapping them on the dashboard
      provider.loginNurseryOwner(
        phone: provider.savedSellerPhone!,
        password: provider.savedSellerPassword ?? "1234",
      );
    }

    if (provider.isLoggedIn && provider.currentUser != null) {
      final user = provider.currentUser!;
      if (user.role == UserRole.superAdmin || user.isAdmin) {
        destinationScreen = const SuperAdminDashboardScreen();
      } else {
        destinationScreen = RoleSelectionScreen(
          autoShowLanguageDialog: !provider.hasSelectedInitialLanguage,
        );
      }
    } else {
      destinationScreen = RoleSelectionScreen(
        autoShowLanguageDialog: !provider.hasSelectedInitialLanguage,
      );
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, animation, secondaryAnimation) => destinationScreen,
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;

    return Scaffold(
      backgroundColor: const Color(0xFF0A1E14),
      body: GestureDetector(
        onTap: _navigateToNextScreen, // Tap anywhere to skip instantly
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Botanical Leaf Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/leaf_background.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFF0F2E1C),
                ),
              ),
            ),

            // 2. Deep Organic Gradient Overlay for High Contrast
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xEB0A1E14),
                      const Color(0xF20F2F1E),
                      const Color(0xF808160E),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            // 3. Subtle Ambient Emerald Glow Behind Center
            Center(
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4ADE80).withValues(alpha: 0.18),
                            blurRadius: 90,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // 4. Center Brand Presentation
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animated Logo Emblem
                      AnimatedBuilder(
                        animation: _mainController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: Opacity(
                              opacity: _fadeAnimation.value,
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2D6A4F),
                                Color(0xFF1B4332),
                              ],
                            ),
                            border: Border.all(
                              color: const Color(0xFF4ADE80).withValues(alpha: 0.65),
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4ADE80).withValues(alpha: 0.35),
                                blurRadius: 26,
                                spreadRadius: 4,
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.asset(
                                'assets/icon/app_icon.png',
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.eco_rounded,
                                  size: 52,
                                  color: Color(0xFF4ADE80),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Brand Name "TREE BAZAAR"
                      AnimatedBuilder(
                        animation: _mainController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeAnimation.value,
                            child: child,
                          );
                        },
                        child: Column(
                          children: [
                            // 3-Leaf Flourish on top of title
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Transform.rotate(
                                  angle: -0.25,
                                  child: const Icon(
                                    Icons.eco_rounded,
                                    size: 16,
                                    color: Color(0xFF4ADE80),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.eco_rounded,
                                  size: 22,
                                  color: Color(0xFF52B788),
                                ),
                                const SizedBox(width: 4),
                                Transform.rotate(
                                  angle: 0.25,
                                  child: const Icon(
                                    Icons.eco_rounded,
                                    size: 16,
                                    color: Color(0xFF4ADE80),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Stylized Title with TM Trademark
                            RichText(
                              textAlign: TextAlign.center,
                              text: const TextSpan(
                                children: [
                                  TextSpan(
                                    text: "TREE ",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 4.5,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black54,
                                          blurRadius: 10,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextSpan(
                                    text: "BAZZAR",
                                    style: TextStyle(
                                      color: Color(0xFF4ADE80),
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 4.5,
                                      shadows: [
                                        Shadow(
                                          color: Color(0xFF1B4332),
                                          blurRadius: 14,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                  ),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.top,
                                    child: Padding(
                                      padding: EdgeInsets.only(left: 3, bottom: 12),
                                      child: Text(
                                        "TM",
                                        style: TextStyle(
                                          color: Color(0xFFFFD166),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Marathi Transliteration with TM
                            Text(
                              s.t("ट्री बाजार™", "Plant Nursery Network™"),
                              style: TextStyle(
                                color: const Color(0xFFB7E4C7).withValues(alpha: 0.9),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Animated Brand Tagline Glass Badge
                      SlideTransition(
                        position: _badgeSlideAnimation,
                        child: FadeTransition(
                          opacity: _badgeFadeAnimation,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xE60D2818),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: const Color(0xFF52B788).withValues(alpha: 0.55),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.35),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFF2D6A4F).withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4ADE80).withValues(alpha: 0.18),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.eco_rounded,
                                        size: 15,
                                        color: Color(0xFF4ADE80),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          const TextSpan(
                                            text: "Tree Bazzar™ ",
                                            style: TextStyle(
                                              color: Color(0xFF4ADE80),
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const TextSpan(
                                            text: "• ",
                                            style: TextStyle(
                                              color: Color(0xFFFFD166),
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: s.t(
                                                "रोपांचे डिजिटल मार्केट",
                                                "Digital Plant Market"),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 5. Bottom Loading Indicator
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: const LinearProgressIndicator(
                            backgroundColor: Color(0x334ADE80),
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4ADE80)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.t("लोड होत आहे...", "Loading..."),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 6. Instant Skip Button in Top Right
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16, right: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: TextButton(
                        onPressed: _navigateToNextScreen,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.skip,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 11,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
