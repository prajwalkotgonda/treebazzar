import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tree_bazzar_provider.dart';
import '../theme/app_colors.dart';
import 'language_selection_dialog.dart';

class LanguageSwitchButton extends StatelessWidget {
  final bool isLight;
  final bool isCompact;
  final bool isSegmented;

  const LanguageSwitchButton({
    super.key,
    this.isLight = false,
    this.isCompact = false,
    this.isSegmented = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final langName = provider.s.currentLangName;

    if (isSegmented) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => LanguageSelectionDialog.show(context),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.botanicalLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.language_rounded,
                    size: 16,
                    color: Color(0xFF1E5631),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  langName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E5631),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  size: 20,
                  color: Color(0xFF1E5631),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: () => LanguageSelectionDialog.show(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 10 : 14,
          vertical: isCompact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: isLight
              ? Colors.white.withValues(alpha: 0.22)
              : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isLight
                ? Colors.white.withValues(alpha: 0.4)
                : AppColors.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.translate_rounded,
              size: isCompact ? 14 : 16,
              color: isLight ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              langName,
              style: TextStyle(
                fontSize: isCompact ? 11 : 12,
                fontWeight: FontWeight.bold,
                color: isLight ? Colors.white : AppColors.primary,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: isCompact ? 16 : 18,
              color: isLight ? Colors.white : AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
