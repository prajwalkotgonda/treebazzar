import 'dart:async';
import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/nursery_model.dart';
import '../../models/advertisement_model.dart';
import '../../models/plant_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/location_helper.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/plant_image_widget.dart';
import '../admin/super_admin_dashboard_screen.dart';
import '../role_selection_screen.dart';
import '../../models/seller_material_catalog.dart';
import 'category_products_screen.dart';
import 'care_guides_screen.dart';
import 'my_garden_screen.dart';
import 'nursery_map_directory_screen.dart';
import 'nursery_detail_screen.dart';
import 'plant_detail_screen.dart';
import 'saved_favorites_screen.dart';
import 'search_results_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _currentTabIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  late final PageController _bannerPageController;
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;
  DateTime? _lastBackPressTime;
  int _bannerItemCount = 4;

  @override
  void initState() {
    super.initState();
    _bannerPageController = PageController();
    _startBannerTimer();

    // Auto-detect mobile's live GPS location when customer enters
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
      if (!provider.currentLocation.isLiveGps && !provider.isFetchingLocation) {
        provider.fetchLiveLocation();
      }

    });
  }


  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      if (_bannerPageController.hasClients && _bannerItemCount > 0) {
        final nextIndex = (_currentBannerIndex + 1) % _bannerItemCount;
        _bannerPageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );
      }

    });
  }


  void _handleHomeAdTap(Advertisement ad, TreeBazzarProvider provider) {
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
      _performSearch(ad.actionValue);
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
    _bannerTimer?.cancel();
    _bannerPageController.dispose();
    _searchController.dispose();
    super.dispose();
  }


  void _openLocationPicker(BuildContext context, TreeBazzarProvider provider) {
    final s = provider.s;
    final citySearchCtrl = TextEditingController();
    bool isResolvingCustomCity = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final isLive = provider.currentLocation.isLiveGps;
            final isFetching = provider.isFetchingLocation;

            Future<void> applyCustomCity() async {
              final q = citySearchCtrl.text.trim();
              if (q.isEmpty || isResolvingCustomCity) return;
              setModalState(() => isResolvingCustomCity = true);
              final resolved = await LocationHelper.resolveLocationFromQuery(q);
              if (!modalCtx.mounted) return;
              setModalState(() => isResolvingCustomCity = false);
              if (resolved != null) {
                provider.updateLocation(resolved);
                if (ctx.mounted) Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      s.t(
                        "हे गाव/शहर सापडले नाही. कृपया जवळचे मोठे शहर किंवा तालुका टाका.",
                        "Location not found. Please enter nearby city or taluka.",
                      ),
                    ),
                    backgroundColor: Colors.orange.shade800,
                  ),
                );
              }
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(modalCtx).viewInsets.bottom),
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s.selectLocationTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    Text(
                      s.selectLocationSubtitle,
                      style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                    ),
                    const SizedBox(height: 16),

                    // LIVE GPS CARD
                    InkWell(
                      onTap: isFetching
                          ? null
                          : () async {
                              setModalState(() {});
                              final result = await provider.fetchLiveLocation();
                              setModalState(() {});
                              if (ctx.mounted) {
                                if (result.isSuccess) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "${provider.s.t('मोबाईल लोकेशन सेट झाले:', 'Mobile location set:')} ${provider.currentLocation.getCityName(provider.s.lang)}",
                                      ),
                                      backgroundColor: AppColors.primary,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                  Navigator.pop(ctx);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        result.getErrorMessage(provider.isMarathi),
                                      ),
                                      backgroundColor: Colors.red,
                                      duration: const Duration(seconds: 3),
                                    ),
                                  );
                                }

                              }

                            },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isLive ? const Color(0xFFE8F5E9) : const Color(0xFFF1F8E9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isLive ? AppColors.primary : const Color(0xFFA5D6A7),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isLive ? AppColors.primary : const Color(0xFF2E7D32),
                                shape: BoxShape.circle,
                              ),
                              child: isFetching
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.my_location_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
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
                                          s.useLiveGps,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                      ),
                                      if (isLive) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF2E7D32),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            s.liveGpsBadge,
                                            style: const TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    isFetching
                                        ? s.detectingLocation
                                        : (isLive
                                            ? (provider.currentLocation.getSubArea(s.lang).isNotEmpty
                                                ? "${provider.currentLocation.getSubArea(s.lang)}, ${provider.currentLocation.getCityName(s.lang)}"
                                                : provider.currentLocation.getCityName(s.lang))
                                            : (s.t("थेट मोबाईलचे चालू स्थान मिळवा", "Detect real mobile location from device"))),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isLive ? const Color(0xFF1B5E20) : AppColors.textMedium,
                                      fontWeight: isLive ? FontWeight.w600 : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isFetching)
                              const SizedBox()
                            else if (isLive)
                              const Icon(Icons.check_circle, color: AppColors.primary, size: 22)
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  s.refreshGps,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),
                    Text(
                      s.selectCityManually,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMedium,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // CUSTOM CITY / VILLAGE SEARCH INPUT
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: citySearchCtrl,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => applyCustomCity(),
                            decoration: InputDecoration(
                              hintText: s.t(
                                "तुमचे शहर / तालुका / गाव लिहा...",
                                "Type your city / taluka / village...",
                              ),
                              hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textLight),
                              prefixIcon: const Icon(Icons.search_rounded, size: 19, color: AppColors.primary),
                              filled: true,
                              fillColor: const Color(0xFFF6F9F6),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: isResolvingCustomCity ? null : applyCustomCity,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isResolvingCustomCity
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text(s.t("सेट करा", "Set"), style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // PRESET CITIES
                    ...LocationHelper.presetLocations.map((loc) {
                      final isSelected = !isLive &&
                          provider.hasResolvedLocation &&
                          provider.currentLocation.cityNameMr == loc.cityNameMr;
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        leading: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on,
                            size: 18,
                            color: isSelected ? Colors.white : AppColors.textMedium,
                          ),
                        ),
                        title: Text(
                          loc.getCityName(s.lang),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? AppColors.primary : AppColors.textDark,
                          ),
                        ),
                        subtitle: Text(
                          loc.getSubArea(s.lang),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle, color: AppColors.primary, size: 20)
                            : null,
                        onTap: () {
                          provider.updateLocation(loc);
                          Navigator.pop(ctx);
                        },
                      );
                    }),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }


  void _performSearch(String query) {
    if (query.trim().isEmpty) return;
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    provider.setSearchQuery(query);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchResultsScreen(initialQuery: query),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final thirstyCount = provider.gardenWaterNeedsCount;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentTabIndex != 0) {
          setState(() {
            _currentTabIndex = 0;
          });
          return;
        }

        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
          return;
        }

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
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: _currentTabIndex,
          children: [
            _buildExploreBody(context, provider),
            const MyGardenScreen(),
            const CareGuidesScreen(),
            _buildProfileBody(context, provider),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Permanent Customer Support Helpline Strip (Kayam visible)
                InkWell(
                  onTap: () => UrlHelper.callSupport(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0FDF4),
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFDCFCE7), width: 1),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.phone_in_talk_rounded,
                          size: 13,
                          color: Color(0xFF166534),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s.t("मदत व हेल्पलाइन:", "Helpline & Support:"),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF166534),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 5),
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

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(
                        index: 0,
                        icon: Icons.search_rounded,
                        activeIcon: Icons.search_rounded,
                        label: s.t("खरेदी", "Explore"),
                      ),
                      _buildNavItem(
                        index: 1,
                        icon: Icons.yard_outlined,
                        activeIcon: Icons.yard_rounded,
                        label: s.t("माझी बाग", "My Plants"),
                        badgeCount: thirstyCount,
                      ),
                      _buildNavItem(
                        index: 2,
                        icon: Icons.menu_book_outlined,
                        activeIcon: Icons.menu_book_rounded,
                        label: s.t("केअर गाईड", "Plant Care"),
                      ),
                      _buildNavItem(
                        index: 3,
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: s.t("खाते", "Profile"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    int badgeCount = 0,
  }) {
    final isSelected = _currentTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentTabIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.botanicalLight : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  size: 22,
                  color: isSelected ? AppColors.primary : AppColors.textMedium,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.waterBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "$badgeCount",
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }


  Widget _buildTopHeaderBox(BuildContext context, TreeBazzarProvider provider, dynamic s) {
    final canPop = Navigator.canPop(context);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF143D22), // deep forest green
            Color(0xFF1E5631), // brand primary green
            Color(0xFF2D6A4F), // fresh botanical green
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF143D22).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Row: Back button / Brand Leaf + Location Box + Language Switch
              Row(
                children: [
                  if (canPop)
                    GestureDetector(
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                          );
                        }

                      },
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.eco_rounded,
                          color: AppColors.accent,
                          size: 18,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),

                  // Proper Location Box Card
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openLocationPicker(context, provider),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: provider.isFetchingLocation
                                  ? const SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    )
                                  : Icon(
                                      provider.currentLocation.isLiveGps
                                          ? Icons.my_location_rounded
                                          : Icons.near_me_rounded,
                                      size: 12,
                                      color: provider.currentLocation.isLiveGps
                                          ? const Color(0xFF2E7D32)
                                          : AppColors.primary,
                                    ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          provider.isFetchingLocation
                                              ? s.detectingLocation
                                              : (provider.currentLocation.getSubArea(s.lang).isNotEmpty
                                                  ? provider.currentLocation.getSubArea(s.lang)
                                                  : s.currentLocation),
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFD8F3DC),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                        Flexible(
                                          child: Text(
                                            provider.isFetchingLocation && !provider.hasResolvedLocation
                                                ? s.detectingLocation
                                                : (provider.hasResolvedLocation
                                                    ? provider.currentLocation.getCityName(s.lang)
                                                    : s.t("लोकेशन निवडा", "Select Location")),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Language Switch Button
                  const LanguageSwitchButton(isCompact: true, isLight: true),
                ],
              ),
              const SizedBox(height: 6),

              // Search Bar Box (Compact & Clean)
              Container(
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _performSearch,
                  onChanged: (val) {
                    provider.setSearchQuery(val);
                    setState(() {});
                  },
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: s.searchHint,
                    hintStyle: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textLight,
                    ),
                    prefixIcon: IconButton(
                      icon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => _performSearch(_searchController.text),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16, color: AppColors.textLight),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery("");
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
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


  // --- TAB 0: EXPLORE & MARKETPLACE (FULLSCREEN 15 CATEGORIES) ---
  Widget _buildExploreBody(BuildContext context, TreeBazzarProvider provider) {
    final s = provider.s;
    final allCategories = SellerMaterialCatalog.categories;
    final q = provider.searchQuery.trim().toLowerCase();

    final filteredCategories = allCategories.where((cat) {
      if (q.isEmpty) return true;
      return cat.nameMr.toLowerCase().contains(q) ||
          cat.nameEn.toLowerCase().contains(q) ||
          cat.descriptionMr.toLowerCase().contains(q) ||
          cat.descriptionEn.toLowerCase().contains(q) ||
          cat.subItems.any((sub) =>
              sub.nameMr.toLowerCase().contains(q) ||
              sub.nameEn.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(104),
        child: _buildTopHeaderBox(context, provider, s),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          const topPadding = 6.0;
          const bottomPadding = 6.0;
          const headerHeight = 22.0;
          const headerGap = 6.0;
          const fixedNonCardSpace = topPadding + bottomPadding + headerHeight + headerGap;

          final isFullList = q.isEmpty && filteredCategories.length == allCategories.length;

          // Compute card height and gap to perfectly fit the screen with ZERO scroll
          double cardHeight;
          double gap;

          final canFitSingleScreen = isFullList && availableHeight > fixedNonCardSpace + 350;

          if (canFitSingleScreen) {
            final availableForCards = availableHeight - fixedNonCardSpace;
            gap = ((availableForCards * 0.08) / 6.0).clamp(4.0, 7.0);
            cardHeight = ((availableForCards - (6.0 * gap) - 1.5) / 7.0);
          } else {
            cardHeight = 60.0;
            gap = 6.0;
          }


          final contentWidget = Padding(
            padding: const EdgeInsets.fromLTRB(14, topPadding, 14, bottomPadding),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🌟 Business Types Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.grid_view_rounded,
                              size: 14,
                              color: Color(0xFF1E5631),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              s.t("सर्व ७ व्यवसाय पर्याय", "All 7 Business Types"),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.t("थेट दर व साहित्य ➔", "Direct Stock & Rates ➔"),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: headerGap),

                // 🌟 3. Category Cards
                if (filteredCategories.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textLight),
                        const SizedBox(height: 12),
                        Text(
                          s.t("या नावाची श्रेणी सापडली नाही.", "No category found matching your search."),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMedium,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery("");
                            setState(() {});
                          },
                          child: Text(s.t("सर्व ७ श्रेणी पहा", "View All 7 Categories")),
                        ),
                      ],
                    ),
                  )
                else
                  for (int idx = 0; idx < filteredCategories.length; idx++) ...[
                    _buildCategoryCard(
                      context: context,
                      cat: filteredCategories[idx],
                      originalIndex: allCategories.indexOf(filteredCategories[idx]) + 1,
                      s: s,
                      cardHeight: cardHeight,
                    ),
                    if (idx < filteredCategories.length - 1)
                      SizedBox(height: gap),
                  ],
              ],
            ),
          );

          if (canFitSingleScreen) {
            // 🎯 Fixed Single Screen: Absolutely ZERO scroll, rock-solid fit!
            return SizedBox(
              width: constraints.maxWidth,
              height: availableHeight,
              child: contentWidget,
            );
          }


          // Fallback scroll when user searches or on extra small devices
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: contentWidget,
          );
        },
      ),
    );
  }


  Widget _buildCategoryCard({
    required BuildContext context,
    required SellerCategoryItem cat,
    required int originalIndex,
    required S s,
    required double cardHeight,
  }) {
    final subPreview = cat.subItems
        .take(3)
        .map((sub) => sub.getName(s))
        .join(" • ");
    final badgeSize = (cardHeight * 0.62).clamp(36.0, 44.0);
    final arrowSize = (cardHeight * 0.44).clamp(26.0, 32.0);

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E7DE),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryProductsScreen(category: cat),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          splashColor: const Color(0xFF1E5631).withValues(alpha: 0.12),
          highlightColor: const Color(0xFF1E5631).withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                // Sequence Number + Emoji Squircle Badge
                Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    color: cat.accentColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(badgeSize * 0.25),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        cat.emoji,
                        style: TextStyle(fontSize: (badgeSize * 0.5).clamp(18.0, 22.0)),
                      ),
                      Positioned(
                        top: 1.5,
                        left: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3.5,
                            vertical: 0.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(3.5),
                          ),
                          child: Text(
                            "$originalIndex",
                            style: const TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Title + Sub-items preview
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        cat.getName(s),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: (cardHeight > 62 ? 14.0 : 13.0),
                          color: const Color(0xFF1F2937),
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subPreview.isNotEmpty) ...[
                        SizedBox(height: (cardHeight > 62 ? 3 : 2)),
                        Text(
                          subPreview,
                          style: TextStyle(
                            fontSize: (cardHeight > 62 ? 11.0 : 10.0),
                            color: Colors.grey.shade600,
                            height: 1.15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Direct Click Action Arrow
                Container(
                  width: arrowSize,
                  height: arrowSize,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: (arrowSize * 0.42).clamp(11.0, 13.0),
                    color: const Color(0xFF1E5631),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  // ignore: unused_element
  Widget _buildPopularPlantCard(
    BuildContext context,
    Plant plant,
    Nursery? nursery,
    double dist,
    TreeBazzarProvider provider,
  ) {
    final s = provider.s;
    final plantName = plant.getName(s.lang);

    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEFF2F5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            final effectiveNursery = nursery ??
                provider.getNurseryById(plant.nurseryId) ??
                (provider.nurseries.isNotEmpty ? provider.nurseries.first : null);
            final effectiveDist = dist > 0
                ? dist
                : (effectiveNursery != null ? provider.getDistanceToNursery(effectiveNursery) : 0.0);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PlantDetailScreen(
                  plant: plant,
                  nursery: effectiveNursery,
                  distanceKm: effectiveDist,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cutout thumbnail with soft green wash
                Container(
                  height: 88,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: PlantImageWidget(
                          plant: plant,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      // Plant Category Tag at Top-Left
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            provider.s.translateCategory(plant.category),
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  plantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  plant.getPriceDisplay(s.lang),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                Text(
                  provider.s.translateCategory(plant.category),
                  style: const TextStyle(fontSize: 9, color: AppColors.textLight),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  // --- TAB 3: CUSTOMER PROFILE & NURSERY ADMIN SWITCH ---
  Widget _buildProfileBody(BuildContext context, TreeBazzarProvider provider) {
    final user = provider.currentUser;
    final s = provider.s;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          s.t("माझे खाते व सेटिंग्ज", "Profile & Settings"),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.botanicalLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: AppColors.primary, size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.getName(s.lang) ?? (s.t("अतिथी ग्राहक", "Guest Customer")),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.phone ?? "-",
                          style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              "📍 ${provider.currentLocation.getCityName(s.lang)}",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            if (provider.currentLocation.isLiveGps) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFF81C784)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF2E7D32),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      s.t("थेट स्थान", "Live Location"),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (provider.currentLocation.subAreaMr.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              provider.currentLocation.getSubArea(s.lang),
                              style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                            ),
                          ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _openLocationPicker(context, provider),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.my_location, size: 12, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  s.t("लोकेशन बदला / रिफ्रेश", "Change / Refresh GPS"),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Favorites & Map Navigation Shortcuts
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                      title: Text(s.t("माझे आवडते (Saved Favorites)", "Saved Favorites")),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SavedFavoritesScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ListTile(
                      leading: const Icon(Icons.map_rounded, color: AppColors.primary),
                      title: Text(s.t("नर्सरी नकाशा (Nursery Map)", "Nursery Map & Locations")),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const NurseryMapDirectoryScreen()),
                        );
                      },
                    ),
                    if (provider.isSuperAdmin) ...[
                      const Divider(height: 1, color: AppColors.border),
                      ListTile(
                        leading: const Icon(Icons.admin_panel_settings_rounded, color: Colors.deepPurple),
                        title: Text(s.t("मुख्य ॲडमिन डॅशबोर्ड", "Super Admin Dashboard")),
                        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const SuperAdminDashboardScreen()),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Switch to Nursery Admin Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E5631), Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t("रोपवाटिका चालक पॅनेल", "Nursery Admin Panel"),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.t("आपली नर्सरी व रोपे मॅनेज करा", "Manage your plants & stock"),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      s.t("उघडा", "Open"),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Customer Care Section ──────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.support_agent_rounded,
                              size: 18, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          s.t("ग्राहक सेवा", "Customer Care"),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  // Email Support
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(0),
                        bottomRight: Radius.circular(0),
                      ),
                      onTap: () => UrlHelper.openEmail(
                        UrlHelper.appSupportEmail,
                        subject: s.t(
                            "Tree Bazaar™ ॲप - मदत हवी आहे",
                            "Tree Bazaar™ App - Support Request"),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(Icons.email_rounded,
                                  size: 20, color: Color(0xFFF57F17)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t("ईमेल सपोर्ट", "Email Support"),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    UrlHelper.appSupportEmail,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                size: 20, color: AppColors.textLight),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, color: AppColors.border),
                  // WhatsApp Support
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => UrlHelper.openWhatsApp(
                        phoneNumber: UrlHelper.appSupportPhone,
                        message: s.t(
                          "नमस्कार! मला Tree Bazaar™ ॲपबद्दल मदत हवी आहे.",
                          "Hello! I need help with the Tree Bazaar™ app.",
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(Icons.chat_rounded,
                                  size: 20, color: Color(0xFF25D366)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t("WhatsApp वर संपर्क",
                                        "WhatsApp Support"),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "+91 ${UrlHelper.appSupportPhone}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                size: 20, color: AppColors.textLight),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, color: AppColors.border),
                  // Phone Helpline
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                      onTap: () => UrlHelper.callSupport(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F2FD),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(Icons.phone_rounded,
                                  size: 20, color: Color(0xFF1565C0)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t("फोन हेल्पलाइन", "Phone Helpline"),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "+91 ${UrlHelper.appSupportPhone}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                size: 20, color: AppColors.textLight),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Language & Actions
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.language_rounded, color: AppColors.primary),
                      title: Text(s.t("भाषा बदला", "Change Language")),
                      trailing: const LanguageSwitchButton(isCompact: true),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ListTile(
                      leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                      title: Text(
                        s.t("लॉगआउट करा", "Log out"),
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () => _showLogoutConfirmDialog(context, provider, s),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLogoutConfirmDialog(
    BuildContext context,
    TreeBazzarProvider provider,
    S s,
  ) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                s.t("लॉगआउट करायचे आहे का?", "Confirm Logout?"),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          s.t(
            "आपण Tree Bazaar खात्यातून बाहेर पडू इच्छिता का? आपण पुन्हा कधीही आपल्या मोबाईल नंबरने सहज लॉगिन करू शकता.",
            "Are you sure you want to log out of Tree Bazaar? You can easily log back in anytime with your mobile number.",
          ),
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textMedium,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: Text(
              s.t("रद्द करा", "Cancel"),
              style: const TextStyle(
                color: AppColors.textMedium,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 16),
            label: Text(
              s.t("होय, लॉगआउट", "Yes, Logout"),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      provider.logout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
        (route) => false,
      );
    }
  }

  // ignore: unused_element
  IconData _getIconForPlant(Plant plant) {
    final cat = plant.category.toLowerCase();
    final name = "${plant.nameMr} ${plant.nameEn}".toLowerCase();
    if (cat.contains("फळ") ||
        cat.contains("fruit") ||
        name.contains("आंबा") ||
        name.contains("mango") ||
        name.contains("पेरू") ||
        name.contains("guava") ||
        name.contains("डाळिंब") ||
        name.contains("pomegranate") ||
        name.contains("लिंबू") ||
        name.contains("lemon") ||
        name.contains("नारळ") ||
        name.contains("coconut")) {
      return Icons.nature;
    } else if (cat.contains("फूल") ||
        cat.contains("फुल") ||
        cat.contains("flower") ||
        name.contains("गुलाब") ||
        name.contains("rose") ||
        name.contains("झेंडू") ||
        name.contains("marigold") ||
        name.contains("मोगरा") ||
        name.contains("jasmine")) {
      return Icons.local_florist;
    } else if (cat.contains("शोभ") ||
        cat.contains("indoor") ||
        cat.contains("ornamental") ||
        name.contains("पाम") ||
        name.contains("palm") ||
        name.contains("स्नेक") ||
        name.contains("snake")) {
      return Icons.grass;
    } else if (cat.contains("भाजी") ||
        cat.contains("vegetable") ||
        name.contains("टोमॅटो") ||
        name.contains("tomato") ||
        name.contains("मिरची") ||
        name.contains("chilli") ||
        name.contains("वांगी") ||
        name.contains("brinjal")) {
      return Icons.agriculture;
    } else if (cat.contains("शेती") ||
        cat.contains("timber") ||
        name.contains("सागवान") ||
        name.contains("teak")) {
      return Icons.park;
    }

    return Icons.eco;
  }


  // ignore: unused_element
  Widget _buildQuickSearchPill(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _performSearch(title),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  // ignore: unused_element
  Widget _buildMarigoldBanner(BuildContext context, TreeBazzarProvider provider) {
    final s = provider.s;
    final dynamicHomeAds = provider.activeHomeAdvertisements;

    // If dynamic ads are added from web/admin panel, show ONLY dynamic ads and remove old default ads!
    // If no dynamic ads exist, fall back to the default sample banners.
    final banners = dynamicHomeAds.isNotEmpty
        ? dynamicHomeAds.map((ad) {
            return _PromoBannerItem(
              badge: ad.badge.isNotEmpty
                  ? ad.badge
                  : s.t("📢 विशेष ऑफर • प्रायोजित", "📢 Special Offer • Sponsored"),
              title: ad.title,
              subtitle: ad.description,
              action: ad.ctaText.isNotEmpty ? ad.ctaText : s.t("माहिती घ्या ➔", "Get Info ➔"),
              imageUrl: ad.imageUrl.isNotEmpty
                  ? ad.imageUrl
                  : "https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?w=800&q=80",
              fallbackIcon: Icons.campaign_rounded,
              gradientColors: const [Color(0xFF1E5631), Color(0xFF143E23), Color(0xFF092211)],
              shadowColor: const Color(0xFF1E5631),
              onTap: () => _handleHomeAdTap(ad, provider),
            );
          }).toList()
        : [
            // Slide 1: Bulk Farmer Requirement (घाऊक रोपांची गरज) - Forest Green Theme
            _PromoBannerItem(
              badge: s.t("🌾 शेतकरी व घाऊक खरेदी", "🌾 Farmers & Bulk Orders"),
              title: s.t("रोपांची मोठी किंवा घाऊक गरज आहे?", "Need Bulk Plants for Farming?"),
              subtitle: s.t("तुमची मागणी मोफत नोंदवा — परिसरातील सर्व नर्सरींकडून थेट सर्वोत्तम दर मिळवा", "Post free requirement to receive direct quotes from verified nurseries"),
              action: s.t("मागणी नोंदवा ➔", "Post Requirement ➔"),
              imageUrl: "https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?w=800&q=80",
              fallbackIcon: Icons.agriculture_rounded,
              gradientColors: const [Color(0xFF195B38), Color(0xFF0F3E24), Color(0xFF072113)],
              shadowColor: const Color(0xFF195B38),
              onTap: () {
                _showPostRequirementBottomSheet(context, provider);
              },
            ),

            // Slide 2: Fresh Marigold Seedlings (झेंडू रोपे) - Orange Festive Theme
            _PromoBannerItem(
              badge: s.t("सणासुदीची खास ऑफर", "Special Offer • Festive Season"),
              title: s.t("ताजी झेंडूची रोपे उपलब्ध!", "Fresh Marigold Seedlings Available!"),
              subtitle: s.t("केशरी व पिवळा कलकत्ता झेंडू — थेट जवळच्या रोपवाटिकेमधून ₹१० पासून", "Yellow & Orange Calcutta Marigold — directly from nearby nurseries from ₹10"),
              action: s.t("झेंडू रोपे पहा ➔", "View Marigolds ➔"),
              imageUrl: "https://images.unsplash.com/photo-1597848212624-a19eb35e2651?w=800&q=80",
              fallbackIcon: Icons.local_florist_rounded,
              gradientColors: const [Color(0xFFE65100), Color(0xFFF57C00), Color(0xFFFFA000)],
              shadowColor: const Color(0xFFE65100),
              onTap: () {
                _performSearch(s.t("झेंडू", "Marigold"));
              },
            ),

            // Slide 3: Original Kesar Mango & Fruit Grafts (केशर आंबा व फळझाडे कलमे) - Lush Green Theme
            _PromoBannerItem(
              badge: s.t("खात्रीशीर प्रमाणित कलमे", "Certified Grafts • High Yield"),
              title: s.t("ओरिजिनल केशर आंबा व पेरू कलमे!", "Original Kesar Mango & Fruit Grafts!"),
              subtitle: s.t("२-३ वर्षे जुनी निरोगी प्रमाणित कलमे — फळधारणेची हमी व घरपोच डिलिव्हरी", "Certified 2-3 yr healthy grafted plants with door delivery"),
              action: s.t("फळझाडे कलमे पहा ➔", "Explore Fruit Plants ➔"),
              imageUrl: "https://images.unsplash.com/photo-1553279768-865429fa0078?w=800&q=80",
              fallbackIcon: Icons.nature_rounded,
              gradientColors: const [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)],
              shadowColor: const Color(0xFF1B5E20),
              onTap: () {
                _performSearch(s.t("आंबा", "Mango"));
              },
            ),

            // Slide 4: Exotic Indoor & Decorative Plants (शोभेची झाडे) - Emerald Teal Theme
            _PromoBannerItem(
              badge: s.t("घर आणि बागेसाठी खास", "Home & Garden • Air Purifying"),
              title: s.t("अरेका पाम, कलमी गुलाब व इनडोअर रोपे", "Exotic Indoor & Flowering Plants"),
              subtitle: s.t("कमी देखभालीत घर व ऑफिस सुंदर करणारी उत्तम शोभेची रोपे ₹५० पासून", "Fresh low-maintenance plants in designer pots from ₹50"),
              action: s.t("शोभेची झाडे पहा ➔", "Shop Home Plants ➔"),
              imageUrl: "https://images.unsplash.com/photo-1614594975525-e45190c55d0b?w=800&q=80",
              fallbackIcon: Icons.grass_rounded,
              gradientColors: const [Color(0xFF00695C), Color(0xFF00897B), Color(0xFF26A69A)],
              shadowColor: const Color(0xFF00695C),
              onTap: () {
                _performSearch(s.t("शोभेची झाडे", "Indoor"));
              },
            ),
          ];

    if (_bannerItemCount != banners.length) {
      _bannerItemCount = banners.length;
    }

    return Column(
      children: [
        SizedBox(
          height: 185,
          child: PageView.builder(
            controller: _bannerPageController,
            itemCount: banners.length,
            onPageChanged: (idx) {
              setState(() {
                _currentBannerIndex = idx;
              });
            },
            itemBuilder: (context, idx) {
              final item = banners[idx];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: item.shadowColor.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // 1. High-Resolution Background Photo
                        Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                          errorBuilder: (context, error, stackTrace) => Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: item.gradientColors,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        ),

                        // 2. Multi-stop Dark Gradient Overlay for Maximum Readability
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                (item.gradientColors.isNotEmpty
                                        ? item.gradientColors.first
                                        : const Color(0xFF1E5631))
                                    .withValues(alpha: 0.95),
                                (item.gradientColors.length > 1
                                        ? item.gradientColors[1]
                                        : const Color(0xFF143E23))
                                    .withValues(alpha: 0.88),
                                Colors.black.withValues(alpha: 0.45),
                                Colors.black.withValues(alpha: 0.15),
                              ],
                              stops: const [0.0, 0.58, 0.85, 1.0],
                            ),
                          ),
                        ),

                        // 3. Foreground Content Row (Badge, Title, Subtitle, CTA Button & Photo Badge)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (item.badge.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.25),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.4),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Text(
                                          item.badge,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    if (item.subtitle.isNotEmpty)
                                      Text(
                                        item.subtitle,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.white,
                                          height: 1.25,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    const Spacer(),
                                    ElevatedButton(
                                      onPressed: item.onTap,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: item.gradientColors.isNotEmpty
                                            ? item.gradientColors.first
                                            : const Color(0xFF1E5631),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        elevation: 2,
                                      ),
                                      child: Text(
                                        item.action,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              // High-quality Squircle Photo Badge for Prominent Image Display
                              Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Image.network(
                                    item.imageUrl,
                                    width: 84,
                                    height: 84,
                                    fit: BoxFit.cover,
                                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                                    loadingBuilder: (ctx, child, progress) {
                                      if (progress == null) return child;
                                      return Container(
                                        color: Colors.white.withValues(alpha: 0.2),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: Colors.white.withValues(alpha: 0.25),
                                      child: Icon(
                                        item.fallbackIcon,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Animated Slide Indicator Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(banners.length, (idx) {
            final isActive = _currentBannerIndex == idx;
            return GestureDetector(
              onTap: () {
                _bannerPageController.animateToPage(
                  idx,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOutCubic,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 6,
                width: isActive ? 22 : 6,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }


  // ignore: unused_element
  Widget _buildPostRequirementQuickCard(BuildContext context, TreeBazzarProvider provider) {
    final s = provider.s;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.agriculture_rounded, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t("रोपांची मोठी किंवा घाऊक गरज आहे?", "Need Bulk Plants for Farming?"),
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  s.t("थेट मागणी नोंदवा व उत्तम दर मिळवा", "Post requirement to get direct quotes"),
                  style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showPostRequirementBottomSheet(context, provider),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: Text(
              s.t("मागणी टाका", "Post"),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }


  void _showPostRequirementBottomSheet(BuildContext context, TreeBazzarProvider provider) {
    final s = provider.s;

    final plantNameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: "100");
    final nameCtrl = TextEditingController(text: provider.currentUser?.name ?? "");
    final phoneCtrl = TextEditingController(text: provider.currentUser?.phone ?? "");
    final locationCtrl = TextEditingController(text: provider.currentLocation.cityName);
    final noteCtrl = TextEditingController();

    String selectedCategory = s.t("फळझाडे", "Fruit Plants");
    final categories = [
      s.t("फळझाडे", "Fruit Plants"),
      s.t("शेतीची झाडे", "Agricultural Plants"),
      s.t("फुलझाडे", "Flowering Plants"),
      s.t("भाजीपाला रोपे", "Vegetable Seedlings"),
      s.t("सावलीची झाडे", "Shade Trees"),
      s.t("औषधी वनस्पती", "Medicinal Plants"),
      s.t("इतर", "Other"),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.agriculture_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.t("रोपांची घाऊक मागणी नोंदवा", "Post Bulk Plant Requirement"),
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textDark),
                              ),
                              Text(
                                s.t("नर्सरी मालक थेट तुमच्याशी संपर्क करून दर देतील", "Verified nurseries will contact you with best quotes"),
                                style: const TextStyle(fontSize: 11.5, color: AppColors.textMedium),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Plant Name
                    TextFormField(
                      controller: plantNameCtrl,
                      decoration: InputDecoration(
                        labelText: s.t("हवे असणारे रोप / वाण *", "Plant or Variety Name *"),
                        hintText: s.t("उदा. केशर आंबा, महोगनी, सागवान, झेंडू...", "e.g. Kesar Mango, Teak, Marigold..."),
                        prefixIcon: const Icon(Icons.eco_rounded, color: AppColors.primary, size: 20),
                        filled: true,
                        fillColor: const Color(0xFFF9FBF9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Category & Quantity Row
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCategory,
                            decoration: InputDecoration(
                              labelText: s.t("कॅटेगरी", "Category"),
                              isDense: true,
                              filled: true,
                              fillColor: const Color(0xFFF9FBF9),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: categories.map((cat) {
                              return DropdownMenuItem(value: cat, child: Text(cat, style: const TextStyle(fontSize: 13)));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedCategory = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: s.t("संख्या *", "Quantity *"),
                              hintText: "100",
                              prefixIcon: const Icon(Icons.numbers, color: AppColors.primary, size: 20),
                              filled: true,
                              fillColor: const Color(0xFFF9FBF9),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Farmer Name & Mobile
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: nameCtrl,
                            decoration: InputDecoration(
                              labelText: s.t("आपले नाव *", "Your Name *"),
                              hintText: s.t("शेतकऱ्याचे नाव", "Farmer Name"),
                              isDense: true,
                              filled: true,
                              fillColor: const Color(0xFFF9FBF9),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: phoneCtrl,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            decoration: InputDecoration(
                              counterText: "",
                              labelText: s.t("मोबाईल नंबर *", "Phone Number *"),
                              hintText: "9876543210",
                              isDense: true,
                              filled: true,
                              fillColor: const Color(0xFFF9FBF9),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // District / Village Location
                    TextFormField(
                      controller: locationCtrl,
                      decoration: InputDecoration(
                        labelText: s.t("जिल्हा / तालुका / गाव *", "District / Location *"),
                        hintText: s.t("उदा. सांगली, कोल्हापूर, सोलापूर...", "e.g. Sangli, Kolhapur..."),
                        prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primary, size: 20),
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFFF9FBF9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Additional Note
                    TextFormField(
                      controller: noteCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: s.t("काही विशेष सूचना? (पर्यायी)", "Special Note (Optional)"),
                        hintText: s.t("उदा. २ फूट उंचीची कलमे हवीत, वाहतूक व्यवस्था हवी", "e.g. Need 2ft grafts, tempo transport required"),
                        filled: true,
                        fillColor: const Color(0xFFF9FBF9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                        label: Text(
                          s.t("मागणी सबमिट करा (Submit)", "Submit Requirement"),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                        onPressed: () async {
                          final plantName = plantNameCtrl.text.trim();
                          final phone = phoneCtrl.text.trim();
                          final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                          final farmerName = nameCtrl.text.trim();
                          final district = locationCtrl.text.trim();

                          if (plantName.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(s.t("कृपया रोपाचे नाव टाका.", "Please enter plant name."))),
                            );
                            return;
                          }

                          final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
                          if (cleanPhone.isEmpty || cleanPhone.length != 10) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(s.t("मोबाईल नंबर बरोबर १० अंकी असावा.", "Mobile number must be exactly 10 digits."))),
                            );
                            return;
                          }


                          Navigator.pop(ctx);

                          await provider.submitGeneralBulkRequirement(
                            plantName: plantName,
                            category: selectedCategory,
                            quantity: qty > 0 ? qty : 50,
                            customerName: farmerName.isNotEmpty ? farmerName : "शेतकरी",
                            customerPhone: phone,
                            district: district.isNotEmpty ? district : "महाराष्ट्र",
                            note: noteCtrl.text.trim().isNotEmpty ? noteCtrl.text.trim() : null,
                          );

                          // Confirmation dialog
                          if (context.mounted) {
                            showDialog(
                              context: context,
                              builder: (dCtx) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 28),
                                    const SizedBox(width: 8),
                                    Text(s.t("मागणी नोंदवली गेली!", "Requirement Posted!")),
                                  ],
                                ),
                                content: Text(
                                  s.t("आपली '$plantName' ($qty रोपे) ची मागणी सर्व नोंदणीकृत नर्सरी मालकांपर्यंत पोहोचली आहे. ते लवकरच आपल्याशी संपर्क करतील.", "Your bulk requirement for '$plantName' ($qty plants) is broadcasted to verified nurseries."),
                                  style: const TextStyle(fontSize: 13.5, height: 1.4),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dCtx),
                                    child: Text(s.t("ठीक आहे", "OK")),
                                  ),
                                ],
                              ),
                            );
                          }

                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

}

class _PromoBannerItem {
  final String badge;
  final String title;
  final String subtitle;
  final String action;
  final String imageUrl;
  final IconData fallbackIcon;
  final List<Color> gradientColors;
  final Color shadowColor;
  final VoidCallback onTap;

  const _PromoBannerItem({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.imageUrl,
    required this.fallbackIcon,
    required this.gradientColors,
    required this.shadowColor,
    required this.onTap,
  });
}
