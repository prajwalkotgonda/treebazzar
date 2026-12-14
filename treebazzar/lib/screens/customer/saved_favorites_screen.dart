import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/distance_badge.dart';
import '../../widgets/plant_card.dart';
import 'nursery_detail_screen.dart';
import 'plant_detail_screen.dart';

class SavedFavoritesScreen extends StatelessWidget {
  const SavedFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;

    final favoritePlants = provider.plants
        .where((p) => provider.isPlantFavorite(p.id))
        .toList();

    final favoriteNurseries = provider.nurseries
        .where((n) => provider.isNurseryFavorite(n.id))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            s.t("माझे आवडते (Favorites)", "My Saved Favorites"),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMedium,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            tabs: [
              Tab(
                text: "${s.t('आवडती रोपे', 'Favorite Plants')} (${favoritePlants.length})",
                icon: const Icon(Icons.eco_rounded, size: 18),
              ),
              Tab(
                text: "${s.t('रोपवाटिका', 'Nurseries')} (${favoriteNurseries.length})",
                icon: const Icon(Icons.storefront_rounded, size: 18),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Favorite Plants
            favoritePlants.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite_border_rounded, size: 60, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            s.t("अद्याप कोणतीही रोपे सेव्ह केलेली नाहीत", "No favorite plants saved yet"),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.t("रोपाच्या कार्डवरील ❤️ चिन्हावर क्लिक करून सेव्ह करा", "Tap the heart icon on any plant card to save it"),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favoritePlants.length,
                    itemBuilder: (ctx, idx) {
                      final plant = favoritePlants[idx];
                      final nursery = provider.getNurseryById(plant.nurseryId) ??
                          (provider.nurseries.isNotEmpty ? provider.nurseries.first : null);
                      if (nursery == null) return const SizedBox.shrink();
                      return PlantCard(
                        plant: plant,
                        nursery: nursery,
                        distanceKm: provider.getDistanceToNursery(nursery),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PlantDetailScreen(
                                plant: plant,
                                nursery: nursery,
                                distanceKm: provider.getDistanceToNursery(nursery),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),

            // Tab 2: Favorite Nurseries
            favoriteNurseries.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.storefront_outlined, size: 60, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            s.t("कोणतीही रोपवाटिका सेव्ह केलेली नाही", "No nurseries saved yet"),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.t("नर्सरी प्रोफाइल उघडून ❤️ वर टॅप करा", "Open nursery profile and tap heart to save"),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favoriteNurseries.length,
                    itemBuilder: (ctx, idx) {
                      final nursery = favoriteNurseries[idx];
                      final dist = provider.getDistanceToNursery(nursery);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 1,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              nursery.primaryBannerImage,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                              errorBuilder: (_, _, _) => Container(
                                width: 60,
                                height: 60,
                                color: AppColors.primarySoft,
                                child: const Icon(Icons.storefront, color: AppColors.primary),
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  nursery.getName(s.lang),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ),
                              if (nursery.isVerified)
                                const Icon(Icons.verified, size: 14, color: AppColors.primary),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text("${nursery.getAddress(s.lang)}, ${nursery.getCity(s.lang)}", style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 4),
                              DistanceBadge(distanceKm: dist, isCompact: true),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () {
                              provider.toggleNurseryFavorite(nursery.id);
                            },
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => NurseryDetailScreen(nursery: nursery),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
