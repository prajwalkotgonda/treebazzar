import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/seller_material_catalog.dart';
import '../../models/user_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../widgets/language_switch_button.dart';
import '../nursery_admin/nursery_dashboard_screen.dart';
import '../role_selection_screen.dart';
import 'nursery_auth_screen.dart';

/// 🌿 Seller Category Selection Screen (Direct Clickable & Clean UI)
/// 
/// Streamlined category picker:
/// - No crowded banners or redundant direct login buttons
/// - No bottom footer / "पुढे जा" button
/// - Every category card is 1-Tap directly clickable to proceed immediately!
class SellerCategorySelectionScreen extends StatefulWidget {
  final bool isEditMode;
  final String? nurseryId;
  final List<String>? initialSelectedCategories;

  const SellerCategorySelectionScreen({
    super.key,
    this.isEditMode = false,
    this.nurseryId,
    this.initialSelectedCategories,
  });

  @override
  State<SellerCategorySelectionScreen> createState() =>
      _SellerCategorySelectionScreenState();
}

class _SellerCategorySelectionScreenState
    extends State<SellerCategorySelectionScreen> {
  final Set<String> _selectedCategoryIds = {};
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initFromExistingCategories();
      });
    }
  }

  void _initFromExistingCategories() {
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final nursery = widget.nurseryId != null
        ? (provider.nurseries.firstWhere(
            (n) => n.id == widget.nurseryId,
            orElse: () => provider.loggedInOwnerNursery ?? provider.savedSellerNursery ?? provider.nurseries.first,
          ))
        : (provider.loggedInOwnerNursery ?? provider.savedSellerNursery);

    if (nursery != null && nursery.sellerCategoryIds.isNotEmpty) {
      setState(() {
        _selectedCategoryIds.clear();
        _selectedCategoryIds.addAll(nursery.sellerCategoryIds);
      });
      return;
    }

    final specs = widget.initialSelectedCategories ?? nursery?.specialties ?? [];
    if (specs.isEmpty) {
      setState(() {
        _selectedCategoryIds.add("nursery_plants");
      });
      return;
    }

    final matchedIds = <String>{};
    for (final cat in SellerMaterialCatalog.categories) {
      final match = specs.any((s) {
        final lower = s.toLowerCase().trim();
        return lower == cat.id.toLowerCase() ||
            lower == cat.nameMr.toLowerCase().trim() ||
            lower == cat.nameEn.toLowerCase().trim();
      });
      if (match) {
        matchedIds.add(cat.id);
      }
    }

    if (matchedIds.isEmpty) {
      matchedIds.add("nursery_plants");
    }

    setState(() {
      _selectedCategoryIds.addAll(matchedIds);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onCategoryTapped(SellerCategoryItem cat, bool isMr) async {
    // 🚀 Instant tactile feedback on tap anywhere on the card!
    HapticFeedback.lightImpact();

    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);

    // ── Edit Mode (From Dashboard) ─────────────────────────────────────────
    if (widget.isEditMode) {
      final effectiveNurseryId = widget.nurseryId ??
          provider.loggedInOwnerNursery?.id ??
          provider.savedSellerNursery?.id;

      final newSelection = Set<String>.from(_selectedCategoryIds);
      if (newSelection.contains(cat.id)) {
        if (newSelection.length > 1) {
          newSelection.remove(cat.id);
        }
      } else {
        newSelection.add(cat.id);
      }

      final List<String> newSpecialties = [];
      for (final c in SellerMaterialCatalog.categories) {
        if (newSelection.contains(c.id)) {
          newSpecialties.add(c.getName(provider.s));
        }
      }

      if (effectiveNurseryId != null) {
        provider.updateNurserySpecialties(
          nurseryId: effectiveNurseryId,
          specialties: newSpecialties,
          sellerCategoryIds: newSelection.toList(),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isMr
                  ? "${cat.getName(provider.s)} श्रेणी निवडली!"
                  : "${cat.getName(provider.s)} category updated!",
            ),
            backgroundColor: const Color(0xFF1E5631),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(true);
      }
      return;
    }

    // ── New Flow: Directly Click Category Anywhere to Proceed Instantly ───
    final catName = cat.getName(provider.s);
    final List<String> categoryNames = [catName];
    final List<String> subItemNames = cat.subItems.map((s) => s.getName(provider.s)).toList();

    // If owner is ALREADY registered or logged in, directly switch to dashboard!
    if (provider.isLoggedIn &&
        provider.currentUser?.role == UserRole.nurseryAdmin &&
        provider.loggedInOwnerNursery != null) {
      provider.setRole(UserRole.nurseryAdmin);

      if (mounted) {
        // Push dashboard so back button naturally returns to Seven Category Selection Screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => NurseryDashboardScreen(
              activeCategory: catName,
              activeCategoryId: cat.id,
            ),
          ),
        );
      }
      return;
    }

    // Direct 1-tap navigation to NurseryAuthScreen (Section 5 registration form)
    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => NurseryAuthScreen(
            initialIsRegister: true,
            selectedCategories: categoryNames,
            selectedSubcategories: subItemNames,
            selectedCategoryIds: [cat.id],
          ),
        ),
      );
    }
  }

  Future<void> _confirmLogout(TreeBazzarProvider provider) async {
    final s = provider.s;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: Colors.redAccent),
            const SizedBox(width: 8),
            Text(
              s.t("लॉगआउट करायचे आहे का?", "Confirm Logout?"),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          s.t("लॉगआउट केल्यावर आपण नवीन किंवा दुसऱ्या मोबाईल नंबरने नोंदणी/लॉगिन करू शकता.", "Logging out allows you to log in or register with a different mobile number."),
          style: const TextStyle(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.t("रद्द करा", "Cancel")),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.t("लॉगआउट करा", "Logout")),
          ),
        ],
      ),
    );

    if (confirm == true) {
      provider.logout();
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              "लॉगआउट झाले! आता नवीन नंबरने नोंदणी किंवा लॉगिन करा.",
              "Logged out! You can now register or login with a new number.",
            ),
          ),
          backgroundColor: const Color(0xFF1E5631),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final isMr = s.isMr;
    final allCategories = SellerMaterialCatalog.categories;

    // Filter categories based on search input
    final filteredCategories = allCategories.where((cat) {
      final q = _searchQuery.toLowerCase().trim();
      if (q.isEmpty) return true;
      return cat.nameMr.toLowerCase().contains(q) ||
          cat.nameEn.toLowerCase().contains(q) ||
          cat.descriptionMr.toLowerCase().contains(q) ||
          cat.descriptionEn.toLowerCase().contains(q) ||
          cat.subItems.any((s) =>
              s.nameMr.toLowerCase().contains(q) ||
              s.nameEn.toLowerCase().contains(q));
    }).toList();

    void handleBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
        );
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) handleBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9F6),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1B432A),
              size: 20,
            ),
            onPressed: handleBack,
          ),
          title: Text(
            widget.isEditMode ? s.t("व्यवसाय श्रेण्या बदला", "Change Categories") : s.t("व्यवसाय / विक्रेता श्रेणी निवडा", "Select Category"),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B432A),
            ),
          ),
          actions: [
            if (provider.isLoggedIn && provider.currentUser?.role == UserRole.nurseryAdmin)
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 21),
                tooltip: s.t("लॉगआउट / खाते बदला", "Logout / Switch Account"),
                onPressed: () => _confirmLogout(provider),
              ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: LanguageSwitchButton(isSegmented: false),
            ),
          ],
        ),
        body: Column(
        children: [
          // ── Clean & Spacious Header ─────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (provider.isLoggedIn && provider.currentUser?.role == UserRole.nurseryAdmin) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFC8E6C9)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_circle_rounded, color: Color(0xFF2E7D32), size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "${s.t('सक्रिय खाते', 'Active Account')}: ${provider.loggedInOwnerNursery?.nurseryName ?? provider.currentUser?.name ?? ''} (${provider.currentUser?.phone ?? ''})",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1B432A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: Colors.red.shade700,
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 14),
                          label: Text(
                            s.t("लॉगआउट", "Logout"),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _confirmLogout(provider),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F8F5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE0EFE5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.login_rounded, color: Color(0xFF2E7D32), size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            s.t("आधीच नोंदणीकृत खाते आहे का?", "Already registered?"),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const NurseryAuthScreen(initialIsRegister: false),
                              ),
                            );
                          },
                          child: Text(
                            s.t("येथे थेट लॉगिन करा ›", "Login here ›"),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E5631),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                Text(
                  isMr
                      ? "तुमचा व्यवसाय प्रकार निवडा (टॅप करा)"
                      : "Tap your business category to continue",
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B432A),
                  ),
                ),
                const SizedBox(height: 8),

                // Search Bar
                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9F6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E7DE)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: const TextStyle(fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText: isMr
                          ? "शोध घ्या: उदा. रोपवाटिका, कोकोपीट, बियाणे..."
                          : "Search e.g. nursery, cocopeat, seeds...",
                      hintStyle: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade500,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: Color(0xFF2E7D32),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = "";
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Direct 1-Tap Clickable Categories List ───────────────────────
          Expanded(
            child: filteredCategories.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 44,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.t("कोणतीही श्रेणी सापडली नाही", "No category found"),
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    itemCount: filteredCategories.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final cat = filteredCategories[index];
                      final isSelected = _selectedCategoryIds.contains(cat.id);
                      final originalIndex = allCategories.indexOf(cat) + 1;
                      final subPreview = cat.subItems
                          .take(3)
                          .map((s) => s.getName(provider.s))
                          .join(" • ");
                      final titleText = cat.getName(provider.s);

                      return Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFF1F8F2)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF1E5631)
                                : const Color(0xFFE2E7DE),
                            width: isSelected ? 1.6 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 5,
                              offset: const Offset(0, 1.5),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: () => _onCategoryTapped(cat, isMr),
                            borderRadius: BorderRadius.circular(14),
                            splashColor: const Color(0xFF1E5631).withValues(alpha: 0.12),
                            highlightColor: const Color(0xFF1E5631).withValues(alpha: 0.06),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  // Sequence Number + Emoji Badge
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: cat.accentColor.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          cat.emoji,
                                          style: const TextStyle(fontSize: 22),
                                        ),
                                        Positioned(
                                          top: 1,
                                          left: 2,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.55),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              "$originalIndex",
                                              style: const TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Title + Sub-items preview
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          titleText,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14.5,
                                            color: Color(0xFF1F2937),
                                            height: 1.25,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (subPreview.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            subPreview,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey.shade600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Direct Click Action Arrow
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF1E5631)
                                          : const Color(0xFFE8F5E9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 13,
                                      color: isSelected ? Colors.white : const Color(0xFF1E5631),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );
}
}
