import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/models/nursery_model.dart';

void main() {
  test('Verify all 6 supported languages in Tree Bazaar localization catalog', () {
    final testLanguages = [
      AppLanguage.en,
      AppLanguage.mr,
      AppLanguage.hi,
      AppLanguage.gu,
      AppLanguage.kn,
      AppLanguage.ta,
    ];

    final sampleKeys = [
      ("माझी बाग", "My Plants"),
      ("केअर गाईड", "Plant Care"),
      ("खाते", "Profile"),
      ("नकाशा", "Map"),
      ("सर्व कॅटेगरीज पहा", "View All Categories"),
      ("बागेत जोडले! ✓", "Added to garden! ✓"),
      ("माझे खाते व सेटिंग्ज", "Profile & Settings"),
      ("अतिथी ग्राहक", "Guest Customer"),
      ("लोकेशन बदला / रिफ्रेश", "Change / Refresh Location"),
      ("माझे आवडते (Saved Favorites)", "Saved Favorites"),
      ("मुख्य ॲडमिन डॅशबोर्ड", "Super Admin Dashboard"),
      ("आपली नर्सरी व रोपे मॅनेज करा", "Manage your plants & stock"),
      ("उघडा", "Open"),
      ("भाषा बदला", "Change Language"),
      ("प्रमाणित रोप", "Verified Plant"),
      ("TreeBazzar प्रमाणित विक्रेता", "TreeBazzar Verified Partner"),
      ("खात्रीशीर शेतकरी / रोपवाटिका", "Certified Nursery Seller"),
      ("सांगली व कोल्हापूर परिसर, महाराष्ट्र", "Sangli & Kolhapur Region, Maharashtra"),
      ("सकाळी ८:०० ते संध्याकाळी ७:००", "8:00 AM - 7:00 PM"),
      ("घाऊक मागणी", "Bulk Order"),
      ("रोपवाटिका नोंदणी पूर्ण करा", "Complete Nursery Registration"),
      ("किमान ४ अक्षरी पासवर्ड टाका", "Enter minimum 4 characters"),
      ("नवीन रोप यशस्वीरीत्या जोडले गेले!", "New plant listed successfully!"),
      ("कॅमेरा फोटो काढा", "Take Photo"),
      ("गॅलरीमधून निवडा", "Choose Gallery"),
      ("प्रीमियम सदस्यता प्लॅन", "Premium Subscription"),
      ("🌟 सर्वाधिक पसंतीचा व्यावसायिक प्लॅन", "🌟 Most Popular Business Plan"),
      ("६ महिने प्रीमियम सदस्यता", "6 Months Premium Membership"),
      ("PayU पेमेंट अयशस्वी झाले", "PayU Payment Incomplete"),
      ("UPI द्वारे त्वरित ₹६,४९९ भरा", "Pay ₹6,499 via UPI"),
      ("WhatsApp वर मदत मिळवा", "Get Help on WhatsApp"),
      ("१) व्यवसायाचे नाव *", "1) Business Name *"),
      ("२) व्यवसायाचा पत्ता / गाव *", "2) Business Address / Village *"),
      ("५. उत्पादक व्यवसाय नोंदणी तपशील", "5. Producer Business Details"),
      ("व्यवसाय श्रेण्या बदला", "Change Categories"),
      ("व्यवसाय / विक्रेता श्रेणी निवडा", "Select Category"),
      ("लॉगआउट करायचे आहे का?", "Confirm Logout?"),
    ];

    for (final lang in testLanguages) {
      final s = S(lang);
      expect(s.currentLangName.isNotEmpty, isTrue);
      expect(s.appTitle, equals("Tree Bazaar"));
      expect(s.appTagline.isNotEmpty, isTrue);
      expect(s.selectRoleTitle.isNotEmpty, isTrue);

      for (final pair in sampleKeys) {
        final result = s.t(pair.$1, pair.$2);
        expect(result.isNotEmpty, isTrue, reason: "Key ${pair.$2} failed for ${lang.name}");
      }

      expect(s.translateCategory("फुलझाडे").isNotEmpty, isTrue);
      expect(s.translateCategory("फळझाडे").isNotEmpty, isTrue);
    }
  });

  test('Verify Gujarati and other regional language translation for Plant Detail screen fields', () {
    // 1. Variety Name
    final variety = PlantVariety(
      varietyName: "केशर आंबा कलम (२-वर्ष)",
      varietyNameEn: "Kesar Mango Graft (2-yr)",
      price: 180,
      note: "३ फूट उंची",
      noteEn: "3 ft height",
    );
    expect(variety.getName(AppLanguage.gu), contains("કેસર કેરી"));
    expect(variety.getNote(AppLanguage.gu), contains("૩ ફૂટ"));

    // 2. Plant Description
    final plant = Plant(
      id: "p1",
      nurseryId: "n1",
      nameMr: "केशर आंबा कलम",
      nameEn: "Kesar Mango Grafted",
      category: "फळझाडे",
      description: "उत्कृष्ट व Quality seedlings उपलब्ध.",
      descriptionEn: "High quality certified seedlings available.",
      imageUrl: "https://example.com/plant.jpg",
      varieties: [variety],
    );
    expect(plant.getDescription(AppLanguage.gu), contains("ઉત્કૃષ્ટ અને ગુણવત્તાયુક્ત"));

    // 3. Nursery details
    final nursery = Nursery(
      id: "n1",
      ownerUid: "o1",
      nurseryName: "ग्रीन व्हॅली हायटेक नर्सरी",
      nurseryNameEn: "Green Valley Hi-Tech Nursery",
      ownerName: "भूषण पाटील",
      ownerNameEn: "Bhushan Patil",
      phone: "9822012345",
      whatsapp: "9822012345",
      address: "कवलापूर रोड, सांगली-मिरज बायपास",
      addressEn: "Kavalapur Road, Sangli-Miraj Bypass",
      city: "सांगली",
      cityEn: "Sangli",
      district: "सांगली",
      latitude: 16.85,
      longitude: 74.58,
      nurseryImages: const [],
      openingHours: "सकाळी 8:00 ते संध्याकाळी 7:00",
      openingHoursEn: "8:00 AM - 7:00 PM",
    );

    expect(nursery.getName(AppLanguage.gu), equals("ગ્રીન વેલી હાઇ-ટેક નર્સરી"));
    expect(nursery.getOwnerName(AppLanguage.gu), equals("ભૂષણ પાટીલ"));
    expect(nursery.getAddress(AppLanguage.gu), contains("કવલાપુર"));
    expect(nursery.getCity(AppLanguage.gu), equals("સાંગલી"));
    expect(nursery.getOpeningHours(AppLanguage.gu), contains("સવારે"));
    expect(nursery.getState(AppLanguage.mr), equals("महाराष्ट्र"));
    expect(nursery.getCountry(AppLanguage.mr), equals("भारत"));

    // 4. Strings & WhatsApp required label
    final sMr = S(AppLanguage.mr);
    expect(sMr.whatsappLabel, contains("*"));
    expect(sMr.countryLabel, contains("*"));
    expect(sMr.stateLabel, contains("*"));
  });
}
