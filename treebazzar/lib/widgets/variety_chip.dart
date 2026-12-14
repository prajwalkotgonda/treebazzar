import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/plant_model.dart';
import '../providers/tree_bazzar_provider.dart';
import '../theme/app_colors.dart';

class VarietyChip extends StatelessWidget {
  final PlantVariety variety;
  final bool isSelected;
  final VoidCallback? onTap;

  const VarietyChip({
    super.key,
    required this.variety,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final lang = provider.s.lang;

    return GestureDetector(
      onTap: variety.inStock ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : (variety.inStock ? Colors.white : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (variety.inStock ? AppColors.border : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status dot
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: variety.inStock ? AppColors.success : Colors.grey,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              variety.getName(lang),
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (variety.inStock ? AppColors.textDark : AppColors.textLight),
                decoration: variety.inStock ? null : TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              "₹${variety.price.toInt()}",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? AppColors.accent
                    : (variety.inStock ? AppColors.primary : AppColors.textLight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
