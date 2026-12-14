import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/advertisement_model.dart';
import '../../models/nursery_model.dart';
import '../../models/plant_model.dart';
import '../../models/seller_material_catalog.dart';
import '../../l10n/app_strings.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/distance_badge.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/nursery_contact_helper.dart';
import '../../widgets/plant_image_widget.dart';
import 'nursery_detail_screen.dart';
import 'plant_detail_screen.dart';

enum CategoryViewMode { nurseries, plants }

class _TreeBazzarAdItem {
  final String badge;
  final String title;
  final String description;
  final String cta;
  final String bgImageUrl;
  final VoidCallback onTap;

  const _TreeBazzarAdItem({
    required this.badge,
    required this.title,
    required this.description,
    required this.cta,
    required this.bgImageUrl,
    required this.onTap,
  });
}

class CategoryProductsScreen extends StatefulWidget {
  final SellerCategoryItem category;
  final String? initialSubItemId;

  const CategoryProductsScreen({
    super.key,
    required this.category,
    this.initialSubItemId,
  });

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  late CategoryViewMode _viewMode;
  String? _selectedSubItemId;
  String _searchFilter = "";
  final TextEditingController _searchController = TextEditingController();
  late final PageController _adPageController;
  Timer? _adTimer;
  int _currentAdIndex = 0;
  int _adItemCount = 4;

  @override
  void initState() {
    super.initState();
    _selectedSubItemId = widget.initialSubItemId;
    // Default to nurseries view for plant/nursery categories
    _viewMode = CategoryViewMode.nurseries;
    _adPageController = PageController();
    _startAdTimer();
  }

  void _startAdTimer() {
    _adTimer?.cancel();
    _adTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_adPageController.hasClients && _adItemCount > 0) {
        final next = (_currentAdIndex + 1) % _adItemCount;
        _adPageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  void _handleAdTap(Advertisement ad, TreeBazzarProvider provider) {
    if (ad.actionType == 'nursery' || (ad.nurseryId != null && ad.nurseryId!.isNotEmpty)) {
      final targetId = ad.nurseryId ?? ad.actionValue;
      if (targetId.isNotEmpty) {
        final matches = provider.nurseries.where((n) => n.id == targetId);
        if (matches.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NurseryDetailScreen(nursery: matches.first)),
          );
          return;
        }
      }
    }

    if (ad.actionType == 'whatsapp') {
      final phone = (ad.phone != null && ad.phone!.isNotEmpty)
          ? ad.phone!
          : (ad.actionValue.isNotEmpty ? ad.actionValue : UrlHelper.appSupportPhone);
      UrlHelper.openWhatsApp(
        phoneNumber: phone,
        message: "नमस्कार, मला Tree Bazaar वरील आपल्या जाहिरातीबद्दल (${ad.title}) माहिती हवी आहे.",
      );
      return;
    }

    if (ad.actionType == 'call') {
      final phone = (ad.phone != null && ad.phone!.isNotEmpty)
          ? ad.phone!
          : (ad.actionValue.isNotEmpty ? ad.actionValue : UrlHelper.appSupportPhone);
      UrlHelper.makePhoneCall(phone);
      return;
    }

    if (ad.actionType == 'search' && ad.actionValue.isNotEmpty) {
      _searchController.text = ad.actionValue;
      setState(() {
        _searchFilter = ad.actionValue;
      });
      return;
    }

    // Default fallback
    if (ad.phone != null && ad.phone!.isNotEmpty) {
      UrlHelper.makePhoneCall(ad.phone!);
    } else {
      UrlHelper.callSupport();
    }
  }

  @override
  void dispose() {
    _adTimer?.cancel();
    _adPageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final cat = widget.category;

    // Fetch all products matching this category
    final allCategoryPlants = provider.getPlantsForCategory(cat.id);

    // Filter plants by selected sub-item and search query
    final filteredPlants = allCategoryPlants.where((p) {
      // Exclude demo nursery products
      if (p.nurseryId == "nursery_01") {
        return false;
      }

      if (_selectedSubItemId != null && _selectedSubItemId!.isNotEmpty) {
        final subItem = cat.subItems.firstWhere(
          (s) => s.id == _selectedSubItemId,
          orElse: () => cat.subItems.first,
        );
        final matchesSub = (p.subcategory != null &&
                (p.subcategory!.toLowerCase().contains(subItem.nameMr.toLowerCase()) ||
                    p.subcategory!.toLowerCase().contains(subItem.nameEn.toLowerCase()))) ||
            p.nameMr.toLowerCase().contains(subItem.nameMr.toLowerCase()) ||
            p.nameEn.toLowerCase().contains(subItem.nameEn.toLowerCase());
        if (!matchesSub) return false;
      }

      if (_searchFilter.trim().isNotEmpty) {
        final q = _searchFilter.trim().toLowerCase();
        final nameMatch = p.nameMr.toLowerCase().contains(q) ||
            p.nameEn.toLowerCase().contains(q) ||
            (p.subcategory != null && p.subcategory!.toLowerCase().contains(q));
        if (!nameMatch) return false;
      }

      return true;
    }).toList();

    // Fetch approved nurseries sorted nearest first
    final allNearbyNurseries = provider.getNearbyNurseries();

    // Filter nurseries strictly by category, subcategory specialty or plants, and search query
    final filteredNurseries = allNearbyNurseries.where((nursery) {
      final nurseryCategoryPlants = allCategoryPlants.where((p) => p.nurseryId == nursery.id).toList();
      final allNurseryPlants = provider.plants.where((p) => p.nurseryId == nursery.id).toList();

      // ── Step 1: Nursery must strictly match the selected business category ──
      final matchesCategory = SellerMaterialCatalog.nurseryMatchesCategory(
        nursery: nursery,
        category: cat,
        nurseryPlants: nurseryCategoryPlants,
      );
      if (!matchesCategory) return false;

      // ── Step 2: If subcategory is selected: check matching plants or specialties ──
      if (_selectedSubItemId != null && _selectedSubItemId!.isNotEmpty) {
        final subItem = cat.subItems.firstWhere(
          (s) => s.id == _selectedSubItemId,
          orElse: () => cat.subItems.first,
        );
        final subMr = subItem.nameMr.toLowerCase();
        final subEn = subItem.nameEn.toLowerCase();

        final hasMatchingPlant = allNurseryPlants.any((p) {
          final sub = (p.subcategory ?? '').toLowerCase();
          final pMr = p.nameMr.toLowerCase();
          final pEn = p.nameEn.toLowerCase();
          return sub.contains(subMr) ||
              sub.contains(subEn) ||
              pMr.contains(subMr) ||
              pEn.contains(subEn);
        });

        final hasMatchingSpecialty = nursery.specialties.any((spec) {
          final sLower = spec.toLowerCase();
          return sLower.contains(subMr) || sLower.contains(subEn);
        });

        if (!hasMatchingPlant && !hasMatchingSpecialty && nurseryCategoryPlants.isEmpty) {
          return false;
        }
      }

      // ── Step 3: If search filter is active: check nursery name, location, plants available, specialties ──
      if (_searchFilter.trim().isNotEmpty) {
        final q = _searchFilter.trim().toLowerCase();

        final nameMatch = nursery.nurseryName.toLowerCase().contains(q) ||
            (nursery.nurseryNameEn != null && nursery.nurseryNameEn!.toLowerCase().contains(q));

        final locMatch = nursery.city.toLowerCase().contains(q) ||
            (nursery.cityEn != null && nursery.cityEn!.toLowerCase().contains(q)) ||
            nursery.district.toLowerCase().contains(q) ||
            nursery.address.toLowerCase().contains(q);

        final plantMatch = allNurseryPlants.any((p) {
          return p.nameMr.toLowerCase().contains(q) ||
              p.nameEn.toLowerCase().contains(q) ||
              (p.subcategory != null && p.subcategory!.toLowerCase().contains(q));
        });

        final specMatch = nursery.specialties.any((spec) => spec.toLowerCase().contains(q));

        if (!nameMatch && !locMatch && !plantMatch && !specMatch) {
          return false;
        }
      }

      return true;
    }).toList();

    final dynamicCategoryAds = provider.activeCategoryAdvertisements;
    final List<_TreeBazzarAdItem> treeBazzarAds = dynamicCategoryAds.isNotEmpty
        ? dynamicCategoryAds.map((ad) {
            return _TreeBazzarAdItem(
              badge: ad.badge.isNotEmpty
                  ? ad.badge
                  : s.t("📢 विशेष ऑफर • प्रायोजित", "📢 Special Offer • Sponsored"),
              title: ad.title,
              description: ad.description,
              cta: ad.ctaText.isNotEmpty ? ad.ctaText : s.t("माहिती घ्या ➔", "Get Info ➔"),
              bgImageUrl: ad.imageUrl.isNotEmpty
                  ? ad.imageUrl
                  : "https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=800&q=80",
              onTap: () => _handleAdTap(ad, provider),
            );
          }).toList()
        : [
            _TreeBazzarAdItem(
              badge: s.t("🌾 शेतकरी घाऊक खरेदी • १०-३०% सूट", "🌾 Bulk Farmer Orders • 10-30% Off"),
              title: s.t("मोठ्या ऑर्डर्सवर थेट ५००+ रोपांवर घाऊक सवलत!", "Special Wholesale Discount on 500+ Plants!"),
              description: s.t("थेट नोंदणीकृत नर्सरींकडून मोफत दर मिळवा व थेट शेतावर डिलिव्हरी घ्या.", "Direct nursery quotes with on-farm delivery."),
              cta: s.t("चौकशी करा ➔", "Inquire ➔"),
              bgImageUrl: "https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=800&q=80",
              onTap: () {
                UrlHelper.callSupport();
              },
            ),
            _TreeBazzarAdItem(
              badge: s.t("✅ १००% अस्सल कलमे • हमीभाव", "✅ 100% Genuine Certified Grafts"),
              title: s.t("ओरिजिनल केशर आंबा, पेरू व चिकू कलमे!", "Original Kesar Mango & Fruit Grafts!"),
              description: s.t("२-३ वर्षे जुनी निरोगी प्रमाणित कलमे — १००% फळधारणेची हमी व मार्गदर्शन.", "Healthy 2-3 yr certified grafts with fruiting assurance."),
              cta: s.t("कलमे शोधा ➔", "Search ➔"),
              bgImageUrl: "https://images.unsplash.com/photo-1553279768-865429fa0078?w=800&q=80",
              onTap: () {
                _searchController.text = "कलम";
                setState(() {
                  _searchFilter = "कलम";
                });
              },
            ),
            _TreeBazzarAdItem(
              badge: s.t("🚚 सुरक्षित वाहतूक व पोहोच", "🚚 Safe Transport & Delivery"),
              title: s.t("सांगली, मिरज व कोल्हापूरमध्ये घरपोच डिलिव्हरी!", "Doorstep Delivery in Sangli, Miraj & Kolhapur!"),
              description: s.t("सुरक्षित पॅकिंगसह तुमच्या शेतावर किंवा घरी जलद पोहोच सुविधा.", "Carefully packed doorstep delivery to your farm."),
              cta: s.t("माहिती घ्या ➔", "Get Info ➔"),
              bgImageUrl: "https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=800&q=80",
              onTap: () {
                UrlHelper.callSupport();
              },
            ),
            _TreeBazzarAdItem(
              badge: s.t("💬 शून्य कमिशन • थेट संपर्क", "💬 0% Commission • Direct Connect"),
              title: s.t("नर्सरी मालकांशी थेट व्हाट्सअ‍ॅप किंवा फोनवर बोला!", "Contact Nursery Owners via Call/WhatsApp!"),
              description: s.t("मध्यस्थ नाही, छुपी दलाली नाही — थेट उत्पादकाशी बोलून सर्वोत्तम दर मिळवा.", "Zero broker, zero commission — direct producer deals."),
              cta: s.t("कॉल करा ➔", "Call Now ➔"),
              bgImageUrl: "https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800&q=80",
              onTap: () {
                UrlHelper.callSupport();
              },
            ),
          ];

    if (_adItemCount != treeBazzarAds.length) {
      _adItemCount = treeBazzarAds.length;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(cat.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    cat.getName(s),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    s.isMr ? cat.nameEn : (s.lang == AppLanguage.en ? cat.nameMr : cat.nameEn),
                    style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [
          LanguageSwitchButton(),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // 1. Fixed Top Specific Search Bar (Prominent and clear)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  width: 1.2,
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchFilter = val;
                  });
                },
                decoration: InputDecoration(
                  hintText: _searchHintText(s, cat.id),
                  hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.textMedium),
                  prefixIcon: const Icon(Icons.search_rounded, size: 22, color: AppColors.primary),
                  suffixIcon: _searchFilter.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchFilter = "";
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

          // 3. Fixed View Switcher Tabs: [ 🏡 जवळच्या रोपवाटिका (x) ] | [ 🌿 सर्व रोपे व कलमे (y) ]
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEAEFEA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _viewMode = CategoryViewMode.nurseries;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _viewMode == CategoryViewMode.nurseries
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: _viewMode == CategoryViewMode.nurseries
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.storefront_rounded,
                              size: 16,
                              color: _viewMode == CategoryViewMode.nurseries
                                  ? Colors.white
                                  : AppColors.textMedium,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                cat.id == "nursery_plants"
                                    ? s.t(
                                        "जवळच्या रोपवाटिका",
                                        "Nearby Nurseries",
                                      )
                                    : s.t(
                                        "जवळचे विक्रेते",
                                        "Nearby Sellers",
                                      ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: _viewMode == CategoryViewMode.nurseries
                                      ? Colors.white
                                      : AppColors.textDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _viewMode = CategoryViewMode.plants;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _viewMode == CategoryViewMode.plants
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: _viewMode == CategoryViewMode.plants
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.eco_rounded,
                              size: 16,
                              color: _viewMode == CategoryViewMode.plants
                                  ? Colors.white
                                  : AppColors.textMedium,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                cat.id == "nursery_plants"
                                    ? s.t(
                                        "सर्व रोपे",
                                        "All Plants",
                                      )
                                    : s.t(
                                        "सर्व उत्पादने",
                                        "All Products",
                                      ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: _viewMode == CategoryViewMode.plants
                                      ? Colors.white
                                      : AppColors.textDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 4. Fixed Hero Promotional Advertisement Banner (Always stays visible; never scrolls off screen)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            height: 148,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    // Dynamic Ad Slider with complete slide content
                    PageView.builder(
                      controller: _adPageController,
                      onPageChanged: (idx) {
                        setState(() {
                          _currentAdIndex = idx;
                        });
                      },
                      itemCount: treeBazzarAds.length,
                      itemBuilder: (context, index) {
                        final ad = treeBazzarAds[index];
                        return InkWell(
                          onTap: ad.onTap,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Background Photo
                              Image.network(
                                ad.bgImageUrl,
                                fit: BoxFit.cover,
                                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                                errorBuilder: (_, _, _) => Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF1B4332), Color(0xFF0F291E)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                ),
                              ),
                              // Multi-stop Dark Gradient for maximum readability
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.40),
                                      Colors.black.withValues(alpha: 0.72),
                                      Colors.black.withValues(alpha: 0.94),
                                    ],
                                    stops: const [0.0, 0.45, 1.0],
                                  ),
                                ),
                              ),

                              // Banner Foreground
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Top Row: Sponsored Badge & Slide Dots
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1E5631).withValues(alpha: 0.92),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: const Color(0xFF4ADE80),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.campaign_rounded,
                                                size: 13,
                                                color: Color(0xFFFDE047),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                s.t("📢 विशेष ऑफर • प्रायोजित", "📢 Special Offer • Sponsored"),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.2,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: List.generate(treeBazzarAds.length, (dotIdx) {
                                            final isSelected = dotIdx == (_currentAdIndex % treeBazzarAds.length);
                                            return AnimatedContainer(
                                              duration: const Duration(milliseconds: 300),
                                              margin: const EdgeInsets.symmetric(horizontal: 2.5),
                                              width: isSelected ? 16 : 5,
                                              height: 5,
                                              decoration: BoxDecoration(
                                                color: isSelected ? const Color(0xFFFACC15) : Colors.white.withValues(alpha: 0.45),
                                                borderRadius: BorderRadius.circular(3),
                                              ),
                                            );
                                          }),
                                        ),
                                      ],
                                    ),

                                    // Middle Content: Promotional Offer & Headline
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          ad.badge,
                                          style: const TextStyle(
                                            color: Color(0xFFFDE047),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.2,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          ad.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.bold,
                                            height: 1.2,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          ad.description,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.88),
                                            fontSize: 10.5,
                                            height: 1.2,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),

                                    // Bottom Row: Tap Hint + CTA Button
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            s.t("अधिक माहितीसाठी टॅप करा ➔", "Tap for full details ➔"),
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.70),
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5.5),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                                            ),
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            ad.cta,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.3,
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
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

          // 5. Fixed Results Count & Reset Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _viewMode == CategoryViewMode.nurseries
                          ? "${filteredNurseries.length} ${cat.id == 'nursery_plants' ? s.t('जवळच्या रोपवाटिका', 'Nearby Nurseries') : s.t('जवळचे विक्रेते', 'Nearby Sellers')}"
                          : "${filteredPlants.length} ${cat.id == 'nursery_plants' ? s.t('रोपे सापडली', 'Plants Found') : s.t('उत्पादने सापडली', 'Products Found')}",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_selectedSubItemId != null || _searchFilter.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedSubItemId = null;
                          _searchFilter = "";
                          _searchController.clear();
                        });
                      },
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        s.t("सर्व दाखवा (Reset)", "Reset Filter"),
                        style: const TextStyle(fontSize: 12, color: AppColors.primary),
                      ),
                    ),
                ],
              ),
            ),

          // 6. Scrollable Data Area ONLY: Nurseries View OR Products View
          Expanded(
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                if (_viewMode == CategoryViewMode.nurseries)
            if (filteredNurseries.isEmpty)
              _buildEmptyState(
                context: context,
                s: s,
                emoji: cat.emoji,
                title: (_selectedSubItemId != null || _searchFilter.isNotEmpty)
                    ? s.t("या निकषांनुसार विक्रेते सापडले नाहीत", "No sellers found matching criteria")
                    : s.t("${cat.getName(s)} उपलब्ध नाहीत", "No sellers found in ${cat.getName(s)}"),
                desc: (_selectedSubItemId != null || _searchFilter.isNotEmpty)
                    ? s.t(
                        "कृपया वेगळा शोध शब्द टाईप करा किंवा फिल्टर रिसेट करा.",
                        "Try a different search term or reset filter.",
                      )
                    : s.t(
                        "या श्रेणीमध्ये सध्या नोंदणीकृत रोपवाटिका किंवा उत्पादक उपलब्ध नाहीत. नवीन विक्रेत्यांची पडताळणी सुरू आहे.",
                        "Currently no registered sellers or producers are available in this category.",
                      ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final nursery = filteredNurseries[index];
                      final distanceKm = provider.getDistanceToNursery(nursery);
                      final nurseryCategoryPlants = allCategoryPlants.where((p) => p.nurseryId == nursery.id).toList();
                      final allNurseryPlants = provider.plants.where((p) => p.nurseryId == nursery.id).toList();

                      return _buildNurseryCard(
                        context: context,
                        nursery: nursery,
                        distanceKm: distanceKm,
                        categoryPlants: nurseryCategoryPlants,
                        allPlants: allNurseryPlants,
                        provider: provider,
                      );
                    },
                    childCount: filteredNurseries.length,
                  ),
                ),
              )
          else
            if (filteredPlants.isEmpty)
              _buildEmptyState(
                context: context,
                s: s,
                emoji: cat.emoji,
                title: s.t("या श्रेणीमध्ये सध्या उत्पादने उपलब्ध नाहीत", "No products found in this category right now"),
                desc: s.t(
                  "या साहित्यासाठी तुम्ही घाऊक मागणी नोंदवू शकता, जवळच्या सर्व पुरवठादारांकडून थेट दर मिळतील.",
                  "Post a requirement for this material to receive direct offers from suppliers.",
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final plant = filteredPlants[index];
                      final nursery = provider.getNurseryById(plant.nurseryId) ??
                          (provider.nurseries.isNotEmpty ? provider.nurseries.first : null);
                      final distanceKm = nursery != null
                          ? provider.getDistanceToNursery(nursery)
                          : 0.0;

                      return _buildProductCard(
                        context: context,
                        plant: plant,
                        nursery: nursery,
                        distanceKm: distanceKm,
                        provider: provider,
                      );
                    },
                    childCount: filteredPlants.length,
                  ),
                ),
              ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required BuildContext context,
    required dynamic s,
    required String emoji,
    required String title,
    required String desc,
  }) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: widget.category.accentColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 44)),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                desc,
                style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _searchFilter = "";
                    _selectedSubItemId = null;
                    _searchController.clear();
                  });
                },
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(s.t("फिल्टर रिसेट करा", "Reset Filters")),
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
      ),
    );
  }

  /// Rich Nursery Card showing nearby nursery info, distance, available plants, and direct CTA to NurseryDetailScreen
  Widget _buildNurseryCard({
    required BuildContext context,
    required Nursery nursery,
    required double distanceKm,
    required List<Plant> categoryPlants,
    required List<Plant> allPlants,
    required TreeBazzarProvider provider,
  }) {
    final s = provider.s;
    final nurseryName = nursery.getName(s.lang);

    // Identify if search query matched a specific plant in this nursery
    String? matchedPlantName;
    if (_searchFilter.trim().isNotEmpty) {
      final q = _searchFilter.trim().toLowerCase();
      final matching = allPlants.cast<Plant?>().firstWhere(
        (p) =>
            p != null &&
            (p.nameMr.toLowerCase().contains(q) ||
                p.nameEn.toLowerCase().contains(q) ||
                (p.subcategory != null && p.subcategory!.toLowerCase().contains(q))),
        orElse: () => null,
      );
      if (matching != null) {
        matchedPlantName = matching.getName(s.lang);
      }
    }

    // Top preview plants available at this nursery
    final displayPlants = categoryPlants.isNotEmpty ? categoryPlants : allPlants;
    final customNurseryImg = nursery.nurseryImages.isNotEmpty &&
            !nursery.nurseryImages.first.contains("photo-1585320806297-9794b3e4eeae")
        ? nursery.nurseryImages.first
        : null;
    final topProductImg = displayPlants.cast<Plant?>().firstWhere(
          (p) =>
              p != null &&
              p.imageUrl.isNotEmpty &&
              !p.imageUrl.contains("photo-1585320806297-9794b3e4eeae"),
          orElse: () => null,
        )?.imageUrl;
    final resolvedBanner = customNurseryImg ?? topProductImg ?? nursery.primaryBannerImage;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2EBE4), width: 1),
      ),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          provider.trackProfileView(nursery.id);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NurseryDetailScreen(nursery: nursery),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Cover Photo / Gradient Banner with Distance & Verified Badges
            Stack(
              children: [
                Container(
                  height: 110,
                  width: double.infinity,
                  color: const Color(0xFFE8F2EA),
                  child: Image.network(
                    resolvedBanner,
                    fit: BoxFit.cover,
                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                    errorBuilder: (_, _, _) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.8),
                            const Color(0xFF1B4332),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.storefront_rounded, size: 48, color: Colors.white70),
                      ),
                    ),
                  ),
                ),

                // Gradient shadow overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.45),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.35),
                        ],
                      ),
                    ),
                  ),
                ),

                // Top Left: Verified Badge
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified, color: AppColors.primary, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          s.t("व्हेरीफाईड उत्पादक", "Verified Producer"),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Top Right: Distance Badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: DistanceBadge(distanceKm: distanceKm),
                ),
              ],
            ),

            // Main Details
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Rating Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          nurseryName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 14, color: Color(0xFFD97706)),
                            const SizedBox(width: 3),
                            Text(
                              nursery.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Location Row
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "${nursery.address}, ${nursery.city}, ${nursery.district}",
                          style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Tags Row: Delivery + Plant Count + Match Badge
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (nursery.deliveryAvailable)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_shipping_outlined, size: 12, color: Color(0xFF059669)),
                              const SizedBox(width: 4),
                              Text(
                                s.t("डिलिव्हरी उपलब्ध", "Delivery Available"),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF059669),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (allPlants.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "${allPlants.length} ${_availableItemsSuffix(s, widget.category.id)}",
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      if (matchedPlantName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF08A),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFACC15)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF854D0E)),
                              const SizedBox(width: 3),
                              Text(
                                "✓ \"$matchedPlantName\" उपलब्ध!",
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF854D0E),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  // Available Plants Preview Chips
                  if (displayPlants.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        ...displayPlants.take(4).map((p) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFE5E7EB)),
                            ),
                            child: Text(
                              p.getName(s.lang),
                              style: const TextStyle(fontSize: 10.5, color: AppColors.textDark),
                            ),
                          );
                        }),
                        if (displayPlants.length > 4)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5ECE7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              "+${displayPlants.length - 4} ${s.t('अधिक', 'more')}",
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                            ),
                          ),
                      ],
                    ),
                  ],

                  const Divider(height: 18, color: Color(0xFFE5ECE7)),

                  // Actions: Call, WhatsApp, and "View Info & Plants" CTA (Proper single line)
                  Row(
                    children: [
                      // Quick Call Button
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary, width: 1.2),
                              backgroundColor: const Color(0xFFF1F8F3),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () {
                              provider.trackCallClick(nursery.id);
                              NurseryContactHelper.callNursery(context, nursery);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.phone_rounded, size: 14, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      s.t("कॉल", "Call"),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Quick WhatsApp Button with official WhatsApp icon image
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF25D366), width: 1.2),
                              backgroundColor: const Color(0xFFE8F8EE),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () {
                              provider.trackWhatsappClick(nursery.id);
                              final msg = "नमस्कार, मी Tree Bazaar वर आपली \"$nurseryName\" पाहिली. मला रोपांविषयी माहिती हवी आहे.";
                              NurseryContactHelper.whatsAppNursery(context, nursery, message: msg);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/whatsapp.png',
                                  width: 16,
                                  height: 16,
                                  errorBuilder: (context, error, stackTrace) => const Icon(
                                    Icons.chat_bubble_rounded,
                                    size: 15,
                                    color: Color(0xFF25D366),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      "WhatsApp",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E7E34),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Full Info & Catalog CTA Button
                      Expanded(
                        flex: 4,
                        child: SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () {
                              provider.trackProfileView(nursery.id);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NurseryDetailScreen(nursery: nursery),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                              visualDensity: VisualDensity.compact,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _infoCtaLabel(s, widget.category.id),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                maxLines: 1,
                              ),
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
    );
  }

  Widget _buildProductCard({
    required BuildContext context,
    required Plant plant,
    required Nursery? nursery,
    required double distanceKm,
    required TreeBazzarProvider provider,
  }) {
    final s = provider.s;
    final plantName = plant.getName(s.lang);
    final minPrice = plant.minPrice;
    final maxPrice = plant.maxPrice;

    String priceText;
    if (minPrice == maxPrice) {
      priceText = "₹${minPrice.toStringAsFixed(0)}";
    } else {
      priceText = "₹${minPrice.toStringAsFixed(0)} - ₹${maxPrice.toStringAsFixed(0)}";
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5ECE7), width: 1),
      ),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PlantDetailScreen(plant: plant),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Photo
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 90,
                      height: 90,
                      child: PlantImageWidget(
                        imageUrl: plant.imageUrl,
                        plantName: plantName,
                        category: plant.category,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Main Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (plant.subcategory != null && plant.subcategory!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            margin: const EdgeInsets.only(bottom: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              plant.subcategory!,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),

                        // Product Title
                        Text(
                          plantName,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),

                        // Price
                        Row(
                          children: [
                            Text(
                              priceText,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            if (plant.hasStock) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  s.inStock,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Wholesale rate badge if available
                        if (plant.wholesalePrice != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            "घाऊक: ₹${plant.wholesalePrice!.toStringAsFixed(0)} (किमान ${plant.minWholesaleQty ?? 50} नग)",
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Colors.brown,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              // Available sizes/varieties chips
              if (plant.varieties.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: plant.varieties.take(3).map((v) {
                    final vName = s.isMr
                        ? v.varietyName
                        : (v.varietyNameEn ?? v.varietyName);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE5ECE7)),
                      ),
                      child: Text(
                        "$vName: ₹${v.price.toStringAsFixed(0)}",
                        style: const TextStyle(fontSize: 10.5, color: AppColors.textMedium),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const Divider(height: 16, color: Color(0xFFE5ECE7)),

              // Nursery Info & Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: nursery != null
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NurseryDetailScreen(nursery: nursery),
                                ),
                              );
                            }
                          : null,
                      child: Row(
                        children: [
                          const Icon(Icons.storefront_rounded, size: 15, color: AppColors.primary),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              nursery?.getName(s.lang) ?? s.t("प्रमाणित विक्रेता", "Verified Seller"),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (distanceKm > 0) ...[
                            const SizedBox(width: 4),
                            DistanceBadge(distanceKm: distanceKm),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Call & WhatsApp quick action buttons
                  if (nursery != null) ...[
                    IconButton(
                      icon: const Icon(Icons.phone_outlined, size: 18, color: AppColors.primary),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      tooltip: s.t("कॉल करा", "Call"),
                      onPressed: () {
                        provider.trackCallClick(nursery.id);
                        NurseryContactHelper.callNursery(context, nursery);
                      },
                    ),
                    IconButton(
                      icon: Image.asset(
                        'assets/images/whatsapp.png',
                        width: 18,
                        height: 18,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.chat_outlined, size: 18, color: Color(0xFF25D366)),
                      ),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      tooltip: "WhatsApp",
                      onPressed: () {
                        provider.trackWhatsappClick(nursery.id);
                        final msg = "नमस्कार, मी Tree Bazaar वर आपले \"$plantName\" उत्पादन पाहिले. याबद्दल अधिक माहिती हवी आहे.";
                        NurseryContactHelper.whatsAppNursery(context, nursery, message: msg);
                      },
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Category-specific count badge suffix so non-plant sellers do not show "रोपे उपलब्ध".
  String _availableItemsSuffix(S s, String categoryId) {
    switch (categoryId) {
      case 'nursery_plants':
        return s.t('रोपे उपलब्ध', 'Plants Available');
      case 'soil_water_testing':
        return s.t('चाचण्या उपलब्ध', 'Tests Available');
      default:
        return s.t('उत्पादने उपलब्ध', 'Products Available');
    }
  }

  /// Category-specific CTA label for seller cards.
  String _infoCtaLabel(S s, String categoryId) {
    switch (categoryId) {
      case 'nursery_plants':
        return s.t('माहिती व रोपे ➔', 'Info & Plants ➔');
      case 'soil_water_testing':
        return s.t('माहिती व चाचण्या ➔', 'Info & Tests ➔');
      default:
        return s.t('माहिती व उत्पादने ➔', 'Info & Products ➔');
    }
  }

  /// Category-specific search field hint text.
  String _searchHintText(S s, String categoryId) {
    switch (categoryId) {
      case 'nursery_plants':
        return s.t(
          'शोधा: रोपवाटिका, आंबा, गुलाब, परिसर...',
          'Search: Nursery, mango, rose, location...',
        );
      case 'cocopeat':
        return s.t(
          'शोधा: कोकोपीट, ५ किलो ब्लॉक, विक्रेते, परिसर...',
          'Search: Cocopeat, 5kg block, seller, location...',
        );
      case 'soil_water_testing':
        return s.t(
          'शोधा: माती परीक्षण, पाणी तपासणी, लॅब, परिसर...',
          'Search: Soil test, water test, lab, location...',
        );
      default:
        return s.t(
          'शोधा: उत्पादने, विक्रेते, परिसर...',
          'Search: Products, sellers, location...',
        );
    }
  }
}
