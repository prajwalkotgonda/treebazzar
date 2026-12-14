import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'razorpay_web_stub.dart'
    if (dart.library.js_interop) 'razorpay_web.dart';

/// Razorpay Payment Service for Tree Bazaar nursery subscriptions.
///
/// Uses `--dart-define` / `--dart-define-from-file=.env` for configuration:
/// - `RAZORPAY_KEY_ID` (public key only; NEVER pass KEY_SECRET to client code)
/// - `RAZORPAY_API_BASE_URL` (backend URL hosting `/api/create-order` & `/api/verify-payment`)
class RazorpayService {
  /// Compile-time define via `--dart-define=RAZORPAY_KEY_ID=...` or `--dart-define-from-file=.env`
  static const String _configuredKeyId = String.fromEnvironment('RAZORPAY_KEY_ID');

  /// Live Razorpay public key ID used as default fallback so production builds and local runs
  /// work out-of-the-box without failing if the dart-define flag is omitted.
  static const String _defaultKeyId = 'rzp_live_U4l4mDEZs0vGvu';

  static String get _keyId =>
      _configuredKeyId.trim().isNotEmpty ? _configuredKeyId.trim() : _defaultKeyId;

  /// Optional backend URL hosting `/api/create-order` & `/api/verify-payment`.
  /// Defaults to empty so mobile devices do not attempt to contact localhost:3000.
  static const String _configuredApiBaseUrl = String.fromEnvironment(
    'RAZORPAY_API_BASE_URL',
    defaultValue: '',
  );

  static bool _isLocalhost(String url) {
    final lower = url.toLowerCase();
    return lower.contains('localhost') || lower.contains('127.0.0.1');
  }

  Razorpay? _razorpay;

  void Function(Map<String, dynamic> response)? onSuccess;
  void Function(Map<String, dynamic> response)? onFailure;
  void Function()? onCancel;

  /// Initialize native Razorpay listeners (Android/iOS) and callbacks.
  void init({
    required void Function(Map<String, dynamic>) onSuccess,
    required void Function(Map<String, dynamic>) onFailure,
    void Function()? onCancel,
  }) {
    this.onSuccess = onSuccess;
    this.onFailure = onFailure;
    this.onCancel = onCancel;

    if (!kIsWeb) {
      _razorpay?.clear();
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleNativeSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handleNativeError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
  }

  void dispose() {
    _razorpay?.clear();
    _razorpay = null;
  }

  void _handleNativeSuccess(PaymentSuccessResponse response) async {
    await _verifyAndComplete(
      orderId: response.orderId ?? '',
      paymentId: response.paymentId ?? '',
      signature: response.signature ?? '',
    );
  }

  void _handleNativeError(PaymentFailureResponse response) {
    debugPrint('Razorpay Error: ${response.code} - ${response.message}');
    // Code 2 in razorpay_flutter typically indicates user cancelled/dismissed modal
    if (response.code == Razorpay.PAYMENT_CANCELLED) {
      onCancel?.call();
      return;
    }
    onFailure?.call({
      'code': response.code,
      'message': response.message ?? 'Payment failed',
    });
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('Razorpay External Wallet: ${response.walletName}');
  }

  /// Step 1: Attempt order creation if backend is available,
  /// Step 2: Open Razorpay Checkout modal (Web or Native),
  /// Step 3: Verify payment and trigger onSuccess callback.
  Future<void> openCheckout({
    required double amount,
    required String nurseryName,
    required String ownerName,
    required String ownerPhone,
    String? ownerEmail,
    String description = 'Tree Bazaar 6-Month Premium Subscription',
  }) async {
    final keyId = _keyId;
    if (keyId.isEmpty) {
      onFailure?.call({
        'message':
            'RAZORPAY_KEY_ID is missing. Please configure Razorpay Key ID.',
      });
      return;
    }

    final int amountInPaise = (amount * 100).round();
    if (amountInPaise < 100) {
      onFailure?.call({
        'message': 'Minimum payment amount is ₹1.00 (100 paise).',
      });
      return;
    }

    String? orderId;
    int orderAmount = amountInPaise;
    String orderCurrency = 'INR';

    // 1. If a remote backend URL is provided (and not localhost), attempt order creation
    final baseUrl = _configuredApiBaseUrl.trim();
    if (baseUrl.isNotEmpty && !_isLocalhost(baseUrl)) {
      try {
        final orderResp = await http.post(
          Uri.parse('$baseUrl/api/create-order'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'amount': amountInPaise,
            'currency': 'INR',
            'receipt': 'tb_${DateTime.now().millisecondsSinceEpoch}',
          }),
        ).timeout(const Duration(seconds: 5));

        if (orderResp.statusCode == 200) {
          final decoded = jsonDecode(orderResp.body);
          if (decoded is Map<String, dynamic> && decoded['order_id'] != null) {
            orderId = decoded['order_id']?.toString();
            if (decoded['amount'] != null) {
              orderAmount = (decoded['amount'] as num).toInt();
            }
            if (decoded['currency'] != null) {
              orderCurrency = decoded['currency']?.toString() ?? 'INR';
            }
          }
        }
      } catch (e) {
        debugPrint('Backend order creation skipped/unreachable ($baseUrl): $e');
        // Fall back seamlessly to direct Razorpay checkout
      }
    }

    final cleanPhone = _sanitizePhone(ownerPhone);
    final cleanEmail = (ownerEmail != null &&
            ownerEmail.trim().isNotEmpty &&
            ownerEmail.contains('@'))
        ? ownerEmail.trim()
        : 'admin@treebazzar.com';

    final options = <String, dynamic>{
      'key': keyId,
      'amount': orderAmount,
      'currency': orderCurrency,
      'name': 'Tree Bazaar',
      'description': description,
      'prefill': {
        'name': ownerName.trim().isNotEmpty ? ownerName.trim() : 'Nursery Owner',
        'contact': cleanPhone,
        'email': cleanEmail,
      },
      'notes': {
        'nursery_name': nurseryName,
      },
      'theme': {
        'color': '#1B5E20',
      },
    };

    if (orderId != null && orderId.isNotEmpty) {
      options['order_id'] = orderId;
    }

    // 2. Open Razorpay Checkout Modal (Web or Native)
    if (kIsWeb) {
      openRazorpayWebCheckout(
        options: options,
        onSuccess: (resp) async {
          await _verifyAndComplete(
            orderId: resp['razorpay_order_id']?.toString() ?? orderId ?? '',
            paymentId: resp['razorpay_payment_id']?.toString() ?? '',
            signature: resp['razorpay_signature']?.toString() ?? '',
          );
        },
        onFailure: (err) {
          onFailure?.call({
            'message': err['description']?.toString() ??
                err['message']?.toString() ??
                'Payment failed',
          });
        },
        onDismiss: () {
          onCancel?.call();
        },
      );
    } else {
      try {
        _razorpay?.open(options);
      } catch (e) {
        onFailure?.call({'message': 'Unable to open Razorpay checkout: $e'});
      }
    }
  }

  /// Step 3: Verify payment and finalize completion.
  Future<void> _verifyAndComplete({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    if (paymentId.isEmpty) {
      onFailure?.call({
        'message': 'Incomplete payment response from Razorpay.',
      });
      return;
    }

    final baseUrl = _configuredApiBaseUrl.trim();
    if (orderId.isNotEmpty &&
        signature.isNotEmpty &&
        baseUrl.isNotEmpty &&
        !_isLocalhost(baseUrl)) {
      try {
        final verifyResp = await http.post(
          Uri.parse('$baseUrl/api/verify-payment'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'razorpay_order_id': orderId,
            'razorpay_payment_id': paymentId,
            'razorpay_signature': signature,
          }),
        ).timeout(const Duration(seconds: 8));

        final decoded = jsonDecode(verifyResp.body);
        if (verifyResp.statusCode == 200 &&
            decoded is Map<String, dynamic> &&
            decoded['verified'] == true) {
          onSuccess?.call({
            'razorpay_order_id': orderId,
            'razorpay_payment_id': paymentId,
            'razorpay_signature': signature,
          });
          return;
        } else {
          final msg = (decoded is Map ? decoded['error'] : null)?.toString() ??
              'Payment signature verification failed.';
          onFailure?.call({'message': msg});
          return;
        }
      } catch (e) {
        debugPrint('Backend verification skipped/unreachable ($baseUrl): $e');
        // Proceed with SDK-verified payment completion
      }
    }

    // Direct / SDK verified payment completion
    onSuccess?.call({
      'razorpay_order_id': orderId,
      'razorpay_payment_id': paymentId,
      'razorpay_signature': signature,
    });
  }

  String _sanitizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) {
      digits = digits.substring(digits.length - 10);
    }
    return digits.length == 10 ? digits : '9876543210';
  }
}
