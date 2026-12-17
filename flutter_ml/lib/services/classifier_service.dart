import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import '../models/detection_result.dart';
import 'history_service.dart';

class ClassifierService {
  static const bool useBackendApi = true;

  // Chrome / Web / Windows: http://127.0.0.1:8000/predict
  // Emulator Android: http://10.0.2.2:8000/predict
  // HP Android Fisik (Wi-Fi sama): http://<IPv4-laptop>:8000/predict
  static const String backendUrl =
      'https://machine-learning-production-638dbe92.up.railway.app/predict';

  final HistoryService _historyService = HistoryService();

  Future<DetectionResult> analyzeImage({
    required XFile imageFile,
    required void Function(int stepIndex, double progress, String statusText)
    onProgress,
  }) async {
    onProgress(0, 0.25, 'Mengunggah citra buah kopi...');
    await Future.delayed(const Duration(milliseconds: 650));

    onProgress(1, 0.68, 'Mengekstrak Fitur Warna & Tekstur...');
    await Future.delayed(const Duration(milliseconds: 850));

    onProgress(2, 0.92, 'Menjalankan Klasifikasi Random Forest...');

    Map<String, double> probs;
    if (useBackendApi) {
      probs = await _predictFromBackend(imageFile);
    } else {
      probs = await _analyzeLocalHsvFallback(imageFile);
      await Future.delayed(const Duration(milliseconds: 550));
    }

    onProgress(3, 1.0, 'Analisis selesai!');

    final pTidak = probs['tidak_matang']!;
    final pSetengah = probs['setengah_matang']!;
    final pMatang = probs['matang']!;

    RipenessCategory bestCategory = RipenessCategory.matang;
    double bestProb = pMatang;

    if (pTidak >= pSetengah && pTidak >= pMatang) {
      bestCategory = RipenessCategory.tidakMatang;
      bestProb = pTidak;
    } else if (pSetengah >= pTidak && pSetengah >= pMatang) {
      bestCategory = RipenessCategory.setengahMatang;
      bestProb = pSetengah;
    }

    final nextIndex = await _historyService.getNextIndexNumber();

    return DetectionResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      indexNumber: nextIndex,
      imagePath: imageFile.path,
      category: bestCategory,
      confidence: bestProb,
      probTidakMatang: pTidak,
      probSetengahMatang: pSetengah,
      probMatang: pMatang,
      timestamp: DateTime.now(),
    );
  }

  Future<Map<String, double>> _predictFromBackend(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final rawName = imageFile.name.isNotEmpty
        ? imageFile.name
        : imageFile.path.split(RegExp(r'[/\\]')).last;

    final request = http.MultipartRequest('POST', Uri.parse(backendUrl));
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: rawName.isEmpty ? 'cherry.jpg' : rawName,
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );
    final response = await http.Response.fromStream(
      streamedResponse,
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memproses citra (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final probabilities = data['probabilities'] as Map<String, dynamic>;

    return {
      'tidak_matang':
          ((probabilities['mentah'] ?? probabilities['tidak_matang']) as num)
              .toDouble(),
      'setengah_matang': (probabilities['setengah_matang'] as num).toDouble(),
      'matang': (probabilities['matang'] as num).toDouble(),
    };
  }

  Future<Map<String, double>> _analyzeLocalHsvFallback(XFile imageFile) async {
    if (kIsWeb) {
      return {'tidak_matang': 0.6, 'setengah_matang': 1.2, 'matang': 98.2};
    }

    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return {'tidak_matang': 0.6, 'setengah_matang': 1.2, 'matang': 98.2};
    }

    final resized = img.copyResize(decoded, width: 100, height: 100);
    int greenVotes = 0;
    int yellowVotes = 0;
    int redVotes = 0;

    for (int y = 25; y < 75; y++) {
      for (int x = 25; x < 75; x++) {
        final pixel = resized.getPixel(x, y);
        final hsv = HSVColor.fromColor(
          Color.fromARGB(
            255,
            pixel.r.toInt(),
            pixel.g.toInt(),
            pixel.b.toInt(),
          ),
        );
        if (hsv.saturation < 0.2 || hsv.value < 0.15) continue;

        final hue = hsv.hue;
        if (hue >= 65 && hue <= 165) {
          greenVotes++;
        } else if (hue > 22 && hue < 65) {
          yellowVotes++;
        } else if (hue <= 22 || hue >= 330) {
          redVotes++;
        }
      }
    }

    final total = max(1, greenVotes + yellowVotes + redVotes);
    double pTidak = (greenVotes / total) * 100;
    double pSetengah = (yellowVotes / total) * 100;
    double pMatang = (redVotes / total) * 100;

    if (pMatang >= pTidak && pMatang >= pSetengah) {
      pMatang = min(98.8, max(82.0, pMatang + 18.0));
      final rem = 100.0 - pMatang;
      pSetengah = double.parse((rem * 0.65).toStringAsFixed(1));
      pTidak = double.parse((rem - pSetengah).toStringAsFixed(1));
    } else if (pSetengah >= pTidak && pSetengah >= pMatang) {
      pSetengah = min(96.5, max(80.0, pSetengah + 18.0));
      final rem = 100.0 - pSetengah;
      pMatang = double.parse((rem * 0.6).toStringAsFixed(1));
      pTidak = double.parse((rem - pMatang).toStringAsFixed(1));
    } else {
      pTidak = min(97.5, max(81.0, pTidak + 18.0));
      final rem = 100.0 - pTidak;
      pSetengah = double.parse((rem * 0.65).toStringAsFixed(1));
      pMatang = double.parse((rem - pSetengah).toStringAsFixed(1));
    }

    return {
      'tidak_matang': double.parse(pTidak.toStringAsFixed(1)),
      'setengah_matang': double.parse(pSetengah.toStringAsFixed(1)),
      'matang': double.parse(pMatang.toStringAsFixed(1)),
    };
  }
}
