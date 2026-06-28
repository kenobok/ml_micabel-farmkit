import 'package:flutter/material.dart';

import '../../data/crops_data.dart';
import '../../models/saved_crop.dart';
import '../../theme/app_theme.dart';

class CropScheduleScreen extends StatelessWidget {
  const CropScheduleScreen({
    super.key,
    required this.savedCrop,
    required this.crop,
  });

  final SavedCrop savedCrop;
  final CropInfo crop;

  // ── Growth phases ────────────────────────────────────────────
  List<_Phase> _phases() {
    final d = crop.daysToMaturity;
    return [
      _Phase(
        name: 'Germination & Establishment',
        icon: Icons.spa_outlined,
        startDay: 0,
        endDay: (d * 0.20).round(),
        color: Colors.orange.shade300,
        tips: [
          'Keep soil moist but not waterlogged.',
          'Protect young seedlings from direct harsh sun.',
          'Watch for damping-off fungal disease.',
        ],
      ),
      _Phase(
        name: 'Vegetative Growth',
        icon: Icons.eco_outlined,
        startDay: (d * 0.20).round(),
        endDay: (d * 0.50).round(),
        color: AppTheme.sage,
        tips: [
          'Apply nitrogen-rich fertiliser to support leaf growth.',
          'Weed consistently — competition is most damaging now.',
          'Begin staking/trellising if the crop needs support.',
        ],
      ),
      _Phase(
        name: 'Flowering & Fruiting',
        icon: Icons.local_florist_outlined,
        startDay: (d * 0.50).round(),
        endDay: (d * 0.80).round(),
        color: AppTheme.gold,
        tips: [
          'Switch to potassium-rich fertiliser to improve fruit/tuber set.',
          'Ensure consistent watering — moisture stress drops flowers.',
          'Scout for pests daily during this critical phase.',
        ],
      ),
      _Phase(
        name: 'Maturation & Harvest Ready',
        icon: Icons.agriculture_outlined,
        startDay: (d * 0.80).round(),
        endDay: d,
        color: Colors.green.shade600,
        tips: [
          'Reduce or stop irrigation in the final 2 weeks.',
          'Watch for signs of crop maturity specific to this crop.',
          'Prepare storage or market arrangements in advance.',
        ],
      ),
    ];
  }

  int get _daysElapsed =>
      DateTime.now().difference(savedCrop.plantingDate).inDays;

  int get _currentPhaseIndex {
    final elapsed = _daysElapsed;
    final phases = _phases();
    for (int i = 0; i < phases.length; i++) {
      if (elapsed < phases[i].endDay) return i;
    }
    return phases.length; // past harvest
  }

  Widget _buildProgressHeader() {
    final elapsed = _daysElapsed;
    final total = crop.daysToMaturity;
    final progress = (elapsed / total).clamp(0.0, 1.0);
    final plantDate = savedCrop.plantingDate;
    final harvestDate = plantDate.add(Duration(days: total));
    final isPast = elapsed >= total;
    final isFuture = elapsed < 0;

    String statusText;
    if (isFuture) {
      statusText =
          'Planting in ${(-elapsed)} day${(-elapsed) == 1 ? '' : 's'}';
    } else if (isPast) {
      statusText = '🎉 Harvest time! (${elapsed - total} days past estimate)';
    } else {
      statusText = 'Day $elapsed of $total · ${total - elapsed} days to harvest';
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.forest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(crop.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      crop.name,
                      style: const TextStyle(
                        color: AppTheme.cream,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      savedCrop.region,
                      style: const TextStyle(
                          color: AppTheme.mint, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.15),
              color: isPast ? Colors.green : AppTheme.gold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            statusText,
            style: const TextStyle(
                color: AppTheme.cream,
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Planted: ${kMonthShort[plantDate.month]} ${plantDate.year}',
                style: const TextStyle(
                    color: AppTheme.mint, fontSize: 12),
              ),
              Text(
                'Harvest: ${kMonthShort[harvestDate.month]} ${harvestDate.year}',
                style: const TextStyle(
                    color: AppTheme.goldLight, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseTimeline() {
    final phases = _phases();
    final currentIdx = _currentPhaseIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text('Growth Phases', style: AppTheme.headingMedium),
        ),
        ...List.generate(phases.length, (i) {
          final phase = phases[i];
          final isActive = i == currentIdx;
          final isPast = i < currentIdx;
          final isFuture = i > currentIdx;

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timeline indicator
                Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isPast
                            ? AppTheme.mint
                            : isActive
                                ? phase.color
                                : AppTheme.cream,
                        border: Border.all(
                          color: isFuture ? AppTheme.border : phase.color,
                          width: isActive ? 2.5 : 1,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isPast ? Icons.check : phase.icon,
                        size: 18,
                        color: isPast
                            ? AppTheme.forest
                            : isActive
                                ? Colors.white
                                : AppTheme.lightText,
                      ),
                    ),
                    if (i < phases.length - 1)
                      Container(
                        width: 2,
                        height: 24,
                        color: isPast ? AppTheme.mint : AppTheme.border,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isActive
                          ? phase.color.withOpacity(0.08)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isActive ? phase.color : AppTheme.border,
                        width: isActive ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                phase.name,
                                style: AppTheme.headingSmall.copyWith(
                                  color: isFuture
                                      ? AppTheme.lightText
                                      : AppTheme.forest,
                                ),
                              ),
                            ),
                            if (isActive)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: phase.color,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: const Text(
                                  'NOW',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                          ],
                        ),
                        Text(
                          'Day ${phase.startDay} – ${phase.endDay}',
                          style: AppTheme.bodySmall,
                        ),
                        if (isActive || isPast) ...[
                          const SizedBox(height: 10),
                          ...phase.tips.map((tip) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text('• ',
                                        style: TextStyle(
                                            color: AppTheme.sage,
                                            fontWeight: FontWeight.w700,
                                            height: 1.6)),
                                    Expanded(
                                      child: Text(tip,
                                          style: AppTheme.bodySmall
                                              .copyWith(
                                                  color: AppTheme.mid)),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCropFacts() {
    final items = [
      _Fact('Soil type', crop.soilType, Icons.landscape_outlined),
      _Fact('Spacing', crop.spacing, Icons.grid_3x3),
      _Fact('Fertiliser', crop.fertiliser, Icons.science_outlined),
      _Fact('Water needs', crop.waterNeeds, Icons.water_drop_outlined),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text('Crop Facts', style: AppTheme.headingMedium),
        ),
        ...items.map(
          (f) => Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.cardDecoration,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.cream,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(f.icon, size: 18, color: AppTheme.forest),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.label, style: AppTheme.label),
                      const SizedBox(height: 2),
                      Text(f.value, style: AppTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommonPests() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text('Watch Out For', style: AppTheme.headingMedium),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.cardDecoration,
          child: Column(
            children: crop.commonPests
                .map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.bug_report_outlined,
                            size: 16, color: AppTheme.earth),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(p, style: AppTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      appBar: AppBar(
        title: Text(crop.name),
        backgroundColor: AppTheme.forest,
        iconTheme: const IconThemeData(color: AppTheme.cream),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProgressHeader(),
            _buildPhaseTimeline(),
            const SizedBox(height: 8),
            _buildCropFacts(),
            const SizedBox(height: 16),
            _buildCommonPests(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _Phase {
  final String name;
  final IconData icon;
  final int startDay;
  final int endDay;
  final Color color;
  final List<String> tips;

  const _Phase({
    required this.name,
    required this.icon,
    required this.startDay,
    required this.endDay,
    required this.color,
    required this.tips,
  });
}

class _Fact {
  final String label;
  final String value;
  final IconData icon;

  const _Fact(this.label, this.value, this.icon);
}
