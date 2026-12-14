import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/services/razorpay_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('razorpay_flutter');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => <dynamic, dynamic>{});
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('RazorpayService', () {
    test('initializes and disposes cleanly', () {
      final service = RazorpayService();
      var failedMessage = '';

      service.init(
        onSuccess: (_) {},
        onFailure: (err) {
          failedMessage = err['message']?.toString() ?? '';
        },
        onCancel: () {},
      );

      expect(service.onSuccess, isNotNull);
      expect(service.onFailure, isNotNull);
      expect(service.onCancel, isNotNull);
      expect(failedMessage, isEmpty);

      service.dispose();
    });

    test('uses default Razorpay Key ID and invokes open without error', () async {
      final service = RazorpayService();
      Map<String, dynamic>? failure;

      service.init(
        onSuccess: (_) {},
        onFailure: (err) => failure = err,
      );

      await service.openCheckout(
        amount: 6499.0,
        nurseryName: 'Green Valley Nursery',
        ownerName: 'Akshay',
        ownerPhone: '9876543210',
      );

      // Should open checkout without complaining about missing RAZORPAY_KEY_ID
      expect(failure, isNull);
      service.dispose();
    });

    test('validates minimum payment amount gracefully', () async {
      final service = RazorpayService();
      Map<String, dynamic>? failure;

      service.init(
        onSuccess: (_) {},
        onFailure: (err) => failure = err,
      );

      await service.openCheckout(
        amount: 0.50,
        nurseryName: 'Green Valley Nursery',
        ownerName: 'Akshay',
        ownerPhone: '9876543210',
      );

      expect(failure, isNotNull);
      expect(failure!['message'], contains('Minimum payment amount'));
      service.dispose();
    });
  });
}
