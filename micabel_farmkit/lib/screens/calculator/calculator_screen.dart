import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/crops_data.dart';
import '../../theme/app_theme.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // ── Form state ───────────────────────────────────────────────
  CropInfo? _selectedCrop;
  String _plotUnit = 'hectares'; // 'hectares' | 'plots'
  bool _hasResult = false;

  final _plotSizeCtrl   = TextEditingController();
  final _seedCostCtrl   = TextEditingController();
  final _fertCostCtrl   = TextEditingController();
  final _labourCostCtrl = TextEditingController();
  final _otherCostCtrl  = TextEditingController();
  final _marketPriceCtrl= TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // ── Results ───────────────────────────────────────────────────
  double _estimatedYieldKg  = 0;
  double _totalInputCost    = 0;
  double _grossRevenue      = 0;
  double _netProfit         = 0;
  double _breakevenPriceKg  = 0;
  double _costPerKg         = 0;
  num _roi               = 0;

  @override
  void dispose() {
    _plotSizeCtrl.dispose();
    _seedCostCtrl.dispose();
    _fertCostCtrl.dispose();
    _labourCostCtrl.dispose();
    _otherCostCtrl.dispose();
    _marketPriceCtrl.dispose();
    super.dispose();
  }

  // 1 Nigerian plot ≈ 0.06 hectares (50ft × 100ft)
  static const double _plotToHa = 0.06;

  double get _hectares {
    final raw = double.tryParse(_plotSizeCtrl.text) ?? 0;
    return _plotUnit == 'hectares' ? raw : raw * _plotToHa;
  }

  void _calculate() {
    if (!_formKey.currentState!.validate() || _selectedCrop == null) return;

    final ha         = _hectares;
    final yieldTonne = _selectedCrop!.yieldPerHectare * ha;
    final yieldKg    = yieldTonne * 1000;

    final seed   = double.tryParse(_seedCostCtrl.text)    ?? 0;
    final fert   = double.tryParse(_fertCostCtrl.text)    ?? 0;
    final labour = double.tryParse(_labourCostCtrl.text)  ?? 0;
    final other  = double.tryParse(_otherCostCtrl.text)   ?? 0;
    final total  = seed + fert + labour + other;

    final marketPrice = double.tryParse(_marketPriceCtrl.text) ?? 0;
    final gross  = yieldKg * marketPrice;
    final net    = gross - total;
    final bep    = yieldKg > 0 ? total / yieldKg : 0.0;
    final cpk    = yieldKg > 0 ? total / yieldKg : 0.0;
    final roi    = total > 0 ? ((net / total) * 100) : 0.0;

    setState(() {
      _estimatedYieldKg = yieldKg;
      _totalInputCost   = total;
      _grossRevenue     = gross;
      _netProfit        = net;
      _breakevenPriceKg = bep;
      _costPerKg        = cpk;
      _roi              = roi;
      _hasResult        = true;
    });
  }

  void _reset() {
    setState(() {
      _selectedCrop = null;
      _hasResult = false;
      _plotSizeCtrl.clear();
      _seedCostCtrl.clear();
      _fertCostCtrl.clear();
      _labourCostCtrl.clear();
      _otherCostCtrl.clear();
      _marketPriceCtrl.clear();
    });
  }

  // ── Widgets ───────────────────────────────────────────────────
  Widget _numField(
    TextEditingController ctrl,
    String label,
    String hint, {
    bool isCurrency = true,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: isCurrency ? '₦ ' : null,
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Required';
        if (double.tryParse(v) == null) return 'Enter a valid number';
        return null;
      },
    );
  }

  Widget _resultTile(String label, String value, {Color? color, bool big = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: color?.withOpacity(0.07) ?? AppTheme.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color?.withOpacity(0.25) ?? AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTheme.bodyMedium.copyWith(
                  fontWeight: big ? FontWeight.w600 : FontWeight.w400)),
          Text(value,
              style: TextStyle(
                fontSize: big ? 16 : 14,
                fontWeight: FontWeight.w700,
                color: color ?? AppTheme.forest,
              )),
        ],
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 1000000) return '₦${(v / 1000000).toStringAsFixed(2)}M';
    if (v >= 1000) return '₦${(v / 1000).toStringAsFixed(1)}k';
    return '₦${v.toStringAsFixed(0)}';
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Crop picker
          DropdownButtonFormField<CropInfo>(
            value: _selectedCrop,
            decoration: const InputDecoration(labelText: 'Select crop'),
            isExpanded: true,
            items: kCrops.map((c) {
              return DropdownMenuItem(
                value: c,
                child: Row(
                  children: [
                    Text(c.emoji),
                    const SizedBox(width: 8),
                    Text(c.name),
                  ],
                ),
              );
            }).toList(),
            onChanged: (v) => setState(() => _selectedCrop = v),
            validator: (v) => v == null ? 'Please select a crop' : null,
          ),
          if (_selectedCrop != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.mint.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '📊 Estimated yield: ${_selectedCrop!.yieldPerHectare} t/ha'
                ' · Matures in ${_selectedCrop!.daysToMaturity} days',
                style: AppTheme.bodySmall
                    .copyWith(color: AppTheme.forest, fontWeight: FontWeight.w500),
              ),
            ),
          ],

          const SizedBox(height: 16),
          Text('Plot Size', style: AppTheme.label),
          const SizedBox(height: 8),

          // Plot unit toggle
          Row(
            children: ['hectares', 'plots'].map((unit) {
              final selected = _plotUnit == unit;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _plotUnit = unit),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: EdgeInsets.only(right: unit == 'hectares' ? 6 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.forest : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? AppTheme.forest : AppTheme.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unit == 'hectares' ? 'Hectares' : 'Plots (50×100ft)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected ? AppTheme.cream : AppTheme.mid,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          _numField(_plotSizeCtrl, 'Plot size', '1.0', isCurrency: false),

          const SizedBox(height: 20),
          Text('Input Costs (₦)', style: AppTheme.label),
          const SizedBox(height: 10),
          _numField(_seedCostCtrl,   'Seed / planting material', '0'),
          const SizedBox(height: 10),
          _numField(_fertCostCtrl,   'Fertiliser & agro-chemicals', '0'),
          const SizedBox(height: 10),
          _numField(_labourCostCtrl, 'Labour cost', '0'),
          const SizedBox(height: 10),
          _numField(_otherCostCtrl,  'Transport & other costs', '0'),

          const SizedBox(height: 20),
          Text('Market Price', style: AppTheme.label),
          const SizedBox(height: 10),
          _numField(_marketPriceCtrl, 'Expected price per kg', '0'),

          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('Calculate'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final isProfit = _netProfit >= 0;
    final profitColor = isProfit ? Colors.green.shade700 : Colors.red.shade700;
    final roiStr = '${_roi.toStringAsFixed(1)}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Summary card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isProfit ? AppTheme.forest : Colors.red.shade800,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                isProfit ? '🎉 Profitable' : '⚠️ Loss Making',
                style: const TextStyle(
                    color: AppTheme.cream,
                    fontSize: 13,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              Text(
                _fmt(_netProfit.abs()),
                style: const TextStyle(
                    color: AppTheme.goldLight,
                    fontSize: 32,
                    fontWeight: FontWeight.w700),
              ),
              Text(
                isProfit ? 'Estimated net profit' : 'Estimated net loss',
                style: const TextStyle(color: AppTheme.mint, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _miniStat('ROI', roiStr),
                  _miniStat('Yield', '${(_estimatedYieldKg / 1000).toStringAsFixed(1)} t'),
                  _miniStat('Break-even', '₦${_breakevenPriceKg.toStringAsFixed(0)}/kg'),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        Text('Detailed Breakdown', style: AppTheme.headingMedium),
        const SizedBox(height: 10),

        _resultTile('Estimated yield',
            '${(_estimatedYieldKg / 1000).toStringAsFixed(2)} tonnes'
            ' (${_estimatedYieldKg.toStringAsFixed(0)} kg)'),
        const SizedBox(height: 8),
        _resultTile('Total input cost', _fmt(_totalInputCost)),
        const SizedBox(height: 8),
        _resultTile('Cost per kg', '₦${_costPerKg.toStringAsFixed(2)}/kg'),
        const SizedBox(height: 8),
        _resultTile('Break-even price', '₦${_breakevenPriceKg.toStringAsFixed(2)}/kg'),
        const SizedBox(height: 8),
        _resultTile('Gross revenue', _fmt(_grossRevenue),
            color: AppTheme.sage),
        const SizedBox(height: 8),
        _resultTile('Net profit / loss', _fmt(_netProfit),
            color: profitColor, big: true),

        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _reset,
          icon: const Icon(Icons.refresh),
          label: const Text('New Calculation'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _miniStat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: AppTheme.cream,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
        Text(label,
            style: const TextStyle(color: AppTheme.mint, fontSize: 11)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      appBar: AppBar(
        title: const Text('Produce Calculator'),
        actions: [
          if (_hasResult)
            IconButton(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              tooltip: 'Reset',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: AppTheme.surfaceDecoration,
              child: Row(
                children: [
                  const Text('🧮', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Farm Profit Calculator',
                            style: AppTheme.headingSmall),
                        Text(
                          'Estimate your yield, cost, and profit before you plant.',
                          style: AppTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _hasResult ? _buildResults() : _buildForm(),
          ],
        ),
      ),
    );
  }
}