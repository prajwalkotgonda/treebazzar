import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../providers/tree_bazzar_provider.dart';
import '../services/url_helper.dart';
import '../theme/app_colors.dart';
import '../widgets/language_selection_dialog.dart';
import '../widgets/language_switch_button.dart';
import 'auth/customer_auth_screen.dart';
import 'auth/seller_category_selection_screen.dart';
import 'customer/customer_home_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  final bool autoShowLanguageDialog;
  const RoleSelectionScreen({super.key, this.autoShowLanguageDialog = false});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  DateTime? _lastBackPressTime;

  @override
  void initState() {
    super.initState();
    if (widget.autoShowLanguageDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
        final prefs = await SharedPreferences.getInstance();
        final alreadySelected = provider.hasSelectedInitialLanguage ||
            (prefs.getBool('has_selected_initial_language') ?? false) ||
            prefs.containsKey('app_language');

        if (!alreadySelected && mounted) {
          await LanguageSelectionDialog.show(
            context,
            onLanguageConfirmed: () {
              provider.markInitialLanguageSelected();
            },
          );
          if (mounted) {
            provider.markInitialLanguageSelected();
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final currentUser = provider.currentUser;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackPressTime == null ||
            now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
          _lastBackPressTime = now;
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                s.t(
                  "ॲपमधून बाहेर पडण्यासाठी पुन्हा एकदा मागे दाबा",
                  "Press back again to exit",
                ),
              ),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        SystemNavigator.pop();
      },
      child: Scaffold(
      body: Stack(
        children: [
          // 1. Natural Botanical Leaf Background (framing top leaves and bottom nursery plants)
          Positioned.fill(
            child: Image.asset(
              'assets/images/leaf_background.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // 2. Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              child: Column(
                children: [
                  // Top Row: Language Toggle Pill (Right-aligned, as in UI design)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const [LanguageSwitchButton(isSegmented: true)],
                  ),

                  // If user is logged in, show small badge
                  if (currentUser != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.account_circle,
                                color: Color(0xFF1E5631),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                currentUser.role == UserRole.nurseryAdmin
                                    ? "${s.loggedIn(currentUser.name)} (${s.t("उत्पादक", "Producer")})"
                                    : "${s.loggedIn(currentUser.name)} (${s.t("ग्राहक", "Customer")})",
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      title: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.red.shade50,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            s.t("लॉगआउट करायचे आहे का?", "Confirm Logout?"),
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      content: Text(
                                        s.t(
                                          "आपण खात्यातून बाहेर पडू इच्छिता का?",
                                          "Are you sure you want to log out?",
                                        ),
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(ctx).pop(false),
                                          child: Text(s.t("रद्द करा", "Cancel")),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.redAccent,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          ),
                                          onPressed: () => Navigator.of(ctx).pop(true),
                                          child: Text(s.t("लॉगआउट", "Logout")),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    provider.logout();
                                  }
                                },
                                child: Text(
                                  s.logout,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Helpline Support Pill (Above "तुम्ही कोण?")
                  Center(
                    child: InkWell(
                      onTap: () => UrlHelper.callSupport(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1E5631).withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.phone_in_talk_rounded,
                              size: 14,
                              color: Color(0xFF1E5631),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              s.t("मदत व हेल्पलाइन:", "Help & Support:"),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D6A4F),
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Text(
                              UrlHelper.appSupportPhone,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF133F20),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Centered Title & Subtitle
                  Text(
                    s.selectRoleTitle, // "तुम्ही कोण?" / "Who Are You?"
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF133F20),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.selectRoleSubtitle, // "तुमच्या गरजेनुसार पुढे सुरू करा"
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3E6047),
                    ),
                  ),

                  const SizedBox(height: 34),

                  // Card 1: Customer / Farmer Card
                  _buildModernRoleCard(
                    context: context,
                    icon: Icons.eco_rounded,
                    title: s.roleCustomerTitle,
                    subtitle1: s.customerSubtitle1,
                    subtitle2: s.customerSubtitle2,
                    onTap: () {
                      if (provider.isLoggedIn &&
                          provider.currentUser?.role == UserRole.customer) {
                        provider.setRole(UserRole.customer);
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const CustomerHomeScreen(),
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CustomerAuthScreen(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  // Card 2: Nursery Owner Card
                  _buildModernRoleCard(
                    context: context,
                    icon: Icons.storefront_rounded,
                    title: s.roleNurseryTitle,
                    subtitle1: s.nurserySubtitle1,
                    subtitle2: s.nurserySubtitle2,
                    onTap: () {
                      provider.setRole(UserRole.nurseryAdmin);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SellerCategorySelectionScreen(),
                        ),
                      );
                    },
                  ),

                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildModernRoleCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle1,
    required String subtitle2,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E5631).withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: const Color(0xFF1E5631).withValues(alpha: 0.08),
          highlightColor: const Color(0xFFE8F7ED).withValues(alpha: 0.4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left Icon Container (Squircle mint container)
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF7EE),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Icon(icon, color: const Color(0xFF1B5E20), size: 32),
                  ),
                ),
                const SizedBox(width: 16),

                // Middle Text Information
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF153E22),
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle1,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5D7867),
                          height: 1.25,
                        ),
                      ),
                      Text(
                        subtitle2,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5D7867),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),

                // Right Action Button (Circular green with forward arrow)
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4C9A2A),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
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
