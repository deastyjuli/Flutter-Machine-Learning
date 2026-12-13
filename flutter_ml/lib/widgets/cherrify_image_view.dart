import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CherrifyImageView extends StatelessWidget {
  final String imagePath;
  final BoxFit fit;

  const CherrifyImageView({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath.isEmpty) {
      return _fallbackBox();
    }

    // Di Flutter Web, imagePath dari image_picker biasanya berupa URL blob/network
    if (kIsWeb) {
      return Image.network(
        imagePath,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallbackBox(),
      );
    }

    // Di Android, iOS, atau Windows (non-web)
    final file = File(imagePath);
    if (!file.existsSync()) {
      return _fallbackBox();
    }

    return Image.file(
      file,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallbackBox(),
    );
  }

  Widget _fallbackBox() {
    return Container(
      color: AppColors.surfaceSoft,
      alignment: Alignment.center,
      child: const Icon(
        Icons.coffee_rounded,
        color: AppColors.espresso,
        size: 32,
      ),
    );
  }
}
