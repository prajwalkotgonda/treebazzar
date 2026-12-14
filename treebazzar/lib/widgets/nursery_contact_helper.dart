import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/nursery_model.dart';
import '../providers/tree_bazzar_provider.dart';
import '../services/url_helper.dart';
import '../theme/app_colors.dart';

/// Shared helper to launch Call or WhatsApp for a [Nursery], showing a clean
/// number picker bottom sheet when the nursery has multiple phone numbers.
class NurseryContactHelper {
  static Future<void> callNursery(
    BuildContext context,
    Nursery nursery,
  ) async {
    final numbers = nursery.allCallNumbers;
    if (numbers.isEmpty) {
      await UrlHelper.makePhoneCall(nursery.phone);
      return;
    }
    if (numbers.length == 1) {
      await UrlHelper.makePhoneCall(numbers.first);
      return;
    }
    if (!context.mounted) return;
    await _showNumberPicker(
      context: context,
      nursery: nursery,
      numbers: numbers,
      isWhatsApp: false,
      onSelect: (selected) => UrlHelper.makePhoneCall(selected),
    );
  }

  static Future<void> whatsAppNursery(
    BuildContext context,
    Nursery nursery, {
    required String message,
  }) async {
    final numbers = nursery.allWhatsAppNumbers;
    if (numbers.isEmpty) {
      await UrlHelper.openWhatsApp(phoneNumber: nursery.whatsapp, message: message);
      return;
    }
    if (numbers.length == 1) {
      await UrlHelper.openWhatsApp(phoneNumber: numbers.first, message: message);
      return;
    }
    if (!context.mounted) return;
    await _showNumberPicker(
      context: context,
      nursery: nursery,
      numbers: numbers,
      isWhatsApp: true,
      onSelect: (selected) => UrlHelper.openWhatsApp(
        phoneNumber: selected,
        message: message,
      ),
    );
  }

  static Future<void> _showNumberPicker({
    required BuildContext context,
    required Nursery nursery,
    required List<String> numbers,
    required bool isWhatsApp,
    required Future<bool> Function(String phone) onSelect,
  }) async {
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final s = provider.s;
    final accentColor = isWhatsApp ? const Color(0xFF25D366) : AppColors.primary;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  isWhatsApp
                      ? s.t("WhatsApp साठी नंबर निवडा", "Select Number for WhatsApp")
                      : s.t("कॉल करण्यासाठी नंबर निवडा", "Select Number to Call"),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  nursery.getName(s.lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 14),
                for (int i = 0; i < numbers.length; i++) ...[
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    tileColor: const Color(0xFFF9FBF9),
                    leading: CircleAvatar(
                      backgroundColor: accentColor.withValues(alpha: 0.12),
                      child: Icon(
                        isWhatsApp ? Icons.chat_rounded : Icons.call_rounded,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      numbers[i],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    subtitle: Text(
                      i == 0
                          ? s.t("मुख्य नंबर", "Primary Number")
                          : s.t("नंबर ${i + 1}", "Number ${i + 1}"),
                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: accentColor),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onSelect(numbers[i]);
                    },
                  ),
                  if (i < numbers.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
