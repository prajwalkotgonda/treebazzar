import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/advertisement_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';

class AdminAdsView extends StatelessWidget {
  const AdminAdsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final allAds = provider.advertisements;
    final activeCount = allAds.where((a) => a.isCurrentlyActive).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_photo_alternate_rounded, color: Colors.white),
        label: Text(
          s.t("+ नवीन जाहिरात जोडा", "+ Add New Ad"),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () => _showAddEditAdDialog(context, provider),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        children: [
          // Summary Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E5631), Color(0xFF143E23)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.campaign_rounded, color: Color(0xFFFDE047), size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t("जाहिरात व बॅनर व्यवस्थापन", "Ad & Banner Management"),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.t(
                          "सक्रिय जाहिराती: $activeCount / एकूण: ${allAds.length}\nFirebase रिअल-टाइम सिंक",
                          "Active Ads: $activeCount / Total: ${allAds.length}\nFirebase Realtime Synced",
                        ),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (allAds.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.photo_library_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    s.t("अद्याप कोणतीही प्रायोजित जाहिरात नाही", "No sponsored ads found"),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.t(
                      "नवीन जाहिरात जोडण्यासाठी खालील बटणावर टॅप करा. जाहिरात जोडताच मोबाईल ॲपमध्ये लगेच दिसेल.",
                      "Tap below to add a new advertisement banner. It will instantly appear in the app.",
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(s.t("पहिली जाहिरात जोडा", "Add First Ad")),
                    onPressed: () => _showAddEditAdDialog(context, provider),
                  ),
                ],
              ),
            )
          else
            ...allAds.map((ad) => _buildAdCard(context, provider, ad)),
        ],
      ),
    );
  }

  Widget _buildAdCard(BuildContext context, TreeBazzarProvider provider, Advertisement ad) {
    final s = provider.s;
    final isLive = ad.isCurrentlyActive;
    final daysLeft = ad.daysRemaining;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLive ? AppColors.primary.withValues(alpha: 0.3) : Colors.grey.shade300,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image Preview
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 7,
                  child: Image.network(
                    ad.imageUrl,
                    fit: BoxFit.cover,
                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(Icons.broken_image_rounded, size: 40, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      ad.badge,
                      style: const TextStyle(
                        color: Color(0xFFFDE047),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isLive ? const Color(0xFF16A34A) : Colors.red.shade700,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isLive
                          ? s.t("सुरू (Active)", "Live")
                          : s.t("बंद / मुदत संपली", "Inactive"),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ad Title & Nursery Name
                Text(
                  ad.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  ad.description,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textMedium),
                ),
                const SizedBox(height: 8),

                // Details Badges
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (ad.nurseryName != null && ad.nurseryName!.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.storefront, size: 14, color: AppColors.primary),
                        label: Text(ad.nurseryName!, style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    Chip(
                      avatar: const Icon(Icons.calendar_today, size: 13, color: Colors.blueGrey),
                      label: Text(
                        daysLeft != null
                            ? s.t("$daysLeft दिवस शिल्लक", "$daysLeft days left")
                            : s.t("अमर्यादित", "Unlimited"),
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: Colors.grey.shade100,
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    Chip(
                      avatar: const Icon(Icons.touch_app, size: 14, color: Colors.deepOrange),
                      label: Text(
                        "${ad.actionType.toUpperCase()}: ${ad.ctaText}",
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: Colors.deepOrange.shade50,
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                const Divider(height: 20),

                // Controls Row: Switch + Edit + Delete
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          s.t("जाहिरात दाखवा:", "Show in App:"),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 8),
                        Switch.adaptive(
                          value: ad.isActive,
                          activeTrackColor: AppColors.primary,
                          onChanged: (val) {
                            provider.toggleAdvertisement(ad.id, val);
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: Colors.blueGrey, size: 20),
                          tooltip: s.t("बदल करा", "Edit"),
                          onPressed: () => _showAddEditAdDialog(context, provider, existingAd: ad),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                          tooltip: s.t("हटवा", "Delete"),
                          onPressed: () => _confirmDeleteAd(context, provider, ad),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddEditAdDialog(BuildContext context, TreeBazzarProvider provider, {Advertisement? existingAd}) {
    final s = provider.s;
    final isEditing = existingAd != null;

    final titleCtrl = TextEditingController(text: existingAd?.title ?? "");
    final badgeCtrl = TextEditingController(text: existingAd?.badge ?? "📢 विशेष ऑफर • प्रायोजित");
    final descCtrl = TextEditingController(text: existingAd?.description ?? "");
    final imgCtrl = TextEditingController(
      text: existingAd?.imageUrl ?? "https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=800&q=80",
    );
    final ctaCtrl = TextEditingController(text: existingAd?.ctaText ?? "माहिती घ्या ➔");
    final phoneCtrl = TextEditingController(text: existingAd?.phone ?? "");

    String? selectedNurseryId = existingAd?.nurseryId;
    String selectedActionType = existingAd?.actionType ?? "nursery";
    int validityDays = existingAd?.daysRemaining ?? 15;

    final nurseries = provider.nurseries;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 18,
                right: 18,
                bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing
                              ? s.t("जाहिरात बदला (Edit Ad)", "Edit Advertisement")
                              : s.t("नवीन प्रायोजित जाहिरात जोडा", "Add Sponsored Advertisement"),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),

                    // Nursery Selector
                    Text(s.t("नर्सरी निवडा (Nursery)", "Select Nursery"),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedNurseryId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        hintText: s.t("सामान्य / सर्व नर्सरींसाठी", "General / All Nurseries"),
                      ),
                      items: [
                        DropdownMenuItem<String>(
                          value: null,
                          child: Text(s.t("सामान्य प्रायोजित ऑफर (ट्री बाजार)", "General Tree Bazaar Sponsored")),
                        ),
                        ...nurseries.map((n) {
                          return DropdownMenuItem<String>(
                            value: n.id,
                            child: Text(n.getName(s), overflow: TextOverflow.ellipsis),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setDialogState(() {
                          selectedNurseryId = val;
                          if (val != null) {
                            final match = nurseries.firstWhere((n) => n.id == val);
                            if (phoneCtrl.text.isEmpty) {
                              phoneCtrl.text = match.phone;
                            }
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // Title
                    Text(s.t("जाहिरातीचा मथळा / शीर्षक", "Ad Title"),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        hintText: s.t("उदा. ५०% सवलत - सर्व फळझाडे कलमे उपलब्ध!", "e.g. 50% Off Fruit Grafts!"),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Description
                    Text(s.t("ऑफरची माहिती (Description)", "Offer Description"),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        hintText: s.t(
                          "उदा. ओरिजिनल केशर आंबा व पेरू कलमे थेट शेतावर डिलिव्हरीसह",
                          "e.g. Certified grafted plants with doorstep delivery",
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Badge Text
                    Text(s.t("बॅज टॅग (Badge)", "Badge Tag"),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: badgeCtrl,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        hintText: "📢 विशेष ऑफर • प्रायोजित",
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Image URL
                    Text(s.t("बॅनर फोटो URL", "Banner Image URL"),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: imgCtrl,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        hintText: "https://images.unsplash.com/...",
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Action Type & Phone
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.t("क्लिक ॲक्शन", "Click Action"),
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: selectedActionType,
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                items: const [
                                  DropdownMenuItem(value: "nursery", child: Text("नर्सरी प्रोफाईल")),
                                  DropdownMenuItem(value: "whatsapp", child: Text("व्हॉट्सॲप चॅट")),
                                  DropdownMenuItem(value: "call", child: Text("फोन कॉल")),
                                  DropdownMenuItem(value: "search", child: Text("शोध (Search)")),
                                ],
                                onChanged: (val) {
                                  if (val != null) setDialogState(() => selectedActionType = val);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.t("बटण नाव (CTA)", "CTA Button"),
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: ctaCtrl,
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  hintText: "माहिती घ्या ➔",
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Phone Number (Optional)
                    Text(s.t("संपर्क फोन / व्हॉट्सॲप नंबर (Phone)", "Contact Phone / WhatsApp"),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        hintText: "उदा. 9890141195",
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Validity Days
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(s.t("कालावधी: $validityDays दिवस", "Validity: $validityDays Days"),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Wrap(
                          spacing: 6,
                          children: [7, 15, 30, 60].map((d) {
                            final isSel = validityDays == d;
                            return ChoiceChip(
                              label: Text("$d दिवस"),
                              selected: isSel,
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: isSel ? Colors.white : AppColors.textDark,
                                fontSize: 11,
                              ),
                              onSelected: (_) => setDialogState(() => validityDays = d),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (titleCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(s.t("कृपया जाहिरातीचे शीर्षक लिहा", "Please enter ad title"))),
                            );
                            return;
                          }

                          String? nurseryName;
                          if (selectedNurseryId != null) {
                            final match = nurseries.where((n) => n.id == selectedNurseryId).firstOrNull;
                            nurseryName = match?.getName(s);
                          }

                          final now = DateTime.now();
                          final expiry = now.add(Duration(days: validityDays));

                          final ad = Advertisement(
                            id: existingAd?.id ?? "",
                            title: titleCtrl.text.trim(),
                            badge: badgeCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            imageUrl: imgCtrl.text.trim(),
                            nurseryId: selectedNurseryId,
                            nurseryName: nurseryName,
                            phone: phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : null,
                            ctaText: ctaCtrl.text.trim(),
                            actionType: selectedActionType,
                            actionValue: selectedNurseryId ?? phoneCtrl.text.trim(),
                            isActive: true,
                            startDate: now,
                            expiryDate: expiry,
                            placement: "all",
                            priority: 1,
                            createdAt: existingAd?.createdAt ?? now,
                          );

                          Navigator.pop(ctx);
                          final ok = await provider.saveAdvertisement(ad);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? s.t("जाहिरात यशस्वीरित्या सेव्ह झाली! ॲपमध्ये लगेच दिसेल.", "Ad saved successfully! App updated.")
                                      : s.t("जाहिरात सेव्ह करताना त्रुटी आली", "Error saving ad"),
                                ),
                                backgroundColor: ok ? AppColors.primary : Colors.red,
                              ),
                            );
                          }
                        },
                        child: Text(
                          isEditing
                              ? s.t("बदल सेव्ह करा", "Save Changes")
                              : s.t("जाहिरात प्रकाशित करा ➔", "Publish Ad ➔"),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteAd(BuildContext context, TreeBazzarProvider provider, Advertisement ad) {
    final s = provider.s;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t("जाहिरात हटवायची आहे का?", "Delete Advertisement?")),
        content: Text(
          s.t(
            "\"${ad.title}\" ही जाहिरात कायमस्वरूपी हटवली जाईल आणि मोबाईल ॲपमधून लगेच निघून जाईल.",
            "This advertisement will be permanently deleted and removed from the mobile app.",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t("रद्द करा", "Cancel")),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.deleteAdvertisement(ad.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(s.t("जाहिरात हटवण्यात आली", "Advertisement deleted")),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(s.t("हटवा", "Delete")),
          ),
        ],
      ),
    );
  }
}
