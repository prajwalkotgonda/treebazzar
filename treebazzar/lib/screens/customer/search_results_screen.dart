import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/distance_badge.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/nursery_contact_helper.dart';
import '../../widgets/plant_image_widget.dart';
import '../../widgets/variety_chip.dart';
import 'nursery_detail_screen.dart';
import 'plant_detail_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final String initialQuery;

  const SearchResultsScreen({
    super.key,
    required this.initialQuery,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
      if (provider.searchQuery != widget.initialQuery) {
        provider.setSearchQuery(widget.initialQuery);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final results = provider.getFilteredPlantResults();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: false,
          textInputAction: TextInputAction.search,
          onChanged: (val) {
            provider.setSearchQuery(val);
          },
          onSubmitted: (val) {
            provider.setSearchQuery(val);
          },
          decoration: InputDecoration(
            hintText: s.searchHint,
            hintStyle: const TextStyle(fontSize: 14, color: AppColors.textLight),
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      provider.setSearchQuery("");
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: LanguageSwitchButton(isCompact: true),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Result Header & Sorting indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.searchResultsFor(
                          provider.searchQuery.isEmpty
                              ? widget.initialQuery
                              : provider.searchQuery,
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 12, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            s.nearestFirstTag(provider.currentLocation.getCityName(s.lang)),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    s.optionsFound(results.length),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Smart Filter Bar (Preserves existing theme & styling)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // 1. In Stock Filter Chip
                  FilterChip(
                    label: Text(
                      s.t("फक्त उपलब्ध (In Stock)", "In Stock Only"),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: provider.filterOnlyInStock ? AppColors.primary : AppColors.textDark,
                      ),
                    ),
                    selected: provider.filterOnlyInStock,
                    onSelected: (val) {
                      provider.setFilterOnlyInStock(val);
                    },
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: const Color(0xFFF1F5F2),
                    checkmarkColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  const SizedBox(width: 8),

                  // 2. Max Price Filter Chip
                  FilterChip(
                    label: Text(
                      provider.maxPriceFilter != null
                          ? "≤ ₹${provider.maxPriceFilter!.toInt()}"
                          : (s.t("किंमत (सर्व)", "Price (All)")),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: provider.maxPriceFilter != null ? AppColors.primary : AppColors.textDark,
                      ),
                    ),
                    selected: provider.maxPriceFilter != null,
                    onSelected: (_) {
                      // Cycle through price filters: null -> 50 -> 150 -> 300 -> null
                      if (provider.maxPriceFilter == null) {
                        provider.setMaxPriceFilter(50);
                      } else if (provider.maxPriceFilter == 50) {
                        provider.setMaxPriceFilter(150);
                      } else if (provider.maxPriceFilter == 150) {
                        provider.setMaxPriceFilter(300);
                      } else {
                        provider.setMaxPriceFilter(null);
                      }
                    },
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: const Color(0xFFF1F5F2),
                    checkmarkColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  const SizedBox(width: 8),

                  // 3. Distance Filter Chip
                  FilterChip(
                    label: Text(
                      provider.maxDistanceFilterKm != null
                          ? "≤ ${provider.maxDistanceFilterKm!.toInt()} km"
                          : (s.t("अंतर (सर्व)", "Distance (All)")),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: provider.maxDistanceFilterKm != null ? AppColors.primary : AppColors.textDark,
                      ),
                    ),
                    selected: provider.maxDistanceFilterKm != null,
                    onSelected: (_) {
                      // Cycle through distance: null -> 5km -> 15km -> 30km -> null
                      if (provider.maxDistanceFilterKm == null) {
                        provider.setMaxDistanceFilterKm(5);
                      } else if (provider.maxDistanceFilterKm == 5) {
                        provider.setMaxDistanceFilterKm(15);
                      } else if (provider.maxDistanceFilterKm == 15) {
                        provider.setMaxDistanceFilterKm(30);
                      } else {
                        provider.setMaxDistanceFilterKm(null);
                      }
                    },
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: const Color(0xFFF1F5F2),
                    checkmarkColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),

                  if (provider.filterOnlyInStock || provider.maxPriceFilter != null || provider.maxDistanceFilterKm != null) ...[
                    const SizedBox(width: 8),
                    ActionChip(
                      label: Text(
                        s.t("रीसेट करा", "Reset"),
                        style: const TextStyle(fontSize: 11, color: Colors.redAccent, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => provider.clearFilters(),
                      backgroundColor: Colors.red.shade50,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Search Results List
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(
                              color: AppColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.noPlantsFound,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.noPlantsFoundHint,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    itemBuilder: (ctx, idx) {
                      final item = results[idx];
                      return _buildDetailedSearchResultCard(context, provider, item);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedSearchResultCard(
    BuildContext context,
    TreeBazzarProvider provider,
    PlantSearchResult item,
  ) {
    final s = provider.s;
    final plant = item.plant;
    final nursery = item.nursery;
    final plantName = plant.getName(s.lang);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Nursery Name + Distance Badge
          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NurseryDetailScreen(nursery: nursery),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.storefront, size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nursery.getName(s.lang),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          "${nursery.getAddress(s.lang)}, ${nursery.getCity(s.lang)}",
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DistanceBadge(distanceKm: item.distanceKm),
                ],
              ),
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Plant Details Row
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Plant Image
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PlantDetailScreen(
                          plant: plant,
                          nursery: nursery,
                          distanceKm: item.distanceKm,
                        ),
                      ),
                    );
                  },
                  child: PlantImageWidget(
                    plant: plant,
                    width: 85,
                    height: 85,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 14),

                // Name, Category & Price
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              plantName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: plant.hasStock
                                  ? AppColors.successBg
                                  : AppColors.errorBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              plant.hasStock ? s.inStockBadge : s.outOfStock,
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
                      const SizedBox(height: 4),
                      Text(
                        plant.getPriceDisplay(s.lang),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plant.getDescription(s.lang),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMedium,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Varieties List Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.availableVarietiesAndPrices,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: plant.varieties.map((v) {
                    return VarietyChip(variety: v);
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Action Buttons: Call Nursery, WhatsApp, View Details
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Call Button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      provider.trackCallClick(nursery.id);
                      NurseryContactHelper.callNursery(context, nursery);
                    },
                    icon: const Icon(Icons.call, size: 16),
                    label: Text(
                      s.callNursery,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // WhatsApp Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      provider.trackWhatsappClick(nursery.id);
                      NurseryContactHelper.whatsAppNursery(
                        context,
                        nursery,
                        message: s.t("नमस्कार ${nursery.getName(true)}, मला आपल्याकडील '${plant.getName(true)}' खरेदी करायची आहेत. रोपे उपलब्ध आहेत का?", "Hello ${nursery.getName(false)}, I am inquiring from Tree Bazaar regarding '${plant.getName(false)}'. Are seedlings available?"),
                      );
                    },
                    icon: Image.asset(
                      'assets/images/whatsapp.png',
                      width: 16,
                      height: 16,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.chat, size: 16),
                    ),
                    label: Text(
                      s.whatsApp,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // View Details Button
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PlantDetailScreen(
                          plant: plant,
                          nursery: nursery,
                          distanceKm: item.distanceKm,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
                  tooltip: s.fullDetails,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
