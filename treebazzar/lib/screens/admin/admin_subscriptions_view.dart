import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/subscription_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/subscription_service.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';

class AdminSubscriptionsView extends StatelessWidget {
  const AdminSubscriptionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final isMr = s.isMr;
    final subService = SubscriptionService();
    final allNurseries = provider.nurseries;

    return StreamBuilder<List<NurserySubscription>>(
      stream: subService.streamAllSubscriptions(),
      builder: (context, snapshot) {
        final subsList = snapshot.data ?? [];
        final subsMap = {for (var sub in subsList) sub.nurseryId: sub};

        if (allNurseries.isEmpty) {
          return Center(
            child: Text(
              isMr ? "कोणतीही रोपवाटिका उपलब्ध नाही" : "No nurseries registered",
              style: const TextStyle(color: AppColors.textMedium),
            ),
          );
        }

        final verifiedSubs = subsList
            .where((sub) => sub.paymentStatus == 'verified' && sub.lastPaymentId != null && sub.lastPaymentId!.isNotEmpty)
            .toList()
          ..sort((a, b) => (b.paymentDate ?? b.createdAt).compareTo(a.paymentDate ?? a.createdAt));

        final premiumCount = subsList.where((sub) => sub.isPremiumActive).length;

        return Column(
          children: [
            // Admin Payment Summary Banner
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.payments_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isMr
                              ? "प्रीमियम सक्रिय: $premiumCount | व्हेरिफाइड पेमेंट्स: ${verifiedSubs.length}"
                              : "Premium Active: $premiumCount | Verified Payments: ${verifiedSubs.length}",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (verifiedSubs.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      isMr
                          ? "शेवटचे पेमेंट: ${verifiedSubs.first.ownerName} • ₹${verifiedSubs.first.planAmount.toInt()} (${verifiedSubs.first.paymentMethod ?? 'Razorpay'}) • ID: ${verifiedSubs.first.lastPaymentId}"
                          : "Latest: ${verifiedSubs.first.ownerName} • ₹${verifiedSubs.first.planAmount.toInt()} (${verifiedSubs.first.paymentMethod ?? 'Razorpay'}) • ID: ${verifiedSubs.first.lastPaymentId}",
                      style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: allNurseries.length,
                itemBuilder: (context, index) {
            final nursery = allNurseries[index];
            final sub = subsMap[nursery.id] ??
                NurserySubscription(
                  nurseryId: nursery.id,
                  ownerName: nursery.getOwnerName(isMr),
                  ownerPhone: nursery.phone,
                  createdAt: DateTime.now(),
                  trialDays: 6,
                );

            final isPremium = sub.isPremiumActive;
            final isTrial = sub.isTrialActive;
            final isPendingPayment = sub.paymentStatus == 'pending';

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isPremium
                      ? AppColors.primary
                      : (isPendingPayment
                          ? Colors.orange
                          : (isTrial ? Colors.blue.shade300 : Colors.red.shade300)),
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Nursery & Owner
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nursery.getName(isMr),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${s.ownerLabel}: ${nursery.getOwnerName(isMr)}",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Status Chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isPremium
                                ? AppColors.primary.withValues(alpha: 0.12)
                                : (isPendingPayment
                                    ? Colors.orange.shade50
                                    : (isTrial
                                        ? Colors.blue.shade50
                                        : Colors.red.shade50)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isPremium
                                ? (isMr ? "प्रीमियम सक्रिय" : "Premium Active")
                                : (isPendingPayment
                                    ? (isMr ? "पैसे तपासणी प्रलंबित" : "Verify Payment")
                                    : (isTrial
                                        ? (isMr ? "मोफत ट्रायल" : "Free Trial")
                                        : (isMr ? "ट्रायल संपले" : "Trial Expired"))),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isPremium
                                  ? AppColors.primary
                                  : (isPendingPayment
                                      ? Colors.orange.shade900
                                      : (isTrial ? Colors.blue.shade800 : Colors.red.shade800)),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 20),

                    // Requirement 6: Visible Phone Number
                    Row(
                      children: [
                        const Icon(Icons.phone, size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          "मोबाईल / Phone: ${nursery.phone}",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.call, size: 20, color: AppColors.primary),
                          onPressed: () => UrlHelper.makePhoneCall(nursery.phone),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chat, size: 20, color: Colors.green),
                          onPressed: () => UrlHelper.openWhatsApp(
                            phoneNumber: nursery.whatsapp.isNotEmpty ? nursery.whatsapp : nursery.phone,
                            message: "नमस्कार ${nursery.getOwnerName(isMr)}, Tree Bazaar सबस्क्रिप्शनबाबत...",
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Requirement 7: Trial Status, Premium Status, Payment Details, Subscription Expiry
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow(
                            label: isMr ? "ट्रायल स्थिती (Trial):" : "Trial Status:",
                            value: isTrial
                                ? (isMr ? "सुरू (उरले ${sub.daysLeftInTrial} दिवस)" : "Active (${sub.daysLeftInTrial} days left)")
                                : (isMr ? "संपले (Expired)" : "Expired"),
                            valueColor: isTrial ? Colors.blue.shade700 : Colors.red.shade700,
                          ),
                          _buildInfoRow(
                            label: isMr ? "मुदतवाढ वापर (Extensions):" : "Extensions Used:",
                            value: isMr
                                ? "${sub.trialExtensionsCount} / ३ वेळा वाढवले (उरले: ${sub.extensionsLeft})"
                                : "${sub.trialExtensionsCount} of 3 used (${sub.extensionsLeft} left)",
                            valueColor: sub.canExtendTrial ? Colors.indigo.shade700 : Colors.grey.shade700,
                          ),
                          _buildInfoRow(
                            label: isMr ? "प्रीमियम स्थिती (Premium):" : "Premium Status:",
                            value: isPremium
                                ? (isMr ? "सक्रिय (उरले ${sub.daysLeftInPremium} दिवस)" : "Active (${sub.daysLeftInPremium} days left)")
                                : (isMr ? "अक्रिय (Not Active)" : "Not Active"),
                            valueColor: isPremium ? AppColors.primary : AppColors.textMedium,
                          ),
                          if (sub.premiumExpiryDate != null)
                            _buildInfoRow(
                              label: isMr ? "सदस्यता मुदत (Expiry):" : "Subscription Expiry:",
                              value: "${sub.premiumExpiryDate!.day}/${sub.premiumExpiryDate!.month}/${sub.premiumExpiryDate!.year}",
                              valueColor: AppColors.textDark,
                            ),
                          if (sub.lastPaymentId != null && sub.lastPaymentId!.isNotEmpty) ...[
                            _buildInfoRow(
                              label: isMr ? "पेमेंट आयडी:" : "Payment ID:",
                              value: sub.lastPaymentId!,
                              valueColor: Colors.deepPurple,
                            ),
                            if (sub.paymentMethod != null && sub.paymentMethod!.isNotEmpty)
                              _buildInfoRow(
                                label: isMr ? "पेमेंट माध्यम:" : "Method / Amount:",
                                value: "${sub.paymentMethod!} (₹${sub.planAmount.toInt()})",
                                valueColor: AppColors.textDark,
                              ),
                            if (sub.paymentDate != null)
                              _buildInfoRow(
                                label: isMr ? "पेमेंट तारीख:" : "Payment Date:",
                                value: "${sub.paymentDate!.day}/${sub.paymentDate!.month}/${sub.paymentDate!.year} ${sub.paymentDate!.hour.toString().padLeft(2, '0')}:${sub.paymentDate!.minute.toString().padLeft(2, '0')}",
                                valueColor: AppColors.textMedium,
                              ),
                            _buildInfoRow(
                              label: isMr ? "पेमेंट स्टेटस:" : "Payment Status:",
                              value: sub.paymentStatus.toUpperCase(),
                              valueColor: sub.paymentStatus == 'verified' ? Colors.green : Colors.orange,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Action Buttons for Admin
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Extend Trial Button (+3 days per time, max 3 times)
                        OutlinedButton.icon(
                          onPressed: sub.canExtendTrial
                              ? () async {
                                  final ok = await subService.extendFreeTrial(
                                    nurseryId: nursery.id,
                                    additionalDays: 3,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          ok
                                              ? (isMr
                                                  ? "३ दिवस वाढवले! (${sub.trialExtensionsCount + 1}/३ वेळा वापरले)"
                                                  : "+3 Days extended! (${sub.trialExtensionsCount + 1}/3 used)")
                                              : (isMr
                                                  ? "कमाल ३ वेळा मुदतवाढ मर्यादा पूर्ण झाली आहे!"
                                                  : "Max 3 extensions limit reached!"),
                                        ),
                                        backgroundColor: ok ? AppColors.primary : Colors.orange,
                                      ),
                                    );
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.more_time, size: 16),
                          label: Text(
                            sub.canExtendTrial
                                ? (isMr
                                    ? "+३ दिवस वाढवा (${sub.trialExtensionsCount}/३)"
                                    : "+3 Days (${sub.trialExtensionsCount}/3)")
                                : (isMr ? "कमाल ३/३ पूर्ण" : "Max (3/3)"),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: sub.canExtendTrial ? Colors.blue : Colors.grey,
                            ),
                            foregroundColor: sub.canExtendTrial ? Colors.blue : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Activate / Verify 6 Months Premium
                        ElevatedButton.icon(
                          onPressed: () async {
                            final ok = await subService.activateSixMonthsPremium(
                              nurseryId: nursery.id,
                              transactionId: sub.lastPaymentId ?? "ADMIN_DIRECT_ACTIVATE",
                              method: sub.paymentMethod ?? "Admin Panel",
                              notes: "Activated by Super Admin",
                            );
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isMr
                                        ? "✅ ${nursery.getName(isMr)} साठी ६ महिन्यांचा प्रीमियम सक्रिय केला!"
                                        : "✅ 6-Month Premium activated for ${nursery.getName(isMr)}!",
                                  ),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.verified, size: 16),
                          label: Text(
                            isPremium
                                ? (isMr ? "मुदत पुन्हा वाढवा" : "Renew 6M")
                                : (isMr ? "६ महिने मंजूर करा" : "Approve 6 Months"),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
