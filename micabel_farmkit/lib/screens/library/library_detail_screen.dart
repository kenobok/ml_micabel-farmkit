import 'package:flutter/material.dart';

import '../../data/crops_data.dart';
import '../../theme/app_theme.dart';

class LibraryDetailScreen extends StatelessWidget {
  const LibraryDetailScreen({super.key, required this.crop});

  final CropInfo crop;

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Text(text, style: AppTheme.headingMedium),
      );

  Widget _infoCard(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
            child: Icon(icon, size: 18, color: AppTheme.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTheme.label),
                const SizedBox(height: 3),
                Text(value, style: AppTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Planting calendar per region ─────────────────────────────
  Widget _plantingCalendar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...kRegions.map((region) {
            final months = crop.monthsForRegion(region);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(region,
                      style: AppTheme.headingSmall
                          .copyWith(fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: List.generate(12, (i) {
                      final m = i + 1;
                      final isPlanting = months.contains(m);
                      return Container(
                        width: 36,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isPlanting
                              ? AppTheme.forest
                              : AppTheme.cream,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isPlanting
                                ? AppTheme.forest
                                : AppTheme.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          kMonthShort[m],
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: isPlanting
                                ? AppTheme.cream
                                : AppTheme.lightText,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            );
          }),
          Row(
            children: [
              _legend(AppTheme.forest, AppTheme.cream, 'Plant'),
              const SizedBox(width: 12),
              _legend(AppTheme.cream, AppTheme.lightText, 'Off-season'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color bg, Color text, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 14,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: AppTheme.border),
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                fontSize: 11, color: AppTheme.mid)),
      ],
    );
  }

  Widget _careSteps() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: List.generate(crop.careSteps.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.forest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: AppTheme.cream,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    crop.careSteps[i],
                    style: AppTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _pestList() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: crop.commonPests.map((p) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.bug_report_outlined,
                    size: 18, color: AppTheme.earth),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(p, style: AppTheme.bodyMedium),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        slivers: [
          // ── Hero app bar ────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 180,
            backgroundColor: AppTheme.forest,
            iconTheme: const IconThemeData(color: AppTheme.cream),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  const EdgeInsets.symmetric(horizontal: 60, vertical: 14),
              title: Text(
                crop.name,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.cream),
              ),
              background: Container(
                color: AppTheme.forest,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    Text(crop.emoji,
                        style: const TextStyle(fontSize: 60)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.gold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        crop.category,
                        style: const TextStyle(
                            color: AppTheme.goldLight, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Content ─────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick stats row
                  Row(
                    children: [
                      _quickStat(
                          '⏱', '${crop.daysToMaturity} days', 'Maturity'),
                      const SizedBox(width: 10),
                      _quickStat(
                          '📦',
                          '${crop.yieldPerHectare} t/ha',
                          'Avg yield'),
                      const SizedBox(width: 10),
                      _quickStat('💧', crop.waterNeeds.split('.').first,
                          'Water'),
                    ],
                  ),

                  _sectionTitle('About this Crop'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration,
                    child: Text(crop.description,
                        style: AppTheme.bodyMedium),
                  ),

                  _sectionTitle('Planting Calendar'),
                  _plantingCalendar(),

                  _sectionTitle('Agronomic Requirements'),
                  _infoCard('Soil type', crop.soilType,
                      Icons.landscape_outlined),
                  _infoCard('Spacing', crop.spacing,
                      Icons.grid_3x3),
                  _infoCard('Fertiliser', crop.fertiliser,
                      Icons.science_outlined),
                  _infoCard('Water needs', crop.waterNeeds,
                      Icons.water_drop_outlined),

                  _sectionTitle('Step-by-Step Care Guide'),
                  _careSteps(),

                  _sectionTitle('Common Pests & Diseases'),
                  _pestList(),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStat(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: AppTheme.surfaceDecoration,
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.forest),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(label,
                style: AppTheme.bodySmall.copyWith(fontSize: 10),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
