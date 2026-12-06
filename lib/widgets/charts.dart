import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Single-series trend line (smooth, gradient fill) styled after the
/// "Monthly Volume" inspiration screen. The card title names the series, so
/// no legend is drawn. Touch shows a tooltip with the exact value.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.values,
    required this.labels,
    required this.formatValue,
    this.height = 180,
  });

  final List<double> values;
  final List<String> labels;
  final String Function(double) formatValue;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return SizedBox(height: height);
    final maxV = values.reduce(math.max);
    final minV = values.reduce(math.min);
    final span = (maxV - minV).abs();
    final pad = span == 0 ? (maxV == 0 ? 1.0 : maxV * 0.2) : span * 0.2;
    final minY = math.max(0.0, minV - pad);
    final maxY = maxV + pad;
    final labelEvery = math.max(1, (labels.length / 4).ceil());

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          minX: 0,
          maxX: (values.length - 1).toDouble().clamp(1, double.infinity),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: (maxY - minY) / 3,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final i = value.round();
                  if (i != value || i < 0 || i >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  final isLast = i == labels.length - 1;
                  if (i % labelEvery != 0 && !isLast) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(labels[i],
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 11)),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.cardHigh,
              tooltipBorderRadius: BorderRadius.circular(10),
              getTooltipItems: (spots) => spots
                  .map((s) => LineTooltipItem(
                        '${labels[s.x.round()]}\n',
                        const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                        children: [
                          TextSpan(
                            text: formatValue(s.y),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ))
                  .toList(),
            ),
            getTouchedSpotIndicator: (bar, idx) => idx
                .map((_) => TouchedSpotIndicatorData(
                      const FlLine(
                          color: AppColors.textMuted, strokeWidth: 1),
                      FlDotData(
                        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                          radius: 5,
                          color: AppColors.accent,
                          strokeWidth: 2,
                          strokeColor: AppColors.card,
                        ),
                      ),
                    ))
                .toList(),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < values.length; i++)
                  FlSpot(i.toDouble(), values[i]),
              ],
              isCurved: true,
              preventCurveOverShooting: true,
              curveSmoothness: 0.3,
              color: AppColors.accent,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: values.length <= 12,
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.accent,
                  strokeWidth: 2,
                  strokeColor: AppColors.card,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.accent.withValues(alpha: 0.30),
                    AppColors.accent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
