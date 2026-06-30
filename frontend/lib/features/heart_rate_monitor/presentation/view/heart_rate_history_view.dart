import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../data/heart_rate_result.dart';
import '../viewmodels/heart_rate_history_viewmodel.dart';

class HeartRateHistoryView extends GetView<HeartRateHistoryViewModel> {
  const HeartRateHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Heart Rate History',
          style: AppFonts.navLabel.copyWith(color: Colors.white),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          );
        }
        if (controller.records.isEmpty) {
          return _buildEmpty();
        }
        return RefreshIndicator(
          onRefresh: controller.loadHistory,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsRow(),
                const SizedBox(height: 24),
                if (controller.records.length >= 3) ...[
                  _buildTrendChart(),
                  const SizedBox(height: 24),
                ],
                Text(
                  'All Readings',
                  style: AppFonts.titleSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...controller.records.map(_buildRecordCard),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite_border, size: 72, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            'No measurements yet',
            style: AppFonts.headlineSmall.copyWith(color: Colors.white60),
          ),
          const SizedBox(height: 8),
          Text(
            'Take your first heart rate measurement to see your history.',
            style: AppFonts.bodyMedium.copyWith(color: Colors.white38),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.favorite),
            label: const Text('Measure Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Obx(() {
      final stats = controller.stats.value;
      if (stats == null) return const SizedBox.shrink();

      return Row(
        children: [
          Expanded(child: _buildStat('Average', '${stats['avg_bpm'] ?? '--'}', 'BPM', AppColors.primary)),
          const SizedBox(width: 8),
          Expanded(child: _buildStat('Lowest', '${stats['min_bpm'] ?? '--'}', 'BPM', AppColors.success)),
          const SizedBox(width: 8),
          Expanded(child: _buildStat('Highest', '${stats['max_bpm'] ?? '--'}', 'BPM', AppColors.error)),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStat(
              'Irregular',
              '${stats['irregular_count'] ?? 0}',
              'readings',
              AppColors.warning,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStat(String label, String value, String unit, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppFonts.headlineSmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          Text(
            unit,
            style: AppFonts.labelSmall.copyWith(color: Colors.white38, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppFonts.bodySmall.copyWith(color: Colors.white54, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart() {
    return Container(
      height: 180,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              'BPM Trend',
              style: AppFonts.labelMedium.copyWith(color: Colors.white60),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              final records = controller.records.reversed.toList();
              final spots = records.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), e.value.bpm);
              }).toList();

              final bpms = records.map((r) => r.bpm).toList();
              final minY = (bpms.reduce((a, b) => a < b ? a : b) - 10).clamp(30.0, 200.0);
              final maxY = (bpms.reduce((a, b) => a > b ? a : b) + 10).clamp(50.0, 250.0);

              return LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.white.withValues(alpha: 0.08),
                      strokeWidth: 1,
                    ),
                    drawVerticalLine: false,
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (v, _) => Text(
                          '${v.round()}',
                          style: AppFonts.labelSmall.copyWith(
                            color: Colors.white38,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.secondary,
                      barWidth: 2,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (s, _, __, ___) => FlDotCirclePainter(
                          radius: 3,
                          color: AppColors.secondary,
                          strokeWidth: 1,
                          strokeColor: Colors.white,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.secondary.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                  minY: minY,
                  maxY: maxY,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(HeartRateResult record) {
    final isNormal = record.rhythmStatus == 'normal';
    final color = isNormal
        ? AppColors.success
        : (record.rhythmStatus == 'irregular' ? AppColors.error : AppColors.warning);

    final dateStr = '${record.measuredAt.year}-'
        '${record.measuredAt.month.toString().padLeft(2, '0')}-'
        '${record.measuredAt.day.toString().padLeft(2, '0')} '
        '${record.measuredAt.hour.toString().padLeft(2, '0')}:'
        '${record.measuredAt.minute.toString().padLeft(2, '0')}';

    return Card(
      color: Colors.white.withValues(alpha: 0.05),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.15),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: Icon(Icons.favorite, color: color, size: 22),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${record.bpmDisplay} BPM',
                    style: AppFonts.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    record.rhythmLabel,
                    style: AppFonts.bodySmall.copyWith(color: color),
                  ),
                  Text(
                    dateStr,
                    style: AppFonts.bodySmall.copyWith(color: Colors.white38),
                  ),
                ],
              ),
            ),
            if (record.hrvMs != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'HRV',
                    style: AppFonts.labelSmall.copyWith(
                      color: Colors.white38,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    '${record.hrvMs!.round()} ms',
                    style: AppFonts.bodySmall.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}