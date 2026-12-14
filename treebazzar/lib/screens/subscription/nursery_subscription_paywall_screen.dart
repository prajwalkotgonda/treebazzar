import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/subscription_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/razorpay_service.dart';
import '../../services/subscription_service.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';

class NurserySubscriptionPaywallScreen extends StatefulWidget {
  final String nurseryId;
  final String nurseryName;
  final String ownerName;
  final String ownerPhone;
  final bool isEmbedded;

  const NurserySubscriptionPaywallScreen({
    super.key,
    required this.nurseryId,
    required this.nurseryName,
    required this.ownerName,
    required this.ownerPhone,
    this.isEmbedded = false,
  });

  @override
  State<NurserySubscriptionPaywallScreen> createState() =>
      _NurserySubscriptionPaywallScreenState();
}

class _NurserySubscriptionPaywallScreenState
    extends State<NurserySubscriptionPaywallScreen> {
  final _service = SubscriptionService();
  final _razorpayService = RazorpayService();
  bool _isRazorpayLoading = false;
  SubscriptionPlanConfig _activeConfig = SubscriptionService().currentPlanConfig;

  @override
  void initState() {
    super.initState();
    _razorpayService.init(
      onSuccess: _handleRazorpaySuccess,
      onFailure: _handleRazorpayFailure,
      onCancel: () {
        if (!mounted) return;
        setState(() => _isRazorpayLoading = false);
      },
    );
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  // ─── Razorpay callbacks ───────────────────────────────────────────────

  void _handleRazorpaySuccess(Map<String, dynamic> response) async {
    final s = _s;
    setState(() => _isRazorpayLoading = true);

    final paymentId = response['razorpay_payment_id']?.toString() ?? '';
    final orderId = response['razorpay_order_id']?.toString() ?? '';
    final signature = response['razorpay_signature']?.toString() ?? '';

    // Save to Firestore as a verified payment (backend signature verified)
    await _service.submitPaymentRequest(
      nurseryId: widget.nurseryId,
      ownerName: widget.ownerName,
      ownerPhone: widget.ownerPhone,
      transactionId: paymentId,
      paymentMethod: 'Razorpay',
      amount: _activeConfig.planAmount,
      durationMonths: _activeConfig.planDurationMonths,
      razorpayOrderId: orderId,
      razorpaySignature: signature,
      autoVerified: true,
    );

    if (!mounted) return;
    setState(() => _isRazorpayLoading = false);
    _showSuccessDialog(paymentId, s);
  }

  void _handleRazorpayFailure(Map<String, dynamic> response) {
    debugPrint('Razorpay Failure response: $response');
    if (!mounted) return;
    final s = _s;
    final isMr = s.isMr;
    setState(() => _isRazorpayLoading = false);

    final errorMessage =
        response['message']?.toString() ?? 'Payment Incomplete';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline_rounded, color: Colors.orange.shade800, size: 32),
            ),
            const SizedBox(height: 14),
            Text(
              s.t('Razorpay पेमेंट अयशस्वी झाले', 'Razorpay Payment Incomplete'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isMr ? 'Razorpay गेटवे कडून त्रुटी आली ($errorMessage).\nकृपया पुन्हा प्रयत्न करा:' : '${s.t('Razorpay गेटवे कडून त्रुटी आली', 'Gateway error')}: $errorMessage.\n${s.t('कृपया पुन्हा प्रयत्न करा:', 'Please try again:')}',
              style: const TextStyle(fontSize: 13, color: AppColors.textMedium, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _openRazorpay();
                },
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: Text(
                  s.t('पुन्हा प्रयत्न करा', 'Try Again'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  UrlHelper.openWhatsApp(
                    phoneNumber: UrlHelper.appSupportPhone,
                    message: _activeConfig.showDuration
                        ? "नमस्कार Tree Bazaar, मला ${_activeConfig.planDurationMonths} महिन्यांच्या प्रीमियम सदस्यतेचे (₹${_activeConfig.formattedAmount}) पेमेंट करायचे आहे."
                        : "नमस्कार Tree Bazaar, मला प्रीमियम सदस्यतेचे (₹${_activeConfig.formattedAmount}) पेमेंट करायचे आहे.",
                  );
                },
                icon: const Icon(Icons.support_agent_rounded, size: 20, color: Color(0xFF25D366)),
                label: Text(
                  s.t('WhatsApp वर मदत मिळवा', 'Get Help on WhatsApp'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
                ),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  S get _s {
    final prov = Provider.of<TreeBazzarProvider>(context, listen: false);
    return prov.s;
  }

  void _showSuccessDialog(String paymentId, S s) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified, size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              s.t('🎉 पेमेंट यशस्वी!', '🎉 Payment Successful!'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
              Text(
                '${_activeConfig.showDuration ? s.t('तुमची ${_activeConfig.planDurationMonths} महिन्यांची Tree Bazaar प्रीमियम सदस्यता सक्रिय झाली आहे!', 'Your ${_activeConfig.planDurationMonths}-month Tree Bazaar Premium subscription is now active!') : s.t('तुमची Tree Bazaar प्रीमियम सदस्यता सक्रिय झाली आहे!', 'Your Tree Bazaar Premium subscription is now active!')}\n\nPayment ID: $paymentId',
                style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                textAlign: TextAlign.center,
              ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (!widget.isEmbedded && Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(s.t('डॅशबोर्डवर जा', 'Go to Dashboard')),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Razorpay checkout ───────────────────────────────────────────────

  Future<void> _openRazorpay([SubscriptionPlanConfig? configOverride]) async {
    setState(() => _isRazorpayLoading = true);
    final latestConfig = configOverride ?? await _service.getPlanConfig();
    _activeConfig = latestConfig;
    await _razorpayService.openCheckout(
      amount: latestConfig.planAmount,
      nurseryName: widget.nurseryName,
      ownerName: widget.ownerName,
      ownerPhone: widget.ownerPhone,
    );
    if (mounted) {
      setState(() => _isRazorpayLoading = false);
    }
  }

  // ─── Payment method bottom sheet (available for future use) ───────────────

  // ignore: unused_element
  void _showPaymentMethodPicker(BuildContext context, S s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              s.t('पेमेंट पद्धत निवडा', 'Choose Payment Method'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.t(
                'खालीलपैकी कोणत्याही सुरक्षित पद्धतीने ₹${_activeConfig.formattedAmount} भरा',
                'Pay ₹${_activeConfig.formattedAmount} securely using any of the options below',
              ),
              style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
            ),
            const SizedBox(height: 20),

            // ── Razorpay Card ──
            _PaymentOptionCard(
              icon: Icons.credit_card_rounded,
              iconBg: const Color(0xFF072B4F),
              label: s.t('Razorpay – कार्ड / नेट बँकिंग / UPI / EMI', 'Razorpay – Card / Net Banking / UPI / EMI'),
              sublabel: s.t('सर्वात सुरक्षित व त्वरित पेमेंट – तात्काळ सक्रियकरण', 'Safest & instant payment – subscription activated immediately'),
              badge: s.t('सर्वात जलद ✓', 'Instant ✓'),
              badgeColor: const Color(0xFF388E3C),
              onTap: () {
                Navigator.pop(ctx);
                _openRazorpay();
              },
            ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 14, color: AppColors.textLight),
                const SizedBox(width: 4),
                Text(
                  s.t('१०० % सुरक्षित पेमेंट गेटवे', '100% Secure Payment Gateway'),
                  style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final isMr = s.isMr;

    return StreamBuilder<SubscriptionPlanConfig>(
      stream: _service.streamPlanConfig(),
      initialData: _service.currentPlanConfig,
      builder: (context, configSnapshot) {
        final planConfig = configSnapshot.data ?? const SubscriptionPlanConfig();
        _activeConfig = planConfig;

        return StreamBuilder<NurserySubscription?>(
          stream: _service.streamNurserySubscription(widget.nurseryId),
          builder: (context, snapshot) {
            final sub = snapshot.data;
            final isVerifiedPremium = sub?.isPremiumActive ?? false;
            final isPending = sub?.paymentStatus == 'pending';
            final activeMonths = sub?.planDurationMonths ?? planConfig.planDurationMonths;

            // ── Already premium ──────────────────────────────────────────────
            if (isVerifiedPremium) {
              return Scaffold(
                backgroundColor: AppColors.background,
                body: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.verified, size: 72, color: AppColors.primary),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            s.t('🎉 अभिनंदन! प्रीमियम सक्रिय झाले आहे', '🎉 Congratulations! Premium Active'),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            planConfig.showDuration
                                ? (isMr
                                    ? 'तुमची $activeMonths महिन्यांची Tree Bazaar प्रीमियम सदस्यता सक्रिय आहे. मुदत: ${sub?.premiumExpiryDate?.day}/${sub?.premiumExpiryDate?.month}/${sub?.premiumExpiryDate?.year}'
                                    : 'Your $activeMonths-month Tree Bazaar Premium membership is active until ${sub?.premiumExpiryDate?.day}/${sub?.premiumExpiryDate?.month}/${sub?.premiumExpiryDate?.year}')
                                : (isMr
                                    ? 'तुमची Tree Bazaar प्रीमियम सदस्यता सक्रिय आहे. मुदत: ${sub?.premiumExpiryDate?.day}/${sub?.premiumExpiryDate?.month}/${sub?.premiumExpiryDate?.year}'
                                    : 'Your Tree Bazaar Premium membership is active until ${sub?.premiumExpiryDate?.day}/${sub?.premiumExpiryDate?.month}/${sub?.premiumExpiryDate?.year}'),
                            style: const TextStyle(fontSize: 14, color: AppColors.textMedium),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                s.t('डॅशबोर्डवर जा', 'Go to Dashboard'),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

        // ── Main paywall ─────────────────────────────────────────────────
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            title: Text(
              s.t('प्रीमियम सदस्यता प्लॅन', 'Premium Subscription'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            actions: const [LanguageSwitchButton(), SizedBox(width: 8)],
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Trial expired alert
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFB74D)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer_off_outlined, color: Color(0xFFE65100), size: 36),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.t(
                                    '${planConfig.trialDaysMr} दिवसांचा मोफत ट्रायल कालावधी संपला आहे!',
                                    'Your ${planConfig.trialDays}-Day Free Trial Has Ended!',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFBF360C),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  planConfig.showDuration
                                      ? s.t(
                                          'नर्सरी सेवा, नवीन ग्राहक व ऑर्डर्स सुरू ठेवण्यासाठी कृपया खालील ${planConfig.monthsMr} महिन्यांचा प्रीमियम प्लॅन निवडा.',
                                          'To continue listing plants and receiving farmer orders, please activate the ${planConfig.planDurationMonths}-month premium plan below.',
                                        )
                                      : s.t(
                                          'नर्सरी सेवा, नवीन ग्राहक व ऑर्डर्स सुरू ठेवण्यासाठी कृपया खालील प्रीमियम प्लॅन निवडा.',
                                          'To continue listing plants and receiving farmer orders, please activate the premium plan below.',
                                        ),
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF5D4037)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Pending verification badge
                    if (isPending) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF64B5F6)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.hourglass_top, color: Color(0xFF1565C0)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isMr
                                    ? 'तुमचा UTR (${sub?.lastPaymentId}) ॲडमिन पडताळणीच्या प्रतीक्षेत आहे. लवकरच मंजुरी मिळेल.'
                                    : 'Your UTR (${sub?.lastPaymentId}) is awaiting admin verification. Approval will be granted shortly.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF0D47A1),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Premium plan card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                            ),
                            child: Center(
                              child: Text(
                                s.t('🌟 सर्वाधिक पसंतीचा व्यावसायिक प्लॅन', '🌟 Most Popular Business Plan'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                Text(
                                  planConfig.showDuration
                                      ? s.t(
                                          '${planConfig.monthsMr} महिने प्रीमियम सदस्यता',
                                          '${planConfig.planDurationMonths} Months Premium Membership',
                                        )
                                      : s.t(
                                          'प्रीमियम सदस्यता',
                                          'Premium Membership',
                                        ),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '₹',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Text(
                                        planConfig.formattedAmount,
                                        style: const TextStyle(
                                          fontSize: 40,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      if (planConfig.showDuration)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 16, left: 4),
                                          child: Text(
                                            s.t('/ ${planConfig.monthsMr} महिने', '/ ${planConfig.planDurationMonths} months'),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textMedium,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (planConfig.showDuration)
                                  Text(
                                    s.t(
                                      '(केवळ ₹${planConfig.formattedPerMonth} प्रति महिना)',
                                      '(Just ₹${planConfig.formattedPerMonth} / month)',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMedium,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                const Divider(height: 32),
                                _buildFeatureRow(
                                  icon: Icons.all_inclusive,
                                  title: s.t('अमर्यादित रोपे लिस्टिंग', 'Unlimited Plant Listings'),
                                  subtitle: s.t('हजारो शेतकरी व ग्राहकांपर्यंत पोहोचा', 'Reach thousands of buyers & farmers'),
                                ),
                                _buildFeatureRow(
                                  icon: Icons.person_search,
                                  title: s.t('शेतकऱ्यांच्या सर्व मागण्या (Buyer Leads)', 'Direct Farmer Bulk Enquiries'),
                                  subtitle: s.t('मोठ्या ऑर्डर्ससाठी थेट शेतकऱ्यांशी संपर्क', 'Direct buyer contacts for large nursery orders'),
                                ),
                                _buildFeatureRow(
                                  icon: Icons.verified_user,
                                  title: s.t('व्हेरिफाइड नर्सरी ग्रीन बॅज', 'Verified Nursery Badge'),
                                  subtitle: s.t('शेतकऱ्यांचा विश्वास आणि प्राधान्य', 'Higher trust score among farmer network'),
                                ),
                                _buildFeatureRow(
                                  icon: Icons.support_agent,
                                  title: s.t('२४x७ प्राधान्य ग्राहक सपोर्ट', 'Priority Customer Support'),
                                  subtitle: s.t('Tree Bazaar टीमकडून तांत्रिक मदत', 'Dedicated helpline & fast technical support'),
                                ),
                                const SizedBox(height: 20),

                                // ── PRIMARY CTA: Razorpay ──────────
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton.icon(
                                    onPressed: _isRazorpayLoading
                                        ? null
                                        : () => _openRazorpay(planConfig),
                                    icon: _isRazorpayLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.credit_card_rounded, size: 22),
                                    label: Text(
                                      s.t(
                                        'Razorpay ने ₹${planConfig.formattedAmount} भरा ➔',
                                        'Pay ₹${planConfig.formattedAmount} via Razorpay ➔',
                                      ),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF072B4F),
                                      foregroundColor: Colors.white,
                                      elevation: 3,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Razorpay accepted icons row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.credit_card, size: 16, color: AppColors.textLight),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          isMr
                                              ? 'Visa • Mastercard • RuPay • UPI • Net Banking • EMI'
                                              : 'Visa • Mastercard • RuPay • UPI • Net Banking • EMI',
                                          maxLines: 1,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textLight,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.lock, size: 12, color: AppColors.textLight),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          isMr
                                              ? '१०० % सुरक्षित पेमेंट – SSL एन्क्रिप्टेड'
                                              : '100% Secure Payment – SSL Encrypted',
                                          maxLines: 1,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textLight,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Need help
                    Center(
                      child: TextButton.icon(
                        onPressed: () => UrlHelper.makePhoneCall('9405947273'),
                        icon: const Icon(Icons.phone, size: 18, color: AppColors.earth),
                        label: Text(
                          s.t('काही अडचण असल्यास ॲडमिनला फोन करा', 'Need assistance? Call Admin Support'),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.earth,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Razorpay loading overlay
              if (_isRazorpayLoading)
                Container(
                  color: Colors.black.withValues(alpha: 0.35),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 16),
                        Text(
                          'Processing payment...',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
      },
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable payment option card ─────────────────────────────────────────────

class _PaymentOptionCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final String sublabel;
  final String badge;
  final Color badgeColor;
  final VoidCallback onTap;

  const _PaymentOptionCard({
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.sublabel,
    required this.badge,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5ECE7)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sublabel,
                      style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textLight),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
