import '../l10n/app_strings.dart';

enum UserRole { customer, nurseryAdmin, superAdmin }

class AppUser {
  final String uid;
  final String name;
  final String? nameEn;
  final String phone;
  final String password;
  final UserRole role;
  final String? assignedNurseryId;
  final String? city;
  final String? cityEn;
  final String? district;
  final String? taluka;
  final bool isAdmin;

  AppUser({
    required this.uid,
    required this.name,
    this.nameEn,
    required this.phone,
    this.password = "1234",
    required this.role,
    this.assignedNurseryId,
    this.city,
    this.cityEn,
    this.district,
    this.taluka,
    this.isAdmin = false,
  });

  String getName([dynamic langOrIsMr]) {
    final isMr = langOrIsMr is AppLanguage ? (langOrIsMr == AppLanguage.mr) : (langOrIsMr == true);
    return isMr ? name : ((nameEn != null && nameEn!.isNotEmpty) ? nameEn! : name);
  }
  String getCity([dynamic langOrIsMr]) {
    final isMr = langOrIsMr is AppLanguage ? (langOrIsMr == AppLanguage.mr) : (langOrIsMr == true);
    return isMr ? (city ?? "") : ((cityEn != null && cityEn!.isNotEmpty) ? cityEn! : (city ?? ""));
  }

  bool get isCustomer => role == UserRole.customer;
  bool get isNurseryAdmin => role == UserRole.nurseryAdmin;
  bool get isSuperAdmin => role == UserRole.superAdmin || isAdmin;

  AppUser copyWith({
    String? uid,
    String? name,
    String? nameEn,
    String? phone,
    String? password,
    UserRole? role,
    String? assignedNurseryId,
    String? city,
    String? cityEn,
    String? district,
    String? taluka,
    bool? isAdmin,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      nameEn: nameEn ?? this.nameEn,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      assignedNurseryId: assignedNurseryId ?? this.assignedNurseryId,
      city: city ?? this.city,
      cityEn: cityEn ?? this.cityEn,
      district: district ?? this.district,
      taluka: taluka ?? this.taluka,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}
