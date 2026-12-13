import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum RipenessCategory { tidakMatang, setengahMatang, matang }

extension RipenessCategoryExt on RipenessCategory {
  String get label {
    switch (this) {
      case RipenessCategory.tidakMatang:
        return 'Tidak Matang';
      case RipenessCategory.setengahMatang:
        return 'Setengah Matang';
      case RipenessCategory.matang:
        return 'Matang';
    }
  }

  String get description {
    switch (this) {
      case RipenessCategory.tidakMatang:
        return 'Buah kopi masih hijau, belum siap panen.';
      case RipenessCategory.setengahMatang:
        return 'Buah kopi mulai menguning, tunggu hingga merah penuh.';
      case RipenessCategory.matang:
        return 'Buah kopi matang sempurna, siap panen.';
    }
  }

  Color get color {
    switch (this) {
      case RipenessCategory.tidakMatang:
        return AppColors.unripeGreen;
      case RipenessCategory.setengahMatang:
        return AppColors.halfRipeAmber;
      case RipenessCategory.matang:
        return AppColors.ripeRed;
    }
  }

  static RipenessCategory fromString(String value) {
    final normalized = value.toLowerCase().trim();
    if (normalized.contains('tidak') || normalized.contains('mentah')) {
      return RipenessCategory.tidakMatang;
    } else if (normalized.contains('setengah')) {
      return RipenessCategory.setengahMatang;
    }
    return RipenessCategory.matang;
  }
}

class DetectionResult {
  final String id;
  final int indexNumber;
  final String imagePath;
  final RipenessCategory category;
  final double confidence;
  final double probTidakMatang;
  final double probSetengahMatang;
  final double probMatang;
  final DateTime timestamp;

  DetectionResult({
    required this.id,
    required this.indexNumber,
    required this.imagePath,
    required this.category,
    required this.confidence,
    required this.probTidakMatang,
    required this.probSetengahMatang,
    required this.probMatang,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'indexNumber': indexNumber,
        'imagePath': imagePath,
        'category': category.name,
        'confidence': confidence,
        'probTidakMatang': probTidakMatang,
        'probSetengahMatang': probSetengahMatang,
        'probMatang': probMatang,
        'timestamp': timestamp.toIso8601String(),
      };

  factory DetectionResult.fromJson(Map<String, dynamic> json) {
    return DetectionResult(
      id: json['id'] as String? ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      indexNumber: (json['indexNumber'] as num?)?.toInt() ?? 1,
      imagePath: json['imagePath'] as String? ?? '',
      category: RipenessCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => RipenessCategory.matang,
      ),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      probTidakMatang: (json['probTidakMatang'] as num?)?.toDouble() ?? 0.0,
      probSetengahMatang:
          (json['probSetengahMatang'] as num?)?.toDouble() ?? 0.0,
      probMatang: (json['probMatang'] as num?)?.toDouble() ?? 0.0,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
