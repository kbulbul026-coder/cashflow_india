import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/services/tracker_calculator.dart';

enum TrackerChartType { pie, bar }

class TrackerChartsCard extends StatefulWidget {
  const TrackerChartsCard({super.key, required this.summary});

  final TrackerSummary summary;

  @override
  State<TrackerChartsCard> createState() => _TrackerChartsCardState();
}

class _TrackerChartsCardState extends State<TrackerChartsCard> {
  TrackerChartType _chartType = TrackerChartType.pie;
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = widget.summary;
    final items = <_ChartDatum>[
      _ChartDatum(
        label: l10n.trackerEarnedIncome,
        value: summary.earnedIncome,
        color: Colors.blue.shade600,
      ),
      _ChartDatum(
        label: l10n.trackerPassiveIncome,
        value: summary.passiveIncome,
        color: Colors.green.shade600,
      ),
      _ChartDatum(
        label: l10n.trackerExpenses,
        value: summary.expenses,
        color: Colors.red.shade500,
      ),
      _ChartDatum(
        label: l10n.trackerAssetPurchase,
        value: summary.assetPurchases,
        color: Colors.amber.shade700,
      ),
    ];

    final hasData = items.any((d) => d.value > 0);
    final selected = (_selectedIndex != null && _selectedIndex! < items.length)
        ? items[_selectedIndex!]
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.trackerChartTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                SegmentedButton<TrackerChartType>(
                  key: const Key('tracker_chart_toggle'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment<TrackerChartType>(
                      value: TrackerChartType.pie,
                      label: Text(l10n.trackerPieChart),
                    ),
                    ButtonSegment<TrackerChartType>(
                      value: TrackerChartType.bar,
                      label: Text(l10n.trackerBarChart),
                    ),
                  ],
                  selected: <TrackerChartType>{_chartType},
                  onSelectionChanged: (sel) =>
                      setState(() => _chartType = sel.first),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!hasData)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  l10n.trackerNoChartData,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else if (_chartType == TrackerChartType.pie)
              SizedBox(
                height: 170,
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTapUp: (details) => _handlePieTap(details, items),
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _PieChartPainter(
                            items: items,
                            selectedIndex: _selectedIndex,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < items.length; i++)
                            InkWell(
                              onTap: () => setState(() => _selectedIndex = i),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: items[i].color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${items[i].label}: ${formatInr(items[i].value)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: _selectedIndex == i
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 170,
                child: CustomPaint(
                  painter: _BarChartPainter(
                    items: items,
                    selectedIndex: _selectedIndex,
                  ),
                ),
              ),
            if (selected != null && hasData) ...[
              const SizedBox(height: 6),
              Text(
                '${selected.label}: ${formatInr(selected.value)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: selected.color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _handlePieTap(TapUpDetails details, List<_ChartDatum> items) {
    final total = items.fold<int>(0, (sum, d) => sum + d.value);
    if (total <= 0) return;
    final box = context.findRenderObject() as RenderBox?;
    final size = box?.size;
    if (size == null) return;
    final center = Offset(size.width * 0.25, 85);
    final dx = details.localPosition.dx - center.dx;
    final dy = details.localPosition.dy - center.dy;
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    var start = 0.0;
    for (var i = 0; i < items.length; i++) {
      final sweep = (items[i].value / total) * 2 * math.pi;
      if (angle >= start && angle <= start + sweep) {
        setState(() => _selectedIndex = i);
        return;
      }
      start += sweep;
    }
  }
}

class _ChartDatum {
  const _ChartDatum({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;
}

class _PieChartPainter extends CustomPainter {
  const _PieChartPainter({required this.items, required this.selectedIndex});

  final List<_ChartDatum> items;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final total = items.fold<int>(0, (sum, d) => sum + d.value);
    if (total <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) * 0.38;
    var startAngle = -math.pi / 2;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.value <= 0) continue;
      final sweep = (item.value / total) * 2 * math.pi;
      final isSelected = selectedIndex == i;
      final radius = isSelected ? baseRadius + 6 : baseRadius;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        true,
        Paint()..color = item.color,
      );
      startAngle += sweep;
    }

    // Donut cutout for clean readability
    canvas.drawCircle(
      center,
      baseRadius * 0.48,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.items != items ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({required this.items, required this.selectedIndex});

  final List<_ChartDatum> items;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = items.fold<int>(1, (max, d) => math.max(max, d.value));
    const bottomPad = 24.0;
    const topPad = 14.0;
    final chartHeight = size.height - bottomPad - topPad;
    final slotWidth = size.width / items.length;
    final barWidth = math.min(44.0, slotWidth * 0.56);

    final baselinePaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(8, size.height - bottomPad),
      Offset(size.width - 8, size.height - bottomPad),
      baselinePaint,
    );

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final barHeight = (item.value / maxVal) * chartHeight;
      final left = (slotWidth * i) + (slotWidth - barWidth) / 2;
      final top = size.height - bottomPad - barHeight;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = selectedIndex == i
              ? item.color
              : item.color.withValues(alpha: 0.82),
      );

      final labelPainter = TextPainter(
        text: TextSpan(
          text: formatInr(item.value),
          style: TextStyle(fontSize: 9, color: Colors.grey.shade800),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slotWidth);
      labelPainter.paint(
        canvas,
        Offset(left + (barWidth - labelPainter.width) / 2, size.height - 18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.items != items ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
