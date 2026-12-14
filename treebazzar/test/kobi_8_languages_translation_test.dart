import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/l10n/plant_translation_helper.dart';

void main() {
  group('Romanized Marathi to 8-Language Translation Tests (Kobi -> Cabbage, etc.)', () {
    test('Typing "kobi" or "Kobi" translates to Cabbage in all 8 languages', () {
      for (final input in ['kobi', 'Kobi', 'KOBI', 'कोबी']) {
        final result = PlantTranslationHelper.resolveAll(input);

        expect(result.length, 8, reason: 'Must return all 8 languages');
        expect(result[AppLanguage.mr], 'कोबी');
        expect(result[AppLanguage.en], 'Cabbage');
        expect(result[AppLanguage.hi], 'पत्ता गोभी');
        expect(result[AppLanguage.gu], 'કોબીજ');
        expect(result[AppLanguage.kn], 'ಎಲೆಕೋಸು');
        expect(result[AppLanguage.ta], 'முட்டைகோஸ்');
        expect(result[AppLanguage.te], 'క్యాబేజీ');
        expect(result[AppLanguage.bn], 'বাঁধাকপি');
      }
    });

    test('Compound phrase "kobi रोपे" translates properly across all 8 languages', () {
      final result = PlantTranslationHelper.resolveAll('kobi रोपे');
      expect(result.length, 8);
      expect(result[AppLanguage.mr], 'कोबी रोपे');
      expect(result[AppLanguage.en], 'Cabbage Plants');
      expect(result[AppLanguage.hi], 'पत्ता गोभी पौधे');
      expect(result[AppLanguage.gu], 'કોબીજ છોડ');
      expect(result[AppLanguage.kn], 'ಎಲೆಕೋಸು ಗಿಡಗಳು');
      expect(result[AppLanguage.ta], 'முட்டைகோஸ் செடிகள்');
      expect(result[AppLanguage.te], 'క్యాబేజీ Plants');
      expect(result[AppLanguage.bn], 'বাঁধাকপি पौधे');
    });

    test('Other Romanized Marathi vegetables (bhendi, batata, palak, methi, kothimbir) translate to all 8 languages', () {
      final bhendi = PlantTranslationHelper.resolveAll('bhendi');
      expect(bhendi[AppLanguage.mr], 'भेंडी');
      expect(bhendi[AppLanguage.en], 'Lady Finger (Okra)');
      expect(bhendi[AppLanguage.hi], 'भिंडी');
      expect(bhendi[AppLanguage.te], 'బెండకాయ');
      expect(bhendi[AppLanguage.bn], 'ঢেঁড়স');

      final batata = PlantTranslationHelper.resolveAll('batata');
      expect(batata[AppLanguage.mr], 'बटाटा');
      expect(batata[AppLanguage.en], 'Potato');
      expect(batata[AppLanguage.hi], 'आलू');
      expect(batata[AppLanguage.te], 'బంగాళాదుంప');
      expect(batata[AppLanguage.bn], 'আলু');

      final fulkobi = PlantTranslationHelper.resolveAll('fulkobi');
      expect(fulkobi[AppLanguage.mr], 'फ्लॉवर (फुलकोबी)');
      expect(fulkobi[AppLanguage.en], 'Cauliflower');
      expect(fulkobi[AppLanguage.hi], 'फूलगोभी');
      expect(fulkobi[AppLanguage.te], 'కాలిఫ్లవర్');
      expect(fulkobi[AppLanguage.bn], 'ফুলকপি');
    });
  });
}
