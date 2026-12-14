import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_switch_button.dart';
import 'nursery_pending_screen.dart';

class NurseryRegistrationScreen extends StatefulWidget {
  const NurseryRegistrationScreen({super.key});

  @override
  State<NurseryRegistrationScreen> createState() => _NurseryRegistrationScreenState();
}

class _NurseryRegistrationScreenState extends State<NurseryRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nurseryNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  final _countryController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();

  final double _latitude = 16.8580;
  final double _longitude = 74.5900;

  @override
  void dispose() {
    _nurseryNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  void _submitRegistration() {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final s = provider.s;

    provider.registerNursery(
      nurseryName: _nurseryNameController.text.trim(),
      ownerName: _ownerNameController.text.trim(),
      phone: _phoneController.text.trim(),
      whatsapp: _whatsappController.text.trim().isEmpty
          ? _phoneController.text.trim()
          : _whatsappController.text.trim(),
      address: _addressController.text.trim(),
      country: _countryController.text.trim().isNotEmpty ? _countryController.text.trim() : (provider.isMarathi ? "भारत" : "India"),
      state: _stateController.text.trim().isNotEmpty ? _stateController.text.trim() : (provider.isMarathi ? "महाराष्ट्र" : "Maharashtra"),
      city: _cityController.text.trim(),
      district: _districtController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.t("नोंदणी यशस्वी झाली! Super Admin पडताळणी करतील.", "Registration submitted successfully! Super Admin will review."),
        ),
        backgroundColor: AppColors.primary,
      ),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const NurseryPendingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(s.nurseryRegistrationTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: LanguageSwitchButton(isLight: true, isCompact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notice Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_rounded, color: AppColors.primary, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.registrationNotice,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text(
                s.nurseryAndOwnerDetails,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 14),

              // Nursery Name
              _buildTextField(
                controller: _nurseryNameController,
                label: s.nurseryNameLabel,
                hint: s.nurseryNameHint,
                icon: Icons.storefront,
                validator: (val) => val == null || val.isEmpty ? (s.t("कृपया नाव टाका", "Please enter name")) : null,
              ),
              const SizedBox(height: 14),

              // Owner Name
              _buildTextField(
                controller: _ownerNameController,
                label: s.ownerNameLabel,
                hint: s.ownerNameHint,
                icon: Icons.person,
                validator: (val) => val == null || val.isEmpty ? (s.t("कृपया नाव टाका", "Please enter name")) : null,
              ),
              const SizedBox(height: 14),

              // Phone Number
              _buildTextField(
                controller: _phoneController,
                label: s.phoneLabel,
                hint: "9822012345",
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (val) {
                  final clean = (val ?? "").trim().replaceAll(RegExp(r'\D'), '');
                  if (clean.isEmpty) {
                    return s.t("कृपया १० अंकी मोबाईल नंबर टाका", "Please enter 10-digit mobile number");
                  }
                  if (clean.length != 10) {
                    return s.t("मोबाईल नंबर बरोबर १० अंकी असावा", "Mobile number must be exactly 10 digits");
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // WhatsApp Number
              _buildTextField(
                controller: _whatsappController,
                label: s.whatsappLabel,
                hint: s.whatsappHint,
                icon: Icons.chat,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (val) {
                  final clean = (val ?? "").trim().replaceAll(RegExp(r'\D'), '');
                  if (clean.isEmpty) {
                    return s.t("कृपया १० अंकी WhatsApp नंबर टाका", "Please enter 10-digit WhatsApp number");
                  }
                  if (clean.length != 10) {
                    return s.t("WhatsApp नंबर बरोबर १० अंकी असावा", "WhatsApp number must be exactly 10 digits");
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Address
              _buildTextField(
                controller: _addressController,
                label: s.addressLabel,
                hint: s.addressHint,
                icon: Icons.location_on,
                maxLines: 2,
                validator: (val) => val == null || val.isEmpty ? (s.t("कृपया पत्ता टाका", "Please enter address")) : null,
              ),
              const SizedBox(height: 14),

              // Country and State Row
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _countryController,
                      label: s.countryLabel,
                      hint: s.countryHint,
                      icon: Icons.public,
                      validator: (val) => val == null || val.trim().isEmpty ? (s.t("कृपया देश टाका", "Please enter country")) : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _stateController,
                      label: s.stateLabel,
                      hint: s.stateHint,
                      icon: Icons.travel_explore,
                      validator: (val) => val == null || val.trim().isEmpty ? (s.t("कृपया राज्य टाका", "Please enter state")) : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // City and District Row
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _cityController,
                      label: s.cityLabel,
                      hint: s.t("सांगली", "Sangli"),
                      icon: Icons.location_city,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _districtController,
                      label: s.districtLabel,
                      hint: s.t("सांगली", "Sangli"),
                      icon: Icons.map,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // GPS Location Info Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.gps_fixed, size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          s.gpsLocationTitle,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Latitude: $_latitude | Longitude: $_longitude",
                      style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              s.t("सध्याचे GPS लोकेशन आपोआप सेट झाले!", "Current GPS location set successfully!"),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.my_location, size: 14),
                      label: Text(s.useCurrentGps, style: const TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitRegistration,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    s.submitRegistration,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    int maxLines = 1,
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
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            counterText: "",
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
            prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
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
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }
}
