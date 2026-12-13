import 'package:flutter/material.dart';
import 'package:flutter_ml/widgets/cherrify_image_view.dart';
import '../models/detection_result.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';

class ResultScreen extends StatefulWidget {
  final DetectionResult result;
  final VoidCallback onSavedToHistory;
  final VoidCallback onDetectAgain;

  const ResultScreen({
    super.key,
    required this.result,
    required this.onSavedToHistory,
    required this.onDetectAgain,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final HistoryService _historyService = HistoryService();
  bool _isSaved = false;
  bool _isSaving = false;

  Future<void> _handleSaveHistory() async {
    if (_isSaved || _isSaving) return;
    setState(() => _isSaving = true);

    await _historyService.saveResult(widget.result);

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isSaved = true;
    });
    widget.onSavedToHistory();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil deteksi berhasil disimpan ke Riwayat!'),
        backgroundColor: AppColors.espresso,
      ),
    );
  }

  void _openFullScreenPreview(String imagePath) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: CherrifyImageView(
                  imagePath: imagePath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: IconButton.filled(
                    onPressed: () => Navigator.pop(ctx),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final res = widget.result;
    final categoryColor = res.category.color;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
        child: Column(
          children: [
            // 1. Kartu Foto Citra Terdeteksi dengan Pill Header
            Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 14),
                  width: double.infinity,
                  height: 195,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderTan),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CherrifyImageView(
                          imagePath: res.imagePath,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: GestureDetector(
                            onTap: () => _openFullScreenPreview(res.imagePath),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.espresso,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.fullscreen_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderTan),
                  ),
                  child: const Text(
                    'Citra Terdeteksi',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.espresso,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 2. Kartu Hasil Klasifikasi & Distribusi Probabilitas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: categoryColor, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HASIL KLASIFIKASI',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.espressoMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        res.category.label,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: categoryColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: categoryColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${res.confidence.toStringAsFixed(2)}%',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    res.category.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.espressoMuted,
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(color: AppColors.borderTan, height: 1),
                  ),

                  const Text(
                    'Distribusi Probabilitas Kelas',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.espresso,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _ProbabilityBar(
                    label: 'Tidak Matang',
                    percentage: res.probTidakMatang,
                    color: AppColors.unripeGreen,
                  ),
                  const SizedBox(height: 10),
                  _ProbabilityBar(
                    label: 'Setengah Matang',
                    percentage: res.probSetengahMatang,
                    color: AppColors.halfRipeAmber,
                  ),
                  const SizedBox(height: 10),
                  _ProbabilityBar(
                    label: 'Matang',
                    percentage: res.probMatang,
                    color: AppColors.ripeRed,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 3. Tombol Simpan Riwayat
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaved ? null : _handleSaveHistory,
                icon: Icon(
                  _isSaved
                      ? Icons.check_circle_rounded
                      : Icons.download_rounded,
                  size: 20,
                ),
                label: Text(
                  _isSaved ? 'Tersimpan di Riwayat' : 'Simpan Riwayat',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isSaved
                      ? AppColors.unripeGreen
                      : AppColors.espresso,
                  disabledBackgroundColor: AppColors.unripeGreen,
                  disabledForegroundColor: Colors.white,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 4. Tombol Deteksi Lagi
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onDetectAgain,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Deteksi Lagi'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.cardWhite,
                  foregroundColor: AppColors.espresso,
                  side: const BorderSide(color: AppColors.espresso, width: 1.3),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProbabilityBar extends StatelessWidget {
  final String label;
  final double percentage;
  final Color color;

  const _ProbabilityBar({
    required this.label,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = (percentage / 100).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.espresso,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: normalized,
            minHeight: 8,
            backgroundColor: AppColors.surfaceSoft,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
