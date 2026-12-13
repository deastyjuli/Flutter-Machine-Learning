import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Logo utama Cherrify (3 biji kopi berwarna di dalam lingkaran daun)
class CherrifyLogo extends StatelessWidget {
  final double size;
  const CherrifyLogo({super.key, this.size = 160});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFCECD9),
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      child: CustomPaint(painter: _CherrifyLogoPainter()),
    );
  }
}

class _CherrifyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;

    final brownStroke = Paint()
      ..color = AppColors.espresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.032
      ..strokeCap = StrokeCap.round;

    final brownFill = Paint()
      ..color = AppColors.espresso
      ..style = PaintingStyle.fill;

    // Lingkaran utama terbuka di kanan atas
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -0.35, 5.55, false, brownStroke);

    // Daun penopang di bagian bawah
    final leafBase = Path()
      ..moveTo(center.dx - radius * 0.88, center.dy + radius * 0.25)
      ..quadraticBezierTo(
        center.dx,
        center.dy + radius * 0.48,
        center.dx + radius * 0.92,
        center.dy - radius * 0.15,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.85,
        center.dy + radius * 0.95,
        center.dx - radius * 0.1,
        center.dy + radius * 0.98,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.65,
        center.dy + radius * 0.82,
        center.dx - radius * 0.88,
        center.dy + radius * 0.25,
      )
      ..close();
    canvas.drawPath(leafBase, brownFill);

    // Tunas daun di kanan atas
    final sprout = Path()
      ..moveTo(center.dx + radius * 0.86, center.dy - radius * 0.15)
      ..quadraticBezierTo(
        center.dx + radius * 0.85,
        center.dy - radius * 0.58,
        center.dx + radius * 1.18,
        center.dy - radius * 0.62,
      )
      ..quadraticBezierTo(
        center.dx + radius * 1.18,
        center.dy - radius * 0.24,
        center.dx + radius * 0.86,
        center.dy - radius * 0.15,
      )
      ..close();
    canvas.drawPath(sprout, brownFill);

    // Tiga biji kopi (Hijau, Kuning-Oranye, Merah)
    _drawBean(
      canvas,
      Offset(center.dx - radius * 0.50, center.dy + radius * 0.02),
      size.width * 0.145,
      size.height * 0.21,
      -0.12,
      AppColors.unripeGreen,
    );
    _drawBean(
      canvas,
      Offset(center.dx - radius * 0.02, center.dy - radius * 0.03),
      size.width * 0.155,
      size.height * 0.22,
      0.02,
      AppColors.halfRipeAmber,
    );
    _drawBean(
      canvas,
      Offset(center.dx + radius * 0.46, center.dy - radius * 0.05),
      size.width * 0.16,
      size.height * 0.23,
      0.14,
      AppColors.ripeRed,
    );
  }

  void _drawBean(
    Canvas canvas,
    Offset pos,
    double w,
    double h,
    double angle,
    Color color,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    final beanPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final oval = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    canvas.drawOval(oval, beanPaint);

    // Garis belahan tengah biji kopi
    final creasePaint = Paint()
      ..color = const Color(0x553E2314)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round;

    final crease = Path()
      ..moveTo(0, -h * 0.34)
      ..quadraticBezierTo(-w * 0.14, 0, w * 0.06, h * 0.34);
    canvas.drawPath(crease, creasePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ikon biji kopi tunggal untuk kartu Kategori Kematangan
class CoffeeCherryIcon extends StatelessWidget {
  final Color color;
  final double size;

  const CoffeeCherryIcon({super.key, required this.color, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CoffeeCherryIconPainter(color: color)),
    );
  }
}

class _CoffeeCherryIconPainter extends CustomPainter {
  final Color color;
  _CoffeeCherryIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = AppColors.espresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    // Tangkai & daun kecil di kanan atas
    canvas.drawLine(
      Offset(size.width * 0.56, size.height * 0.28),
      Offset(size.width * 0.56, size.height * 0.14),
      strokePaint,
    );

    final leafPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final leafPath = Path()
      ..moveTo(size.width * 0.56, size.height * 0.24)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.12,
        size.width * 0.86,
        size.height * 0.18,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.32,
        size.width * 0.56,
        size.height * 0.24,
      )
      ..close();
    canvas.drawPath(leafPath, leafPaint);
    canvas.drawPath(leafPath, strokePaint);

    // Buah kopi miring
    canvas.save();
    canvas.translate(size.width * 0.45, size.height * 0.62);
    canvas.rotate(math.pi / 6);

    final bodyRect = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * 0.44,
      height: size.height * 0.58,
    );
    canvas.drawOval(bodyRect, leafPaint);
    canvas.drawOval(bodyRect, strokePaint);

    // Garis tengah biji
    final crease = Path()
      ..moveTo(0, -size.height * 0.20)
      ..quadraticBezierTo(-3, 0, 2, size.height * 0.20);
    canvas.drawPath(crease, strokePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CoffeeCherryIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Bottom Navigation Bar konsisten di seluruh layar utama
class CherrifyBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CherrifyBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.borderTan, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_rounded,
                  outlinedIcon: Icons.home_outlined,
                  label: 'Beranda',
                  isSelected: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.history_rounded,
                  outlinedIcon: Icons.history_rounded,
                  label: 'Riwayat',
                  isSelected: currentIndex == 1,
                  onTap: () => onTap(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData outlinedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.outlinedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.navPillBg : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isSelected ? icon : outlinedIcon,
              color: isSelected ? AppColors.espresso : AppColors.espressoMuted,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.espresso : AppColors.espressoMuted,
            ),
          ),
        ],
      ),
    );
  }
}
