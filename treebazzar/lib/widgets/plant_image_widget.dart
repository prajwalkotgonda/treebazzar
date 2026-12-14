import 'dart:convert' show base64Decode;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/plant_model.dart';
import '../theme/app_colors.dart';

class PlantImageWidget extends StatelessWidget {
  final Plant? plant;
  final String? imageUrl;
  final String? plantName;
  final String? category;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const PlantImageWidget({
    super.key,
    this.plant,
    this.imageUrl,
    this.plantName,
    this.category,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final name = plantName ?? (plant != null ? "${plant!.nameEn} ${plant!.nameMr}" : "");
    final cat = category ?? (plant?.category ?? "");

    String effectiveUrl;
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      effectiveUrl = imageUrl!.trim();
    } else if (plant != null) {
      effectiveUrl = plant!.effectiveImageUrl;
    } else {
      effectiveUrl = Plant.getFallbackImageFor(name: name, category: cat);
    }

    final fallbackUrl = Plant.getFallbackImageFor(name: name, category: cat);

    Widget imageContent;

    if (effectiveUrl.startsWith('data:image')) {
      try {
        final commaIdx = effectiveUrl.indexOf(',');
        final base64Str = commaIdx != -1
            ? effectiveUrl.substring(commaIdx + 1)
            : effectiveUrl;
        final bytes = base64Decode(base64Str.trim());
        imageContent = Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _buildNetworkFallback(fallbackUrl),
        );
      } catch (_) {
        imageContent = _buildNetworkFallback(fallbackUrl);
      }
    } else if (!kIsWeb &&
        (effectiveUrl.startsWith('/') || effectiveUrl.startsWith('file://'))) {
      final filePath = effectiveUrl.replaceFirst('file://', '');
      final file = File(filePath);
      if (file.existsSync()) {
        imageContent = Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _buildNetworkFallback(fallbackUrl),
        );
      } else {
        imageContent = _buildNetworkFallback(fallbackUrl);
      }
    } else if (kIsWeb &&
        (effectiveUrl.startsWith('/') || effectiveUrl.startsWith('file://'))) {
      // Local mobile path on web: fallback to catalog image
      imageContent = _buildNetworkFallback(fallbackUrl);
    } else if (effectiveUrl.startsWith('assets/')) {
      imageContent = Image.asset(
        effectiveUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _buildNetworkFallback(fallbackUrl),
      );
    } else {
      imageContent = Image.network(
        effectiveUrl,
        width: width,
        height: height,
        fit: fit,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        loadingBuilder: (ctx, child, progress) {
          if (progress == null) return child;
          return Container(
            width: width,
            height: height,
            color: const Color(0xFFF1F5F2),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary.withValues(alpha: 0.6),
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _buildNetworkFallback(fallbackUrl),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageContent,
      );
    }

    return imageContent;
  }

  Widget _buildNetworkFallback(String fallbackUrl) {
    return Image.network(
      fallbackUrl,
      width: width,
      height: height,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      loadingBuilder: (ctx, child, progress) {
        if (progress == null) return child;
        return Container(
          width: width,
          height: height,
          color: const Color(0xFFF1F5F2),
        );
      },
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: const Color(0xFFE8F5E9),
        child: const Center(
          child: Icon(
            Icons.eco_rounded,
            color: AppColors.primary,
            size: 32,
          ),
        ),
      ),
    );
  }
}
