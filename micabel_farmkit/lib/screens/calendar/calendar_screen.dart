import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/crops_data.dart';
import '../../models/saved_crop.dart';
import '../../theme/app_theme.dart';
import 'crop_schedule_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String _selectedRegion = kRegions[1]; // Middle Belt default
  late int _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now().month;
  }

  // ── Hive box ─────────────────────────────────────────────────
  Box<SavedCrop> get _box => Hive.box<SavedCrop>('saved_crops');

  bool _isSaved(String cropId) =>
      _box.values.any((sc) => sc.cropId == cropId);

  Future<void> _toggleSave(CropInfo crop) async {
    final existing = _box.values.cast<SavedCrop?>().firstWhere(
          (sc) => sc?.cropId == crop.id,
          orElse: () => null,
        );

    if (existing != null) {
      await existing.delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${crop.name} removed from your farm.')),
        );
      }
    } else {
      await _showSaveCropDialog(crop);
    }
    setState(() {});
  }

  Future<void> _showSaveCropDialog(CropInfo crop) async {
    int chosenMonth = _selectedMonth;
    int chosenYear = DateTime.now().year;
    final now = DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDlgState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Add ${crop.name} to My Farm',
                style: AppTheme.headingMedium),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('When do you plan to plant?',
                    style: AppTheme.bodyMedium),
                const SizedBox(height: 16),
                // Month dropdown
                DropdownButtonFormField<int>(
                  value: chosenMonth,
                  decoration: const InputDecoration(labelText: 'Planting month'),
                  items: List.generate(12, (i) {
                    final m = i + 1;
                    return DropdownMenuItem(
                      value: m,
                      child: Text(kMonthNames[m]),
                    );
                  }),
                  onChanged: (v) {
                    if (v != null) setDlgState(() => chosenMonth = v);
                  },
                ),
                const SizedBox(height: 12),
                // Year dropdown (current and next year)
                DropdownButtonFormField<int>(
                  value: chosenYear,
                  decoration: const InputDecoration(labelText: 'Planting year'),
                  items: [now.year, now.year + 1]
                      .map((y) => DropdownMenuItem(
                            value: y,
                            child: Text(y.toString()),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlgState(() => chosenYear = v);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final sc = SavedCrop(
                    cropId: crop.id,
                    region: _selectedRegion,
                    plantingMonth: chosenMonth,
                    plantingYear: chosenYear,
                    savedAt: DateTime.now(),
                  );
                  await _box.add(sc);
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('${crop.name} added to your farm plan!')),
                    );
                  }
                },
                child: const Text('Save to My Farm'),
              ),
            ],
          );
        });
      },
    );
  }

  void _openSchedule(SavedCrop sc) {
    final crop = cropById(sc.cropId);
    if (crop == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CropScheduleScreen(savedCrop: sc, crop: crop),
      ),
    );
  }

  // ── Derived data ──────────────────────────────────────────────
  List<CropInfo> get _cropsThisMonth =>
      cropsForRegionMonth(_selectedRegion, _selectedMonth);

  List<SavedCrop> get _savedCrops => _box.values.toList()
    ..sort((a, b) => b.savedAt.compareTo(a.savedAt));

  // ── UI helpers ────────────────────────────────────────────────
  Widget _buildRegionChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: kRegions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final r = kRegions[i];
          final selected = r == _selectedRegion;
          return ChoiceChip(
            label: Text(r),
            selected: selected,
            onSelected: (_) => setState(() => _selectedRegion = r),
          );
        },
      ),
    );
  }

  Widget _buildMonthSelector() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 12,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final m = i + 1;
          final selected = m == _selectedMonth;
          return GestureDetector(
            onTap: () => setState(() => _selectedMonth = m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 48,
              height: 52,
              decoration: BoxDecoration(
                color: selected ? AppTheme.forest : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppTheme.forest : AppTheme.border,
                ),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    kMonthShort[m],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: selected ? AppTheme.cream : AppTheme.mid,
                    ),
                  ),
                  Text(
                    m.toString(),
                    style: TextStyle(
                      fontSize: 10,
                      color: selected ? AppTheme.mint : AppTheme.lightText,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCropRow(CropInfo crop) {
    final saved = _isSaved(crop.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.cream,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(crop.emoji, style: const TextStyle(fontSize: 22)),
        ),
        title: Text(crop.name, style: AppTheme.headingSmall),
        subtitle: Text(
          '${crop.daysToMaturity} days · ${crop.yieldPerHectare} t/ha · ${crop.category}',
          style: AppTheme.bodySmall,
        ),
        trailing: GestureDetector(
          onTap: () => _toggleSave(crop),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: saved ? AppTheme.forest : Colors.transparent,
              border: Border.all(
                color: saved ? AppTheme.forest : AppTheme.border,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(
              saved ? Icons.check : Icons.add,
              size: 18,
              color: saved ? AppTheme.cream : AppTheme.mid,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSavedCropRow(SavedCrop sc) {
    final crop = cropById(sc.cropId);
    if (crop == null) return const SizedBox.shrink();

    final plantingDate = sc.plantingDate;
    final harvestDate =
        plantingDate.add(Duration(days: crop.daysToMaturity));
    final now = DateTime.now();
    final total = crop.daysToMaturity;
    final elapsed = now.difference(plantingDate).inDays.clamp(0, total);
    final progress = elapsed / total;

    String phase;
    Color phaseColor;
    if (progress <= 0) {
      phase = 'Not yet planted';
      phaseColor = AppTheme.lightText;
    } else if (progress < 0.2) {
      phase = 'Germination';
      phaseColor = Colors.orange;
    } else if (progress < 0.5) {
      phase = 'Vegetative growth';
      phaseColor = AppTheme.sage;
    } else if (progress < 0.8) {
      phase = 'Flowering / Fruiting';
      phaseColor = AppTheme.gold;
    } else if (progress < 1.0) {
      phase = 'Maturation';
      phaseColor = Colors.green;
    } else {
      phase = 'Ready for harvest!';
      phaseColor = AppTheme.forest;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _openSchedule(sc),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(crop.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(crop.name, style: AppTheme.headingSmall),
                        Text(sc.region, style: AppTheme.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: phaseColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      phase,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: phaseColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: AppTheme.cream,
                  color: phaseColor,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Planted: ${kMonthShort[plantingDate.month]} ${plantingDate.year}',
                    style: AppTheme.bodySmall,
                  ),
                  Text(
                    'Harvest: ${kMonthShort[harvestDate.month]} ${harvestDate.year}',
                    style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.forest,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        slivers: [
          // ── App bar ─────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 110,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              title: const Text('Crop Calendar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.cream)),
              background: Container(color: AppTheme.forest),
            ),
          ),

          // ── Region selector ──────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Your Region', style: AppTheme.label),
                  ),
                  const SizedBox(height: 8),
                  _buildRegionChips(),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      kRegionDescriptions[_selectedRegion] ?? '',
                      style: AppTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Month selector ───────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Select Month', style: AppTheme.label),
                  ),
                  const SizedBox(height: 8),
                  _buildMonthSelector(),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          const SliverToBoxAdapter(child: Divider()),

          // ── Crops to plant this month ────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Plant in ${kMonthNames[_selectedMonth]}',
                            style: AppTheme.headingMedium),
                        Text(
                          '${_cropsThisMonth.length} crop${_cropsThisMonth.length == 1 ? '' : 's'} for $_selectedRegion',
                          style: AppTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: _cropsThisMonth.isEmpty
                ? SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: AppTheme.surfaceDecoration,
                      child: Text(
                        'No crops recommended for planting in '
                        '${kMonthNames[_selectedMonth]} in $_selectedRegion. '
                        'Try a different month.',
                        style: AppTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _buildCropRow(_cropsThisMonth[i]),
                      childCount: _cropsThisMonth.length,
                    ),
                  ),
          ),

          // ── My saved farm plans ──────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: ValueListenableBuilder(
                valueListenable: _box.listenable(),
                builder: (_, __, ___) => Text(
                  'My Farm Plans (${_box.length})',
                  style: AppTheme.headingMedium,
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: ValueListenableBuilder(
              valueListenable: _box.listenable(),
              builder: (_, __, ___) {
                final saved = _savedCrops;
                if (saved.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: AppTheme.surfaceDecoration,
                      child: Text(
                        'Tap the + button next to a crop above to add it to your farm plan.',
                        style: AppTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _buildSavedCropRow(saved[i]),
                    childCount: saved.length,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
