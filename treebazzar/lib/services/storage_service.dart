import 'dart:convert';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// Top-level function for background isolate compression via [compute].
/// Resizes down to crisp max 1200px while maintaining aspect ratio and encodes
/// with high visual clarity JPEG (quality 85) for 90%+ file size reduction.
Uint8List _compressImageInIsolate(Uint8List rawBytes) {
  try {
    final img.Image? decoded = img.decodeImage(rawBytes);
    if (decoded == null) return rawBytes;

    // Resize if dimensions exceed 1200px
    img.Image processed = decoded;
    const int maxDim = 1200;
    if (decoded.width > maxDim || decoded.height > maxDim) {
      if (decoded.width >= decoded.height) {
        processed = img.copyResize(
          decoded,
          width: maxDim,
          interpolation: img.Interpolation.cubic,
        );
      } else {
        processed = img.copyResize(
          decoded,
          height: maxDim,
          interpolation: img.Interpolation.cubic,
        );
      }
    }

    // High visual quality (85) ensures crisp details with fast upload (< 250 KB)
    final compressed = img.encodeJpg(processed, quality: 85);
    return Uint8List.fromList(compressed);
  } catch (e) {
    debugPrint("Image compression fallback error: $e");
    return rawBytes;
  }
}

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static const String _bunnyStorageZone = String.fromEnvironment(
    'BUNNY_STORAGE_ZONE',
    defaultValue: 'treebazzarphotoes',
  );
  static const String _bunnyStorageHost = String.fromEnvironment(
    'BUNNY_STORAGE_HOST',
    defaultValue: 'storage.bunnycdn.com',
  );
  static const String _bunnyStorageApiKey = String.fromEnvironment(
    'BUNNY_STORAGE_API_KEY',
    defaultValue: '9a9a803a-36b2-413c-9e308c6904e8-0ffe-4219',
  );
  static const String _bunnyCdnUrl = String.fromEnvironment(
    'BUNNY_CDN_URL',
    defaultValue: 'https://treebazzarphotoes.b-cdn.net',
  );
  static const String _bunnyProxyApiUrl = String.fromEnvironment(
    'BUNNY_UPLOAD_API_URL',
    defaultValue: '',
  );

  /// Uploads JPEG bytes to Bunny.net Storage and returns the public CDN URL,
  /// or null if the upload fails so callers can fall back cleanly.
  static Future<String?> _uploadToBunny({
    required Uint8List bytes,
    required String storagePath,
    Function(double progress)? onProgress,
  }) async {
    try {
      onProgress?.call(0.25);
      final proxyUrl = _bunnyProxyApiUrl.trim();
      if (proxyUrl.isNotEmpty) {
        final response = await http
            .post(
              Uri.parse(proxyUrl),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'path': storagePath,
                'contentType': 'image/jpeg',
                'dataBase64': base64Encode(bytes),
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (response.statusCode == 200) {
          final parsed = jsonDecode(response.body) as Map<String, dynamic>;
          final cdnUrl = parsed['url'] as String?;
          if (cdnUrl != null && cdnUrl.isNotEmpty) {
            onProgress?.call(1.0);
            debugPrint("✅ Bunny.net Proxy Upload Success: $cdnUrl");
            return cdnUrl;
          }
        }
        debugPrint("⚠️ Bunny.net Proxy Upload failed (${response.statusCode}): ${response.body}");
        return null;
      }

      final uploadUri = Uri.https(
        _bunnyStorageHost,
        '/$_bunnyStorageZone/$storagePath',
      );
      final response = await http
          .put(
            uploadUri,
            headers: {
              'AccessKey': _bunnyStorageApiKey,
              'Content-Type': 'image/jpeg',
            },
            body: bytes,
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final baseCdn = _bunnyCdnUrl.replaceAll(RegExp(r'/+$'), '');
        final publicUrl = '$baseCdn/$storagePath';
        onProgress?.call(1.0);
        debugPrint("✅ Bunny.net Upload Success: $publicUrl");
        return publicUrl;
      }
      debugPrint("⚠️ Bunny.net Upload failed (${response.statusCode}): ${response.body}");
    } catch (e) {
      debugPrint("⚠️ Bunny.net Upload Exception: $e");
    }
    return null;
  }

  /// Optimizes and compresses raw image bytes smoothly in background isolate.
  /// Bypasses compression if the image is already lightweight (<= 200 KB).
  static Future<Uint8List> compressImageBytes(Uint8List rawBytes) async {
    if (rawBytes.lengthInBytes <= 200 * 1024) {
      return rawBytes;
    }
    try {
      final compressed = await compute(_compressImageInIsolate, rawBytes);
      debugPrint(
        "⚡ Image compressed: ${(rawBytes.lengthInBytes / 1024).toStringAsFixed(1)} KB -> ${(compressed.lengthInBytes / 1024).toStringAsFixed(1)} KB",
      );
      return compressed;
    } catch (e) {
      debugPrint("compute isolate fallback: $e");
      return rawBytes;
    }
  }

  /// Uploads a plant or product photo to Firebase Cloud Storage.
  /// Backed by Firebase Blaze plan with permanent public download URL.
  static Future<String> uploadPlantImage({
    required XFile file,
    required String nurseryId,
    String? plantId,
    Function(double progress)? onProgress,
  }) async {
    final effectiveNurseryId =
        nurseryId.trim().isNotEmpty ? nurseryId.trim() : "general";
    final effectivePlantId =
        (plantId != null && plantId.trim().isNotEmpty) ? plantId.trim() : "new";
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath =
        'plants/$effectiveNurseryId/${effectivePlantId}_$timestamp.jpg';

    try {
      final rawBytes = await file.readAsBytes();
      final bytes = await compressImageBytes(rawBytes);

      final bunnyUrl = await _uploadToBunny(
        bytes: bytes,
        storagePath: storagePath,
        onProgress: onProgress,
      );
      if (bunnyUrl != null && bunnyUrl.isNotEmpty) {
        return bunnyUrl;
      }

      final ref = _storage.ref().child(storagePath);
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'nurseryId': effectiveNurseryId,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      final uploadTask = ref.putData(bytes, metadata);

      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((event) {
          if (event.totalBytes > 0) {
            final prog = event.bytesTransferred / event.totalBytes;
            onProgress(prog);
          }
        });
      }

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      debugPrint("✅ Firebase Storage Plant Upload Success: $downloadUrl");
      return downloadUrl;
    } catch (e) {
      debugPrint("⚠️ Firebase Storage Plant Upload Exception: $e");
      return "";
    }
  }

  /// Uploads a nursery profile or banner photo to Firebase Cloud Storage.
  static Future<String> uploadNurseryImage({
    required XFile file,
    required String nurseryId,
  }) async {
    final effectiveNurseryId =
        nurseryId.trim().isNotEmpty ? nurseryId.trim() : "general";
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = 'nurseries/$effectiveNurseryId/nursery_$timestamp.jpg';

    try {
      final rawBytes = await file.readAsBytes();
      final bytes = await compressImageBytes(rawBytes);

      final bunnyUrl = await _uploadToBunny(
        bytes: bytes,
        storagePath: storagePath,
      );
      if (bunnyUrl != null && bunnyUrl.isNotEmpty) {
        return bunnyUrl;
      }

      final ref = _storage.ref().child(storagePath);
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'nurseryId': effectiveNurseryId,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      final uploadTask = ref.putData(bytes, metadata);

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      debugPrint("✅ Firebase Storage Nursery Upload Success: $downloadUrl");
      return downloadUrl;
    } catch (e) {
      debugPrint("⚠️ Firebase Storage Nursery Upload Exception: $e");
      return "";
    }
  }
}

