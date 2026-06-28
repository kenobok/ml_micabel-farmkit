import 'package:flutter/material.dart';

import '../../data/crops_data.dart';
import '../../theme/app_theme.dart';
import 'library_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() => _query = _searchCtrl.text.toLowerCase().trim());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<CropInfo> get _filtered {
    return kCrops.where((c) {
      final matchQuery = _query.isEmpty ||
          c.name.toLowerCase().contains(_query) ||
          c.category.toLowerCase().contains(_query) ||
          c.description.toLowerCase().contains(_query);
      final matchCat =
          _selectedCategory == null || c.category == _selectedCategory;
      return matchQuery && matchCat;
    }).toList();
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchCtrl,
      decoration: InputDecoration(
        hintText: 'Search crops…',
        prefixIcon: const Icon(Icons.search, color: AppTheme.lightText),
        suffixIcon: _query.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close, size: 18, color: AppTheme.lightText),
                onPressed: () {
                  _searchCtrl.clear();
                  FocusScope.of(context).unfocus();
                },
              )
            : null,
      ),
    );
  }

  Widget _buildCategoryChips() {
    final cats = kCategories;
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // "All" chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: _selectedCategory == null,
              onSelected: (_) => setState(() => _selectedCategory = null),
            ),
          ),
          ...cats.map((cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) => setState(() =>
                      _selectedCategory =
                          _selectedCategory == cat ? null : cat),
                ),
              )),
        ],
      ),
    );
  }

  // ── Emoji colour backgrounds per category ─────────────────────
  Color _catColor(String cat) {
    switch (cat) {
      case 'Tuber':
        return const Color(0xFFFFF3E0);
      case 'Cereal':
        return const Color(0xFFF3F8E0);
      case 'Vegetable':
        return const Color(0xFFE8F5E9);
      case 'Legume':
        return const Color(0xFFFCE4EC);
      case 'Fruit':
        return const Color(0xFFE3F2FD);
      default:
        return AppTheme.cream;
    }
  }

  Widget _buildCropCard(CropInfo crop) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LibraryDetailScreen(crop: crop),
          ),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _catColor(crop.category),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(crop.emoji,
                    style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(crop.name,
                              style: AppTheme.headingSmall),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _catColor(crop.category),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            crop.category,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.mid,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      crop.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _pill('⏱ ${crop.daysToMaturity}d'),
                        const SizedBox(width: 6),
                        _pill('📦 ${crop.yieldPerHectare}t/ha'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right,
                  color: AppTheme.lightText, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(text,
          style: const TextStyle(fontSize: 10, color: AppTheme.mid)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      appBar: AppBar(
        title: const Text('Crop Library'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Container(
            color: AppTheme.forest,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                _buildSearchBar(),
                const SizedBox(height: 10),
                _buildCategoryChips(),
              ],
            ),
          ),
        ),
      ),
      body: filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🌿',
                      style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('No crops found for "$_query"',
                      style: AppTheme.bodyMedium),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _selectedCategory = null);
                    },
                    child: const Text('Clear filters'),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${filtered.length} crop${filtered.length == 1 ? '' : 's'}',
                    style: AppTheme.label,
                  ),
                ),
                ...filtered.map(_buildCropCard),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}
