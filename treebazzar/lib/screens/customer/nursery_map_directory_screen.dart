import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/nursery_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/distance_badge.dart';
import 'nursery_detail_screen.dart';

class NurseryMapDirectoryScreen extends StatefulWidget {
  const NurseryMapDirectoryScreen({super.key});

  @override
  State<NurseryMapDirectoryScreen> createState() => _NurseryMapDirectoryScreenState();
}

class _NurseryMapDirectoryScreenState extends State<NurseryMapDirectoryScreen> {
  Nursery? _selectedNursery;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final nurseries = provider.getNearbyNurseries();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          s.t("नर्सरी नकाशा व अंतर (Nursery Map)", "Nursery Availability Map"),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          // Visual Map Grid Canvas (Free of third-party paid API keys, resilient fallback)
          Container(
            color: const Color(0xFFE8F0E6),
            child: CustomPaint(
              size: Size.infinite,
              painter: _BotanicalGridPainter(),
            ),
          ),

          // Compass & GPS center indicator
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.my_location_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    provider.currentLocation.getCityName(s.lang),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),

          // Map Markers for each nursery in the area
          Positioned.fill(
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final centerX = constraints.maxWidth / 2;
                final centerY = (constraints.maxHeight - 200) / 2;

                return Stack(
                  children: [
                    // Center pin: Customer current location
                    Positioned(
                      left: centerX - 16,
                      top: centerY - 16,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF1E88E5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_pin_circle, color: Colors.white, size: 18),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              s.t("माझे स्थान", "You"),
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Nursery Markers distributed based on offsets
                    ...nurseries.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final n = entry.value;
                      final dist = provider.getDistanceToNursery(n);

                      // Calculate visual offset for display
                      final radius = 50.0 + (dist * 12.0).clamp(30.0, 130.0);
                      final posX = (centerX + radius * (idx % 2 == 0 ? 1 : -1) * (0.6 + (idx * 0.15))).clamp(20.0, constraints.maxWidth - 60.0);
                      final posY = (centerY + radius * (idx % 3 == 0 ? 1 : -0.7) * (0.6 + (idx * 0.12))).clamp(60.0, constraints.maxHeight - 240.0);

                      final isSelected = _selectedNursery?.id == n.id;

                      return Positioned(
                        left: posX,
                        top: posY,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedNursery = n;
                            });
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.accent : AppColors.primary,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: isSelected ? 10 : 4,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.storefront_rounded,
                                  color: isSelected ? AppColors.primaryDark : Colors.white,
                                  size: isSelected ? 24 : 18,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                constraints: const BoxConstraints(maxWidth: 85),
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  n.getName(s.lang),
                                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),

          // Bottom Preview Card when a nursery is tapped or nearby list
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: _selectedNursery != null
                ? Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.storefront, color: AppColors.primary, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          _selectedNursery!.getName(s.lang),
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (_selectedNursery!.isVerified) ...[
                                        const SizedBox(width: 4),
                                        const Icon(Icons.verified, size: 14, color: AppColors.primary),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    "${_selectedNursery!.getAddress(s.lang)}, ${_selectedNursery!.getCity(s.lang)}",
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
                                    maxLines: 1,
                                  ),
                                ],
                              ),
                            ),
                            DistanceBadge(
                              distanceKm: provider.getDistanceToNursery(_selectedNursery!),
                              isCompact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => NurseryDetailScreen(nursery: _selectedNursery!),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.info_outline, size: 14),
                                label: Text(provider.s.nurseryProfileBtn, style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  UrlHelper.openMapNavigation(
                                    latitude: _selectedNursery!.latitude,
                                    longitude: _selectedNursery!.longitude,
                                    destinationName: _selectedNursery!.getName(s.lang),
                                  );
                                },
                                icon: const Icon(Icons.navigation, size: 14),
                                label: Text(provider.s.viewDirections, style: const TextStyle(fontSize: 11)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.touch_app_rounded, color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.t("नकाशावरील कोणत्याही रोपवाटिका आयकॉनवर टॅप करा", "Tap any nursery pin on the map to view details & directions"),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BotanicalGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFD4E2D0)
      ..strokeWidth = 0.8;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Concentric range circles centered
    final center = Offset(size.width / 2, (size.height - 200) / 2);
    final circlePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(center, 60, circlePaint);
    canvas.drawCircle(center, 120, circlePaint);
    canvas.drawCircle(center, 180, circlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
