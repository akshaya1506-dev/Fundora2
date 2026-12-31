import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';

class MonthlyCashFlow {
  const MonthlyCashFlow({
    required this.month,
    required this.contributions,
    required this.expenses,
  });

  final String month;
  final double contributions;
  final double expenses;

  double get net => contributions - expenses;
}

class MonthlyBalancePoint {
  const MonthlyBalancePoint({
    required this.month,
    required this.balance,
  });

  final String month;
  final double balance;
}

class AllocationSlice {
  const AllocationSlice({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final double amount;
  final Color color;
}

class CommunityPerformancePoint {
  const CommunityPerformancePoint({
    required this.name,
    required this.collected,
    required this.expenses,
    required this.color,
  });

  final String name;
  final double collected;
  final double expenses;
  final Color color;

  double get remaining => (collected - expenses).clamp(0.0, double.infinity);
  double get utilizationPct =>
      collected <= 0 ? 0.0 : (expenses / collected) * 100.0;
  double get savingsRatio =>
      collected <= 0 ? 0.0 : (remaining / collected).clamp(0.0, 1.0);
}

/// Interactive grouped bar chart comparing monthly Contributions vs Expenses in INR.
class CashFlowBarChart extends StatefulWidget {
  const CashFlowBarChart({
    super.key,
    required this.data,
    this.height = 200,
  });

  final List<MonthlyCashFlow> data;
  final double height;

  @override
  State<CashFlowBarChart> createState() => _CashFlowBarChartState();
}

class _CashFlowBarChartState extends State<CashFlowBarChart> {
  int? _selectedIndex;

  void _handleTap(Offset localPosition, double totalWidth) {
    if (widget.data.isEmpty) return;
    const leftPad = 42.0;
    final chartW = totalWidth - leftPad;
    if (chartW <= 0) return;
    final dx = (localPosition.dx - leftPad).clamp(0.0, chartW - 1);
    final index = (dx / (chartW / widget.data.length))
        .floor()
        .clamp(0, widget.data.length - 1);
    setState(() {
      _selectedIndex = _selectedIndex == index ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeIdx = (_selectedIndex != null && _selectedIndex! < widget.data.length)
        ? _selectedIndex
        : null;
    final activeItem = activeIdx != null ? widget.data[activeIdx] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _ChartLegendDot(color: FundoraColors.royalPurple, label: 'Contributions'),
            _ChartLegendDot(color: FundoraColors.coral, label: 'Expenses'),
            Text(
              'Tap a month to inspect',
              style: TextStyle(color: FundoraColors.textMuted, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (activeItem != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: FundoraColors.lavenderTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  activeItem.month,
                  style: const TextStyle(
                    color: FundoraColors.royalPurple,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
                Text(
                  'Contributions: ${formatInr(activeItem.contributions)}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Expenses: ${formatInr(activeItem.expenses)}',
                  style: const TextStyle(
                    color: FundoraColors.coral,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Net: ${formatInr(activeItem.net, showSign: true)}',
                  style: const TextStyle(
                    color: FundoraColors.royalPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            onTapUp: (details) =>
                _handleTap(details.localPosition, constraints.maxWidth),
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: CustomPaint(
                painter: _CashFlowBarPainter(
                  data: widget.data,
                  selectedIndex: activeIdx,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CashFlowBarPainter extends CustomPainter {
  _CashFlowBarPainter({required this.data, this.selectedIndex});

  final List<MonthlyCashFlow> data;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const leftPad = 42.0;
    const bottomPad = 24.0;
    const topPad = 8.0;
    final chartW = size.width - leftPad;
    final chartH = size.height - bottomPad - topPad;

    var maxVal = 0.0;
    for (final item in data) {
      maxVal = math.max(maxVal, math.max(item.contributions, item.expenses));
    }
    if (maxVal <= 0) maxVal = 1;
    maxVal = (maxVal / 10000).ceil() * 10000.0;

    final gridPaint = Paint()
      ..color = FundoraColors.purpleOutline.withValues(alpha: 0.7)
      ..strokeWidth = 1;

    const labelStyle = TextStyle(
      color: FundoraColors.textMuted,
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );

    const steps = 4;
    for (var i = 0; i <= steps; i++) {
      final frac = i / steps;
      final y = topPad + chartH - frac * chartH;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width, y), gridPaint);

      final val = (maxVal * frac).round();
      final text = val == 0 ? '₹0' : '₹${(val / 1000).round()}k';
      final tp = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    final groupWidth = chartW / data.length;
    final barWidth = math.min(16.0, math.max(6.0, groupWidth * 0.24));
    const barGap = 4.0;

    for (var i = 0; i < data.length; i++) {
      final item = data[i];
      final isSelected = selectedIndex == i;
      final dimmed = selectedIndex != null && !isSelected;
      final centerX = leftPad + groupWidth * i + groupWidth / 2;

      if (isSelected) {
        final highlight = Paint()
          ..color = FundoraColors.lavenderTint.withValues(alpha: 0.85);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              leftPad + groupWidth * i + 2,
              topPad,
              groupWidth - 4,
              chartH,
            ),
            const Radius.circular(8),
          ),
          highlight,
        );
      }

      final contribPaint = Paint()
        ..color = FundoraColors.royalPurple.withValues(alpha: dimmed ? 0.35 : 1.0);
      final expensePaint = Paint()
        ..color = FundoraColors.coral.withValues(alpha: dimmed ? 0.35 : 1.0);

      final cHeight = (item.contributions / maxVal) * chartH;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            centerX - barWidth - barGap / 2,
            topPad + chartH - cHeight,
            barWidth,
            cHeight,
          ),
          topLeft: const Radius.circular(5),
          topRight: const Radius.circular(5),
        ),
        contribPaint,
      );

      final eHeight = (item.expenses / maxVal) * chartH;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            centerX + barGap / 2,
            topPad + chartH - eHeight,
            barWidth,
            eHeight,
          ),
          topLeft: const Radius.circular(5),
          topRight: const Radius.circular(5),
        ),
        expensePaint,
      );

      final monthTp = TextPainter(
        text: TextSpan(
          text: item.month,
          style: isSelected
              ? const TextStyle(
                  color: FundoraColors.royalPurple,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                )
              : labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      monthTp.paint(
        canvas,
        Offset(centerX - monthTp.width / 2, topPad + chartH + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CashFlowBarPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.selectedIndex != selectedIndex;
}

/// Interactive line chart showing monthly fund balances in Indian Rupees.
class FundBalanceLineChart extends StatefulWidget {
  const FundBalanceLineChart({
    super.key,
    required this.points,
    this.height = 190,
  });

  final List<MonthlyBalancePoint> points;
  final double height;

  @override
  State<FundBalanceLineChart> createState() => _FundBalanceLineChartState();
}

class _FundBalanceLineChartState extends State<FundBalanceLineChart> {
  int? _selectedIndex;

  void _handleTap(Offset localPosition, double totalWidth) {
    if (widget.points.isEmpty) return;
    const leftPad = 48.0;
    final chartW = totalWidth - leftPad - 12;
    if (chartW <= 0) return;
    final stepX = widget.points.length == 1
        ? chartW
        : chartW / (widget.points.length - 1);
    final idx = ((localPosition.dx - leftPad) / stepX)
        .round()
        .clamp(0, widget.points.length - 1);
    setState(() {
      _selectedIndex = _selectedIndex == idx ? null : idx;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeIdx = _selectedIndex ?? (widget.points.isNotEmpty ? widget.points.length - 1 : null);
    final activePoint = activeIdx != null ? widget.points[activeIdx] : null;
    final prevBalance = (activeIdx != null && activeIdx > 0)
        ? widget.points[activeIdx - 1].balance
        : null;
    final delta = (activePoint != null && prevBalance != null)
        ? activePoint.balance - prevBalance
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activePoint != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: FundoraColors.lavenderTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  '${activePoint.month} Balance: ${formatInr(activePoint.balance)}',
                  style: const TextStyle(
                    color: FundoraColors.royalPurple,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (delta != null)
                  Text(
                    'MoM Change: ${formatInr(delta, showSign: true)}',
                    style: const TextStyle(
                      color: FundoraColors.coral,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            onTapUp: (details) =>
                _handleTap(details.localPosition, constraints.maxWidth),
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: CustomPaint(
                painter: _BalanceLinePainter(
                  points: widget.points,
                  selectedIndex: activeIdx,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceLinePainter extends CustomPainter {
  _BalanceLinePainter({required this.points, this.selectedIndex});

  final List<MonthlyBalancePoint> points;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftPad = 48.0;
    const rightPad = 12.0;
    const topPad = 10.0;
    const bottomPad = 24.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    var maxVal = 0.0;
    for (final p in points) {
      maxVal = math.max(maxVal, p.balance);
    }
    maxVal = maxVal <= 0 ? 10000 : (maxVal / 25000).ceil() * 25000.0;

    final gridPaint = Paint()
      ..color = FundoraColors.purpleOutline.withValues(alpha: 0.7)
      ..strokeWidth = 1;

    const labelStyle = TextStyle(
      color: FundoraColors.textMuted,
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );

    const steps = 4;
    for (var i = 0; i <= steps; i++) {
      final frac = i / steps;
      final y = topPad + chartH - frac * chartH;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y), gridPaint);
      final val = (maxVal * frac).round();
      final text = val == 0 ? '₹0' : '₹${(val / 1000).round()}k';
      final tp = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    final coords = <Offset>[];
    final stepX = points.length == 1 ? 0.0 : chartW / (points.length - 1);
    for (var i = 0; i < points.length; i++) {
      final x = leftPad + i * stepX;
      final y = topPad + chartH - (points[i].balance / maxVal) * chartH;
      coords.add(Offset(x, y));
    }

    final areaPath = Path()..moveTo(coords.first.dx, topPad + chartH);
    for (final c in coords) {
      areaPath.lineTo(c.dx, c.dy);
    }
    areaPath.lineTo(coords.last.dx, topPad + chartH);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          FundoraColors.lavender.withValues(alpha: 0.42),
          FundoraColors.lavender.withValues(alpha: 0.04),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));
    canvas.drawPath(areaPath, areaPaint);

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 1; i < coords.length; i++) {
      linePath.lineTo(coords[i].dx, coords[i].dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = FundoraColors.royalPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    for (var i = 0; i < coords.length; i++) {
      final isSelected = i == selectedIndex;
      canvas.drawCircle(
        coords[i],
        isSelected ? 6.5 : 4.2,
        Paint()..color = isSelected ? FundoraColors.coral : FundoraColors.royalPurple,
      );
      canvas.drawCircle(
        coords[i],
        isSelected ? 3.2 : 2.0,
        Paint()..color = Colors.white,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: points[i].month,
          style: isSelected
              ? const TextStyle(
                  color: FundoraColors.royalPurple,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                )
              : labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(coords[i].dx - tp.width / 2, topPad + chartH + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _BalanceLinePainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.selectedIndex != selectedIndex;
}

/// Interactive donut chart summarizing fund allocation in Indian Rupees.
class FundAllocationDonutChart extends StatefulWidget {
  const FundAllocationDonutChart({
    super.key,
    required this.slices,
    required this.centerLabel,
    required this.centerValue,
  });

  final List<AllocationSlice> slices;
  final String centerLabel;
  final String centerValue;

  @override
  State<FundAllocationDonutChart> createState() =>
      _FundAllocationDonutChartState();
}

class _FundAllocationDonutChartState extends State<FundAllocationDonutChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final total = widget.slices.fold<double>(0, (sum, s) => sum + s.amount);
    final activeIdx = (_selectedIndex != null && _selectedIndex! < widget.slices.length)
        ? _selectedIndex
        : null;
    final activeSlice = activeIdx != null ? widget.slices[activeIdx] : null;

    return Column(
      children: [
        SizedBox(
          width: 170,
          height: 170,
          child: CustomPaint(
            painter: _DonutPainter(
              slices: widget.slices,
              total: total,
              selectedIndex: activeIdx,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activeSlice?.label ?? widget.centerLabel,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: FundoraColors.textMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    activeSlice != null
                        ? formatInr(activeSlice.amount)
                        : widget.centerValue,
                    style: const TextStyle(
                      color: FundoraColors.royalPurple,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < widget.slices.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() {
              _selectedIndex = _selectedIndex == i ? null : i;
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              decoration: BoxDecoration(
                color: activeIdx == i
                    ? FundoraColors.lavenderTint
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: widget.slices[i].color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.slices[i].label,
                      style: TextStyle(
                        color: FundoraColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight:
                            activeIdx == i ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '${formatInr(widget.slices[i].amount)} · ${total > 0 ? ((widget.slices[i].amount / total) * 100).round() : 0}%',
                    style: const TextStyle(
                      color: FundoraColors.royalPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.slices,
    required this.total,
    this.selectedIndex,
  });

  final List<AllocationSlice> slices;
  final double total;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 22.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = FundoraColors.lavenderTint
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      return;
    }

    var startAngle = -math.pi / 2;
    const gap = 0.04;

    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final sweep = (slice.amount / total) * (2 * math.pi);
      final isSelected = selectedIndex == i;
      final dimmed = selectedIndex != null && !isSelected;
      final paint = Paint()
        ..color = slice.color.withValues(alpha: dimmed ? 0.3 : 1.0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? strokeWidth + 5 : strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, math.max(0.01, sweep - gap), false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.slices != slices ||
      oldDelegate.total != total ||
      oldDelegate.selectedIndex != selectedIndex;
}

/// Interactive horizontal bar chart ranking community financial performance.
class CommunityPerformanceChart extends StatefulWidget {
  const CommunityPerformanceChart({
    super.key,
    required this.items,
  });

  final List<CommunityPerformancePoint> items;

  @override
  State<CommunityPerformanceChart> createState() =>
      _CommunityPerformanceChartState();
}

class _CommunityPerformanceChartState extends State<CommunityPerformanceChart> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final safeIdx = _selectedIndex.clamp(0, widget.items.length - 1);
    final selected = widget.items[safeIdx];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < widget.items.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _selectedIndex = i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: safeIdx == i
                    ? FundoraColors.lavenderTint.withValues(alpha: 0.65)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.items[i].name,
                          style: TextStyle(
                            color: FundoraColors.royalPurple,
                            fontSize: 13,
                            fontWeight: safeIdx == i
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${(widget.items[i].savingsRatio * 100).round()}% retained',
                        style: const TextStyle(
                          color: FundoraColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: widget.items[i].savingsRatio,
                      minHeight: 10,
                      backgroundColor: FundoraColors.ivoryContainer,
                      color: widget.items[i].color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: FundoraColors.warmIvory,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: FundoraColors.purpleOutline),
          ),
          child: Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              Text(
                selected.name,
                style: const TextStyle(
                  color: FundoraColors.royalPurple,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
              Text(
                'Collected: ${formatInr(selected.collected)}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'Expenses: ${formatInr(selected.expenses)}',
                style: const TextStyle(color: FundoraColors.coral, fontSize: 12),
              ),
              Text(
                'Remaining: ${formatInr(selected.remaining)}',
                style: const TextStyle(
                  color: FundoraColors.royalPurple,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              Text(
                'Utilisation: ${selected.utilizationPct.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChartLegendDot extends StatelessWidget {
  const _ChartLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: FundoraColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
