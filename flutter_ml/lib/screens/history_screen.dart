import 'package:flutter/material.dart';
import 'package:flutter_ml/widgets/cherrify_image_view.dart';
import '../models/detection_result.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  final ValueChanged<DetectionResult> onSelectHistoryItem;

  const HistoryScreen({super.key, required this.onSelectHistoryItem});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryService _historyService = HistoryService();
  List<DetectionResult> _allItems = [];
  String _selectedFilter = 'Semua'; // Semua, Matang, Setengah, Tidak Matang
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final items = await _historyService.getHistory();
    if (!mounted) return;
    setState(() {
      _allItems = items;
      _isLoading = false;
    });
  }

  Future<void> _deleteSingleItem(DetectionResult item) async {
    final numLabel = item.indexNumber.toString().padLeft(3, '0');
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Riwayat?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.espresso,
          ),
        ),
        content: Text(
          'Riwayat deteksi Buah Kopi #$numLabel akan dihapus secara permanen.',
          style: const TextStyle(color: AppColors.espressoMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.espressoMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ripeRed,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _historyService.deleteResult(item.id);
    await _loadHistory();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Buah Kopi #$numLabel dihapus dari riwayat.'),
        backgroundColor: AppColors.espresso,
      ),
    );
  }

  Future<void> _clearAllHistory() async {
    if (_allItems.isEmpty) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Semua Riwayat?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.espresso,
          ),
        ),
        content: Text(
          'Seluruh ${_allItems.length} data riwayat deteksi akan dihapus secara permanen.',
          style: const TextStyle(color: AppColors.espressoMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.espressoMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ripeRed,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    for (final item in List<DetectionResult>.from(_allItems)) {
      await _historyService.deleteResult(item.id);
    }
    await _loadHistory();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua riwayat deteksi berhasil dihapus.'),
        backgroundColor: AppColors.espresso,
      ),
    );
  }

  List<DetectionResult> get _filteredItems {
    if (_selectedFilter == 'Semua') return _allItems;
    if (_selectedFilter == 'Matang') {
      return _allItems
          .where((e) => e.category == RipenessCategory.matang)
          .toList();
    }
    if (_selectedFilter == 'Setengah') {
      return _allItems
          .where((e) => e.category == RipenessCategory.setengahMatang)
          .toList();
    }
    return _allItems
        .where((e) => e.category == RipenessCategory.tidakMatang)
        .toList();
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(dt.year, dt.month, dt.day);

    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');

    if (target == today) return 'Hari ini, $hh:$mm WIB';
    if (target == yesterday) return 'Kemarin, $hh:$mm WIB';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final dd = dt.day.toString().padLeft(2, '0');
    return '$dd ${months[dt.month - 1]} ${dt.year}, $hh:$mm WIB';
  }

  @override
  Widget build(BuildContext context) {
    final displayed = _filteredItems;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Halaman + Ikon Hapus Semua Riwayat
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Riwayat Deteksi',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.espresso,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Total: ${_allItems.length} Buah Teranalisis',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.espressoMuted,
                      ),
                    ),
                  ],
                ),
                if (_allItems.isNotEmpty)
                  IconButton(
                    onPressed: _clearAllHistory,
                    tooltip: 'Hapus semua riwayat',
                    icon: const Icon(
                      Icons.delete_sweep_rounded,
                      color: AppColors.ripeRed,
                      size: 26,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            // 4 Filter Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipPill(
                    label: 'Semua',
                    activeColor: AppColors.espresso,
                    isSelected: _selectedFilter == 'Semua',
                    onTap: () => setState(() => _selectedFilter = 'Semua'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: 'Matang',
                    activeColor: AppColors.ripeRed,
                    isSelected: _selectedFilter == 'Matang',
                    onTap: () => setState(() => _selectedFilter = 'Matang'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: 'Setengah',
                    activeColor: AppColors.halfRipeAmber,
                    isSelected: _selectedFilter == 'Setengah',
                    onTap: () => setState(() => _selectedFilter = 'Setengah'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: 'Tidak Matang',
                    activeColor: AppColors.unripeGreen,
                    isSelected: _selectedFilter == 'Tidak Matang',
                    onTap: () =>
                        setState(() => _selectedFilter = 'Tidak Matang'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Daftar Riwayat
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.espresso,
                      ),
                    )
                  : displayed.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada riwayat deteksi tersimpan.',
                            style: TextStyle(
                              fontSize: 14.5,
                              color: AppColors.espressoMuted,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: displayed.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final item = displayed[idx];
                            final badgeColor = item.category.color;
                            final numLabel =
                                item.indexNumber.toString().padLeft(3, '0');

                            return Dismissible(
                              key: ValueKey(item.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: AppColors.ripeRed,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (_) async {
                                await _historyService.deleteResult(item.id);
                                _loadHistory();
                              },
                              child: InkWell(
                                onTap: () => widget.onSelectHistoryItem(item),
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardWhite,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: AppColors.borderTan,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: SizedBox(
                                          width: 54,
                                          height: 54,
                                          child: CherrifyImageView(
                                            imagePath: item.imagePath,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _formatDateTime(item.timestamp),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.espressoMuted,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Buah Kopi #$numLabel',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.espresso,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: badgeColor,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '${item.category.label} • ${item.confidence.toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _deleteSingleItem(item),
                                        tooltip: 'Hapus riwayat',
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppColors.ripeRed,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final Color activeColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.activeColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : AppColors.cardWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: activeColor, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : activeColor,
          ),
        ),
      ),
    );
  }
}
