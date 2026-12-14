import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_catalog.dart';
import '../../models/nursery_model.dart';
import '../../models/plant_model.dart';
import '../../models/report_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/distance_badge.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/nursery_contact_helper.dart';
import '../../widgets/plant_image_widget.dart';
import '../../widgets/variety_chip.dart';
import 'nursery_detail_screen.dart';

class PlantDetailScreen extends StatefulWidget {
  final Plant plant;
  final Nursery? nursery;
  final double distanceKm;

  const PlantDetailScreen({
    super.key,
    required this.plant,
    this.nursery,
    this.distanceKm = 0.0,
  });

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  int _selectedVarietyIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nId = widget.nursery?.id ?? widget.plant.nurseryId;
      if (nId.isNotEmpty) {
        Provider.of<TreeBazzarProvider>(context, listen: false)
            .trackPlantDetailView(nId);
      }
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
            s.t("तक्रार / त्रुटी नोंदवा", "Report an Issue"),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t("या रोपाबाबत किंवा रोपवाटिकेबाबत तक्रार नोंदवा:", "Select the reason for reporting this listing:"),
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
                      targetType: 'plant',
                      targetId: widget.plant.id,
                      targetTitle: widget.plant.getName(s.lang),
                      nurseryId: widget.nursery?.id ?? '',
                      nurseryName: widget.nursery?.nurseryName ?? '',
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
                  targetType: 'plant',
                  targetId: widget.plant.id,
                  targetTitle: widget.plant.getName(s.lang),
                  nurseryId: widget.nursery?.id ?? '',
                  nurseryName: widget.nursery?.getName(s.lang) ?? 'TreeBazzar Partner',
                  reason: selectedReason,
                  description: descController.text.trim(),
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        s.t("आपली तक्रार यशस्वीरीत्या नोंदवली गेली आहे. ॲडमिन टीम लवकरच तपासणी करेल.", "Report submitted successfully. Administrator will review it."),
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

  void _showBulkEnquiryDialog(
    BuildContext context,
    TreeBazzarProvider provider,
    Plant plant,
    Nursery? nursery,
    PlantVariety? variety,
  ) {
    if (variety == null) return;
    final s = provider.s;
    final qtyController = TextEditingController(text: "500");
    final noteController = TextEditingController();
    int qty = 500;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          final estTotal = variety.price * qty;
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        s.t("शेतकरी घाऊक मागणी (Bulk Enquiry)", "Farmer Bulk Plant Enquiry"),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "${plant.getName(s.lang)} — ${variety.getName(s.lang)} (₹${variety.price.toInt()} ${s.perPlant})",
                  style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Text(
                  s.t("आवश्यक रोपांची संख्या (Quantity):", "Required Plants Quantity:"),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary),
                      onPressed: () {
                        if (qty > 50) {
                          setSheetState(() {
                            qty -= 50;
                            qtyController.text = "$qty";
                          });
                        }
                      },
                    ),
                    Expanded(
                      child: TextField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onChanged: (val) {
                          final parsed = int.tryParse(val) ?? 0;
                          if (parsed > 0) {
                            setSheetState(() => qty = parsed);
                          }
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                      onPressed: () {
                        setSheetState(() {
                          qty += 50;
                          qtyController.text = "$qty";
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t("अंदाजे एकूण रक्कम:", "Estimated Total:"),
                        style: const TextStyle(fontSize: 13, color: AppColors.textDark),
                      ),
                      Text(
                        "₹${estTotal.toInt()}",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: s.t("विशेष सूचना / लागवडीची तारीख (ऐच्छिक)...", "Special note / plantation date (optional)..."),
                    hintStyle: const TextStyle(fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (qty <= 0) return;
                      final targetNursery = nursery ??
                          Nursery(
                            id: plant.nurseryId,
                            ownerUid: '',
                            nurseryName: 'TreeBazzar Verified Nursery',
                            ownerName: 'मालक',
                            phone: '9822012345',
                            whatsapp: '9822012345',
                            address: '',
                            city: 'सांगली',
                            district: 'सांगली',
                            latitude: 0,
                            longitude: 0,
                            nurseryImages: [],
                          );

                      await provider.submitFarmerEnquiry(
                        plant: plant,
                        variety: variety,
                        quantity: qty,
                        nursery: targetNursery,
                        note: noteController.text.trim(),
                      );

                      if (ctx.mounted) Navigator.pop(ctx);

                      final plantTitle = plant.getName(s.lang);
                      final varietyTitle = variety.getName(s.lang);
                      final nurseryName = targetNursery.getName(s.lang);
                      final msg = provider.isMarathi
                          ? "नमस्कार $nurseryName, मी TreeBazzar ॲपवरून शेतकरी घाऊक मागणी करत आहे:\n\n🌱 रोप: $plantTitle\n🌿 व्हरायटी: $varietyTitle\n📦 संख्या: $qty रोपे\n💰 अंदाजे रक्कम: ₹${estTotal.toInt()}\n📍 लोकेशन: ${provider.currentLocation.cityName}\n${noteController.text.trim().isNotEmpty ? "📝 टीप: ${noteController.text.trim()}\n" : ""}\nकृपया उपलब्धता व दर निश्चिती सांगा."
                          : "Hello $nurseryName, I am submitting a bulk farmer enquiry via Tree Bazaar:\n\n🌱 Plant: $plantTitle\n🌿 Variety: $varietyTitle\n📦 Quantity: $qty plants\n💰 Approx Total: ₹${estTotal.toInt()}\n📍 Location: ${provider.currentLocation.cityName}\n${noteController.text.trim().isNotEmpty ? "📝 Note: ${noteController.text.trim()}\n" : ""}\nPlease confirm availability and delivery.";

                      final nId = targetNursery.id.isNotEmpty ? targetNursery.id : plant.nurseryId;
                      if (nId.isNotEmpty) provider.trackWhatsappClick(nId);

                      UrlHelper.openWhatsApp(
                        phoneNumber: targetNursery.whatsapp.isNotEmpty ? targetNursery.whatsapp : targetNursery.phone,
                        message: msg,
                      );
                    },
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      s.t("WhatsApp वर घाऊक मागणी पाठवा", "Send Bulk Enquiry on WhatsApp"),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final plant = widget.plant;
    final nursery = widget.nursery;
    final selectedVariety = plant.varieties.isNotEmpty
        ? plant.varieties[_selectedVarietyIndex]
        : null;

    final plantName = s.getPlantName(nameMr: plant.nameMr, nameEn: plant.nameEn);
    final categoryName = s.translateCategory(plant.category);

    final catLower = "${plant.category} ${plant.subcategory ?? ''}".toLowerCase();
    final bool isTc = catLower.contains("टिश्यू") || catLower.contains("टिश्यु") || catLower.contains("tissue");
    final bool isCocopeat = catLower.contains("कोकोपीट") ||
        catLower.contains("cocopeat") ||
        catLower.contains("coir") ||
        catLower.contains("perlite") ||
        catLower.contains("vermiculite");
    final bool isSeeds = catLower.contains("बियाणे") ||
        (catLower.contains("seed") && !catLower.contains("seedling"));
    final bool isTrays = catLower.contains("ट्रे") ||
        catLower.contains("tray") ||
        catLower.contains("कॅव्हिटी") ||
        catLower.contains("cavity") ||
        catLower.contains("root trainer");
    final bool isMachinery = catLower.contains("मशिनरी") ||
        catLower.contains("machinery") ||
        catLower.contains("उपकरण") ||
        catLower.contains("equipment") ||
        catLower.contains("पंप") ||
        catLower.contains("sprayer") ||
        catLower.contains("tool");
    final bool isLab = catLower.contains("परीक्षण") ||
        catLower.contains("testing") ||
        (catLower.contains("lab") && !isTc);
    final bool isFertilizerOrPot = catLower.contains("खत") ||
        catLower.contains("fertilizer") ||
        catLower.contains("पॉटींग") ||
        catLower.contains("potting") ||
        catLower.contains("कुंडी") ||
        catLower.contains("औषध") ||
        catLower.contains("pesticide");
    final bool isNonPlant = isCocopeat ||
        isSeeds ||
        isTrays ||
        isMachinery ||
        isLab ||
        isFertilizerOrPot;
    final String? customUnit = selectedVariety != null &&
            selectedVariety.varietyName.trim().isNotEmpty &&
            selectedVariety.varietyName.trim().toLowerCase() != "standard" &&
            (isNonPlant ||
                (selectedVariety.note != null &&
                    selectedVariety.note!.trim() == selectedVariety.varietyName.trim()))
        ? selectedVariety.getName(s.lang).trim()
        : null;
    final String unitLabel = (customUnit != null && customUnit.isNotEmpty)
        ? "/ $customUnit"
        : (isLab
            ? s.t("/ सेवा", "/ service")
            : (isNonPlant ? s.t("/ नग", "/ unit") : s.perPlantUnit));
    final String descriptionText = plant.getDescription(s.lang).trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Collapsible Image App Bar
          SliverAppBar(
            expandedHeight: 280,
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
              // Favorite Button
              CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.35),
                child: IconButton(
                  icon: Icon(
                    provider.isPlantFavorite(plant.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: provider.isPlantFavorite(plant.id) ? Colors.redAccent : Colors.white,
                    size: 20,
                  ),
                  onPressed: () {
                    provider.togglePlantFavorite(plant.id);
                  },
                ),
              ),
              const SizedBox(width: 6),

              // Report Issue Button
              CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.35),
                child: IconButton(
                  icon: const Icon(Icons.report_problem_outlined, color: Colors.white, size: 20),
                  tooltip: s.t("तक्रार नोंदवा", "Report Issue"),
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
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PlantImageWidget(plant: plant, fit: BoxFit.cover),
                  // Gradient Overlay
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black38,
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Distance Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          categoryName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      if (widget.distanceKm > 0)
                        DistanceBadge(distanceKm: widget.distanceKm)
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.botanicalLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.verified, size: 13, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Text(
                                isLab
                                    ? s.t("प्रमाणित सेवा", "Verified Service")
                                    : (isNonPlant
                                        ? s.t("प्रमाणित उत्पादन", "Verified Product")
                                        : s.t("प्रमाणित रोप", "Verified Plant")),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    plantName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (plant.scientificName != null && plant.scientificName!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        plant.scientificName!.trim(),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (!s.isEn && plant.nameEn.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        plant.nameEn,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textLight,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Price Display
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        selectedVariety != null
                            ? "₹${selectedVariety.price.toInt()}"
                            : (plant.minPrice == plant.maxPrice
                                ? "₹${plant.minPrice.toInt()}"
                                : "₹${plant.minPrice.toInt()} - ₹${plant.maxPrice.toInt()}"),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          unitLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: plant.hasStock ? AppColors.successBg : AppColors.errorBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          plant.hasStock ? s.inStockLong : s.outOfStockLong,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: plant.hasStock ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (plant.wholesalePrice != null || plant.deliveryAvailable) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F8F4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD4EAD9)),
                      ),
                      child: Row(
                        children: [
                          if (plant.wholesalePrice != null) ...[
                            const Icon(Icons.local_offer_rounded, size: 16, color: Color(0xFF1B5E20)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t("शेतकरी घाऊक दर (Bulk Rate)", "Farmer Wholesale Rate"),
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                                  ),
                                  Text(
                                    "₹${plant.wholesalePrice!.toInt()} $unitLabel (${plant.minWholesaleQty ?? 50}+ ${s.t("नगांसाठी", "units")})",
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF1B5E20)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (plant.deliveryAvailable) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F2FD),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.local_shipping_rounded, size: 14, color: Color(0xFF1565C0)),
                                  const SizedBox(width: 4),
                                  Text(
                                    s.t("वाहतूक उपलब्ध", "Delivery Available"),
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),

                  // Planta Quick Specs 4-Box Row (live plants only)
                  if (!isNonPlant) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          _buildQuickSpecTile(
                            icon: Icons.wb_sunny_rounded,
                            color: AppColors.sunAmber,
                            bgColor: AppColors.sunAmberSoft,
                            title: s.sunlight,
                            value: plant.getSunlight(s.lang) ?? (s.t("६+ तास ऊन", "Full Sun")),
                          ),
                          _buildSpecDivider(),
                          _buildQuickSpecTile(
                            icon: Icons.water_drop_rounded,
                            color: AppColors.waterBlue,
                            bgColor: AppColors.waterBlueSoft,
                            title: s.watering,
                            value: plant.getWatering(s.lang) ?? (s.t("२ दिवसांनी", "Every 2d")),
                          ),
                          _buildSpecDivider(),
                          _buildQuickSpecTile(
                            icon: Icons.height_rounded,
                            color: AppColors.primary,
                            bgColor: AppColors.botanicalLight,
                            title: s.size,
                            value: plant.getSize(s.lang) ?? (s.t("१ - २ फूट", "1-2 ft")),
                          ),
                          _buildSpecDivider(),
                          _buildQuickSpecTile(
                            icon: Icons.thermostat_rounded,
                            color: AppColors.humidityTeal,
                            bgColor: AppColors.humidityTealSoft,
                            title: s.humidity,
                            value: plant.getHumidity(s.lang) ?? (s.t("साधारण", "Medium")),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Varieties Selection Section
                  if (plant.varieties.isNotEmpty) ...[
                    Text(
                      s.selectVariety,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(plant.varieties.length, (idx) {
                        final v = plant.varieties[idx];
                        return VarietyChip(
                          variety: v,
                          isSelected: _selectedVarietyIndex == idx,
                          onTap: () {
                            setState(() {
                              _selectedVarietyIndex = idx;
                            });
                          },
                        );
                      }),
                    ),
                    if (selectedVariety?.note != null && selectedVariety!.note!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.info_outline, size: 14, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            "${s.t('टीप', 'Note')}: ${selectedVariety.getNote(s.lang)}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],

                  // How to care / पाणी व काळजी कार्ड (Planta Screen 8)
                  if (plant.getCareGuide(s.lang) != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.botanicalLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.tips_and_updates_rounded, color: AppColors.primary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                s.howToCare,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            plant.getCareGuide(s.lang)!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textDark,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Description
                  if (descriptionText.isNotEmpty) ...[
                    Text(
                      isLab
                          ? s.t("सेवेची माहिती व वैशिष्ट्ये:", "Service Details:")
                          : (isNonPlant
                              ? s.t("उत्पादनाची माहिती व वैशिष्ट्ये:", "Product Details:")
                              : s.plantDetails),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      descriptionText,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMedium,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Detailed Specifications (Plant / Material Details)
                  if (plant.plantAge != null || plant.potSize != null || plant.potType != null || plant.subcategory != null) ...[
                    Builder(
                      builder: (context) {
                        final String sectionTitle;
                        if (isTc) {
                          sectionTitle = s.t("टिश्यू कल्चर माहिती व वैशिष्ट्ये", "Tissue Culture Details");
                        } else if (isCocopeat) {
                          sectionTitle = s.t("कोकोपीट तांत्रिक माहिती व पॅकिंग", "Cocopeat Details & Packing");
                        } else if (isSeeds) {
                          sectionTitle = s.t("बियाणे तपशील व उगवण क्षमता", "Seed Details & Germination");
                        } else if (isTrays) {
                          sectionTitle = s.t("ट्रे तपशील व जाडी", "Tray Specifications & Thickness");
                        } else if (isMachinery) {
                          sectionTitle = s.t("मशिनरी क्षमता व वॉरंटी तपशील", "Machinery Capacity & Warranty");
                        } else if (isLab) {
                          sectionTitle = s.t("परीक्षण पॅकेज व घटक तपशील", "Testing Package Details");
                        } else {
                          sectionTitle = s.t("रोपाची सविस्तर माहिती", "Plant Specifications");
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sectionTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  if (plant.subcategory != null && plant.subcategory!.isNotEmpty)
                                    _buildSpecRow(
                                      icon: Icons.account_tree_outlined,
                                      label: s.t("उप-कॅटेगरी", "Subcategory"),
                                      value: AppCatalog.get(s.lang, mr: plant.subcategory, en: plant.subcategory) ?? plant.subcategory!,
                                    ),
                                  if (plant.potSize != null && plant.potSize!.isNotEmpty)
                                    _buildSpecRow(
                                      icon: Icons.straighten_rounded,
                                      label: () {
                                        if (isTc) return s.t("हार्डनिंग स्टेज", "Hardening Stage");
                                        if (isCocopeat) return s.t("ब्लॉक / पॅक साईज", "Pack Size");
                                        if (isSeeds) return s.t("पाकीट साईज / संख्या", "Pack Size");
                                        if (isTrays) return s.t("कॅव्हिटी संख्या", "Cavities");
                                        if (isMachinery) return s.t("मोटर / क्षमता", "Capacity / HP");
                                        if (isLab) return s.t("तपासले जाणारे घटक", "Parameters");
                                        return s.t("कुंडी आकार", "Pot Size");
                                      }(),
                                      value: AppCatalog.translateNote(plant.potSize!, s.lang),
                                    ),
                                  if (plant.plantHeight != null && plant.plantHeight!.isNotEmpty)
                                    _buildSpecRow(
                                      icon: Icons.height_rounded,
                                      label: () {
                                        if (isTc) return s.t("किमान बुकिंग प्रमाण", "Min Booking Qty");
                                        if (isCocopeat) return s.t("विस्तार क्षमता", "Expansion");
                                        if (isSeeds) return s.t("शुद्धता %", "Purity %");
                                        if (isTrays) return s.t("शीट जाडी", "Thickness");
                                        if (isMachinery) return s.t("पॉवर सोर्स", "Power Source");
                                        if (isLab) return s.t("आवश्यक नमुना", "Sample Size");
                                        return s.t("उंची", "Height");
                                      }(),
                                      value: AppCatalog.translateNote(plant.plantHeight!, s.lang),
                                    ),
                                  if (plant.plantAge != null && plant.plantAge!.isNotEmpty)
                                    _buildSpecRow(
                                      icon: Icons.calendar_month_outlined,
                                      label: () {
                                        if (isTc) return s.t("डिलिव्हरी कालावधी", "Ready Period");
                                        if (isCocopeat) return s.t("EC स्तर / क्षारता", "EC Level");
                                        if (isSeeds) return s.t("उगवण क्षमता", "Germination Rate");
                                        if (isTrays) return s.t("बंडल साईज", "Bundle Size");
                                        if (isMachinery) return s.t("वॉरंटी", "Warranty");
                                        if (isLab) return s.t("रिपोर्ट कालावधी", "Delivery Time");
                                        return s.t("रोपाचे वय", "Plant Age");
                                      }(),
                                      value: AppCatalog.translateNote(plant.plantAge!, s.lang),
                                    ),
                                  if (plant.potType != null && plant.potType!.isNotEmpty)
                                    _buildSpecRow(
                                      icon: Icons.local_florist_outlined,
                                      label: () {
                                        if (isTc) return s.t("लॅब सर्टिफिकेशन", "Certification");
                                        if (isCocopeat) return s.t("मटेरियल ग्रेड", "Grade");
                                        if (isSeeds) return s.t("बीज प्रक्रिया", "Treatment");
                                        if (isTrays) return s.t("मटेरियल प्रकार", "Material");
                                        if (isMachinery) return s.t("कार्यपद्धती", "Operation");
                                        if (isLab) return s.t("अहवाल व सल्ला", "Advisory");
                                        return s.t("कुंडी प्रकार", "Pot Type");
                                      }(),
                                      value: AppCatalog.translateNote(plant.potType!, s.lang),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Nursery Provider Box
                  Text(
                    s.nurseryProviderDetails,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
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
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: AppColors.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.storefront, color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          nursery != null
                                              ? nursery.getName(s.lang)
                                              : (s.t("TreeBazzar प्रमाणित विक्रेता", "TreeBazzar Verified Partner")),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (nursery?.isVerified ?? true) ...[
                                        const SizedBox(width: 5),
                                        const Icon(Icons.verified, size: 16, color: AppColors.primary),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    nursery != null
                                        ? "${s.ownerLabel}: ${nursery.getOwnerName(s.lang)}"
                                        : (s.t("खात्रीशीर शेतकरी / रोपवाटिका", "Certified Nursery Seller")),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textLight),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                nursery != null
                                    ? "${nursery.getAddress(s.lang)}, ${nursery.getCity(s.lang)}"
                                    : (s.t("सांगली व कोल्हापूर परिसर, महाराष्ट्र", "Sangli & Kolhapur Region, Maharashtra")),
                                style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textLight),
                            const SizedBox(width: 6),
                            Text(
                              nursery != null
                                  ? nursery.getOpeningHours(s.lang)
                                  : (s.t("सकाळी ८:०० ते संध्याकाळी ७:००", "8:00 AM - 7:00 PM")),
                              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                            ),
                          ],
                        ),
                        if (nursery != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => NurseryDetailScreen(nursery: nursery),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.visibility, size: 14),
                                  label: Text(s.nurseryProfileBtn, style: const TextStyle(fontSize: 11)),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.textDark,
                                    side: const BorderSide(color: AppColors.border),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    UrlHelper.openMapNavigation(
                                      latitude: nursery.latitude,
                                      longitude: nursery.longitude,
                                      destinationName: nursery.getName(s.lang),
                                    );
                                  },
                                  icon: const Icon(Icons.directions, size: 14),
                                  label: Text(s.viewDirections, style: const TextStyle(fontSize: 11)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 90), // Spacing for bottom bar
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Sticky Contact Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 44,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Phone Call Button
                Expanded(
                  flex: 3,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final nId = nursery?.id ?? widget.plant.nurseryId;
                      if (nId.isNotEmpty) provider.trackCallClick(nId);
                      if (nursery != null) {
                        NurseryContactHelper.callNursery(context, nursery);
                      } else {
                        UrlHelper.makePhoneCall("9822012345");
                      }
                    },
                    icon: const Icon(Icons.call, size: 16),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.callNursery,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Farmer Bulk Enquiry Button
                Expanded(
                  flex: 4,
                  child: OutlinedButton.icon(
                    onPressed: () => _showBulkEnquiryDialog(context, provider, plant, nursery, selectedVariety),
                    icon: const Icon(Icons.agriculture_rounded, size: 16, color: AppColors.earth),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.t("घाऊक मागणी", "Bulk Order"),
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.earth,
                        ),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.earth,
                      side: const BorderSide(color: AppColors.earth, width: 1.5),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // WhatsApp Chat Button
                Expanded(
                  flex: 4,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final nId = nursery?.id ?? widget.plant.nurseryId;
                      if (nId.isNotEmpty) provider.trackWhatsappClick(nId);
                      final nurseryName = nursery?.nurseryName ?? "TreeBazzar";
                      final varietyName = selectedVariety?.varietyName ?? "";
                      final plantTitle = plant.getName(s.lang);
                      final msg = provider.isMarathi
                          ? "नमस्कार $nurseryName, मला TreeBazzar वरून '$plantTitle'${varietyName.isNotEmpty ? " ($varietyName)" : ""} खरेदी करायचे आहे. कृपया उपलब्धता सांगा."
                          : "Hello $nurseryName, I am inquiring from Tree Bazaar about '$plantTitle'${varietyName.isNotEmpty ? " ($varietyName)" : ""}. Please let me know the availability.";
                      if (nursery != null) {
                        NurseryContactHelper.whatsAppNursery(
                          context,
                          nursery,
                          message: msg,
                        );
                      } else {
                        UrlHelper.openWhatsApp(
                          phoneNumber: "9822012345",
                          message: msg,
                        );
                      }
                    },
                    icon: Image.asset(
                      'assets/images/whatsapp.png',
                      width: 18,
                      height: 18,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.chat_rounded, size: 16),
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.askOnWhatsApp,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildQuickSpecTile({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textLight,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecDivider() {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.border,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildSpecRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textMedium, fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
