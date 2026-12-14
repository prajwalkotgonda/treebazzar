import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/nursery_model.dart';
import '../models/plant_model.dart';
import '../providers/tree_bazzar_provider.dart';
import '../theme/app_colors.dart';
import 'distance_badge.dart';
import 'nursery_contact_helper.dart';
import 'plant_image_widget.dart';

class PlantCard extends StatelessWidget {
  final Plant plant;
  final Nursery nursery;
  final double distanceKm;
  final VoidCallback onTap;

  const PlantCard({
    super.key,
    required this.plant,
    required this.nursery,
    required this.distanceKm,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final plantName = s.getPlantName(nameMr: plant.nameMr, nameEn: plant.nameEn);
    final categoryName = s.translateCategory(plant.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFEFF2F5)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plant Image
                    Stack(
                      children: [
                        PlantImageWidget(
                          plant: plant,
                          width: 96,
                          height: 96,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        // Favorite Heart Button
                        Positioned(
                          top: 4,
                          left: 4,
                          child: GestureDetector(
                            onTap: () {
                              provider.togglePlantFavorite(plant.id);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                provider.isPlantFavorite(plant.id)
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 14,
                                color: provider.isPlantFavorite(plant.id)
                                    ? Colors.redAccent
                                    : AppColors.textMedium,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),

                    // Plant & Nursery Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category & Distance Badge Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    categoryName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              DistanceBadge(distanceKm: distanceKm, isCompact: true),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // Plant Title
                          Text(
                            plantName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                          // Nursery Name
                          Row(
                            children: [
                              const Icon(
                                Icons.storefront_outlined,
                                size: 14,
                                color: AppColors.textLight,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        nursery.getName(s.lang),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textMedium,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (nursery.isVerified) ...[
                                      const SizedBox(width: 4),
                                      const Icon(Icons.verified, size: 13, color: AppColors.primary),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // Planta Care Mini Badges
                          if (plant.sunlight != null || plant.watering != null) ...[
                            Row(
                              children: [
                                if (plant.sunlight != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                    decoration: BoxDecoration(
                                      color: AppColors.sunAmberSoft,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.wb_sunny_rounded, size: 9, color: AppColors.sunAmber),
                                        const SizedBox(width: 2),
                                        Text(
                                          plant.getSunlight(s.lang)!.split(' ')[0],
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.sunAmber,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(width: 4),
                                if (plant.watering != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                    decoration: BoxDecoration(
                                      color: AppColors.waterBlueSoft,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.water_drop_rounded, size: 9, color: AppColors.waterBlue),
                                        const SizedBox(width: 2),
                                        Text(
                                          plant.getWatering(s.lang)!.split(' ')[0],
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.waterBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],

                          // Price & Stock
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  plant.getPriceDisplay(s.lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: plant.hasStock
                                      ? AppColors.successBg
                                      : AppColors.errorBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  plant.hasStock ? s.inStock : s.outOfStock,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: plant.hasStock
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (plant.wholesalePrice != null || plant.deliveryAvailable) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (plant.wholesalePrice != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F5E9),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: const Color(0xFFC8E6C9)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.local_offer_rounded, size: 10, color: Color(0xFF2E7D32)),
                                        const SizedBox(width: 3),
                                        Text(
                                          s.t("घाऊक: ₹${plant.wholesalePrice!.toInt()} (${plant.minWholesaleQty ?? 50}+)", "Wholesale: ₹${plant.wholesalePrice!.toInt()} (${plant.minWholesaleQty ?? 50}+)"),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF2E7D32),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (plant.deliveryAvailable)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE3F2FD),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.local_shipping_rounded, size: 10, color: Color(0xFF1565C0)),
                                        const SizedBox(width: 3),
                                        Text(
                                          s.t("वाहतूक उपलब्ध", "Delivery Avail."),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1565C0),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),

                // Varieties Preview chips & Quick Action Buttons
                Row(
                  children: [
                    // Varieties tags preview
                    Expanded(
                      child: Text(
                        "${s.varieties}: ${plant.varieties.map((v) => v.getName(s.lang).split(' ')[0]).take(3).join(', ')}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Call Button
                    IconButton(
                      icon: const Icon(Icons.call, size: 18, color: AppColors.primary),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tooltip: s.callNursery,
                      onPressed: () {
                        provider.trackCallClick(nursery.id);
                        NurseryContactHelper.callNursery(context, nursery);
                      },
                    ),

                    // WhatsApp Button
                    InkWell(
                      onTap: () {
                        provider.trackWhatsappClick(nursery.id);
                        final nName = nursery.getName(s.lang);
                        final pName = plant.getName(s.lang);
                        NurseryContactHelper.whatsAppNursery(
                          context,
                          nursery,
                          message: s.t(
                            "नमस्कार $nName, मला आपल्याकडील '$pName' बद्दल माहिती हवी आहे.",
                            "Hello $nName, I would like to inquire about '$pName' from Tree Bazaar.",
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF25D366).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/whatsapp.png',
                              width: 15,
                              height: 15,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 14,
                                color: Color(0xFF1E7E34),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              s.whatsApp,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E7E34),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
