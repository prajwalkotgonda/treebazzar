import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/models/advertisement_model.dart';

void main() {
  group('Dynamic Advertisement System Tests', () {
    test('Advertisement serialization (toMap and fromMap) works correctly', () {
      final now = DateTime.now();
      final expiry = now.add(const Duration(days: 15));

      final ad = Advertisement(
        id: 'ad_101',
        title: '५०% सवलत - सर्व फळझाडे कलमे',
        badge: '📢 विशेष ऑफर • प्रायोजित',
        description: 'ओरिजिनल केशर आंबा व पेरू कलमे थेट शेतावर डिलिव्हरीसह',
        imageUrl: 'https://images.unsplash.com/photo-example.jpg',
        nurseryId: 'nursery_01',
        nurseryName: 'ग्रीन व्हॅली नर्सरी',
        phone: '9890141195',
        ctaText: 'माहिती घ्या ➔',
        actionType: 'nursery',
        actionValue: 'nursery_01',
        isActive: true,
        startDate: now,
        expiryDate: expiry,
        placement: 'all',
        priority: 1,
        createdAt: now,
      );

      final map = ad.toMap();
      expect(map['title'], '५०% सवलत - सर्व फळझाडे कलमे');
      expect(map['isActive'], true);
      expect(map['nurseryId'], 'nursery_01');

      final deserialized = Advertisement.fromMap(map, 'ad_101');
      expect(deserialized.id, 'ad_101');
      expect(deserialized.title, ad.title);
      expect(deserialized.badge, ad.badge);
      expect(deserialized.nurseryName, ad.nurseryName);
      expect(deserialized.phone, '9890141195');
      expect(deserialized.isCurrentlyActive, true);
    });

    test('isCurrentlyActive respects isActive and expiryDate', () {
      final now = DateTime.now();

      // 1. Valid Active Ad
      final liveAd = Advertisement(
        id: 'live_1',
        title: 'सक्रिय जाहिरात',
        description: 'वर्णन',
        imageUrl: 'http://img.png',
        isActive: true,
        startDate: now.subtract(const Duration(days: 2)),
        expiryDate: now.add(const Duration(days: 5)),
        createdAt: now,
      );
      expect(liveAd.isCurrentlyActive, true);
      expect(liveAd.daysRemaining, greaterThanOrEqualTo(4));

      // 2. Toggled OFF by Admin
      final disabledAd = liveAd.copyWith(isActive: false);
      expect(disabledAd.isCurrentlyActive, false);

      // 3. Expired Ad
      final expiredAd = liveAd.copyWith(
        expiryDate: now.subtract(const Duration(days: 1)),
      );
      expect(expiredAd.isCurrentlyActive, false);
      expect(expiredAd.daysRemaining, 0);

      // 4. Future Scheduled Ad
      final futureAd = liveAd.copyWith(
        startDate: now.add(const Duration(days: 2)),
      );
      expect(futureAd.isCurrentlyActive, false);
    });

    test('Placement filtering correctly segregates home and category ads', () {
      final now = DateTime.now();
      final ads = [
        Advertisement(
          id: 'ad_all',
          title: 'All screens ad',
          description: 'Desc',
          imageUrl: 'url',
          placement: 'all',
          isActive: true,
          createdAt: now,
        ),
        Advertisement(
          id: 'ad_home',
          title: 'Home only ad',
          description: 'Desc',
          imageUrl: 'url',
          placement: 'home',
          isActive: true,
          createdAt: now,
        ),
        Advertisement(
          id: 'ad_cat',
          title: 'Category only ad',
          description: 'Desc',
          imageUrl: 'url',
          placement: 'category',
          isActive: true,
          createdAt: now,
        ),
      ];

      final homeAds = ads.where((a) => a.placement == 'all' || a.placement == 'home').toList();
      final categoryAds = ads.where((a) => a.placement == 'all' || a.placement == 'category').toList();

      expect(homeAds.length, 2);
      expect(homeAds.map((a) => a.id), containsAll(['ad_all', 'ad_home']));

      expect(categoryAds.length, 2);
      expect(categoryAds.map((a) => a.id), containsAll(['ad_all', 'ad_cat']));
    });

    test('Web Admin generated ads with Timestamps and flexible fields parse properly', () {
      final webAdMap = {
        'heading': 'थेट नर्सरीमधून केशर आंबा कलमे',
        'subtitle': '१००% अस्सल प्रमाणित कलमे, ५०% सूट',
        'bannerUrl': 'https://images.unsplash.com/photo-mango.jpg',
        'tag': '🔥 महा धमाका ऑफर',
        'actionText': 'कॉल करा ➔',
        'action': 'call',
        'phoneNumber': '9890123456',
        'status': 'active',
        'position': 'all',
      };

      final ad = Advertisement.fromMap(webAdMap, 'web_ad_999');
      expect(ad.title, 'थेट नर्सरीमधून केशर आंबा कलमे');
      expect(ad.description, '१००% अस्सल प्रमाणित कलमे, ५०% सूट');
      expect(ad.imageUrl, 'https://images.unsplash.com/photo-mango.jpg');
      expect(ad.badge, '🔥 महा धमाका ऑफर');
      expect(ad.ctaText, 'कॉल करा ➔');
      expect(ad.actionType, 'call');
      expect(ad.phone, '9890123456');
      expect(ad.isActive, true);
      expect(ad.placement, 'all');
      expect(ad.isCurrentlyActive, true);
    });
  });
}
