import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/services/location_helper.dart';

void main() {
  group('Nursery Coordinates & Distance Auto-Resolution Tests', () {
    test('LocationHelper resolves coordinates for key Maharashtra agricultural hubs', () {
      final sangamner = LocationHelper.findCoordinates('संगमनेर');
      expect(sangamner, isNotNull);
      expect((sangamner!.lat - 19.5761).abs(), lessThan(0.01));
      expect((sangamner.lon - 74.2070).abs(), lessThan(0.01));

      final rahuri = LocationHelper.findCoordinates('राहुरी');
      expect(rahuri, isNotNull);
      expect((rahuri!.lat - 19.3892).abs(), lessThan(0.01));

      final rahata = LocationHelper.findCoordinates('राहाता');
      expect(rahata, isNotNull);
      expect((rahata!.lat - 19.7645).abs(), lessThan(0.01));

      final vilad = LocationHelper.findCoordinates('विळद');
      expect(vilad, isNotNull);
      expect((vilad!.lat - 19.1678).abs(), lessThan(0.01));

      final astagaon = LocationHelper.findCoordinates('अस्तगाव');
      expect(astagaon, isNotNull);
      expect((astagaon!.lat - 19.7345).abs(), lessThan(0.01));

      final shrigonda = LocationHelper.findCoordinates('श्रीगोंदा');
      expect(shrigonda, isNotNull);
      expect((shrigonda!.lat - 18.6158).abs(), lessThan(0.01));
    });

    test('getEffectiveCoordinates replaces zero or default placeholder with city coordinates', () {
      // Nursery has default 16.8580, 74.5900 (Sangli placeholder) but city is Sangamner
      final coords = LocationHelper.getEffectiveCoordinates(
        latitude: 16.8580,
        longitude: 74.5900,
        city: 'संगमनेर',
        district: 'अहिल्यानगर',
      );

      // Must be resolved to Sangamner coordinates (~19.57, ~74.20), NOT Sangli (~16.85)
      expect((coords.latitude - 19.5761).abs(), lessThan(0.01));
      expect((coords.longitude - 74.2070).abs(), lessThan(0.01));
    });

    test('getEffectiveCoordinates preserves authentic custom GPS coordinates', () {
      // Authentic custom GPS in Pune
      final customLat = 18.5204;
      final customLon = 73.8567;
      final coords = LocationHelper.getEffectiveCoordinates(
        latitude: customLat,
        longitude: customLon,
        city: 'पुणे',
      );

      expect(coords.latitude, customLat);
      expect(coords.longitude, customLon);
    });

    test('Nursery.fromMap automatically sets effective real-world coordinates from Firestore doc', () {
      final firestoreDoc = {
        'nurseryName': 'pravara Seedlings Nursery',
        'city': 'Sangamner',
        'district': 'Ahmednagar',
        'latitude': 0.0, // Stored as 0.0 in DB
        'longitude': 0.0,
      };

      final nursery = Nursery.fromMap(firestoreDoc, 'nursery_test_01');

      // The nursery latitude & longitude must be automatically resolved to Sangamner!
      expect((nursery.latitude - 19.5761).abs(), lessThan(0.05));
      expect((nursery.longitude - 74.2070).abs(), lessThan(0.05));
    });

    test('Distance calculation correctly reflects accurate geographic distance', () {
      // Customer in Sangli (16.8524, 74.5815)
      final sangliLat = 16.8524;
      final sangliLon = 74.5815;

      // Nursery in Miraj (~8 km from Sangli)
      final mirajDist = LocationHelper.calculateDistance(sangliLat, sangliLon, 16.8273, 74.6436);
      expect(mirajDist, lessThan(15.0));
      expect(mirajDist, greaterThan(3.0));

      // Nursery in Sangamner (~300 km from Sangli)
      final sangamnerDist = LocationHelper.calculateDistance(sangliLat, sangliLon, 19.5761, 74.2070);
      expect(sangamnerDist, greaterThan(280.0));
      expect(sangamnerDist, lessThan(350.0));
    });

    test('Provider does NOT default to Sangli location before GPS or city selection', () {
      final provider = TreeBazzarProvider();
      expect(provider.hasResolvedLocation, isFalse);
      expect(provider.currentLocation.cityNameMr, isNot(equals('सांगली')));
      expect(provider.currentLocation.latitude, equals(0.0));
      expect(provider.currentLocation.longitude, equals(0.0));
    });

    test('Unknown non-Sangli nursery coordinates do NOT fall back to Sangli placeholder', () {
      final coords = LocationHelper.getEffectiveCoordinates(
        latitude: 16.8580,
        longitude: 74.5900,
        city: 'UnknownRemoteGram999',
        district: 'UnknownDist999',
      );
      expect(coords.latitude, equals(0.0));
      expect(coords.longitude, equals(0.0));
    });

    test('findNearestKnownCity & findCoordinates match Sawantwadi, Hyderabad, Nashik properly', () {
      final sawantwadi = LocationHelper.findCoordinates('Sawantwadi');
      expect(sawantwadi, isNotNull);
      expect((sawantwadi!.lat - 15.9049).abs(), lessThan(0.02));

      final hyderabad = LocationHelper.findCoordinates('Begumpeth, Hyderabad');
      expect(hyderabad, isNotNull);
      expect((hyderabad!.lat - 17.385).abs(), lessThan(0.1));

      final nearestPune = LocationHelper.findNearestKnownCity(18.525, 73.855);
      expect(nearestPune, isNotNull);
      expect(nearestPune!.cityEn.toLowerCase(), equals('pune'));
      expect(nearestPune.cityMr, equals('पुणे'));
    });

    test('Customer registration with city sets matching city coordinates instead of Sangli', () {
      final provider = TreeBazzarProvider();
      provider.registerCustomer(
        name: 'अमित',
        phone: '9822001122',
        city: 'नाशिक',
        district: 'नाशिक',
      );
      expect(provider.hasResolvedLocation, isTrue);
      expect(provider.currentLocation.cityNameMr, equals('नाशिक'));
      expect((provider.currentLocation.latitude - 19.9975).abs(), lessThan(0.05));
    });
  });
}
