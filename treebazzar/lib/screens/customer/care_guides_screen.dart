import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/plant_image_widget.dart';
import 'plant_detail_screen.dart';

class CareGuidesScreen extends StatefulWidget {
  const CareGuidesScreen({super.key});

  @override
  State<CareGuidesScreen> createState() => _CareGuidesScreenState();
}

class _CareGuidesScreenState extends State<CareGuidesScreen> {
  String _selectedCategory = "सर्व";

  final List<Map<String, dynamic>> _quickTips = [
    {
      "icon": Icons.water_drop_rounded,
      "color": AppColors.waterBlue,
      "titleMr": "पाणी देण्याचे सुवर्णनियम",
      "titleEn": "Golden Watering Rules",
      "descMr": "मातीचा १ इंच वरचा थर कोरडा असल्यासच पाणी द्या. मुळांना पाणी साचू देऊ नका.",
      "descEn": "Water only when top 1 inch of soil is dry. Avoid overwatering roots.",
    },
    {
      "icon": Icons.wb_sunny_rounded,
      "color": AppColors.sunAmber,
      "titleMr": "सूर्यप्रकाश व सावली",
      "titleEn": "Sunlight & Shade",
      "descMr": "फळझाडांना ६+ तास पूर्ण ऊन लागते, तर इनडोअर झाडांना खिडकीजवळ अप्रत्यक्ष ऊन द्यावे.",
      "descEn": "Fruit plants need 6+ hours direct sun, indoor plants prefer bright indirect light.",
    },
    {
      "icon": Icons.eco_rounded,
      "color": AppColors.primary,
      "titleMr": "सेंद्रिय खते",
      "titleEn": "Organic Fertilizer Tips",
      "descMr": "दर महिन्याला गांडूळखत किंवा निंबोळी पेंड दिल्यास रोगांपासून बचाव होतो.",
      "descEn": "Apply vermicompost or neem cake monthly to boost immunity and flowering.",
    },
    {
      "icon": Icons.pest_control_rounded,
      "color": Color(0xFFE65100),
      "titleMr": "नैसर्गिक कीड नियंत्रण",
      "titleEn": "Natural Pest Protection",
      "descMr": "पानांवर बारीक कीड किंवा मावा दिसल्यास कडुलिंब तेल फवारा.",
      "descEn": "Spray diluted neem oil for natural prevention against aphids and pests.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final plants = provider.plants;

    final categories = ["सर्व", "फुलझाडे", "फळझाडे", "शोभेची झाडे"];

    final cleanSelected = _selectedCategory.trim().toLowerCase();
    final isAll = cleanSelected == "सर्व" || cleanSelected == "all";
    final filteredPlants = plants.where((p) {
      if (isAll) return true;
      return provider.s.translateCategory(p.category).toLowerCase() ==
          provider.s.translateCategory(_selectedCategory).toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.botanicalLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              s.t("रोपांची निगा व सल्ला", "Plant Care Guides"),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageSwitchButton(isCompact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Care Tips Horizontal Cards (Planta Style)
            Text(
              s.t("महत्त्वाचे बागकाम सल्ले", "Essential Care Tips"),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _quickTips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (ctx, idx) {
                  final tip = _quickTips[idx];
                  return Container(
                    width: 260,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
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
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: (tip["color"] as Color).withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(tip["icon"] as IconData, color: tip["color"] as Color, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.t(tip["titleMr"] ?? "", tip["titleEn"] ?? ""),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: Text(
                            s.t(tip["descMr"] ?? "", tip["descEn"] ?? ""),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMedium,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Plant Care Library Section (Planta Screen 9)
            Text(
              s.t("रोपांची माहिती व केअर गाईड", "Plant Profiles & Care Guides"),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),

            // Category Selector Chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, idx) {
                  final cat = categories[idx];
                  final isSelected = isAll
                      ? (idx == 0)
                      : provider.s.translateCategory(_selectedCategory).toLowerCase() ==
                          provider.s.translateCategory(cat).toLowerCase();
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        provider.s.translateCategory(cat),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textMedium,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Plant Cards with Care Specs
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredPlants.length,
              itemBuilder: (ctx, idx) {
                final plant = filteredPlants[idx];
                final nursery = provider.getNurseryById(plant.nurseryId);
                final dist = nursery != null ? provider.getDistanceToNursery(nursery) : 0.0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFEFF2F5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        final effectiveNursery = nursery ??
                            provider.getNurseryById(plant.nurseryId) ??
                            (provider.nurseries.isNotEmpty ? provider.nurseries.first : null);
                        final effectiveDist = dist > 0
                            ? dist
                            : (effectiveNursery != null ? provider.getDistanceToNursery(effectiveNursery) : 0.0);
                        Navigator.push(
                          context,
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
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            PlantImageWidget(
                              plant: plant,
                              width: 70,
                              height: 70,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plant.getName(s.lang),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  Text(
                                    provider.s.translateCategory(plant.category),
                                    style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (plant.getSunlight(s.lang) != null)
                                        _buildSmallTag(
                                          Icons.wb_sunny_rounded,
                                          plant.getSunlight(s.lang)!,
                                          AppColors.sunAmber,
                                          AppColors.sunAmberSoft,
                                        ),
                                      if (plant.getWatering(s.lang) != null)
                                        _buildSmallTag(
                                          Icons.water_drop_rounded,
                                          plant.getWatering(s.lang)!,
                                          AppColors.waterBlue,
                                          AppColors.waterBlueSoft,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: AppColors.textLight,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallTag(IconData icon, String label, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
