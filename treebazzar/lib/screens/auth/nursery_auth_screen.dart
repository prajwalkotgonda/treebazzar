import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../models/seller_material_catalog.dart';
import '../../models/user_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/location_helper.dart';
import '../../services/storage_service.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import '../admin/super_admin_dashboard_screen.dart';
import '../nursery_admin/add_edit_plant_screen.dart';
import '../nursery_admin/nursery_dashboard_screen.dart';
import '../role_selection_screen.dart';
import 'seller_category_selection_screen.dart';

class NurseryAuthScreen extends StatefulWidget {
  final bool initialIsRegister;
  final List<String>? selectedCategories;
  final List<String>? selectedSubcategories;
  final List<String>? selectedCategoryIds;

  const NurseryAuthScreen({
    super.key,
    this.initialIsRegister = false,
    this.selectedCategories,
    this.selectedSubcategories,
    this.selectedCategoryIds,
  });

  @override
  State<NurseryAuthScreen> createState() => _NurseryAuthScreenState();
}

class _NurseryAuthScreenState extends State<NurseryAuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Login Form
  final _loginPhoneController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();

  // Register + Biodata Form
  final _regOwnerNameController = TextEditingController();
  final _regPhoneController = TextEditingController();
  final _regWhatsappController = TextEditingController();
  final List<TextEditingController> _regAdditionalPhoneControllers = [];
  final _regPasswordController = TextEditingController();

  final _regNurseryNameController = TextEditingController();
  final _regAddressController = TextEditingController();
  final _regCountryController = TextEditingController();
  final _regStateController = TextEditingController();
  final _regCityController = TextEditingController();
  final _regDistrictController = TextEditingController();
  final _regBioController = TextEditingController();
  final _regEstYearController = TextEditingController();
  final _regHoursController = TextEditingController();

  final _regFormKey = GlobalKey<FormState>();

  bool _isPasswordVisible = false;
  final Set<String> _selectedCategoryIds = {};
  double _latitude = 0.0;
  double _longitude = 0.0;
  String? _detectedLocationLabel;
  bool _whatsappSameAsPhone = false;

  XFile? _selectedBusinessImage;
  String? _existingBusinessImageUrl;
  bool _isSubmitting = false;

  Future<void> _detectCurrentLocation(bool isMr, {bool silent = false}) async {
    final s = Provider.of<TreeBazzarProvider>(context, listen: false).s;
    try {
      final result = await LocationHelper.fetchCurrentDeviceLocation();
      if (result.isSuccess && result.location != null) {
        final loc = result.location!;
        if (!mounted) return;
        setState(() {
          _latitude = loc.latitude;
          _longitude = loc.longitude;
          final area = isMr ? loc.subAreaMr : loc.subAreaEn;
          final city = isMr ? loc.cityNameMr : loc.cityNameEn;
          _detectedLocationLabel = area.isNotEmpty ? "$area, $city" : city;
        });
        if (!silent && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isMr
                    ? "📍 लोकेशन यशस्वीरित्या मिळाले: ${_detectedLocationLabel ?? ''}"
                    : "📍 Location detected: ${_detectedLocationLabel ?? ''}",
              ),
              backgroundColor: const Color(0xFF1E5631),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (!silent && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.getErrorMessage(isMr)),
              backgroundColor: Colors.orange.shade800,
            ),
          );
        }
      }
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              s.t("लोकेशन मिळवण्यात अडचण आली.", "Could not fetch location."),
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }
    }
  }

  bool get _hasSelectedCategories =>
      widget.selectedCategories != null && widget.selectedCategories!.isNotEmpty;

  bool get _isLivePlantsOnly {
    if (!_hasSelectedCategories) return true;
    if (widget.selectedCategoryIds != null) {
      return widget.selectedCategoryIds!.length == 1 &&
          widget.selectedCategoryIds!.first == 'live_plants';
    }
    return widget.selectedCategories!.length == 1 &&
        (widget.selectedCategories!.first.contains("रोपवाटिका") ||
            widget.selectedCategories!.first.contains("रोपे") ||
            widget.selectedCategories!.first.toLowerCase().contains("plants"));
  }

  bool get _isMaterialSeller => _hasSelectedCategories && !_isLivePlantsOnly;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final savedPhone =
        provider.savedSellerPhone ?? provider.savedSellerNursery?.phone;
    if (savedPhone != null && savedPhone.isNotEmpty) {
      _loginPhoneController.text = savedPhone;
    }

    // Pre-populate registration fields from existing saved business only when updating
    final existingNursery = widget.initialIsRegister ? null : (provider.loggedInOwnerNursery ?? provider.savedSellerNursery);
    if (existingNursery != null) {
      if (_regOwnerNameController.text.isEmpty) _regOwnerNameController.text = existingNursery.ownerName;
      if (_regPhoneController.text.isEmpty) _regPhoneController.text = existingNursery.phone;
      if (_regWhatsappController.text.isEmpty) _regWhatsappController.text = existingNursery.whatsapp;
      if (_regAdditionalPhoneControllers.isEmpty && existingNursery.additionalPhones.isNotEmpty) {
        for (final extra in existingNursery.additionalPhones) {
          _regAdditionalPhoneControllers.add(TextEditingController(text: extra));
        }
      }
      if (_regNurseryNameController.text.isEmpty) _regNurseryNameController.text = existingNursery.nurseryName;
      if (_regAddressController.text.isEmpty) _regAddressController.text = existingNursery.address;
      if (_regCityController.text.isEmpty) _regCityController.text = existingNursery.city;
      if (_regDistrictController.text.isEmpty) _regDistrictController.text = existingNursery.district;
      if (_regBioController.text.isEmpty) _regBioController.text = existingNursery.bio;
      if (_regEstYearController.text.isEmpty) _regEstYearController.text = existingNursery.establishedYear;
      if (_regHoursController.text.isEmpty) _regHoursController.text = existingNursery.openingHours;
      if (_regPasswordController.text.isEmpty && provider.savedSellerPassword != null) {
        _regPasswordController.text = provider.savedSellerPassword!;
      }
      if (existingNursery.nurseryImages.isNotEmpty) {
        _existingBusinessImageUrl = existingNursery.nurseryImages.first;
      }
      for (final spec in existingNursery.specialties) {
        final cat = SellerMaterialCatalog.findByName(spec) ?? SellerMaterialCatalog.findById(spec);
        if (cat != null) _selectedCategoryIds.add(cat.id);
      }
    }

    if (widget.selectedCategoryIds != null && widget.selectedCategoryIds!.isNotEmpty) {
      _selectedCategoryIds.clear();
      _selectedCategoryIds.addAll(widget.selectedCategoryIds!);
    } else if (widget.selectedCategories != null && widget.selectedCategories!.isNotEmpty) {
      _selectedCategoryIds.clear();
      for (final catName in widget.selectedCategories!) {
        final cat = SellerMaterialCatalog.findByName(catName) ?? SellerMaterialCatalog.findById(catName);
        if (cat != null) _selectedCategoryIds.add(cat.id);
      }
    }
    // Default to at least nursery_plants if none selected yet
    if (_selectedCategoryIds.isEmpty) {
      _selectedCategoryIds.add("nursery_plants");
    }

    final initialTab =
        (widget.initialIsRegister && !provider.hasRegisteredSeller) ? 1 : 0;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: initialTab,
    );

    if (_regCountryController.text.trim().isEmpty) {
      _regCountryController.text = "भारत";
    }
    if (_regStateController.text.trim().isEmpty) {
      _regStateController.text = "महाराष्ट्र";
    }

    if (widget.selectedCategories != null &&
        widget.selectedCategories!.isNotEmpty) {
      final joinedCats = widget.selectedCategories!.join(", ");
      _regBioController.text =
          "आमच्याकडे दर्जेदार $joinedCats घाऊक व किरकोळ दरात उपलब्ध आहेत.";
    }

    // 📍 Auto-capture location by default on open (prompts system location permission)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _detectCurrentLocation(provider.s.isMr, silent: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginPhoneController.dispose();
    _loginPasswordController.dispose();
    _regOwnerNameController.dispose();
    _regPhoneController.dispose();
    _regWhatsappController.dispose();
    for (final ctrl in _regAdditionalPhoneControllers) {
      ctrl.dispose();
    }
    _regPasswordController.dispose();
    _regNurseryNameController.dispose();
    _regAddressController.dispose();
    _regCountryController.dispose();
    _regStateController.dispose();
    _regCityController.dispose();
    _regDistrictController.dispose();
    _regBioController.dispose();
    _regEstYearController.dispose();
    _regHoursController.dispose();
    super.dispose();
  }

  Future<void> _onLogin(S s, bool isMr) async {
    if (_isSubmitting) return;
    if (!_loginFormKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);

    bool success = false;
    try {
      success = await provider.loginNurseryOwnerAsync(
        phone: _loginPhoneController.text.trim(),
        password: _loginPasswordController.text.trim(),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }

    if (!mounted) return;

    if (success) {
      if (provider.isSuperAdmin) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              s.t(
                "सुपर ॲडमिन पॅनेलमध्ये स्वागत आहे!",
                "Welcome to Super Admin Dashboard!",
              ),
            ),
            backgroundColor: const Color(0xFF1E3A8A),
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SuperAdminDashboardScreen()),
        );
        return;
      }

      final nursery = provider.loggedInOwnerNursery;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              "स्वागत आहे, ${nursery?.getName(true) ?? 'उत्पादक'}!",
              "Welcome, ${nursery?.getName(false) ?? 'Seller'}!",
            ),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      // Single Mobile Login → Seven Category Selection Screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SellerCategorySelectionScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              "मोबाईल नंबर किंवा पासवर्ड जुळत नाही! नवीन असाल तर नोंदणी करा.",
              "Mobile number or password does not match! Please register if new.",
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickBusinessImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 900,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _selectedBusinessImage = picked;
        });
      }
    } catch (e) {
      debugPrint("Error picking business image: $e");
    }
  }

  void _showImagePickerModal(S s) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                s.t("व्यवसायाचा / बोर्डाचा फोटो निवडा", "Select Business / Board Photo"),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickBusinessImage(ImageSource.camera);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 130,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.camera_alt_rounded, size: 36, color: AppColors.primary),
                          const SizedBox(height: 8),
                          Text(
                            s.t("कॅमेरा", "Camera"),
                            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark),
                          ),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickBusinessImage(ImageSource.gallery);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 130,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library_rounded, size: 36, color: AppColors.primary),
                          const SizedBox(height: 8),
                          Text(
                            s.t("गॅलरी", "Gallery"),
                            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_selectedBusinessImage != null || (_existingBusinessImageUrl != null && _existingBusinessImageUrl!.isNotEmpty)) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _selectedBusinessImage = null;
                      _existingBusinessImageUrl = null;
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: Text(
                    s.t("फोटो काढा", "Remove Photo"),
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _onRegister(S s, bool isMr) async {
    if (!_regFormKey.currentState!.validate()) return;
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);

    if (_selectedCategoryIds.isEmpty) {
      _selectedCategoryIds.add("nursery_plants");
    }

    final phone = _regPhoneController.text.trim();
    if (provider.isPhoneRegisteredAsSeller(phone)) {
      final pass = _regPasswordController.text.trim().isNotEmpty
          ? _regPasswordController.text.trim()
          : (provider.savedSellerPassword ?? "1234");
      provider.loginNurseryOwner(phone: phone, password: pass);
      provider.setRole(UserRole.nurseryAdmin);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              "हा नंबर ($phone) आधीच नोंदणीकृत आहे. थेट कॅटेगरी निवडीवर जात आहोत!",
              "This number ($phone) is already registered. Opening category selection!",
            ),
          ),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 3),
        ),
      );

      // Single Mobile Login → Seven Category Selection Screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SellerCategorySelectionScreen()),
      );
      return;
    }

    final finalCategories = <String>[];
    final finalSubItems = <String>[];
    for (final id in _selectedCategoryIds) {
      final cat = SellerMaterialCatalog.findById(id);
      if (cat != null) {
        finalCategories.add(cat.getName(s));
        for (final sub in cat.subItems) {
          finalSubItems.add(sub.getName(s));
        }
      }
    }
    if (widget.selectedCategories != null) {
      for (final c in widget.selectedCategories!) {
        if (!finalCategories.contains(c)) finalCategories.add(c);
      }
    }
    if (widget.selectedSubcategories != null) {
      for (final sc in widget.selectedSubcategories!) {
        if (!finalSubItems.contains(sc)) finalSubItems.add(sc);
      }
    }

    // 📸 Handle Business Image Upload to Storage
    List<String> nurseryImages = [];
    if (_existingBusinessImageUrl != null && _existingBusinessImageUrl!.isNotEmpty) {
      nurseryImages.add(_existingBusinessImageUrl!);
    }
    if (_selectedBusinessImage != null) {
      setState(() => _isSubmitting = true);
      try {
        final uploadedUrl = await StorageService.uploadNurseryImage(
          file: _selectedBusinessImage!,
          nurseryId: "nursery_${DateTime.now().millisecondsSinceEpoch}",
        );
        if (uploadedUrl.isNotEmpty) {
          nurseryImages = [uploadedUrl];
        }
      } catch (e) {
        debugPrint("Error uploading nursery business image: $e");
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
    }

    final additionalPhones = <String>[];
    for (final ctrl in _regAdditionalPhoneControllers) {
      final clean = ctrl.text.trim().replaceAll(RegExp(r'\D'), '');
      if (clean.length == 10 && !additionalPhones.contains(clean)) {
        additionalPhones.add(clean);
      }
    }

    provider.registerNurseryOwner(
      ownerName: _regOwnerNameController.text.trim(),
      phone: _regPhoneController.text.trim(),
      password: _regPasswordController.text.trim(),
      nurseryName: _regNurseryNameController.text.trim(),
      address: _regAddressController.text.trim(),
      country: _regCountryController.text.trim().isNotEmpty
          ? _regCountryController.text.trim()
          : s.t("भारत", "India"),
      state: _regStateController.text.trim().isNotEmpty
          ? _regStateController.text.trim()
          : s.t("महाराष्ट्र", "Maharashtra"),
      city: _regCityController.text.trim(),
      district: _regDistrictController.text.trim(),
      bio: _regBioController.text.trim().isEmpty
          ? (s.t(
              "आमच्याकडे सर्व प्रकारची दर्जेदार रोपे व कलमे मिळतील.",
              "We provide high quality plants and seedlings.",
            ))
          : _regBioController.text.trim(),
      whatsapp: _regWhatsappController.text.trim().isEmpty
          ? _regPhoneController.text.trim()
          : _regWhatsappController.text.trim(),
      additionalPhones: additionalPhones,
      establishedYear: _regEstYearController.text.trim().isNotEmpty
          ? _regEstYearController.text.trim()
          : "${DateTime.now().year}",
      openingHours: _regHoursController.text.trim().isNotEmpty
          ? _regHoursController.text.trim()
          : s.t("सकाळी ८:०० ते संध्याकाळी ७:००", "8:00 AM to 7:00 PM"),
      specialties: [
        ...finalCategories,
        ...finalSubItems,
      ],
      sellerCategoryIds: _selectedCategoryIds.toList(),
      nurseryImages: nurseryImages,
      latitude: _latitude,
      longitude: _longitude,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.t(
            "नोंदणी यशस्वी! Tree Bazaar™ मध्ये आपले स्वागत आहे.",
            "Registration successful! Welcome to Tree Bazaar™.",
          ),
        ),
        backgroundColor: AppColors.primary,
      ),
    );

    final initialCat = finalCategories.isNotEmpty ? finalCategories.first : "रोपवाटिका, नर्सरी व रोपे उत्पादक";
    final nurseryId = provider.loggedInOwnerNursery?.id ?? "";
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => NurseryDashboardScreen(
          activeCategory: initialCat,
        ),
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditPlantScreen(
          nurseryId: nurseryId,
          initialCategory: initialCat,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final isMr = provider.isMarathi;

    void handleBack() {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
        );
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        handleBack();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF3E2723), size: 20),
            onPressed: handleBack,
          ),
        title: Text(
          _isMaterialSeller
              ? s.t("Our Business - विक्रेता नोंदणी व प्रवेश", "Our Business - Seller Registration & Login")
              : s.t("Our Business - विक्रेता / रोपवाटिका प्रवेश", "Our Business - Seller / Nursery Login"),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3E2723),
          ),
        ),
        backgroundColor: Colors.white.withValues(alpha: 0.85),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF3E2723)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageSwitchButton(isCompact: true),
          ),
        ],
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Botanical leaf background covering 100% of entire screen
            Positioned.fill(
              child: Image.asset(
                'assets/images/leaf_background.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.15),
                      Colors.white.withValues(alpha: 0.70),
                      Colors.white.withValues(alpha: 0.85),
                      Colors.white.withValues(alpha: 0.35),
                    ],
                    stops: const [0.0, 0.20, 0.75, 1.0],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Tab Bar (Clean Fitted Planta Toggle)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: AppColors.earth,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.earth.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: Colors.white,
                        unselectedLabelColor: AppColors.textDark,
                        dividerColor: Colors.transparent,
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        tabs: [
                          Tab(
                            height: 42,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.login_rounded, size: 16),
                                  const SizedBox(width: 6),
                                  Text(s.t("विक्रेता लॉगिन", "Seller Login")),
                                ],
                              ),
                            ),
                          ),
                          Tab(
                            height: 42,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.app_registration_rounded,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _isMaterialSeller
                                        ? s.t("विक्रेता नोंदणी", "Seller Registration")
                                        : s.t("नर्सरी नोंदणी", "Register Nursery"),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Form views based on tab index
                    AnimatedBuilder(
                      animation: _tabController,
                      builder: (context, _) {
                        return _tabController.index == 0
                            ? _buildLoginView(s, isMr)
                            : _buildRegisterBiodataView(s, isMr);
                      },
                    ),
                    const SizedBox(height: 8),
                    Center(child: _buildSupportFooter(s, isMr)),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildSupportFooter(S s, bool isMr) {
    return InkWell(
      onTap: () => UrlHelper.callSupport(),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.phone_in_talk_rounded,
              size: 13,
              color: AppColors.textMedium,
            ),
            const SizedBox(width: 6),
            Text(
              s.t("मदत व संपर्क:", "Help & Support:"),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMedium,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              UrlHelper.appSupportPhone,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.earth,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIN VIEW ---
  Widget _buildLoginView(S s, bool isMr) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),
          _buildTextField(
            controller: _loginPhoneController,
            label: s.t("नोंदणीकृत मोबाईल नंबर *", "Registered Mobile Number *"),
            hint: s.t("उदा. 9822012345", "e.g. 9822012345"),
            icon: Icons.phone_android,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (v) {
              final clean = (v ?? "").trim().replaceAll(RegExp(r'\D'), '');
              if (clean.isEmpty) {
                return s.t(
                  "कृपया १० अंकी मोबाईल नंबर टाका",
                  "Please enter 10-digit mobile number",
                );
              }
              if (clean.length != 10) {
                return s.t(
                  "मोबाईल नंबर बरोबर १० अंकी असावा",
                  "Mobile number must be exactly 10 digits",
                );
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _loginPasswordController,
            label: s.t("पासवर्ड *", "Password *"),
            hint: s.t("पासवर्ड टाका", "Enter password"),
            icon: Icons.lock_outline,
            obscureText: !_isPasswordVisible,
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                color: AppColors.textLight,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _isPasswordVisible = !_isPasswordVisible),
            ),
            validator: (v) => v == null || v.isEmpty
                ? (s.t("पासवर्ड टाका", "Enter password"))
                : null,
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _isSubmitting ? null : () => _onLogin(s, isMr),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.earth,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    s.t("डॅशबोर्डमध्ये लॉगिन करा", "Login to Dashboard"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
          const SizedBox(height: 16),

          Center(
            child: TextButton(
              onPressed: () => _tabController.animateTo(1),
              child: Text(
                _isMaterialSeller
                    ? s.t(
                        "नवीन विक्रेता आहात? येथे व्यवसायाची नोंदणी करा ➔",
                        "New seller? Register your business here ➔",
                      )
                    : s.t(
                        "नवीन रोपवाटिका आहे का? येथे तपशील भरून नोंदणी करा ➔",
                        "New nursery? Register here with nursery details ➔",
                      ),
                style: const TextStyle(
                  color: AppColors.earth,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- REGISTER & BIODATA VIEW ---
  Widget _buildRegisterBiodataView(S s, bool isMr) {
    return Form(
      key: _regFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ========================================================
          // 1. Single Selected Business Category Card (User Selected from Outside)
          // ========================================================
          Builder(
            builder: (context) {
              final selectedId = _selectedCategoryIds.isNotEmpty
                  ? _selectedCategoryIds.first
                  : 'nursery_plants';
              final selectedCat = SellerMaterialCatalog.findById(selectedId) ??
                  SellerMaterialCatalog.categories.first;
              final catTitle = selectedCat.getName(s);
              final catDesc = selectedCat.getDescription(s);
              final subPreview = selectedCat.subItems
                  .take(4)
                  .map((sub) => sub.getName(s))
                  .join(" • ");

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC8E6C9), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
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
                            const Icon(
                              Icons.verified_rounded,
                              color: Color(0xFF1E5631),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              s.t("निवडलेली व्यवसाय श्रेणी", "Selected Category"),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF1E5631),
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SellerCategorySelectionScreen(),
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F8F5),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFC8E6C9)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.edit_rounded, size: 13, color: Color(0xFF1E5631)),
                                const SizedBox(width: 4),
                                Text(
                                  s.t("श्रेणी बदला", "Change"),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E5631),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF86EFAC), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: selectedCat.accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                selectedCat.emoji,
                                style: const TextStyle(fontSize: 22),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  catTitle,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF14532D),
                                  ),
                                ),
                                if (subPreview.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    subPreview,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ] else if (catDesc.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    catDesc,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A34A),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  s.t("सक्रिय", "Active"),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),

          // ========================================================
          // ५. उत्पादक माहिती व नोंदणी फॉर्म (Section 5 from Client Blueprint)
          // ========================================================
          _buildSectionHeader(
            s.t("५. उत्पादक व्यवसाय नोंदणी तपशील", "5. Producer Business Details"),
            Icons.storefront_rounded,
          ),
          const SizedBox(height: 12),

          // १) व्यवसायाचे नाव
          _buildTextField(
            controller: _regNurseryNameController,
            label: s.t("१) व्यवसायाचे नाव *", "1) Business Name *"),
            hint: s.t("उदा. श्री गणेश नर्सरी / ॲग्रो", "e.g. Shree Ganesh Nursery"),
            icon: Icons.storefront,
            validator: (v) => v == null || v.trim().isEmpty
                ? s.t("कृपया व्यवसायाचे नाव टाका", "Please enter business name")
                : null,
          ),
          const SizedBox(height: 14),

          // 📷 व्यवसायाचा / बोर्डाचा फोटो
          _buildBusinessPhotoField(s),
          const SizedBox(height: 14),

          // २) व्यवसायाचा संपूर्ण पत्ता - गाव, तालुका, जिल्हा, राज्य
          _buildTextField(
            controller: _regAddressController,
            label: s.t("२) व्यवसायाचा पत्ता / गाव *", "2) Business Address / Village *"),
            hint: s.t("उदा. मु. पो. मिरजवाडी, मेन रोड", "e.g. At Post Mirajwadi, Main Road"),
            icon: Icons.home_work_rounded,
            maxLines: 2,
            validator: (v) => v == null || v.trim().isEmpty
                ? s.t("कृपया संपूर्ण पत्ता टाका", "Please enter full address")
                : null,
          ),
          const SizedBox(height: 12),

          // Taluka & District
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _regCityController,
                  label: s.t("तालुका / शहर *", "Taluka / City *"),
                  hint: s.t("उदा. मिरज / जुन्नर", "e.g. Miraj / Junnar"),
                  icon: Icons.location_city,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? s.t("कृपया तालुका किंवा शहर टाका", "Please enter taluka or city")
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _regDistrictController,
                  label: s.t("जिल्हा *", "District *"),
                  hint: s.t("उदा. सांगली / पुणे", "e.g. Sangli / Pune"),
                  icon: Icons.map,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? s.t("कृपया जिल्हा टाका", "Please enter district")
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // State & Country
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _regStateController,
                  label: s.t("राज्य *", "State *"),
                  hint: s.t("महाराष्ट्र", "Maharashtra"),
                  icon: Icons.travel_explore,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? s.t("कृपया राज्य टाका", "Please enter state")
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _regCountryController,
                  label: s.t("देश *", "Country *"),
                  hint: s.t("भारत", "India"),
                  icon: Icons.public,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ३) मालकाचे संपूर्ण नाव
          _buildTextField(
            controller: _regOwnerNameController,
            label: s.t("३) मालकाचे संपूर्ण नाव *", "3) Owner's Full Name *"),
            hint: s.t("उदा. सचिन मारुती सावंत", "e.g. Sachin Sawant"),
            icon: Icons.person,
            validator: (v) => v == null || v.trim().isEmpty
                ? s.t("कृपया मालकाचे नाव टाका", "Please enter owner name")
                : null,
          ),
          const SizedBox(height: 14),

          // ४) मोबाईल नंबर
          _buildTextField(
            controller: _regPhoneController,
            label: s.t("४) मोबाईल नंबर (कॉलसाठी) *", "4) Mobile Number (for calls) *"),
            hint: "उदा. 9822199887",
            icon: Icons.phone_android,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            onChanged: (val) {
              if (_whatsappSameAsPhone) {
                setState(() {
                  _regWhatsappController.text = val;
                });
              }
            },
            validator: (v) {
              final clean = (v ?? "").trim().replaceAll(RegExp(r'\D'), '');
              if (clean.length != 10) {
                return s.t("मोबाईल नंबर बरोबर १० अंकी असावा", "Mobile number must be 10 digits");
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // ५) व्हॉट्सॲप नंबर
          _buildTextField(
            controller: _regWhatsappController,
            label: s.t("५) व्हॉट्सॲप नंबर *", "5) WhatsApp Number *"),
            hint: "उदा. 9822199887",
            icon: Icons.chat_rounded,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (v) {
              final clean = (v ?? "").trim().replaceAll(RegExp(r'\D'), '');
              if (clean.length != 10) {
                return s.t("WhatsApp नंबर बरोबर १० अंकी असावा", "WhatsApp number must be 10 digits");
              }
              return null;
            },
          ),
          // Checkbox for Same as Mobile Number
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Row(
              children: [
                Checkbox(
                  value: _whatsappSameAsPhone,
                  activeColor: const Color(0xFF1E5631),
                  visualDensity: VisualDensity.compact,
                  onChanged: (val) {
                    setState(() {
                      _whatsappSameAsPhone = val ?? false;
                      if (_whatsappSameAsPhone) {
                        _regWhatsappController.text = _regPhoneController.text;
                      }
                    });
                  },
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      _whatsappSameAsPhone = !_whatsappSameAsPhone;
                      if (_whatsappSameAsPhone) {
                        _regWhatsappController.text = _regPhoneController.text;
                      }
                    });
                  },
                  child: Text(
                    s.t("व्हॉट्सॲप नंबर मोबाईल नंबरसारखाच आहे", "WhatsApp number is same as mobile"),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ),
              ],
            ),
          ),

          // अतिरिक्त मोबाईल / टीम नंबर्स (कॉल व WhatsApp साठी)
          for (int i = 0; i < _regAdditionalPhoneControllers.length; i++) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _regAdditionalPhoneControllers[i],
                    label: s.t("अतिरिक्त नंबर ${i + 1}", "Additional Number ${i + 1}"),
                    hint: "उदा. 9822199887",
                    icon: Icons.phone_forwarded_rounded,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: (v) {
                      final clean = (v ?? "").trim().replaceAll(RegExp(r'\D'), '');
                      if (clean.isEmpty) return null;
                      if (clean.length != 10) {
                        return s.t("नंबर बरोबर १० अंकी असावा", "Number must be 10 digits");
                      }
                      return null;
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 28, left: 6),
                  child: IconButton(
                    tooltip: s.t("नंबर काढा", "Remove Number"),
                    onPressed: () {
                      setState(() {
                        final removed = _regAdditionalPhoneControllers.removeAt(i);
                        removed.dispose();
                      });
                    },
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _regAdditionalPhoneControllers.add(TextEditingController());
                });
              },
              icon: const Icon(Icons.add_call, size: 17, color: Color(0xFF1E5631)),
              label: Text(
                s.t("+ आणखी नंबर जोडा", "+ Add Number"),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E5631),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF1E5631), width: 1.2),
                backgroundColor: const Color(0xFFF0F7F2),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ६) स्थापना वर्ष
          _buildTextField(
            controller: _regEstYearController,
            label: s.t("६) स्थापना वर्ष *", "6) Established Year *"),
            hint: s.t("उदा. 2018", "e.g. 2018"),
            icon: Icons.calendar_today_rounded,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return s.t("कृपया स्थापना वर्ष टाका", "Please enter established year");
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // ७) सुरक्षित पासवर्ड
          _buildTextField(
            controller: _regPasswordController,
            label: s.t("७) सुरक्षित लॉगिन पासवर्ड तयार करा *", "7) Create Login Password *"),
            hint: s.t("उदा. 1234", "e.g. 1234"),
            icon: Icons.lock_outline,
            obscureText: !_isPasswordVisible,
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                size: 18,
                color: Colors.grey.shade600,
              ),
              onPressed: () {
                setState(() => _isPasswordVisible = !_isPasswordVisible);
              },
            ),
            validator: (v) => v == null || v.length < 4
                ? s.t("किमान ४ अक्षरी पासवर्ड टाका", "Enter minimum 4 characters")
                : null,
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : () => _onRegister(s, isMr),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.earth,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          s.t("फोटो व माहिती जतन करत आहे...", "Saving details..."),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    )
                  : Text(
                      s.t(
                        "व्यवसाय नोंदणी पूर्ण करा",
                        "Complete Business Registration",
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.earth.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.earth),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.earth,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    void Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          onChanged: onChanged,
          validator: validator,
          decoration: InputDecoration(
            counterText: "",
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.textLight,
            ),
            prefixIcon: Icon(icon, size: 20, color: AppColors.earth),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.earth, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBusinessPhotoField(S s) {
    final hasNewPhoto = _selectedBusinessImage != null;
    final hasExistingPhoto = _existingBusinessImageUrl != null && _existingBusinessImageUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.t("व्यवसायाचा / बोर्डाचा फोटो (ऐच्छिक)", "Business / Board Photo (Optional)"),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        if (hasNewPhoto || hasExistingPhoto)
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.6),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: hasNewPhoto
                        ? (kIsWeb
                            ? Image.network(
                                _selectedBusinessImage!.path,
                                fit: BoxFit.cover,
                                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                              )
                            : Image.file(File(_selectedBusinessImage!.path), fit: BoxFit.cover))
                        : Image.network(
                            _existingBusinessImageUrl!,
                            fit: BoxFit.cover,
                            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                            errorBuilder: (_, _, _) => const Icon(Icons.broken_image, size: 20, color: Colors.grey),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle, size: 14, color: Color(0xFF2E7D32)),
                          const SizedBox(width: 4),
                          Text(
                            s.t("फोटो जोडला आहे", "Photo attached"),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        s.t("बदलण्यासाठी येथे टॅप करा", "Tap to change"),
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => _showImagePickerModal(s),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.edit_outlined, size: 18, color: AppColors.earth),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () {
                    setState(() {
                      _selectedBusinessImage = null;
                      _existingBusinessImageUrl = null;
                    });
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.close, size: 18, color: Colors.red),
                  ),
                ),
              ],
            ),
          )
        else
          InkWell(
            onTap: () => _showImagePickerModal(s),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.add_a_photo_outlined,
                    size: 20,
                    color: AppColors.earth,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.t("फोटो निवडा (कॅमेरा किंवा गॅलरी)", "Select photo (Camera or Gallery)"),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textLight,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.earth.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.camera_alt, size: 13, color: AppColors.earth),
                        const SizedBox(width: 4),
                        Text(
                          s.t("निवडा", "Pick"),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.earth,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
