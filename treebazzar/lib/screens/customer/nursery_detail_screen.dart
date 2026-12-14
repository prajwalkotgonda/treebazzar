import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/nursery_model.dart';
import '../../models/plant_model.dart';
import '../../models/report_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/distance_badge.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/nursery_contact_helper.dart';
import '../../widgets/plant_card.dart';
import 'plant_detail_screen.dart';

class NurseryDetailScreen extends StatefulWidget {
  final Nursery nursery;

  const NurseryDetailScreen({
    super.key,
    required this.nursery,
  });

  @override
  State<NurseryDetailScreen> createState() => _NurseryDetailScreenState();
}

class _NurseryDetailScreenState extends State<NurseryDetailScreen> {
  Nursery get nursery => widget.nursery;
  String _customerCategoryFilter = "all"; // "all" | "plants" | "materials"

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TreeBazzarProvider>(context, listen: false)
          .trackProfileView(widget.nursery.id);
    });
  }

  void _showReportDialog(BuildContext context, TreeBazzarProvider provider) {
    final s = provider.s;
    ReportReason selectedReason = ReportReason.incorrectListing;
    final descController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            s.t("रोपवाटिकेबाबत तक्रार नोंदवा", "Report Nursery"),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t("या रोपवाटिकेबाबत तक्रार करण्याचे कारण निवडा:", "Select the reason for reporting this nursery:"),
                  style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ReportReason>(
                  initialValue: selectedReason,
                  isExpanded: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ReportReason.values.map((r) {
                    final rep = CustomerReport(
                      id: '',
                      reporterUid: '',
                      reporterName: '',
                      reporterPhone: '',
                      targetType: 'nursery',
                      targetId: nursery.id,
                      targetTitle: nursery.nurseryName,
                      nurseryId: nursery.id,
                      nurseryName: nursery.nurseryName,
                      reason: r,
                      description: '',
                      createdAt: DateTime.now(),
                    );
                    return DropdownMenuItem(
                      value: r,
                      child: Text(rep.getReasonLabel(s.lang), style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedReason = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: s.t("तपशील लिहा (ऐच्छिक)...", "Write details (optional)..."),
                    hintStyle: const TextStyle(fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.t("रद्द करा", "Cancel")),
            ),
            ElevatedButton(
              onPressed: () async {
                await provider.submitCustomerReport(
                  targetType: 'nursery',
                  targetId: nursery.id,
                  targetTitle: nursery.getName(s.lang),
                  nurseryId: nursery.id,
                  nurseryName: nursery.getName(s.lang),
                  reason: selectedReason,
                  description: descController.text.trim(),
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        s.t("आपली तक्रार यशस्वीरीत्या नोंदवली गेली आहे.", "Report submitted successfully."),
                      ),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(s.t("तक्रार पाठवा", "Submit Report")),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final distanceKm = provider.getDistanceToNursery(nursery);
    final nurseryPlants =
        provider.plants.where((p) => p.nurseryId == nursery.id).toList();

    bool isMaterialItem(Plant p) {
      final text = "${p.category} ${p.subcategory ?? ''} ${p.nameMr} ${p.nameEn}".toLowerCase();
      return text.contains("कुंडी") ||
          text.contains("पॉट") ||
          text.contains("बॅग") ||
          text.contains("ताडपत्री") ||
          text.contains("शेडनेट") ||
          text.contains("कोकोपीट") ||
          text.contains("माती") ||
          text.contains("खत") ||
          text.contains("औषध") ||
          text.contains("सिंचन") ||
          text.contains("पाईप") ||
          text.contains("अवजार") ||
          text.contains("पॅकिंग") ||
          text.contains("मल्च") ||
          text.contains("बियाणे") ||
          text.contains("ट्रे") ||
          text.contains("मशिनरी") ||
          text.contains("मटेरियल") ||
          text.contains("साहित्य");
    }

    final plantOnly = nurseryPlants.where((p) => !isMaterialItem(p)).toList();
    final materialOnly = nurseryPlants.where((p) => isMaterialItem(p)).toList();

    final List<Plant> displayedItems;
    if (_customerCategoryFilter == "plants") {
      displayedItems = plantOnly;
    } else if (_customerCategoryFilter == "materials") {
      displayedItems = materialOnly;
    } else {
      displayedItems = nurseryPlants;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Nursery App Bar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: CircleAvatar(
              backgroundColor: Colors.black.withValues(alpha: 0.35),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              // Save / Favorite Nursery
              CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.35),
                child: IconButton(
                  icon: Icon(
                    provider.isNurseryFavorite(nursery.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: provider.isNurseryFavorite(nursery.id) ? Colors.redAccent : Colors.white,
                    size: 20,
                  ),
                  onPressed: () {
                    provider.toggleNurseryFavorite(nursery.id);
                  },
                ),
              ),
              const SizedBox(width: 6),

              // Report Nursery Button
              CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.35),
                child: IconButton(
                  icon: const Icon(Icons.report_problem_outlined, color: Colors.white, size: 20),
                  tooltip: s.t("तक्रार नोंदवा", "Report Nursery"),
                  onPressed: () => _showReportDialog(context, provider),
                ),
              ),
              const SizedBox(width: 8),

              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageSwitchButton(isLight: true, isCompact: true),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                nursery.primaryBannerImage,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.primary,
                  child: const Icon(Icons.storefront, size: 70, color: Colors.white),
                ),
              ),
            ),
          ),

          // Nursery Header Info
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          nursery.getName(s.lang),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      DistanceBadge(distanceKm: distanceKm),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.person_outline, size: 16, color: AppColors.textLight),
                      const SizedBox(width: 4),
                      Text(
                        "${s.ownerLabel}: ${nursery.getOwnerName(s.lang)}",
                        style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                      ),
                      const SizedBox(width: 14),
                      const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFB800)),
                      const SizedBox(width: 4),
                      Text(
                        "${nursery.rating} (${s.reviewsCount(nursery.reviewCount)})",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textLight),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "${nursery.getAddress(s.lang)}, ${nursery.getCity(s.lang)}",
                          style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textLight),
                      const SizedBox(width: 4),
                      Text(
                        nursery.getOpeningHours(s.lang),
                        style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action Buttons: Call, WhatsApp, Directions (Proper single line)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            provider.trackCallClick(nursery.id);
                            NurseryContactHelper.callNursery(context, nursery);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.call, size: 16),
                              const SizedBox(width: 4),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(s.callNursery, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            provider.trackWhatsappClick(nursery.id);
                            NurseryContactHelper.whatsAppNursery(
                              context,
                              nursery,
                              message: s.t("नमस्कार ${nursery.getName(true)}, मला आपल्या नर्सरीतील रोपांची यादी हवी आहे.", "Hello ${nursery.getName(false)}, I would like to get a list of available plants from your nursery."),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/whatsapp.png',
                                width: 16,
                                height: 16,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.chat, size: 16),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(s.whatsApp, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            UrlHelper.openMapNavigation(
                              latitude: nursery.latitude,
                              longitude: nursery.longitude,
                              destinationName: nursery.getName(s.lang),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.directions, size: 16),
                              const SizedBox(width: 4),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(s.viewDirections, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (nursery.getBio(s.lang).isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.badge_outlined, size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                s.t("रोपवाटिकेचा परिचय (स्थापना वर्ष: ${nursery.establishedYear})", "Nursery Details (Est. Year: ${nursery.establishedYear})"),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            nursery.getBio(s.lang),
                            style: const TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Available Plants Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t("उपलब्ध", "Available"),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        _customerCategoryFilter == "all"
                            ? s.t("एकूण: ${nurseryPlants.length}", "Total: ${nurseryPlants.length}")
                            : "${displayedItems.length} / ${nurseryPlants.length}",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  // Quick Filter Pills if nursery has both
                  if (plantOnly.isNotEmpty && materialOnly.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCustomerFilterPill(
                            label: s.t("सर्व (${nurseryPlants.length})", "All (${nurseryPlants.length})"),
                            isSelected: _customerCategoryFilter == "all",
                            onTap: () => setState(() => _customerCategoryFilter = "all"),
                          ),
                          const SizedBox(width: 8),
                          _buildCustomerFilterPill(
                            label: s.t("🌿 रोपे (${plantOnly.length})", "🌿 Plants (${plantOnly.length})"),
                            isSelected: _customerCategoryFilter == "plants",
                            onTap: () => setState(() => _customerCategoryFilter = "plants"),
                          ),
                          const SizedBox(width: 8),
                          _buildCustomerFilterPill(
                            label: s.t("🪴 साहित्य (${materialOnly.length})", "🪴 Materials (${materialOnly.length})"),
                            isSelected: _customerCategoryFilter == "materials",
                            onTap: () => setState(() => _customerCategoryFilter = "materials"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Plants List
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: displayedItems.isEmpty
                ? SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          nurseryPlants.isEmpty
                              ? s.noPlantsListed
                              : s.t("या श्रेणीत उत्पादने उपलब्ध नाहीत.", "No items in this category."),
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, idx) {
                        final plant = displayedItems[idx];
                        return PlantCard(
                          plant: plant,
                          nursery: nursery,
                          distanceKm: distanceKm,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PlantDetailScreen(
                                  plant: plant,
                                  nursery: nursery,
                                  distanceKm: distanceKm,
                                ),
                              ),
                            );
                          },
                        );
                      },
                      childCount: displayedItems.length,
                    ),
                  ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  Widget _buildCustomerFilterPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6.5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFDCE3D8),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
