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

/// Grouped bar chart comparing monthly Contributions vs Expenses in INR.
class CashFlowBarChart extends StatelessWidget {
  const CashFlowBarChart({
    super.key,
    required this.data,
    this.height = 200,
  });

  final List<MonthlyCashFlow> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _ChartLegendDot(color: FundoraColors.royalPurple, label: 'Contributions'),
            _ChartLegendDot(color: FundoraColors.coral, label: 'Expenses'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _CashFlowBarPainter(data: data),
          ),
        ),
      ],
    );
  }
}

class _CashFlowBarPainter extends CustomPainter {
  _CashFlowBarPainter({required this.data});

  final List<MonthlyCashFlow> data;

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
    // Round max up to nearest 10,000 for crisp gridlines.
    maxVal = (maxVal / 10000).ceil() * 10000.0;

    final gridPaint = Paint()
      ..color = FundoraColors.purpleOutline.withValues(alpha: 0.7)
      ..strokeWidth = 1;

    final labelStyle = const TextStyle(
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

    final contribPaint = Paint()..color = FundoraColors.royalPurple;
    final expensePaint = Paint()..color = FundoraColors.coral;

    for (var i = 0; i < data.length; i++) {
      final item = data[i];
      final centerX = leftPad + groupWidth * i + groupWidth / 2;

      final cHeight = (item.contributions / maxVal) * chartH;
      final cRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(
          centerX - barWidth - barGap / 2,
          topPad + chartH - cHeight,
          barWidth,
          cHeight,
        ),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      );
      canvas.drawRRect(cRect, contribPaint);

      final eHeight = (item.expenses / maxVal) * chartH;
      final eRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(
          centerX + barGap / 2,
          topPad + chartH - eHeight,
          barWidth,
          eHeight,
        ),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      );
      canvas.drawRRect(eRect, expensePaint);

      final monthTp = TextPainter(
        text: TextSpan(text: item.month, style: labelStyle),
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
      oldDelegate.data != data;
}

/// Donut chart summarizing fund allocation in Indian Rupees.
class FundAllocationDonutChart extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final total = slices.fold<double>(0, (sum, s) => sum + s.amount);

    return Column(
      children: [
        SizedBox(
          width: 170,
          height: 170,
          child: CustomPaint(
            painter: _DonutPainter(slices: slices, total: total),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel,
                    style: const TextStyle(
                      color: FundoraColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    centerValue,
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
        const SizedBox(height: 16),
        for (final slice in slices)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: slice.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    slice.label,
                    style: const TextStyle(
                      color: FundoraColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '${formatInr(slice.amount)} · ${total > 0 ? ((slice.amount / total) * 100).round() : 0}%',
                  style: const TextStyle(
                    color: FundoraColors.royalPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.slices, required this.total});

  final List<AllocationSlice> slices;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 22.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      final bg = Paint()
        ..color = FundoraColors.lavenderTint
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, bg);
      return;
    }

    var startAngle = -math.pi / 2;
    const gap = 0.04;

    for (final slice in slices) {
      final sweep = (slice.amount / total) * (2 * math.pi);
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, math.max(0.01, sweep - gap), false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.total != total;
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
