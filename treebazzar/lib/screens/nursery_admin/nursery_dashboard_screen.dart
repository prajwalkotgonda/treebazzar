import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/analytics_model.dart';
import '../../models/enquiry_model.dart';
import '../../models/nursery_model.dart';
import '../../models/plant_model.dart';
import '../../models/seller_material_catalog.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/plant_image_widget.dart';
import '../role_selection_screen.dart';
import '../subscription/nursery_subscription_paywall_screen.dart';
import '../../models/subscription_model.dart';
import '../../services/subscription_service.dart';
import '../auth/seller_category_selection_screen.dart';
import 'add_edit_plant_screen.dart';
import 'nursery_profile_screen.dart';

class NurseryDashboardScreen extends StatefulWidget {
  final String? activeCategory;
  final String? activeCategoryId;

  const NurseryDashboardScreen({
    super.key,
    this.activeCategory,
    this.activeCategoryId,
  });

  @override
  State<NurseryDashboardScreen> createState() => _NurseryDashboardScreenState();
}

class _NurseryDashboardScreenState extends State<NurseryDashboardScreen> {
  int _selectedTab = 0; // 0: Inventory, 1: Farmer Leads
  String _inventoryFilter = "all"; // "all" | "plants" | "materials"
  String? _currentCategory;
  String? _currentCategoryId;

  @override
  void initState() {
    super.initState();
    _currentCategory = widget.activeCategory;
    _currentCategoryId = widget.activeCategoryId;
    if (_currentCategoryId != null && _currentCategoryId!.isNotEmpty) {
      _inventoryFilter = _currentCategoryId!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = Provider.of<TreeBazzarProvider>(context, listen: false);
      final nursery = p.loggedInOwnerNursery;
      if (nursery != null) {
        p.loadAnalyticsForNursery(nursery.id);
        SubscriptionService().getOrInitSubscription(
          nurseryId: nursery.id,
          ownerName: nursery.ownerName,
          ownerPhone: nursery.phone,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final nursery = provider.loggedInOwnerNursery;

    if (nursery != null) {
      return StreamBuilder<NurserySubscription?>(
        stream: SubscriptionService().streamNurserySubscription(nursery.id),
        builder: (context, snapshot) {
          final sub = snapshot.data;
          // Requirement 1 & 2: After 6 days, show Premium Subscription screen
          if (sub != null && !sub.hasActiveAccess) {
            return NurserySubscriptionPaywallScreen(
              nurseryId: nursery.id,
              nurseryName: nursery.getName(s.lang),
              ownerName: nursery.getOwnerName(s.lang),
              ownerPhone: nursery.phone,
              isEmbedded: true,
            );
          }

          return _buildDashboardScaffold(context, provider, s, nursery);
        },
      );
    }

    return _buildDashboardScaffold(context, provider, s, nursery);
  }

  Widget _buildDashboardScaffold(
    BuildContext context,
    TreeBazzarProvider provider,
    S s,
    Nursery? nursery,
  ) {
    final effectiveNurseryId = nursery?.id.trim() ?? "";
    final plants = effectiveNurseryId.isNotEmpty
        ? provider.getPlantsForNursery(effectiveNurseryId)
        : provider.myNurseryPlants;
    final leads = provider.getEnquiriesForNursery(effectiveNurseryId);

    final bool hasMaterialCategory = nursery != null &&
        nursery.specialties.any((spec) {
          final l = spec.toLowerCase();
          return l.contains("कुंडी") ||
              l.contains("कुंड्या") ||
              l.contains("पॉट") ||
              l.contains("ताडपत्री") ||
              l.contains("शेडनेट") ||
              l.contains("कोकोपीट") ||
              l.contains("माती") ||
              l.contains("खत") ||
              l.contains("सिंचन") ||
              l.contains("अवजारे") ||
              l.contains("आधार") ||
              l.contains("पॅकिंग") ||
              l.contains("बियाणे") ||
              l.contains("ट्रे") ||
              l.contains("मशिनरी") ||
              l.contains("हार्डवेअर") ||
              l.contains("लॅब") ||
              l.contains("मत्स्य") ||
              l.contains("पशुखाद्य");
        });

    final bool hasPlantCategory = nursery != null &&
        (nursery.specialties.isEmpty ||
            nursery.specialties.any((spec) {
              if (SellerMaterialCatalog.isMaterialCategory(spec)) return false;
              final l = spec.toLowerCase();
              return l.contains("रोपवाटिका") ||
                  l.contains("रोप") ||
                  l.contains("कलम") ||
                  l.contains("झाड") ||
                  l.contains("टिश्यू") ||
                  l.contains("plant");
            }));

    final bool isSpecificMaterialCategory = _currentCategoryId != null
        ? (_currentCategoryId != 'nursery_plants' && _currentCategoryId != 'tissue_culture')
        : (_currentCategory != null &&
            !_currentCategory!.toLowerCase().contains("रोप") &&
            !_currentCategory!.toLowerCase().contains("कलम") &&
            !_currentCategory!.toLowerCase().contains("झाड") &&
            !_currentCategory!.toLowerCase().contains("plant"));

    final bool isMaterial = isSpecificMaterialCategory || (hasMaterialCategory && !hasPlantCategory);
    final bool hasBothCategories = !isSpecificMaterialCategory && hasMaterialCategory && hasPlantCategory;

    bool isItemMaterial(Plant p) {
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

    final plantOnlyPlants = plants.where((p) => !isItemMaterial(p)).toList();
    final materialOnlyPlants = plants.where((p) => isItemMaterial(p)).toList();

    final List<Plant> displayedPlants;
    if (_inventoryFilter == "plants") {
      displayedPlants = plantOnlyPlants;
    } else if (_inventoryFilter == "materials") {
      displayedPlants = materialOnlyPlants;
    } else if (_inventoryFilter != "all") {
      // Match specific category ID
      final targetCat = SellerMaterialCatalog.categories.firstWhere(
        (c) => c.id == _inventoryFilter,
        orElse: () => SellerMaterialCatalog.categories.first,
      );
      displayedPlants = plants.where((p) {
        final pCategory = p.category.toLowerCase();
        final pSubcategory = (p.subcategory ?? '').toLowerCase();
        final cName = targetCat.getName(s).toLowerCase();
        final cId = targetCat.id.toLowerCase();
        if (pCategory == cName || pSubcategory == cName) return true;
        if (pCategory.contains(cId) || pSubcategory.contains(cId)) return true;

        final pText = "${p.category} ${p.subcategory ?? ''} ${p.nameMr} ${p.nameEn}".toLowerCase();
        if (cId == 'cocopeat' && (pText.contains("कोकोपीट") || pText.contains("cocopeat"))) return true;
        if (cId == 'seeds_producer' && (pText.contains("बियाणे") || pText.contains("seed"))) return true;
        if (cId == 'nursery_trays' && (pText.contains("ट्रे") || pText.contains("tray"))) return true;
        if (cId == 'machinery_equipment' && (pText.contains("मशिन") || pText.contains("equipment") || pText.contains("machinery"))) return true;
        if (cId == 'tissue_culture' && (pText.contains("टिश्यू") || pText.contains("tissue"))) return true;
        if (cId == 'soil_water_testing' && (pText.contains("माती") || pText.contains("testing") || pText.contains("पाणी") || pText.contains("लॅब"))) return true;
        if (cId == 'nursery_plants') {
          final isOther = pText.contains("कोकोपीट") || pText.contains("बियाणे") || pText.contains("ट्रे") || pText.contains("मशिन") || pText.contains("testing");
          if (!isOther) return true;
        }

        return pText.contains(cName) ||
            cName.contains(pText) ||
            targetCat.subItems.any((sub) =>
                pText.contains(sub.nameMr.toLowerCase()) ||
                pText.contains(sub.nameEn.toLowerCase()));
      }).toList();
    } else {
      displayedPlants = plants;
    }

    final inStockCount = displayedPlants.where((p) => p.hasStock).length;
    final totalVarieties = displayedPlants.fold<int>(0, (sum, p) => sum + p.varieties.length);

    Future<void> confirmDashboardLogout(BuildContext context, TreeBazzarProvider provider, S s) async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.logout_rounded, color: Colors.redAccent),
              const SizedBox(width: 8),
              Text(
                s.t("लॉगआउट करायचे आहे का?", "Confirm Logout?"),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            s.t(
              "लॉगआउट केल्यावर आपण नवीन किंवा दुसऱ्या मोबाईल नंबरने नोंदणी/लॉगिन करू शकता.",
              "Logging out allows you to log in or register with a different mobile number.",
            ),
            style: const TextStyle(fontSize: 13.5),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(s.t("लॉगआउट करा", "Logout")),
            ),
          ],
        ),
      );

      if (confirm == true) {
        provider.logout();
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
            (route) => false,
          );
        }
      }
    }

    void handleBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SellerCategorySelectionScreen()),
        );
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        handleBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
            tooltip: s.t("मागे जा (कॅटेगरी निवडा)", "Back (Categories)"),
            onPressed: handleBack,
          ),
          backgroundColor: Colors.white,
          elevation: 0.5,
          centerTitle: true,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _currentCategory != null && _currentCategory!.isNotEmpty
                    ? _currentCategory!
                    : (nursery?.getName(s.lang) ?? s.t("व्यवसाय डॅशबोर्ड", "Business Dashboard")),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      nursery != null
                          ? "${s.ownerLabel}: ${nursery.getOwnerName(s.lang)}"
                          : s.activeAndApproved,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMedium,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        actions: [
          // Nursery Profile / Edit Button
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, color: AppColors.earth, size: 24),
            tooltip: s.t("माहिती बदला", "Edit Profile"),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NurseryProfileScreen()),
              );
            },
          ),

          // Language Switch Button
          const LanguageSwitchButton(isCompact: true),

          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
            tooltip: s.t("लॉगआउट / खाते बदला", "Logout / Switch Account"),
            onPressed: () => confirmDashboardLogout(context, provider, s),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🌟 Subscription Management Banner (Manage Subscription)
            if (nursery != null) _buildSubscriptionManageCard(context, nursery, s),

            // Analytics Metric Cards
            Row(
              children: [
                _buildStatCard(
                  title: isMaterial ? s.t("एकूण प्रॉडक्ट्स", "Total Products") : s.totalPlants,
                  count: displayedPlants.length.toString(),
                  icon: isMaterial ? Icons.inventory_2_rounded : Icons.local_florist,
                  color: AppColors.primary,
                  onTap: () => _showTotalPlantsSheet(context, provider, displayedPlants, isMaterial),
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  title: s.inStockPlants,
                  count: inStockCount.toString(),
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                  onTap: () => _showInStockPlantsSheet(context, provider, displayedPlants, isMaterial),
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  title: s.totalVarieties,
                  count: totalVarieties.toString(),
                  icon: Icons.format_list_bulleted,
                  color: AppColors.warning,
                  onTap: () => _showTotalVarietiesSheet(context, provider, displayedPlants, isMaterial),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Contact Analytics Row (Feature #5: Verified accurate real-time click counts)
            if (nursery != null)
              StreamBuilder<NurseryAnalytics?>(
                stream: provider.streamAnalyticsForNursery(nursery.id),
                builder: (context, snapshot) {
                  final activeAnalytics = snapshot.data ?? provider.getAnalyticsForNursery(nursery.id);
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _showAnalyticsDetailSheet(
                        context,
                        provider,
                        activeAnalytics,
                        nursery,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    s.t("ग्राहकांच्या संपर्काची आकडेवारी (Live Click Analytics)", "Customer Contact Activity (Live Clicks)"),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "${activeAnalytics.totalInteractions} ${s.t('संपर्क', 'Interactions')}",
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                                      ),
                                      const SizedBox(width: 3),
                                      const Icon(Icons.arrow_forward_ios_rounded, size: 9, color: AppColors.primary),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildContactMetric(
                                  icon: Icons.visibility_outlined,
                                  color: AppColors.primary,
                                  count: activeAnalytics.profileViews,
                                  label: s.t("प्रोफाइल पाहिले", "Profile Views"),
                                  onTap: () => _showAnalyticsDetailSheet(context, provider, activeAnalytics, nursery),
                                ),
                                _buildContactMetric(
                                  icon: Icons.eco_outlined,
                                  color: AppColors.humidityTeal,
                                  count: activeAnalytics.plantDetailViews,
                                  label: s.t("रोपे पाहिली", "Plant Views"),
                                  onTap: () => _showAnalyticsDetailSheet(context, provider, activeAnalytics, nursery),
                                ),
                                _buildContactMetric(
                                  icon: Icons.chat_rounded,
                                  color: const Color(0xFF25D366),
                                  count: activeAnalytics.whatsappClicks,
                                  label: "WhatsApp",
                                  onTap: () => _showAnalyticsDetailSheet(context, provider, activeAnalytics, nursery),
                                ),
                                _buildContactMetric(
                                  icon: Icons.phone_outlined,
                                  color: AppColors.waterBlue,
                                  count: activeAnalytics.callClicks,
                                  label: s.t("कॉल क्लीक", "Calls"),
                                  onTap: () => _showAnalyticsDetailSheet(context, provider, activeAnalytics, nursery),
                                ),
                                _buildContactMetric(
                                  icon: Icons.agriculture_rounded,
                                  color: AppColors.earth,
                                  count: activeAnalytics.bulkEnquiries,
                                  label: s.t("घाऊक मागणी", "Bulk Orders"),
                                  onTap: () => _showAnalyticsDetailSheet(context, provider, activeAnalytics, nursery),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 20),



            // 2-Tab Segmented Switcher: Inventory vs Live Buyer Leads
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EFE9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedTab = 0),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTab == 0 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedTab == 0
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 16,
                              color: _selectedTab == 0 ? AppColors.primary : AppColors.textMedium,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                hasBothCategories
                                    ? "${s.t('आमची उत्पादने', 'Our Products')} (${plants.length})"
                                    : (isMaterial
                                        ? "${s.t('माझे प्रॉडक्ट्स', 'My Products')} (${plants.length})"
                                        : "${s.t('माझे प्रॉडक्ट्स', 'My Products')} (${plants.length})"),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: _selectedTab == 0 ? FontWeight.bold : FontWeight.w500,
                                  color: _selectedTab == 0 ? AppColors.primaryDark : AppColors.textMedium,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedTab = 1),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTab == 1 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedTab == 1
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.agriculture_rounded,
                              size: 16,
                              color: _selectedTab == 1 ? AppColors.primary : AppColors.textMedium,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                s.t("शेतकरी ऑर्डर्स", "Buyer Leads"),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: _selectedTab == 1 ? FontWeight.bold : FontWeight.w500,
                                  color: _selectedTab == 1 ? AppColors.primaryDark : AppColors.textMedium,
                                ),
                              ),
                            ),
                            if (leads.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "${leads.length}",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Tab 0: Plants Inventory
            if (_selectedTab == 0) ...[
              // Plant Inventory Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      hasBothCategories
                          ? s.t("माझा स्टॉक (रोपे व साहित्य)", "Stock (Plants & Materials)")
                          : (isMaterial
                              ? s.t("माझा स्टॉक व साहित्याची यादी", "My Stock & Inventory")
                              : s.inventoryTitle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _inventoryFilter == "all"
                        ? (isMaterial
                            ? "${plants.length} ${s.t('प्रॉडक्ट्स', 'products')}"
                            : s.plantCountText(plants.length))
                        : "${displayedPlants.length} / ${plants.length} ${s.t('प्रॉडक्ट्स', 'items')}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Quick Filter Chips: All | Categories with Products
              if (plants.isNotEmpty) ...[
                Builder(
                  builder: (context) {
                    final Map<SellerCategoryItem, List<Plant>> categoryPlantMap = {};
                    for (final cat in SellerMaterialCatalog.categories) {
                      final matched = plants.where((p) {
                        final pText = "${p.category} ${p.subcategory ?? ''} ${p.nameMr} ${p.nameEn}".toLowerCase();
                        final cName = cat.getName(s).toLowerCase();
                        final cId = cat.id.toLowerCase();
                        return pText.contains(cName) ||
                            cName.contains(pText) ||
                            pText.contains(cId) ||
                            cat.subItems.any((sub) =>
                                pText.contains(sub.nameMr.toLowerCase()) ||
                                pText.contains(sub.nameEn.toLowerCase()));
                      }).toList();
                      if (matched.isNotEmpty) {
                        categoryPlantMap[cat] = matched;
                      }
                    }

                    if (categoryPlantMap.length <= 1) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildInventoryFilterChip(
                                label: s.t("सर्व दाखवा", "All"),
                                count: plants.length,
                                isSelected: _inventoryFilter == "all",
                                onTap: () => setState(() => _inventoryFilter = "all"),
                              ),
                              for (final entry in categoryPlantMap.entries) ...[
                                const SizedBox(width: 8),
                                _buildInventoryFilterChip(
                                  label: "${entry.key.emoji} ${entry.key.getName(s)}",
                                  count: entry.value.length,
                                  isSelected: _inventoryFilter == entry.key.id,
                                  onTap: () => setState(() => _inventoryFilter = entry.key.id),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),
              ],

              if (plants.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isMaterial ? Icons.inventory_2_outlined : Icons.eco_outlined,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        isMaterial
                            ? s.t("तुमच्याकडे अजून उत्पादने जोडलेली नाहीत", "No products added yet")
                            : s.t("तुमच्या रोपवाटिकेमध्ये अजून रोपे जोडलेली नाहीत", "No plants added to your nursery yet"),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isMaterial
                            ? s.t("आपले साहित्य व उत्पादने ग्राहकांना दाखवण्यासाठी खालील बटणावर क्लिक करून पहिले प्रॉडक्ट जोडा.", "Click below to add your first product and showcase your materials.")
                            : s.t("आपली झाडे, फुले, फळझाडे व कलमे ग्राहकांना दाखवण्यासाठी खालील बटणावर क्लिक करून पहिले रोप जोडा.", "Click below to add your first plant and showcase trees, flowers, and fruit saplings."),
                        style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: () {
                          final nid = nursery?.id ?? "";
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddEditPlantScreen(
                                nurseryId: nid,
                                initialCategory: _currentCategory,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                        label: Text(
                          s.t("पहिले प्रॉडक्ट जोडा", "Add First Product"),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                )
              else if (displayedPlants.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      const Icon(Icons.filter_list_off_rounded, size: 36, color: AppColors.textLight),
                      const SizedBox(height: 10),
                      Text(
                        s.t("या फिल्टरमध्ये कोणतीही उत्पादने आढळली नाहीत", "No products found in this filter"),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: () => setState(() => _inventoryFilter = "all"),
                        icon: const Icon(Icons.clear_all, size: 16),
                        label: Text(s.t("सर्व उत्पादने दाखवा", "Show All Items")),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayedPlants.length,
                  itemBuilder: (ctx, idx) {
                    final plant = displayedPlants[idx];
                    return _buildInventoryCard(context, provider, plant);
                  },
                ),
            ] else ...[
              // Tab 1: Live Farmer Leads View
              _buildLeadsList(context, provider, nursery, leads),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final nid = nursery?.id ?? "";
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddEditPlantScreen(
                nurseryId: nid,
                initialCategory: _currentCategory,
              ),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white),
        label: Text(
          s.t("नवीन प्रॉडक्ट जोडा", "Add New Product"),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF0FDF4),
              border: Border(
                top: BorderSide(color: Color(0xFFDCFCE7), width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => UrlHelper.callSupport(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.phone_in_talk_rounded,
                          size: 13,
                          color: Color(0xFF166534),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          s.t("मदत:", "Help:"),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF166534),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          UrlHelper.appSupportPhone,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF15803D),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 16,
                  width: 1,
                  color: const Color(0xFFCBD5E1),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                InkWell(
                  onTap: () => confirmDashboardLogout(context, provider, s),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.logout_rounded, size: 14, color: Colors.redAccent),
                        const SizedBox(width: 4),
                        Text(
                          s.t("लॉगआउट", "Logout"),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildSubscriptionManageCard(BuildContext context, Nursery nursery, S s) {
    final subService = SubscriptionService();
    return StreamBuilder<SubscriptionPlanConfig>(
      stream: subService.streamPlanConfig(),
      initialData: subService.currentPlanConfig,
      builder: (context, configSnap) {
        final planConfig = configSnap.data ?? const SubscriptionPlanConfig();
        return StreamBuilder<NurserySubscription?>(
          stream: subService.streamNurserySubscription(nursery.id),
          builder: (context, snapshot) {
            final sub = snapshot.data;
            final isPrem = sub?.isPremium == true;
            final daysLeft = isPrem
                ? (sub?.daysLeftInPremium ?? (planConfig.planDurationMonths * 30))
                : (sub?.daysLeftInTrial ?? planConfig.trialDays);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isPrem
                  ? [const Color(0xFF1E5631), const Color(0xFF2E7D32)]
                  : [const Color(0xFFFFF9E6), const Color(0xFFFFF3CD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isPrem ? const Color(0xFF81C784) : const Color(0xFFFFE082),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isPrem ? Colors.white.withValues(alpha: 0.2) : const Color(0xFFFFB300),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPrem ? Icons.verified_rounded : Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPrem
                          ? s.t("प्रीमियम सदस्यता सक्रिय ✓", "Premium Membership Active ✓")
                          : (planConfig.showDuration
                              ? s.t("${planConfig.monthsMr} महिने व्यवसाय सदस्यता प्लॅन", "${planConfig.planDurationMonths}-Month Business Plan")
                              : s.t("प्रीमियम सदस्यता", "Premium Membership")),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: isPrem ? Colors.white : const Color(0xFF5D4037),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPrem
                          ? s.t("अमर्यादित ऑर्डर्स व ग्राहक कॉल्स उपलब्ध", "Unlimited leads & customer reach")
                          : (planConfig.showDuration
                              ? s.t(
                                  "बाकी दिवस: $daysLeft • ₹${planConfig.formattedAmount} / ${planConfig.monthsMr} महिने",
                                  "$daysLeft days left • ₹${planConfig.formattedAmount} / ${planConfig.planDurationMonths} months",
                                )
                              : s.t(
                                  "बाकी दिवस: $daysLeft • ₹${planConfig.formattedAmount}",
                                  "$daysLeft days left • ₹${planConfig.formattedAmount}",
                                )),
                      style: TextStyle(
                        fontSize: 11,
                        color: isPrem ? Colors.white70 : Colors.brown.shade700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NurserySubscriptionPaywallScreen(
                        nurseryId: nursery.id,
                        nurseryName: nursery.getName(s.lang),
                        ownerName: nursery.getOwnerName(s.lang),
                        ownerPhone: nursery.phone,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPrem ? Colors.white : const Color(0xFF1E5631),
                  foregroundColor: isPrem ? const Color(0xFF1E5631) : Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    s.t("प्लॅन व्यवस्थापन", "Manage Plan"),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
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

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 8),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMedium,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.touch_app_rounded,
                      size: 11,
                      color: color.withValues(alpha: 0.7),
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

  void _showTotalPlantsSheet(
    BuildContext context,
    TreeBazzarProvider provider,
    List<Plant> plants,
    bool isMaterial,
  ) {
    final s = provider.s;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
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
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_florist,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMaterial
                                ? s.t("एकूण उत्पादने व साहित्य", "Total Products & Materials")
                                : s.t("एकूण रोपांची यादी", "Total Plants List"),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            "${plants.length} ${isMaterial ? s.t('उत्पादने जोडलेली आहेत', 'products listed') : s.t('रोपे जोडलेली आहेत', 'plants listed')}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.textLight),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),

                          const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFE5ECE7)),
              if (plants.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      isMaterial
                          ? s.t("अद्याप कोणतीही उत्पादने जोडलेली नाहीत.", "No products added yet.")
                          : s.t("अद्याप कोणतीही रोपे जोडलेली नाहीत.", "No plants added yet."),
                      style: const TextStyle(color: AppColors.textMedium),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: plants.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (c, idx) {
                      final p = plants[idx];
                      final name = p.getName(s.lang);
                      final inStockVars = p.varieties.where((v) => v.inStock).length;
                      final minPrice = p.varieties.isNotEmpty
                          ? p.varieties.map((v) => v.price).reduce((a, b) => a < b ? a : b)
                          : 0.0;
                      final maxPrice = p.varieties.isNotEmpty
                          ? p.varieties.map((v) => v.price).reduce((a, b) => a > b ? a : b)
                          : 0.0;
                      final priceText = minPrice == maxPrice
                          ? "₹${minPrice.toInt()}"
                          : "₹${minPrice.toInt()} - ₹${maxPrice.toInt()}";

                      return InkWell(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddEditPlantScreen(
                                existingPlant: p,
                                nurseryId: p.nurseryId,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAF9),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE5ECE7)),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: 52,
                                  height: 52,
                                  color: Colors.grey.shade100,
                                  child: Image.network(
                                    p.imageUrl,
                                    fit: BoxFit.cover,
                                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.local_florist,
                                      color: AppColors.primary,
                                      size: 26,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "${p.category} • ${p.varieties.length} ${s.t('प्रकार', 'varieties')}",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMedium,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              priceText,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primaryDark,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: inStockVars > 0
                                                  ? AppColors.success.withValues(alpha: 0.12)
                                                  : Colors.red.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              inStockVars > 0
                                                  ? s.t("उपलब्ध", "In Stock")
                                                  : s.t("साठा संपला", "Out of Stock"),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: inStockVars > 0
                                                    ? AppColors.success
                                                    : Colors.red,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddEditPlantScreen(
                            nurseryId: provider.loggedInOwnerNursery?.id ?? "",
                            initialCategory: _currentCategory ?? (isMaterial ? "कोकोपीट उत्पादक" : null),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    label: Text(
                      isMaterial
                          ? s.t("नवीन प्रॉडक्ट जोडा", "Add New Product")
                          : s.t("नवीन रोप जोडा", "Add New Plant"),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInStockPlantsSheet(
    BuildContext context,
    TreeBazzarProvider provider,
    List<Plant> plants,
    bool isMaterial,
  ) {
    final s = provider.s;
    final inStockPlants = plants
        .where((p) => p.varieties.any((v) => v.inStock))
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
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
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        color: AppColors.success,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMaterial
                                ? s.t("उपलब्ध साहित्य व स्टॉक", "In-Stock Products & Materials")
                                : s.t("उपलब्ध रोपे व साठा", "In-Stock Plants & Varieties"),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            "${inStockPlants.length} ${isMaterial ? s.t('उत्पादने सध्या विक्रीसाठी उपलब्ध आहेत', 'products in stock') : s.t('रोपे सध्या विक्रीसाठी उपलब्ध आहेत', 'plants available for sale')}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.textLight),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),

                          const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFE5ECE7)),
              if (inStockPlants.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      isMaterial
                          ? s.t("सध्या कोणतेही साहित्य उपलब्ध नाही.", "No products currently in stock.")
                          : s.t("सध्या कोणतीही रोपे उपलब्ध नाहीत.", "No plants currently in stock."),
                      style: const TextStyle(color: AppColors.textMedium),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: inStockPlants.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (c, idx) {
                      final p = inStockPlants[idx];
                      final name = p.getName(s.lang);
                      final availableVars = p.varieties.where((v) => v.inStock).toList();

                      return InkWell(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddEditPlantScreen(
                                existingPlant: p,
                                nurseryId: p.nurseryId,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAF9),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE5ECE7)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 48,
                                      height: 48,
                                      color: Colors.grey.shade100,
                                      child: Image.network(
                                        p.imageUrl,
                                        fit: BoxFit.cover,
                                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.eco,
                                          color: AppColors.success,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          p.category,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      "${availableVars.length} ${s.t('प्रकार उपलब्ध', 'vars in stock')}",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: availableVars.map((v) {
                                  final pText = v.price.truncateToDouble() == v.price
                                      ? v.price.toInt().toString()
                                      : v.price.toString();
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFD6E4D9)),
                                    ),
                                    child: Text(
                                      "${v.varietyName}: ₹$pText",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTotalVarietiesSheet(
    BuildContext context,
    TreeBazzarProvider provider,
    List<Plant> plants,
    bool isMaterial,
  ) {
    final s = provider.s;
    final List<Map<String, dynamic>> allVars = [];
    for (final p in plants) {
      for (final v in p.varieties) {
        allVars.add({
          "plant": p,
          "variety": v,
        });
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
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
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.format_list_bulleted,
                        color: AppColors.warning,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMaterial
                                ? s.t("एकूण सर्व प्रकार / साईझ", "All Varieties & Sizes")
                                : s.t("एकूण सर्व रोपांचे प्रकार", "All Plant Varieties"),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            "${allVars.length} ${s.t('एकूण नोंदवलेले प्रकार व दर', 'total registered varieties & rates')}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.textLight),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),

                          const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFE5ECE7)),
              if (allVars.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      isMaterial
                          ? s.t("अद्याप कोणतेही प्रकार नोंदवलेले नाहीत.", "No varieties registered yet.")
                          : s.t("अद्याप कोणतेही रोपांचे प्रकार नोंदवलेले नाहीत.", "No plant varieties registered yet."),
                      style: const TextStyle(color: AppColors.textMedium),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: allVars.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (c, idx) {
                      final item = allVars[idx];
                      final Plant p = item["plant"];
                      final PlantVariety v = item["variety"];
                      final plantName = p.getName(s.lang);
                      final pText = v.price.truncateToDouble() == v.price
                          ? v.price.toInt().toString()
                          : v.price.toString();

                      return InkWell(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddEditPlantScreen(
                                existingPlant: p,
                                nurseryId: p.nurseryId,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAF9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5ECE7)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: v.inStock
                                      ? AppColors.primarySoft
                                      : Colors.grey.shade100,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Icon(
                                    v.inStock ? Icons.eco : Icons.remove_circle_outline,
                                    size: 18,
                                    color: v.inStock ? AppColors.primary : Colors.grey,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.varietyName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Text(
                                      "$plantName (${p.category})",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMedium,
                                      ),
                                    ),
                                    if (v.note != null && v.note!.trim().isNotEmpty)
                                      Text(
                                        v.note!.trim(),
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "₹$pText",
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    v.inStock
                                        ? s.t("उपलब्ध", "In Stock")
                                        : s.t("साठा संपला", "Out of Stock"),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: v.inStock ? AppColors.success : Colors.red,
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
          ),
        ),
      ),
    );
  }

  void _showAnalyticsDetailSheet(
    BuildContext context,
    TreeBazzarProvider provider,
    NurseryAnalytics analytics,
    Nursery nursery,
  ) {
    final s = provider.s;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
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
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.t("ग्राहकांच्या संपर्काचा तपशील", "Customer Contact Details"),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            "${analytics.totalInteractions} ${s.t('एकूण लाइव्ह ग्राहक संवाद', 'total customer interactions')}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.textLight),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),

                          const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFE5ECE7)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    _buildAnalyticsRowItem(
                      icon: Icons.visibility_outlined,
                      color: AppColors.primary,
                      title: s.t("रोपवाटिका प्रोफाइल पाहिले", "Nursery Profile Views"),
                      count: analytics.profileViews,
                      desc: s.t(
                        "ग्राहक व शेतकऱ्यांनी Tree Bazaar ॲपवर तुमची रोपवाटिका प्रोफाइल उघडून पाहिली.",
                        "Customers and farmers opened and viewed your nursery profile.",
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildAnalyticsRowItem(
                      icon: Icons.eco_outlined,
                      color: AppColors.humidityTeal,
                      title: s.t("रोपांची माहिती पाहिली", "Plant Details Views"),
                      count: analytics.plantDetailViews,
                      desc: s.t(
                        "ग्राहकांनी तुमच्या रोपांची सविस्तर माहिती, फोटो व किमती पाहिल्या.",
                        "Customers checked details, images, and prices of your plants.",
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildAnalyticsRowItem(
                      icon: Icons.chat_rounded,
                      color: const Color(0xFF25D366),
                      title: "WhatsApp संपर्क (Inquiries)",
                      count: analytics.whatsappClicks,
                      desc: s.t(
                        "ग्राहकांनी थेट रोपांची चौकशी करण्यासाठी WhatsApp बटणावर क्लिक केले.",
                        "Customers tapped the WhatsApp button to chat with you.",
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildAnalyticsRowItem(
                      icon: Icons.phone_outlined,
                      color: AppColors.waterBlue,
                      title: s.t("थेट फोन कॉल क्लीक", "Direct Phone Calls"),
                      count: analytics.callClicks,
                      desc: s.t(
                        "ग्राहकांनी थेट तुमच्या मोबाईल नंबरवर संपर्क साधण्यासाठी कॉल केला.",
                        "Customers tapped to call your contact phone number.",
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildAnalyticsRowItem(
                      icon: Icons.agriculture_rounded,
                      color: AppColors.earth,
                      title: s.t("घाऊक मागणी व शेतकरी ऑर्डर्स", "Bulk Inquiries & Leads"),
                      count: analytics.bulkEnquiries,
                      desc: s.t(
                        "शेतकऱ्यांनी मोठ्या प्रमाणावर रोपे खरेदीसाठी थेट मागणी नोंदवली.",
                        "Farmers submitted bulk purchase inquiry leads.",
                      ),
                    ),
                  ],
                ),
              ),

                          Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        _selectedTab = 1;
                      });
                    },
                    icon: const Icon(Icons.agriculture_rounded, size: 18, color: Colors.white),
                    label: Text(
                      s.t("शेतकरी ऑर्डर्स / चौकशी पहा ➔", "View Buyer Leads ➔"),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsRowItem({
    required IconData icon,
    required Color color,
    required String title,
    required int count,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAF9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5ECE7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "$count",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMedium,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryCard(BuildContext context, TreeBazzarProvider provider, Plant plant) {
    final s = provider.s;
    final totalVarieties = plant.varieties.length;
    final availableVarieties = plant.varieties.where((v) => v.inStock).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main Row: Image + Name + Edit/Delete Buttons
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Plant Image
                PlantImageWidget(
                  plant: plant,
                  width: 70,
                  height: 70,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(width: 12),

                // Name and Category
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.getName(s.lang),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          s.translateCategory(plant.category),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      if (plant.updatedAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          "${s.t('अपडेट', 'Updated')}: ${plant.updatedAt!.day}/${plant.updatedAt!.month} ${plant.updatedAt!.hour}:${plant.updatedAt!.minute.toString().padLeft(2, '0')}",
                          style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                        ),
                      ],
                    ],
                  ),
                ),

                // Actions: Edit & Delete
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                      tooltip: s.editBtn,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AddEditPlantScreen(
                              nurseryId: plant.nurseryId,
                              existingPlant: plant,
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                      tooltip: s.deleteBtn,
                      onPressed: () => _confirmDeletePlant(context, provider, plant),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.border),

          // Varieties & Stock Toggle List
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    s.varietiesSummary(totalVarieties, availableVarieties),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMedium,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    s.stockToggleHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                  ),
                ),
              ],
            ),
          ),

          // Varieties Chips with stock toggle
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
            child: Column(
              children: plant.varieties.asMap().entries.map((entry) {
                final vIdx = entry.key;
                final variety = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: variety.inStock ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: variety.inStock ? const Color(0xFFBBF7D0) : const Color(0xFFFECACA),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              variety.getName(s.lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: variety.inStock ? AppColors.textDark : AppColors.textLight,
                                decoration: variety.inStock ? null : TextDecoration.lineThrough,
                              ),
                            ),
                            if (variety.getNote(s.lang) != null &&
                                variety.getNote(s.lang)!.isNotEmpty)
                              Text(
                                variety.getNote(s.lang)!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.pricePerPlant(variety.price),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: variety.inStock ? AppColors.primary : AppColors.textLight,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Stock State Indicator / Count Pill
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: variety.isLowStock
                                      ? Colors.orange.shade50
                                      : (variety.inStock ? AppColors.primarySoft : Colors.grey.shade100),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: variety.isLowStock
                                        ? Colors.orange
                                        : (variety.inStock ? AppColors.primary.withValues(alpha: 0.3) : Colors.grey),
                                  ),
                                ),
                                child: Text(
                                  variety.isLowStock
                                      ? (s.t("कमी साठा", "Low Stock"))
                                      : (variety.inStock
                                          ? ("${s.t('स्टॉक: ', 'Qty: ')}${variety.stockCount}")
                                          : (s.t("संपले", "Out"))),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: variety.isLowStock
                                        ? Colors.orange.shade900
                                        : (variety.inStock ? AppColors.primary : Colors.grey.shade600),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Stock Toggle Switch
                              GestureDetector(
                                onTap: () {
                                  provider.toggleVarietyStock(plant.id, vIdx);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: variety.inStock ? AppColors.success : Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    variety.inStock ? s.inStock : s.outOfStock,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeletePlant(BuildContext context, TreeBazzarProvider provider, Plant plant) {
    final s = provider.s;
    final plantName = plant.getName(s.lang);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.confirmDeletePlantTitle),
        content: Text(s.confirmDeletePlantMessage(plantName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancelBtn),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deletePlant(plant.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(s.plantDeletedSnackbar(plantName)),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text(s.deleteBtn),
          ),
        ],
      ),
    );
  }

  Widget _buildContactMetric({
    required IconData icon,
    required Color color,
    required int count,
    required String label,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "$count",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeadsList(
    BuildContext context,
    TreeBazzarProvider provider,
    dynamic nursery,
    List<FarmerEnquiry> leads,
  ) {
    final s = provider.s;
    final nurseryName = nursery?.getName(s.lang) ?? s.t("आमच्या", "Our");

    if (leads.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.agriculture_rounded, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 14),
            Text(
              s.t("अजून कोणत्याही शेतकऱ्याची घाऊक मागणी आलेली नाही", "No farmer bulk requirements yet"),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              s.t("शेतकरी ॲपवरून रोपांची घाऊक मागणी नोंदवतील, तेव्हा ती येथे त्वरित दिसेल आणि आपण त्यांना थेट कोटेशन देऊ शकाल.", "When farmers post requirements from the app, they will appear here instantly so you can quote directly."),
              style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                s.t("शेतकऱ्यांच्या थेट मागण्या (Buyer Leads)", "Farmer Bulk Requirements"),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "${leads.length} ${s.t('मागण्या', 'Leads')}",
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: leads.length,
          separatorBuilder: (ctx, i) => const SizedBox(height: 12),
          itemBuilder: (ctx, i) {
            final lead = leads[i];
            final dateStr = "${lead.timestamp.day}/${lead.timestamp.month}/${lead.timestamp.year}";

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5ECE7), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plant & Quantity Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.eco_rounded, size: 16, color: AppColors.primary),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                lead.plantName.isNotEmpty ? lead.plantName : (s.t("रोपांची मागणी", "Plant Request")),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFC8E6C9)),
                        ),
                        child: Text(
                          "${lead.quantity} ${s.t('रोपे', 'Plants')}",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (lead.varietyName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 30),
                      child: Text(
                        "${s.t('कॅटेगरी / वाण', 'Category / Variety')}: ${lead.varietyName}",
                        style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  const SizedBox(height: 10),

                  // Farmer Info
                  Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 15, color: AppColors.textLight),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          lead.customerName.isNotEmpty ? lead.customerName : (s.t("शेतकरी", "Farmer")),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Spacer(),
                      const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textLight),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          lead.customerLocation.isNotEmpty ? lead.customerLocation : "महाराष्ट्र",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                        ),
                      ),
                    ],
                  ),

                  if (lead.note != null && lead.note!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FBF9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE5ECE7)),
                      ),
                      child: Text(
                        "📝 ${lead.note!}",
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textDark, height: 1.3),
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),
                  Text(
                    "${s.t('नोंदणी तारीख', 'Date')}: $dateStr",
                    style: const TextStyle(fontSize: 10.5, color: AppColors.textLight),
                  ),

                  const SizedBox(height: 14),

                  // Actions: Call & WhatsApp Quote
                  Row(
                    children: [
                      // Direct Call
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            UrlHelper.makePhoneCall(lead.customerPhone);
                          },
                          icon: const Icon(Icons.call, size: 16, color: AppColors.primary),
                          label: Text(
                            s.t("कॉल करा", "Call"),
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // WhatsApp Quote
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final msg = s.t("नमस्कार ${lead.customerName} जी, मी $nurseryName रोपवाटिकेमधून बोलत आहे. आपण Tree Bazaar ॲपवर '${lead.plantName}' (${lead.quantity} रोपे) ची मागणी नोंदवली होती. आमच्याकडे उत्तम दर्जाची रोपे उपलब्ध आहेत. आमचा दर प्रति रोप ₹... राहील. कृपया ऑर्डर निश्चितीसाठी कळवा.", "Hello ${lead.customerName}, this is from $nurseryName. We noticed your requirement on Tree Bazaar for '${lead.plantName}' (${lead.quantity} plants). We have healthy certified plants available. Let us know to confirm your order.");
                            UrlHelper.openWhatsApp(
                              phoneNumber: lead.customerPhone,
                              message: msg,
                            );
                          },
                          icon: const Icon(Icons.chat_rounded, size: 16, color: Colors.white),
                          label: Text(
                            s.t("WhatsApp कोटेशन", "Send Quote"),
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInventoryFilterChip({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E5631) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF1E5631) : const Color(0xFFDCE3D8),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF1E5631).withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : const Color(0xFFF1F4EE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "$count",
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF1E5631),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
