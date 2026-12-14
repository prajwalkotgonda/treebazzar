import 'package:url_launcher/url_launcher.dart';

class UrlHelper {
  /// Tree Bazaar official support & helpline number
  static const String appSupportPhone = '9405947273';

  /// Tree Bazaar official support email
  static const String appSupportEmail = 'support@treebazzar.com';

  /// Quick call to official support
  static Future<bool> callSupport() => makePhoneCall(appSupportPhone);

  /// Open email to official support
  static Future<bool> emailSupport() => openEmail(appSupportEmail);

  /// Direct phone call
  static Future<bool> makePhoneCall(String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanNumber,
    );
    try {
      return await launchUrl(launchUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      try {
        if (await canLaunchUrl(launchUri)) {
          return await launchUrl(launchUri);
        }
      } catch (_) {}
      return false;
    }
  }

  /// Open email app with pre-filled recipient
  static Future<bool> openEmail(String email, {String? subject, String? body}) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': subject ?? '',
        'body': body ?? '',
      },
    );
    try {
      return await launchUrl(emailUri);
    } catch (_) {
      return false;
    }
  }

  /// Open WhatsApp chat with prefilled message
  static Future<bool> openWhatsApp({
    required String phoneNumber,
    String? message,
  }) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final fullNumber = cleanNumber.startsWith('91') ? cleanNumber : '91$cleanNumber';
    final text = Uri.encodeComponent(
      message ?? "नमस्कार, मला Tree Bazaar ॲपवरून आपल्या रोपवाटिकेत उपलब्ध असलेल्या रोपांबद्दल माहिती हवी आहे.",
    );
    final Uri whatsappUrl = Uri.parse("https://wa.me/$fullNumber?text=$text");

    try {
      return await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Open Google Maps Navigation
  static Future<bool> openMapNavigation({
    required double latitude,
    required double longitude,
    required String destinationName,
  }) async {
    Uri googleMapsUrl;
    if (latitude != 0.0 && longitude != 0.0) {
      googleMapsUrl = Uri.parse(
        "https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude",
      );
    } else {
      final encodedName = Uri.encodeComponent(destinationName);
      googleMapsUrl = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$encodedName",
      );
    }
    try {
      return await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
