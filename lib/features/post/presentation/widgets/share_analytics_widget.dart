import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:petropal/core/constants/app_colors.dart';
import 'package:petropal/core/constants/app_text_styles.dart';
import 'package:petropal/features/post/presentation/widgets/engagement_chart_widget.dart';


class ShareAnalyticsWidget extends StatefulWidget {
  final Map<String, dynamic> shareAnalytics;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final void Function(DateTime start, DateTime end)? onRangeChange;

  const ShareAnalyticsWidget({
    Key? key,
    required this.shareAnalytics,
    required this.rangeStart,
    required this.rangeEnd,
    required this.onRangeChange,
  }) : super(key: key);

  @override
  State<ShareAnalyticsWidget> createState() => _ShareAnalyticsWidgetState();
}

class _ShareAnalyticsWidgetState extends State<ShareAnalyticsWidget> {
  late DateTime _currentStart;
  late DateTime _currentEnd;

  @override
  void initState() {
    super.initState();
    _currentStart = widget.rangeStart;
    _currentEnd = widget.rangeEnd;
  }

  void _navigateBack() {
    setState(() {
      _currentStart = _currentStart.subtract(const Duration(days: 7));
      _currentEnd = _currentEnd.subtract(const Duration(days: 7));
    });
    widget.onRangeChange?.call(_currentStart, _currentEnd);
  }

  void _navigateForward() {
    setState(() {
      _currentStart = _currentStart.add(const Duration(days: 7));
      _currentEnd = _currentEnd.add(const Duration(days: 7));
    });
    widget.onRangeChange?.call(_currentStart, _currentEnd);
  }

  String get _currentPeriodLabel {
    final df = DateFormat('MMM d');
    return "${df.format(_currentStart)}–${df.format(_currentEnd)}";
  }

  @override
  Widget build(BuildContext context) {
    final totalShares = widget.shareAnalytics['total_shares'] ?? 0;
    final recentShares = widget.shareAnalytics['recent_shares'] ?? 0;
    final sharesByMethod = widget.shareAnalytics['shares_by_method'] as Map<String, dynamic>? ?? {};
    final shareTrend = (widget.shareAnalytics['share_trend'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final topPlatforms = (widget.shareAnalytics['top_platforms'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final shareStats = widget.shareAnalytics['share_stats'] as Map<String, dynamic>? ?? {};
    final engagementMetrics = widget.shareAnalytics['engagement_metrics'] as Map<String, dynamic>? ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Share Analytics",
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 17,
            color: Color(0xFFFF8C00),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _StyledStat(
                label: "Total Shares",
                value: "$totalShares",
              ),
            ),
            Expanded(
              child: _StyledStat(
                label: "Recent Shares",
                value: "$recentShares",
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        _ShareInfoRow(
          label: "Shares by Method:",
          valueWidget: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: sharesByMethod.entries.map((e) =>
              Text("${e.key}: ${e.value}", style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary))
            ).toList(),
          ),
        ),
        const SizedBox(height: 7),
        _ShareInfoRow(
          label: "Top Platforms:",
          valueWidget: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: topPlatforms.map((e) =>
              Text("${e['method']}: ${e['count'] ?? 0}", style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary))
            ).toList(),
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Text("Social Shares: ",
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            Text("${shareStats['social_shares'] ?? 0}",
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary)),
            const SizedBox(width: 18),
            Text("Link Shares: ",
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            Text("${shareStats['link_shares'] ?? 0}",
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary)),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          "Engagement: Shares per View: ${engagementMetrics['shares_per_view'] ?? 0}, Shares per Like: ${engagementMetrics['shares_per_like'] ?? 0}",
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 13),

        // Navigation and Chart
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 18, color: Color(0xFFFF8C00)),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: _navigateBack,
            ),
            Expanded(
              child: Center(
                child: Text(
                  _currentPeriodLabel,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFFFF8C00)),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: _navigateForward,
            ),
          ],
        ),
        if (shareTrend.isNotEmpty)
          EngagementChartWidget(
            title: "Share Trend (Last 7 Days)",
            trendData: shareTrend,
            isShareChart: true,
            rangeStart: _currentStart,
            rangeEnd: _currentEnd,
            onRangeChange: (start, end) {
              setState(() {
                _currentStart = start;
                _currentEnd = end;
              });
              widget.onRangeChange?.call(start, end);
            },
          ),
      ],
    );
  }
}

class _StyledStat extends StatelessWidget {
  final String label;
  final String value;
  const _StyledStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: AppTextStyles.bodyLarge.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        )),
      ],
    );
  }
}

class _ShareInfoRow extends StatelessWidget {
  final String label;
  final Widget valueWidget;
  const _ShareInfoRow({required this.label, required this.valueWidget});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          )),
        ),
        Expanded(child: valueWidget),
      ],
    );
  }
}