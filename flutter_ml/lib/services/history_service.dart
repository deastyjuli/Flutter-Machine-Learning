import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/detection_result.dart';

class HistoryService {
  static const String _storageKey = 'cherrify_detection_history_v1';

  Future<List<DetectionResult>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? [];
    final items = rawList
        .map((item) => DetectionResult.fromJson(jsonDecode(item)))
        .toList();
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  Future<int> getNextIndexNumber() async {
    final existing = await getHistory();
    if (existing.isEmpty) return 1;
    final maxNum = existing
        .map((e) => e.indexNumber)
        .reduce((curr, next) => curr > next ? curr : next);
    return maxNum + 1;
  }

  Future<DetectionResult> saveResult(DetectionResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final currentList = await getHistory();

    // Salin gambar ke direktori permanen aplikasi agar tidak terhapus cache
    String savedImagePath = result.imagePath;
    final sourceFile = File(result.imagePath);
    if (await sourceFile.exists()) {
      final appDir = await getApplicationDocumentsDirectory();
      final historyDir = Directory(p.join(appDir.path, 'saved_cherries'));
      if (!await historyDir.exists()) {
        await historyDir.create(recursive: true);
      }
      final fileName = 'cherry_${result.id}${p.extension(result.imagePath)}';
      final destFile = await sourceFile.copy(p.join(historyDir.path, fileName));
      savedImagePath = destFile.path;
    }

    final finalResult = DetectionResult(
      id: result.id,
      indexNumber: result.indexNumber,
      imagePath: savedImagePath,
      category: result.category,
      confidence: result.confidence,
      probTidakMatang: result.probTidakMatang,
      probSetengahMatang: result.probSetengahMatang,
      probMatang: result.probMatang,
      timestamp: result.timestamp,
    );

    currentList.insert(0, finalResult);
    final encoded = currentList.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
    return finalResult;
  }

  Future<void> deleteResult(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final currentList = await getHistory();
    currentList.removeWhere((item) => item.id == id);
    final encoded = currentList.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }
}
