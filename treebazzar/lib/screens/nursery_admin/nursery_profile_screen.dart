import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/nursery_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/storage_service.dart';
import '../../theme/app_colors.dart';
import '../auth/seller_category_selection_screen.dart';

class NurseryProfileScreen extends StatefulWidget {
  const NurseryProfileScreen({super.key});

  @override
  State<NurseryProfileScreen> createState() => _NurseryProfileScreenState();
}

class _NurseryProfileScreenState extends State<NurseryProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nurseryNameController;
  late TextEditingController _ownerNameController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  final List<TextEditingController> _additionalPhoneControllers = [];
  late TextEditingController _addressController;
  late TextEditingController _countryController;
  late TextEditingController _stateController;
  late TextEditingController _cityController;
  late TextEditingController _districtController;
  late TextEditingController _bioController;
  late TextEditingController _estYearController;
  late TextEditingController _hoursController;

  bool _isEditing = false;
  bool _isUploadingPhoto = false;
  Nursery? _nursery;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    _nursery = provider.loggedInOwnerNursery;

    _nurseryNameController = TextEditingController(text: _nursery?.nurseryName ?? "");
    _ownerNameController = TextEditingController(text: _nursery?.ownerName ?? "");
    _phoneController = TextEditingController(text: _nursery?.phone ?? "");
    _whatsappController = TextEditingController(text: _nursery?.whatsapp ?? "");
    if (_nursery != null) {
      for (final extra in _nursery!.additionalPhones) {
        _additionalPhoneControllers.add(TextEditingController(text: extra));
      }
    }
    _addressController = TextEditingController(text: _nursery?.address ?? "");
    _countryController = TextEditingController(text: _nursery?.country ?? "");
    _stateController = TextEditingController(text: _nursery?.state ?? "");
    _cityController = TextEditingController(text: _nursery?.city ?? "");
    _districtController = TextEditingController(text: _nursery?.district ?? "");
    _bioController = TextEditingController(text: _nursery?.bio ?? "");
    _estYearController = TextEditingController(text: _nursery?.establishedYear ?? "");
    _hoursController = TextEditingController(text: _nursery?.openingHours ?? "");
  }

  @override
  void dispose() {
    _nurseryNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    for (final ctrl in _additionalPhoneControllers) {
      ctrl.dispose();
    }
    _addressController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _bioController.dispose();
    _estYearController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate() || _nursery == null) return;
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final s = provider.s;

    final phoneClean = _phoneController.text.trim().replaceAll(RegExp(r'\D'), '');
    if (phoneClean.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.t("मोबाईल नंबर बरोबर १० अंकी असावा", "Mobile number must be exactly 10 digits")),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final whatsappText = _whatsappController.text.trim();
    final waClean = whatsappText.replaceAll(RegExp(r'\D'), '');
    if (waClean.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.t("कृपया १० अंकी WhatsApp नंबर टाका", "Please enter 10-digit WhatsApp number")),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    if (waClean.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.t("WhatsApp नंबर बरोबर १० अंकी असावा", "WhatsApp number must be exactly 10 digits")),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final additionalPhones = <String>[];
    for (final ctrl in _additionalPhoneControllers) {
      final clean = ctrl.text.trim().replaceAll(RegExp(r'\D'), '');
      if (clean.isEmpty) continue;
      if (clean.length != 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.t("सर्व अतिरिक्त नंबर बरोबर १० अंकी असावेत", "All additional numbers must be 10 digits")),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
      if (!additionalPhones.contains(clean)) {
        additionalPhones.add(clean);
      }
    }

    provider.updateNurseryBiodata(
      nurseryId: _nursery!.id,
      nurseryName: _nurseryNameController.text.trim(),
      ownerName: _ownerNameController.text.trim(),
      phone: _phoneController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      additionalPhones: additionalPhones,
      address: _addressController.text.trim(),
      country: _countryController.text.trim(),
      state: _stateController.text.trim(),
      city: _cityController.text.trim(),
      district: _districtController.text.trim(),
      bio: _bioController.text.trim(),
      openingHours: _hoursController.text.trim(),
      establishedYear: _estYearController.text.trim(),
    );

    setState(() {
      _isEditing = false;
      _nursery = provider.loggedInOwnerNursery;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.t("रोपवाटिकेचा तपशील यशस्वीरीत्या सेव्ह झाला!", "Nursery profile saved successfully!"),
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _pickAndUploadNurseryPhoto(ImageSource source) async {
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final s = provider.s;
    final currentNursery = provider.loggedInOwnerNursery ?? _nursery;
    if (currentNursery == null) return;

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null) return;

      setState(() {
        _isUploadingPhoto = true;
      });

      final downloadUrl = await StorageService.uploadNurseryImage(
        file: picked,
        nurseryId: currentNursery.id,
      );

      await provider.updateNurseryImages(
        nurseryId: currentNursery.id,
        images: [downloadUrl],
      );

      if (mounted) {
        setState(() {
          _nursery = provider.loggedInOwnerNursery;
          _isUploadingPhoto = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.t(
                      "रोपवाटिकेचा मुख्य फोटो यशस्वीरित्या सेव्ह झाला!",
                      "Nursery cover photo uploaded successfully!",
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF1E5E3A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error uploading nursery photo: $e");
      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              s.t(
                "फोटो अपलोड करताना त्रुटी आली, कृपया पुन्हा प्रयत्न करा",
                "Failed to upload photo, please try again",
              ),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showPhotoOptionsDialog(S s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.t("रोपवाटिकेचा फोटो निवडा", "Select Nursery Photo"),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFE8F2EA), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.camera_alt, color: AppColors.primary),
                ),
                title: Text(s.t("कॅमेऱ्याने फोटो काढा", "Take Photo with Camera"), style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadNurseryPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFE8F2EA), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.photo_library, color: AppColors.primary),
                ),
                title: Text(s.t("गॅलरीमधून फोटो निवडा", "Choose from Gallery"), style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadNurseryPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final currentNursery = provider.loggedInOwnerNursery;

    if (currentNursery == null) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(s.t("रोपवाटिका तपशील", "Nursery Profile")),
        ),
        body: Center(child: Text(s.t("रोपवाटिका सापडली नाही.", "Nursery not found."))),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(s.t("रोपवाटिका तपशील", "Nursery Profile")),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: Icon(
              _isEditing ? Icons.close : Icons.edit_note_rounded,
              color: AppColors.earth,
              size: 26,
            ),
            tooltip: _isEditing ? (s.t("रद्द करा", "Cancel")) : (s.t("तपशील बदला", "Edit Profile")),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nursery Cover Image Card with Photo Upload
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 160,
                          width: double.infinity,
                          color: const Color(0xFFE8F2EA),
                          child: Image.network(
                            currentNursery.primaryBannerImage,
                            fit: BoxFit.cover,
                            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.primary,
                              child: const Center(
                                child: Icon(Icons.storefront_rounded, size: 50, color: Colors.white70),
                              ),
                            ),
                          ),
                        ),
                        // Loading overlay if uploading
                        if (_isUploadingPhoto)
                          Positioned.fill(
                            child: Container(
                              color: Colors.black.withValues(alpha: 0.65),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.2),
                                        blurRadius: 16,
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(
                                        width: 32,
                                        height: 32,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E5E3A)),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        s.t("फोटो ऑप्टिमाइझ व सेव्ह होत आहे...", "Optimizing & uploading..."),
                                        style: const TextStyle(
                                          color: Color(0xFF1E5E3A),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        // "फोटो बदला" Badge Button
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: InkWell(
                            onTap: _isUploadingPhoto ? null : () => _showPhotoOptionsDialog(s),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white38, width: 1),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    s.t("फोटो बदला", "Change Photo"),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Top badge
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B4332).withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.cloud_done_rounded, color: Color(0xFF80ED99), size: 14),
                                const SizedBox(width: 5),
                                Text(
                                  s.t("रोपवाटिकेचा मुख्य फोटो", "Main Nursery Cover Photo"),
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Text(
                        s.t(
                          "ग्राहकांना दिसणारा तुमच्या रोपवाटिकेचा/दुकानाचा मुख्य फोटो. कॅमेरा किंवा गॅलरीमधून आपला खरा फोटो जोडा.",
                          "Main photo shown to customers. Upload your real nursery/shop photo using camera or gallery.",
                        ),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),

              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B4226), Color(0xFF8B5A2B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.brown.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: AppColors.earth,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      currentNursery.getName(s.lang),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${s.ownerLabel}: ${currentNursery.getOwnerName(s.lang)}",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFF1E3D3),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified, size: 14, color: Color(0xFFFFD166)),
                          const SizedBox(width: 4),
                          Text(
                            "${s.t('स्थापना वर्ष', 'Est. Year')} ${currentNursery.establishedYear} • ${s.verified}",
                            style: const TextStyle(fontSize: 12, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Status banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _isEditing ? Colors.orange.shade50 : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isEditing ? Colors.orange : AppColors.primaryLight,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isEditing ? Icons.edit : Icons.info_outline,
                      size: 18,
                      color: _isEditing ? Colors.orange.shade800 : AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _isEditing
                            ? (s.t("तुम्ही रोपवाटिकेचा तपशील बदलत आहात. माहिती बदलून 'सेव्ह करा' दाबा.", "You are editing the profile. Update details and click 'Save'."))
                            : (s.t("हा तपशील सर्व ग्राहकांना तुमच्या नर्सरी पेजवर दिसतो.", "This profile is visible to all customers on your nursery page.")),
                        style: TextStyle(
                          fontSize: 12,
                          color: _isEditing ? Colors.orange.shade900 : AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Business Categories Section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.category_rounded, size: 18, color: Color(0xFF1E5631)),
                            const SizedBox(width: 8),
                            Text(
                              s.t("माझ्या व्यवसाय श्रेण्या", "Business Categories"),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final res = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SellerCategorySelectionScreen(
                                  isEditMode: true,
                                  nurseryId: currentNursery.id,
                                  initialSelectedCategories: currentNursery.specialties,
                                ),
                              ),
                            );
                            if (res == true) {
                              setState(() {
                                _nursery = provider.loggedInOwnerNursery;
                              });
                            }
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFE8F5E9),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: const BorderSide(color: Color(0xFFA5D6A7)),
                            ),
                          ),
                          icon: const Icon(Icons.edit, size: 13, color: Color(0xFF1E5631)),
                          label: Text(
                            s.t("बदला / जोडा", "Edit / Add"),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E5631),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.t(
                        "तुम्ही एकाच खात्यातून रोपे आणि साहित्य (कुंड्या, खते इ.) दोन्ही विकू शकता:",
                        "You can manage both Plants and Materials from this account:",
                      ),
                      style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: currentNursery.specialties.map((spec) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F6F0),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFCFDDC9)),
                          ),
                          child: Text(
                            spec,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1B432A),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Biodata fields
              _buildFieldCard(
                title: s.t("रोपवाटिकेचे नाव", "Nursery Name"),
                controller: _nurseryNameController,
                icon: Icons.storefront,
                isEditing: _isEditing,
              ),
              const SizedBox(height: 12),

              _buildFieldCard(
                title: s.t("मालकाचे पूर्ण नाव", "Owner's Full Name"),
                controller: _ownerNameController,
                icon: Icons.person,
                isEditing: _isEditing,
              ),
              const SizedBox(height: 12),

              _buildFieldCard(
                title: s.t("रोपवाटिकेचा परिचय व माहिती", "Nursery Description / Bio"),
                controller: _bioController,
                icon: Icons.article_outlined,
                maxLines: 3,
                isEditing: _isEditing,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("मोबाईल नंबर", "Mobile Number"),
                      controller: _phoneController,
                      icon: Icons.phone,
                      isEditing: _isEditing,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (val) {
                        final clean = (val ?? "").trim().replaceAll(RegExp(r'\D'), '');
                        if (clean.isEmpty) {
                          return s.t("१० अंकी नंबर टाका", "Enter 10-digit phone");
                        }
                        if (clean.length != 10) {
                          return s.t("बरोबर १० अंक हवेत", "Must be 10 digits");
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("WhatsApp नंबर *", "WhatsApp Number *"),
                      controller: _whatsappController,
                      icon: Icons.chat,
                      isEditing: _isEditing,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (val) {
                        final clean = (val ?? "").trim().replaceAll(RegExp(r'\D'), '');
                        if (clean.isEmpty) {
                          return s.t("१० अंकी WhatsApp नंबर टाका", "Enter 10-digit WhatsApp");
                        }
                        if (clean.length != 10) {
                          return s.t("बरोबर १० अंक हवेत", "Must be 10 digits");
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Additional Phone Numbers (Sales / Team)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isEditing ? AppColors.earth.withValues(alpha: 0.5) : AppColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.phone_forwarded_rounded, size: 16, color: AppColors.earth),
                        const SizedBox(width: 6),
                        Text(
                          s.t("अतिरिक्त संपर्क नंबर्स", "Additional Contact Numbers"),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (!_isEditing) ...[
                      if (_additionalPhoneControllers.isEmpty)
                        Text(
                          s.t("कोणताही अतिरिक्त नंबर जोडलेला नाही", "No additional numbers added"),
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _additionalPhoneControllers
                              .map((c) => c.text.trim())
                              .where((t) => t.isNotEmpty)
                              .map(
                                (numText) => Chip(
                                  avatar: const Icon(Icons.call, size: 14, color: AppColors.primary),
                                  label: Text(
                                    numText,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                  backgroundColor: const Color(0xFFF0F7F2),
                                  side: const BorderSide(color: Color(0xFFC8E6C9)),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                    ] else ...[
                      for (int i = 0; i < _additionalPhoneControllers.length; i++) ...[
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _additionalPhoneControllers[i],
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                                decoration: InputDecoration(
                                  counterText: "",
                                  isDense: true,
                                  hintText: s.t("अतिरिक्त नंबर ${i + 1}", "Additional Number ${i + 1}"),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                  border: const UnderlineInputBorder(
                                    borderSide: BorderSide(color: AppColors.earth),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: s.t("नंबर काढा", "Remove Number"),
                              onPressed: () {
                                setState(() {
                                  final removed = _additionalPhoneControllers.removeAt(i);
                                  removed.dispose();
                                });
                              },
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _additionalPhoneControllers.add(TextEditingController());
                          });
                        },
                        icon: const Icon(Icons.add_call, size: 16, color: AppColors.primary),
                        label: Text(
                          s.t("+ आणखी नंबर जोडा", "+ Add Number"),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary),
                          backgroundColor: const Color(0xFFF0F7F2),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("स्थापना वर्ष", "Established Year"),
                      controller: _estYearController,
                      icon: Icons.calendar_today,
                      isEditing: _isEditing,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("कामाची वेळ", "Working Hours"),
                      controller: _hoursController,
                      icon: Icons.access_time,
                      isEditing: _isEditing,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _buildFieldCard(
                title: s.t("संपूर्ण पत्ता", "Complete Address"),
                controller: _addressController,
                icon: Icons.location_on,
                maxLines: 2,
                isEditing: _isEditing,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("शहर / तालुका", "City / Taluka"),
                      controller: _cityController,
                      icon: Icons.location_city,
                      isEditing: _isEditing,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("जिल्हा", "District"),
                      controller: _districtController,
                      icon: Icons.map,
                      isEditing: _isEditing,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("राज्य *", "State *"),
                      controller: _stateController,
                      icon: Icons.travel_explore,
                      isEditing: _isEditing,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return s.t("राज्य टाका", "Enter state");
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFieldCard(
                      title: s.t("देश *", "Country *"),
                      controller: _countryController,
                      icon: Icons.public,
                      isEditing: _isEditing,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return s.t("देश टाका", "Enter country");
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Save Button (when editing)
              if (_isEditing)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: Text(
                      s.t("तपशील सेव्ह करा", "Save Changes"),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.earth,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldCard({
    required String title,
    required TextEditingController controller,
    required IconData icon,
    required bool isEditing,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isEditing ? AppColors.earth.withValues(alpha: 0.5) : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.earth),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (isEditing)
            TextFormField(
              controller: controller,
              maxLines: maxLines,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              maxLength: maxLength,
              validator: validator,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
              decoration: const InputDecoration(
                counterText: "",
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 6),
                border: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.earth)),
              ),
            )
          else
            Text(
              controller.text.isEmpty ? "-" : controller.text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
        ],
      ),
    );
  }
}
