import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/l10n/plant_translation_helper.dart';

void main() {
  test('PlantTranslationHelper resolves "जी-9 केळी टिश्युकल्चर" into all proper languages', () {
    final result = PlantTranslationHelper.resolveAll("जी-9 केळी टिश्युकल्चर");
    expect(result[AppLanguage.mr], equals("जी-9 केळी टिश्युकल्चर"));
    expect(result[AppLanguage.en], equals("G-9 Banana Tissue Culture"));
    expect(result[AppLanguage.hi], equals("जी-9 केला टिशू कल्चर"));
    expect(result[AppLanguage.gu], equals("જી-9 કેળા ટીશ્યુ કલ્ચર"));
    expect(result[AppLanguage.kn], equals("ಜಿ-9 ಬಾಳೆ ಟಿಶ್ಯೂ ಕಲ್ಚರ್"));
    expect(result[AppLanguage.ta], equals("ஜி-9 வாழை திசு வளர்ப்பு"));
  });

  test('PlantTranslationHelper resolves "साग टिश्युकल्चर"', () {
    final result = PlantTranslationHelper.resolveAll("साग टिश्युकल्चर");
    expect(result[AppLanguage.mr], equals("साग टिश्युकल्चर"));
    expect(result[AppLanguage.en], equals("Teak Tissue Culture"));
    expect(result[AppLanguage.hi], equals("सागवान टिशू कल्चर"));
    expect(result[AppLanguage.gu], equals("સાગવાન ટીશ્યુ કલ્ચર"));
  });

  test('PlantTranslationHelper resolves "बांबू (मानवेल)"', () {
    final result = PlantTranslationHelper.resolveAll("बांबू (मानवेल)");
    expect(result[AppLanguage.mr], equals("बांबू (मानवेल)"));
    expect(result[AppLanguage.en], equals("Bamboo (Manvel)"));
    expect(result[AppLanguage.hi], equals("बांस (मानवेल)"));
  });

  test('PlantTranslationHelper resolves compound terms like "सुपर भगवा डाळिंब कलम"', () {
    final result = PlantTranslationHelper.resolveAll("सुपर भगवा डाळिंब कलम");
    expect(result[AppLanguage.mr], equals("सुपर भगवा डाळिंब कलम"));
    expect(result[AppLanguage.en], contains("Pomegranate"));
    expect(result[AppLanguage.hi], contains("अनार"));
    expect(result[AppLanguage.gu], contains("દાડમ"));
  });

  test('PlantTranslationHelper resolves non-dictionary custom word via transliteration', () {
    final result = PlantTranslationHelper.resolveAll("सुभाष पाळेकर खत");
    expect(result[AppLanguage.mr], equals("सुभाष पाळेकर खत"));
    expect(result[AppLanguage.en], contains("Fertilizer"));
    expect(result[AppLanguage.hi], contains("खाद"));
    expect(result[AppLanguage.gu], contains("ખાતર"));
  });

  test('PlantTranslationHelper resolves primary categories ("फुलझाडे", "फळझाडे", "शोभेची झाडे")', () {
    final flResult = PlantTranslationHelper.resolveAll("फुलझाडे");
    expect(flResult[AppLanguage.mr], equals("फुलझाडे"));
    expect(flResult[AppLanguage.en], equals("Flowering Plants"));
    expect(flResult[AppLanguage.hi], equals("फूलों के पौधे"));
    expect(flResult[AppLanguage.gu], equals("ફૂલના છોડ"));
    expect(flResult[AppLanguage.kn], equals("ಹೂವಿನ ಗಿಡಗಳು"));
    expect(flResult[AppLanguage.ta], equals("பூச்செடிகள்"));

    final frResult = PlantTranslationHelper.resolveAll("फळझाडे");
    expect(frResult[AppLanguage.mr], equals("फळझाडे"));
    expect(frResult[AppLanguage.en], equals("Fruit Plants"));
    expect(frResult[AppLanguage.hi], equals("फलदार पौधे"));

    final ornResult = PlantTranslationHelper.resolveAll("शोभेची झाडे");
    expect(ornResult[AppLanguage.mr], equals("शोभेची झाडे"));
    expect(ornResult[AppLanguage.en], equals("Ornamental Plants"));
  });

  test('PlantTranslationHelper resolves reverse English lookup ("Flowering Plants", "Fruit Plants")', () {
    final res = PlantTranslationHelper.resolveAll("Flowering Plants");
    expect(res[AppLanguage.mr], equals("फुलझाडे"));
    expect(res[AppLanguage.en], equals("Flowering Plants"));
    expect(res[AppLanguage.hi], equals("फूलों के पौधे"));
  });

  test('PlantTranslationHelper decomposes compound words ("गुलाबझाडे", "आंबारोप")', () {
    final res1 = PlantTranslationHelper.resolveAll("गुलाबझाडे");
    expect(res1[AppLanguage.mr], equals("गुलाब झाडे"));
    expect(res1[AppLanguage.en], equals("Rose Trees"));

    final res2 = PlantTranslationHelper.resolveAll("गुलाब रोपे");
    expect(res2[AppLanguage.mr], equals("गुलाब रोपे"));
    expect(res2[AppLanguage.en], equals("Rose Plants"));
  });
}
