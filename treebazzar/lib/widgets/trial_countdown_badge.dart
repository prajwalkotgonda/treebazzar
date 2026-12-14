import 'package:provider/provider.dart';
import '../providers/tree_bazzar_provider.dart';
import 'package:flutter/material.dart';
import '../models/subscription_model.dart';
import '../screens/subscription/nursery_subscription_paywall_screen.dart';
import '../services/subscription_service.dart';
import '../theme/app_colors.dart';

class TrialCountdownBadge extends StatelessWidget {
  final String nurseryId;
  final String nurseryName;
  final String ownerName;
  final String ownerPhone;
  final bool isMr;

  const TrialCountdownBadge({
    super.key,
    required this.nurseryId,
    required this.nurseryName,
    required this.ownerName,
    required this.ownerPhone,
    required this.isMr,
  });

  @override
  Widget build(BuildContext context) {
    final s = Provider.of<TreeBazzarProvider>(context).s;
    final subService = SubscriptionService();

    return StreamBuilder<SubscriptionPlanConfig>(
      stream: subService.streamPlanConfig(),
      initialData: subService.currentPlanConfig,
      builder: (context, configSnap) {
        final planConfig = configSnap.data ?? const SubscriptionPlanConfig();
        return StreamBuilder<NurserySubscription?>(
          stream: subService.streamNurserySubscription(nurseryId),
          builder: (context, snapshot) {
            final sub = snapshot.data;
            if (sub == null) return const SizedBox.shrink();

        // If premium is already active, show small subtle green badge
        if (sub.isPremiumActive) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isMr
                      ? "प्रीमियम सदस्य (उरले ${sub.daysLeftInPremium} दिवस)"
                      : "Premium Member (${sub.daysLeftInPremium} days left)",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // If trial active, show orange countdown banner with Upgrade button
        if (sub.isTrialActive) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFD54F)),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time_filled, size: 18, color: Color(0xFFF57F17)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMr
                          ? "मोफत ट्रायल: उरले ${sub.daysLeftInTrial} दिवस"
                          : "Free Trial: ${sub.daysLeftInTrial} Days Left",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE65100),
                        ),
                      ),
                      Text(
                        planConfig.showDuration
                            ? s.t(
                                "${planConfig.monthsMr} महिने प्रीमियम ₹${planConfig.formattedAmount}",
                                "${planConfig.planDurationMonths} Months Premium ₹${planConfig.formattedAmount}",
                              )
                            : s.t(
                                "प्रीमियम सदस्यता ₹${planConfig.formattedAmount}",
                                "Premium Membership ₹${planConfig.formattedAmount}",
                              ),
                        style: const TextStyle(fontSize: 11, color: Color(0xFF795548)),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NurserySubscriptionPaywallScreen(
                          nurseryId: nurseryId,
                          nurseryName: nurseryName,
                          ownerName: ownerName,
                          ownerPhone: ownerPhone,
                        ),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    s.t("अपग्रेड", "Upgrade"),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }

        // If trial expired and no premium
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBEE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEF9A9A)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 20, color: Colors.red),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.t("ट्रायल संपले! सेवा सुरू ठेवण्यासाठी अपग्रेड करा", "Trial ended! Upgrade to continue services"),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NurserySubscriptionPaywallScreen(
                        nurseryId: nurseryId,
                        nurseryName: nurseryName,
                        ownerName: ownerName,
                        ownerPhone: ownerPhone,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  s.t("प्लॅन घ्या", "View Plan"),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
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
}
