import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tree_bazzar_provider.dart';
import '../theme/app_colors.dart';

class DistanceBadge extends StatelessWidget {
  final double distanceKm;
  final bool isCompact;

  const DistanceBadge({
    super.key,
    required this.distanceKm,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (distanceKm <= 0) {
      return const SizedBox.shrink();
    }
    final provider = Provider.of<TreeBazzarProvider>(context);
    final distanceText = provider.s.formatDistance(distanceKm);
    final isVeryClose = distanceKm <= 3.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 6 : 10,
        vertical: isCompact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: isVeryClose ? const Color(0xFFE8F5E9) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isVeryClose ? const Color(0xFFA5D6A7) : const Color(0xFFCBD5E1),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.near_me_rounded,
            size: isCompact ? 12 : 14,
            color: isVeryClose ? AppColors.primary : AppColors.textMedium,
          ),
          const SizedBox(width: 4),
          Text(
            distanceText,
            style: TextStyle(
              fontSize: isCompact ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: isVeryClose ? AppColors.primary : AppColors.textMedium,
            ),
          ),
        ],
      ),
    );
  }
}
