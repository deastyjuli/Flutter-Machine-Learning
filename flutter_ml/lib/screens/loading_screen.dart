import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import '../models/detection_result.dart';
import '../services/classifier_service.dart';
import '../theme/app_theme.dart';

class LoadingScreen extends StatefulWidget {
  final XFile imageFile;
  final ValueChanged<DetectionResult> onCompleted;
  final ValueChanged<String> onError;

  const LoadingScreen({
    super.key,
    required this.imageFile,
    required this.onCompleted,
    required this.onError,
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  final ClassifierService _classifierService = ClassifierService();
  int _activeStep = 0;
  double _progress = 0.25;
  String _statusLabel = 'Mengunggah citra buah kopi...';

  @override
  void initState() {
    super.initState();
    _runClassification();
  }

  Future<void> _runClassification() async {
    try {
      final result = await _classifierService.analyzeImage(
        imageFile: widget.imageFile,
        onProgress: (step, prog, status) {
          if (!mounted) return;
          setState(() {
            _activeStep = step;
            _progress = prog;
            _statusLabel = status;
          });
        },
      );
      if (mounted) {
        widget.onCompleted(result);
      }
    } catch (e) {
      if (mounted) {
        widget.onError('Terjadi kesalahan saat menganalisis citra: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final percentText = '${(_progress * 100).round()}%';

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Indikator Lingkaran + Ikon Biji Kopi
              SizedBox(
                width: 118,
                height: 118,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 112,
                      height: 112,
                      child: CircularProgressIndicator(
                        value: _progress,
                        strokeWidth: 8,
                        backgroundColor: AppColors.surfaceSoft,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.halfRipeAmber,
                        ),
                      ),
                    ),
                    Container(
                      width: 66,
                      height: 66,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.spa_rounded,
                        color: AppColors.espresso,
                        size: 34,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Sedang Menganalisis...',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.espresso,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Memproses tingkat kematangan buah kopi',
                style: TextStyle(
                  fontSize: 14.5,
                  color: AppColors.espressoMuted,
                ),
              ),

              const SizedBox(height: 22),

              // Kartu Tahapan Ekstraksi Fitur & Klasifikasi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _StepRow(
                      text: 'Citra buah berhasil diunggah',
                      state: _activeStep > 0
                          ? _StepState.done
                          : _StepState.inProgress,
                    ),
                    const SizedBox(height: 14),
                    _StepRow(
                      text: 'Ekstraksi 43 Fitur (HSV, Lab, GLCM)...',
                      state: _activeStep > 1
                          ? _StepState.done
                          : (_activeStep == 1
                                ? _StepState.inProgress
                                : _StepState.pending),
                    ),
                    const SizedBox(height: 14),
                    _StepRow(
                      text: 'Klasifikasi Random Forest...',
                      state: _activeStep > 2
                          ? _StepState.done
                          : (_activeStep == 2
                                ? _StepState.inProgress
                                : _StepState.pending),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Bar Progres Persentase
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _statusLabel,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.espresso,
                      ),
                    ),
                  ),
                  Text(
                    percentText,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.espresso,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 10,
                  backgroundColor: AppColors.surfaceSoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.halfRipeAmber,
                  ),
                ),
              ),

              const SizedBox(height: 14),
              const Text(
                'Mohon tunggu sebentar, sistem sedang memproses data.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.espressoMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _StepState { done, inProgress, pending }

class _StepRow extends StatelessWidget {
  final String text;
  final _StepState state;

  const _StepRow({required this.text, required this.state});

  @override
  Widget build(BuildContext context) {
    Widget leading;
    if (state == _StepState.done) {
      leading = const Icon(
        Icons.check_rounded,
        color: Color(0xFF3E8E41),
        size: 20,
      );
    } else if (state == _StepState.inProgress) {
      leading = const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2.3,
          color: AppColors.espresso,
        ),
      );
    } else {
      leading = Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderTan, width: 2),
        ),
      );
    }

    return Row(
      children: [
        leading,
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: state == _StepState.pending
                  ? FontWeight.w500
                  : FontWeight.w600,
              color: AppColors.espresso,
            ),
          ),
        ),
      ],
    );
  }
}
