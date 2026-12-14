import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/location_catalog.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/url_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import '../customer/customer_home_screen.dart';

class CustomerAuthScreen extends StatefulWidget {
  final bool initialIsRegister;
  const CustomerAuthScreen({super.key, this.initialIsRegister = false});

  @override
  State<CustomerAuthScreen> createState() => _CustomerAuthScreenState();
}

class _CustomerAuthScreenState extends State<CustomerAuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Login Controllers
  final _loginPhoneController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();

  // Register Controllers - Starts completely empty by default (no hardcoded prefill)
  final _regNameController = TextEditingController();
  final _regPhoneController = TextEditingController();
  final _regDistrictController = TextEditingController();
  final _regTalukaController = TextEditingController();
  final _regCityController = TextEditingController();
  final _regFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialIsRegister ? 1 : 0,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginPhoneController.dispose();
    _regNameController.dispose();
    _regPhoneController.dispose();
    _regDistrictController.dispose();
    _regTalukaController.dispose();
    _regCityController.dispose();
    super.dispose();
  }

  /// When user types or selects a town/city, auto-resolve matching district & taluka
  void _onCityChanged(String cityName) {
    final query = cityName.trim();
    if (query.isEmpty) return;

    final match = LocationCatalog.findLocationForCity(query);
    if (match != null) {
      setState(() {
        _regDistrictController.text = match.district;
        _regTalukaController.text = match.taluka;
      });
    }
  }

  void _onDistrictSelected(String? district) {
    if (district == null) return;
    setState(() {
      _regDistrictController.text = district;
      // Do NOT force any default taluka, allow customer to choose
      _regTalukaController.clear();
    });
  }

  void _onTalukaSelected(String? taluka) {
    if (taluka == null) return;
    setState(() {
      _regTalukaController.text = taluka;
      // If district is not selected yet, auto-populate parent district
      if (_regDistrictController.text.trim().isEmpty) {
        final parent = LocationCatalog.findDistrictForTaluka(taluka);
        if (parent != null) {
          _regDistrictController.text = parent;
        }
      }
    });
  }

  Future<void> _onLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final phone = _loginPhoneController.text.trim();

    // Check in-memory + direct Firestore query
    final success = await provider.loginCustomerAsync(phone: phone);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${provider.s.t('स्वागत आहे', 'Welcome')}, ${provider.currentUser?.name ?? provider.s.t('ग्राहक', 'Customer')}!",
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.s.t(
              "हा नंबर ($phone) नोंदणीकृत नाही! कृपया प्रथम 'नवीन नोंदणी' करा.",
              "This number ($phone) is not registered! Please register first.",
            ),
          ),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: provider.s.t("नोंदणी करा", "Register"),
            textColor: Colors.white,
            onPressed: () {
              setState(() {
                _tabController.animateTo(1);
                _regPhoneController.text = phone;
              });
            },
          ),
        ),
      );

      // Automatically switch to registration tab and copy the phone number
      setState(() {
        _tabController.animateTo(1);
        _regPhoneController.text = phone;
      });
    }
  }

  void _onRegister() {
    if (!_regFormKey.currentState!.validate()) return;
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);

    provider.registerCustomer(
      name: _regNameController.text.trim(),
      phone: _regPhoneController.text.trim(),
      city: _regCityController.text.trim(),
      district: _regDistrictController.text.trim(),
      taluka: _regTalukaController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "${provider.s.t('नोंदणी यशस्वी! स्वागत आहे', 'Registration successful! Welcome')}, ${_regNameController.text.trim()}!",
        ),
        backgroundColor: AppColors.primary,
      ),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final isMr = provider.isMarathi;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF153C22), size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          s.t("ग्राहक प्रवेश", "Customer Login"),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF153C22),
          ),
        ),
        backgroundColor: Colors.white.withValues(alpha: 0.85),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF153C22)),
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Banner Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9).withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.eco_rounded,
                                color: AppColors.primary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t("ग्राहक खाते", "Customer Account"),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    s.t("रोपवाटिकांमधून दर्जेदार झाडे व रोपे शोधण्यासाठी नोंदणी किंवा लॉगिन करा.", "Explore quality plants & seedlings from verified nurseries nearby."),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMedium,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Planta Clean Toggle Segment (Login vs Register)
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
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: AppColors.textDark,
                      dividerColor: Colors.transparent,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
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
                                Text(s.t("लॉगिन करा", "Login")),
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
                                const Icon(Icons.person_add_alt_1_rounded, size: 16),
                                const SizedBox(width: 6),
                                Text(s.t("नवीन नोंदणी", "Register")),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Dynamic Tab Views
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: _tabController.index == 0
                        ? _buildLoginTab(s, isMr)
                        : _buildRegisterTab(s, isMr),
                  ),
                  const SizedBox(height: 8),
                  Center(child: _buildSupportFooter(s, isMr)),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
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
                color: AppColors.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIN TAB ---
  Widget _buildLoginTab(S s, bool isMr) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTextField(
            controller: _loginPhoneController,
            label: s.t("मोबाईल नंबर *", "Mobile Number *"),
            hint: s.t("१० अंकी मोबाईल नंबर (उदा. 9876543210)", "10-digit mobile number"),
            icon: Icons.phone_android_rounded,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (v) {
              final clean = (v ?? "").trim().replaceAll(RegExp(r'\D'), '');
              if (clean.isEmpty) {
                return s.t("कृपया १० अंकी मोबाईल नंबर टाका", "Please enter 10-digit mobile number");
              }
              if (clean.length != 10) {
                return s.t("मोबाईल नंबर बरोबर १० अंकी असावा", "Mobile number must be exactly 10 digits");
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          // Submit Button
          ElevatedButton(
            onPressed: _onLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              s.t("लॉगिन करा", "Login"),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 14),

          // Switch to Register Tab Link
          Center(
            child: TextButton(
              onPressed: () {
                _tabController.animateTo(1);
              },
              child: Text(
                s.t("नवीन ग्राहक आहात? येथे नोंदणी करा ➔", "New customer? Register here ➔"),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- REGISTER TAB ---
  Widget _buildRegisterTab(S s, bool isMr) {
    final districtOptions = isMr
        ? LocationCatalog.districtsMr
        : LocationCatalog.districtsEn;
    final districtList = List<String>.from(districtOptions);
    if (_regDistrictController.text.isNotEmpty &&
        !districtList.contains(_regDistrictController.text)) {
      districtList.insert(0, _regDistrictController.text);
    }

    final talukaOptions = LocationCatalog.getTalukas(
      _regDistrictController.text.trim(),
    );
    final talukaList = List<String>.from(talukaOptions);
    if (_regTalukaController.text.isNotEmpty &&
        !talukaList.contains(_regTalukaController.text)) {
      talukaList.insert(0, _regTalukaController.text);
    }

    return Form(
      key: _regFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTextField(
            controller: _regNameController,
            label: s.t("आपले पूर्ण नाव *", "Full Name *"),
            hint: s.t("उदा. अक्षय कुंभार", "e.g. Akshay Kumbhar"),
            icon: Icons.person_outline_rounded,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return s.t("कृपया आपले नाव टाका", "Please enter your name");
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          _buildTextField(
            controller: _regPhoneController,
            label: s.t("मोबाईल नंबर *", "Mobile Number *"),
            hint: s.t("१० अंकी मोबाईल नंबर", "10-digit mobile number"),
            icon: Icons.phone_android_rounded,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (v) {
              final clean = (v ?? "").trim().replaceAll(RegExp(r'\D'), '');
              if (clean.isEmpty) {
                return s.t("कृपया १० अंकी मोबाईल नंबर टाका", "Please enter 10-digit mobile number");
              }
              if (clean.length != 10) {
                return s.t("मोबाईल नंबर बरोबर १० अंकी असावा", "Mobile number must be exactly 10 digits");
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // ── Step 1: Town / City (Customer types village or city name directly) ──
          _buildTextField(
            controller: _regCityController,
            label: s.t("गाव / शहर *", "Town / City *"),
            hint: s.t("आपल्या गाव किंवा शहराचे नाव टाका (उदा. मिरज, सांगली, कराड...)", "Enter town or city name (e.g. Miraj, Sangli...)"),
            icon: Icons.location_on_outlined,
            onChanged: _onCityChanged,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return s.t("कृपया गाव किंवा शहर टाका", "Please enter town or city");
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // ── Step 2: District & Taluka Dropdowns (Full-width proper boxes) ──
          _buildDropdownField(
            label: s.t("जिल्हा *", "District *"),
            hint: s.t("जिल्हा निवडा", "Select district"),
            icon: Icons.map_outlined,
            value: _regDistrictController.text,
            items: districtList,
            onChanged: _onDistrictSelected,
            validator: (v) => v == null || v.trim().isEmpty
                ? s.t("जिल्हा निवडा", "Select district")
                : null,
          ),
          const SizedBox(height: 12),

          _buildDropdownField(
            label: s.t("तालुका *", "Taluka *"),
            hint: s.t("तालुका निवडा", "Select taluka"),
            icon: Icons.location_city_outlined,
            value: _regTalukaController.text,
            items: talukaList,
            onChanged: _onTalukaSelected,
            validator: (v) => v == null || v.trim().isEmpty
                ? s.t("तालुका निवडा", "Select taluka")
                : null,
          ),
          const SizedBox(height: 20),

          // Submit Button
          ElevatedButton(
            onPressed: _onRegister,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              s.t("नोंदणी पूर्ण करा", "Complete Registration"),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 14),

          // Switch to Login Tab Link
          Center(
            child: TextButton(
              onPressed: () {
                _tabController.animateTo(0);
              },
              child: Text(
                s.t("आधीच खाते आहे? लॉगिन करा ➔", "Already have an account? Login ➔"),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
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
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          onChanged: onChanged,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: AppColors.textDark),
          decoration: InputDecoration(
            counterText: "",
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
            prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required IconData icon,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    final validValue = (value != null && value.isNotEmpty && items.contains(value)) ? value : null;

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
        DropdownButtonFormField<String>(
          key: ValueKey(validValue),
          initialValue: validValue,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.primary,
            size: 24,
          ),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.textLight,
              fontWeight: FontWeight.normal,
            ),
            prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: const TextStyle(fontSize: 14, color: AppColors.textDark),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    );
  }
}
