import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import '../role_selection_screen.dart';
import 'nursery_dashboard_screen.dart';

class NurseryPendingScreen extends StatefulWidget {
  const NurseryPendingScreen({super.key});

  @override
  State<NurseryPendingScreen> createState() => _NurseryPendingScreenState();
}

class _NurseryPendingScreenState extends State<NurseryPendingScreen> {
  Timer? _pollingTimer;
  bool _isChecking = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    // 1. Initial immediate check after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkApprovalStatus(silent: true);
    });

    // 2. Active Polling Timer: checks every 4 seconds for instant approval detection
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _checkApprovalStatus(silent: true);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkApprovalStatus({bool silent = false}) async {
    if (!mounted || _hasNavigated) return;

    if (!silent) {
      setState(() => _isChecking = true);
    }

    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final isApproved = await provider.checkAndRefreshOwnerApproval();

    if (!mounted) return;

    if (!silent) {
      setState(() => _isChecking = false);
    }

    if (isApproved && !_hasNavigated) {
      _navigateToDashboard();
    } else if (!silent) {
      final s = provider.s;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              "सध्या तुमची विनंती प्रलंबित आहे. मुख्य ॲडमिनने मंजूर करताच ४-५ सेकंदात डॅशबोर्ड आपोआप उघडेल.",
              "Your application is still pending review. It will open automatically within 4-5 seconds once approved.",
            ),
          ),
          backgroundColor: const Color(0xFFF57C00),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _navigateToDashboard() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    _pollingTimer?.cancel();

    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final s = provider.s;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.t(
            "अभिनंदन! मुख्य ॲडमिनने तुमची रोपवाटिका मंजूर केली आहे! डॅशबोर्ड उघडत आहे... 🎉",
            "Congratulations! Super Admin has approved your nursery! Opening dashboard... 🎉",
          ),
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
      ),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const NurseryDashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final nursery = provider.loggedInOwnerNursery;

    // Realtime fallback check on every provider notification
    if (nursery != null && nursery.isApproved && !_hasNavigated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToDashboard();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: true,
        title: Text(s.approvalStatusTitle),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
            );
          },
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: LanguageSwitchButton(isCompact: true),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pending Hourglass Icon container
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFFB74D), width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.hourglass_top_rounded,
                    size: 50,
                    color: Color(0xFFF57C00),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                s.verificationInProgress,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.verificationNotice,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textMedium,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),

              // Nursery Details Card
              if (nursery != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.submittedDetails,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3CD),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              s.pendingReview,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF856404),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(s.t("रोपवाटिका:", "Nursery:"), nursery.getName(s.isMr)),
                      _buildInfoRow(s.t("मालक:", "Owner:"), nursery.getOwnerName(s.isMr)),
                      _buildInfoRow(s.t("मोबाईल:", "Phone:"), nursery.phone),
                      _buildInfoRow(s.t("पत्ता:", "Address:"), "${nursery.getAddress(s.isMr)}, ${nursery.getCity(s.isMr)}"),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Live Status Box & Check Button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFE082)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFF57C00),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          s.t("थेट पडताळणी चालू आहे...", "Live verification in progress..."),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE65100),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.t(
                        "मुख्य ॲडमिनने लॅपटॉपवरून / ॲडमिन पॅनलवरून मंजूर करताच साधारण ४-५ सेकंदात डॅशबोर्ड आपोआप उघडेल.",
                        "Once approved by Admin, this screen will automatically open your dashboard within 4-5 seconds.",
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF795548), height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: _isChecking ? null : () => _checkApprovalStatus(silent: false),
                      icon: _isChecking
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.sync_rounded, size: 18),
                      label: Text(
                        _isChecking
                            ? s.t("तपासत आहे...", "Checking...")
                            : s.t("स्थिती तपासा (Check Status)", "Check Status"),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Switch Back Button
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textMedium,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(s.backToRoleSelection),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              title,
              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
