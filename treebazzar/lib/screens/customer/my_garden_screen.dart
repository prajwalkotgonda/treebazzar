import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/plant_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/plant_image_widget.dart';

class MyGardenScreen extends StatefulWidget {
  const MyGardenScreen({super.key});

  @override
  State<MyGardenScreen> createState() => _MyGardenScreenState();
}

class _MyGardenScreenState extends State<MyGardenScreen> {
  String _selectedFilter = "All"; // All, Indoor, Outdoor

  void _showAddNoteDialog(BuildContext context, UserGardenPlant plant, TreeBazzarProvider provider) {
    final s = provider.s;
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.t("रोपाची वाढ व नोंद", "Add Note & Photo"),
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
              const SizedBox(height: 12),

              // Planta Dotted Upload Container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: AppColors.botanicalLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_a_photo_rounded, color: AppColors.primary, size: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.t("रोपाचा आजचा फोटो जोडा", "Upload Growth Photo"),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.t("वाढीचा रेकॉर्ड ठेवण्यासाठी (JPG, PNG)", "Keep track of plant progress"),
                      style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: controller,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: s.t("उदा. आज नवीन पालवी फुटली, खत घातले...", "e.g. New leaf sprouted today, applied fertilizer..."),
                  hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
                  filled: true,
                  fillColor: const Color(0xFFF8FAF9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      provider.addGardenNote(plant.id, controller.text.trim());
                    }
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          s.t("नोंद यशस्वीरित्या सेव्ह झाली!", "Note saved successfully!"),
                        ),
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(
                    s.t("नोंद जतन करा", "Save Note"),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPlantCareSheet(BuildContext context, UserGardenPlant plant, TreeBazzarProvider provider) {
    final s = provider.s;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const SizedBox(height: 16),

                  // Plant Quick Header
                  Row(
                    children: [
                      PlantImageWidget(
                        imageUrl: plant.imageUrl,
                        plantName: plant.plantNameEn,
                        category: plant.category,
                        width: 64,
                        height: 64,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plant.getNickname(s.isMr),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              s.t(plant.plantNameMr, plant.plantNameEn),
                              style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: plant.needsWaterToday ? AppColors.warningBg : AppColors.successBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                plant.needsWaterToday
                                    ? (s.t("पाण्याची गरज आहे!", "Needs Water!"))
                                    : (s.t("तजेलदार", "Hydrated")),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: plant.needsWaterToday ? AppColors.warning : AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        tooltip: s.t("बागेतून काढा", "Remove"),
                        onPressed: () {
                          provider.removeFromGarden(plant.id);
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Care Schedule Card (Planta Style Screen 12)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAF9),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t("काळजी वेळापत्रक", "Care Schedule"),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            // Water schedule tile
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.waterBlue.withValues(alpha: 0.2)),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(Icons.water_drop_rounded, color: AppColors.waterBlue, size: 24),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.t("पाणी", "Water"),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      s.t("दर ${plant.wateringIntervalDays} दिवसांनी", "Every ${plant.wateringIntervalDays}d"),
                                      style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Fertilizer schedule tile
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(Icons.spa_rounded, color: AppColors.primary, size: 24),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.t("खत", "Fertilizer"),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      s.t("दर १५ दिवसांनी", "Every 15d"),
                                      style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Sun tile
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.sunAmber.withValues(alpha: 0.2)),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(Icons.wb_sunny_rounded, color: AppColors.sunAmber, size: 24),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.t("सूर्यप्रकाश", "Sun"),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      s.t(plant.getLocationType(true), plant.getLocationType(false)),
                                      style: const TextStyle(fontSize: 10, color: AppColors.textLight),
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
                  const SizedBox(height: 16),

                  // Actions: Water now & Fertilize now
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            provider.waterGardenPlant(plant.id);
                            setSheetState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  s.t("पाणी दिले! 💧 रोप ताजेतवाने झाले.", "Watered! 💧 Plant hydrated."),
                                ),
                                backgroundColor: AppColors.waterBlue,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(Icons.water_drop, size: 18),
                          label: Text(s.t("पाणी दिले", "Water Now")),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.waterBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            provider.fertilizeGardenPlant(plant.id);
                            setSheetState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  s.t("खत घातले! 🌱", "Fertilizer applied! 🌱"),
                                ),
                                backgroundColor: AppColors.primary,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(Icons.eco, size: 18),
                          label: Text(s.t("खत घातले", "Fertilize")),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Notes section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t("वाढ व नोंदी", "Growth Notes & Diary"),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showAddNoteDialog(context, plant, provider);
                        },
                        icon: const Icon(Icons.add, size: 16),
                        label: Text(s.t("नोंद करा", "Add Note")),
                        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                      ),
                    ],
                  ),
                  if (plant.notes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        s.t("अजून कोणतीही नोंद नाही. रोपाचा फोटो व माहिती जोडा.", "No notes yet. Add your plant's progress photo & note."),
                        style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                      ),
                    )
                  else
                    ...plant.notes.take(3).map((n) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("• ", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                _translateGardenNote(n, s),
                                style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _translateGardenNote(String note, S s) {
    if (s.isMr) return note;
    final enMap = {
      "नवीन हिरवे पान आले आहे 🌱": "New green leaf sprouted 🌱",
      "खिडकीजवळ ठेवले.": "Placed near window.",
      "३ सुंदर कळ्या आल्या आहेत 🌹": "3 beautiful buds arrived 🌹",
      "नवीन फुटवे येत आहेत 🌿": "New fresh shoots emerging 🌿",
    };
    return s.t(note, enMap[note] ?? note);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final garden = provider.myGarden;

    final filteredPlants = garden.where((p) {
      if (_selectedFilter == "Indoor") return p.locationType == "Indoor";
      if (_selectedFilter == "Outdoor") return p.locationType != "Indoor";
      return true;
    }).toList();

    final thirstyCount = provider.gardenWaterNeedsCount;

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
              child: const Icon(Icons.yard_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.myPlantsTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  "${garden.length} ${s.t('रोपे बागेत आहेत', 'plants in garden')}",
                  style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                ),
              ],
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
            // Filter Pills Row (Planta Style Screen 4: Indoor, Outdoor, Both)
            Row(
              children: [
                _buildFilterChip("All", s.t("सर्व रोपे", "All Plants")),
                const SizedBox(width: 8),
                _buildFilterChip("Indoor", s.t("घरात", "Indoor")),
                const SizedBox(width: 8),
                _buildFilterChip("Outdoor", s.t("बाहेर", "Outdoor")),
              ],
            ),
            const SizedBox(height: 16),

            // Planta Care Reminder Banner (Screen 4 & 12)
            if (thirstyCount > 0)
              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2D6A4F), Color(0xFF1E5631)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.t("$thirstyCount रोपांना पाण्याची गरज आहे!", "$thirstyCount plants need water today!"),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.t("वेळेवर पाणी दिल्यास रोपे निरोगी राहतात.", "Keep your garden thriving with regular care."),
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
                        provider.waterAllGardenPlants();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              s.t("सर्व रोपांना पाणी दिले! 💧", "All plants watered! 💧"),
                            ),
                            backgroundColor: AppColors.waterBlue,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        s.t("पाणी द्या", "Water All"),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.t("माझा प्लँट संग्रह", "My Plant Collection"),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  "${filteredPlants.length} ${s.t('रोपे', 'items')}",
                  style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Plant Cards Grid
            if (filteredPlants.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.filter_vintage_outlined, size: 50, color: AppColors.textLight),
                    const SizedBox(height: 12),
                    Text(
                      s.t("या विभागात अजून रोपे नाहीत", "No plants in this section"),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.t("नर्सरीतून रोपे शोधा व माहिती पहा.", "Explore plants from nurseries."),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredPlants.length,
                itemBuilder: (ctx, idx) {
                  final plant = filteredPlants[idx];
                  return _buildGardenPlantCard(context, plant, provider);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = key;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textMedium,
          ),
        ),
      ),
    );
  }

  Widget _buildGardenPlantCard(
    BuildContext context,
    UserGardenPlant plant,
    TreeBazzarProvider provider,
  ) {
    final s = provider.s;
    final hydration = plant.hydrationPercent;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFEFF2F5)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showPlantCareSheet(context, plant, provider),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Cutout style Plant Thumbnail with rounded background
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      plant.imageUrl.isNotEmpty
                          ? plant.imageUrl
                          : Plant.getFallbackImageFor(name: plant.plantNameEn, category: plant.category),
                      fit: BoxFit.cover,
                      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                      errorBuilder: (_, _, _) => Image.network(
                        Plant.getFallbackImageFor(name: plant.plantNameEn, category: plant.category),
                        fit: BoxFit.cover,
                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.eco_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Plant Information & Badges
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              plant.getNickname(s.isMr),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: plant.needsWaterToday ? AppColors.warningBg : AppColors.botanicalLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.water_drop_rounded,
                                  size: 12,
                                  color: plant.needsWaterToday ? AppColors.warning : AppColors.primary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  "$hydration%",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: plant.needsWaterToday ? AppColors.warning : AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.t(plant.plantNameMr, plant.plantNameEn),
                        style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                      ),
                      const SizedBox(height: 8),

                      // Metric Badges (Sun, Location, Water Interval)
                      Row(
                        children: [
                          _buildBadge(
                            icon: Icons.wb_sunny_rounded,
                            color: AppColors.sunAmber,
                            bgColor: AppColors.sunAmberSoft,
                            label: s.t(plant.getLocationType(true), plant.getLocationType(false)),
                          ),
                          const SizedBox(width: 6),
                          _buildBadge(
                            icon: Icons.repeat_rounded,
                            color: AppColors.waterBlue,
                            bgColor: AppColors.waterBlueSoft,
                            label: "${plant.wateringIntervalDays} ${s.t('दिवस', 'd')}",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Quick Water Action Button
                IconButton(
                  onPressed: () {
                    provider.waterGardenPlant(plant.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          s.t("पाणी दिले! 💧", "Watered! 💧"),
                        ),
                        backgroundColor: AppColors.waterBlue,
                        duration: const Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: plant.needsWaterToday ? AppColors.waterBlue : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.water_drop_rounded,
                      size: 20,
                      color: plant.needsWaterToday ? Colors.white : AppColors.textLight,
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

  Widget _buildBadge({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
