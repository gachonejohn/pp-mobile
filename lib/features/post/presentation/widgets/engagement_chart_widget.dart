import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class EngagementChartWidget extends StatefulWidget {
  final List<Map<String, dynamic>> trendData;
  final String title;
  final bool isShareChart;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final void Function(DateTime start, DateTime end)? onRangeChange;

  const EngagementChartWidget({
    Key? key,
    required this.trendData,
    required this.rangeStart,
    required this.rangeEnd,
    required this.onRangeChange,
    this.title = "Engagements Last 30 Days",
    this.isShareChart = false,
  }) : super(key: key);

  @override
  State<EngagementChartWidget> createState() => _EngagementChartWidgetState();
}

class _EngagementChartWidgetState extends State<EngagementChartWidget> {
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
      if (widget.isShareChart) {
        _currentStart = _currentStart.subtract(const Duration(days: 7));
        _currentEnd = _currentEnd.subtract(const Duration(days: 7));
      } else {
        _currentStart = DateTime(_currentStart.year, _currentStart.month - 1, 1);
        _currentEnd = DateTime(_currentStart.year, _currentStart.month + 1, 0);
      }
    });
    widget.onRangeChange?.call(_currentStart, _currentEnd);
  }

  void _navigateForward() {
    setState(() {
      if (widget.isShareChart) {
        _currentStart = _currentStart.add(const Duration(days: 7));
        _currentEnd = _currentEnd.add(const Duration(days: 7));
      } else {
        _currentStart = DateTime(_currentStart.year, _currentStart.month + 1, 1);
        _currentEnd = DateTime(_currentStart.year, _currentStart.month + 2, 0);
      }
    });
    widget.onRangeChange?.call(_currentStart, _currentEnd);
  }

  String get _currentPeriodLabel {
    if (widget.isShareChart) {
      final df = DateFormat('MMM d');
      return "${df.format(_currentStart)}–${df.format(_currentEnd)}";
    } else {
      return DateFormat('MMMM yyyy').format(_currentStart);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.trendData;
    if (data.isEmpty) {
      return const SizedBox(
        height: 165,
        child: Center(child: Text('No engagement data')),
      );
    }

    final spots = <FlSpot>[];
    final labels = <String>[];
    final fullDates = <String>[];
    for (int i = 0; i < data.length; i++) {
      final e = data[i];
      double count = (e['count'] ?? e['shares'] ?? e['views'] ?? e['total'] ?? 0).toDouble();
      spots.add(FlSpot(i.toDouble(), count));
      final date = DateTime.parse(e['date']);
      labels.add('${date.day}');
      fullDates.add(DateFormat('yyyy-MM-dd').format(date));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 20,
            height: 1.25,
            letterSpacing: -0.41,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 18),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: _navigateBack,
            ),
            Expanded(
              child: Center(
                child: Text(
                  _currentPeriodLabel,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 18),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: _navigateForward,
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 165,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: (data.length * 42).clamp(250, 2000).toDouble(),
              child: LineChart(
                LineChartData(
                  minY: 0,
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              color: Color(0xFF6C7278),
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: data.length > 10 ? (widget.isShareChart ? 1 : 5) : 1,
                        getTitlesWidget: (value, meta) {
                          int idx = value.toInt();
                          bool show;
                          if (widget.isShareChart) {
                            show = true;
                          } else {
                            show = idx == 0 || idx == data.length - 1 || idx % 5 == 0;
                          }
                          if (idx >= 0 && idx < labels.length && show) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                labels[idx],
                                style: const TextStyle(
                                  color: Color(0xFF6C7278),
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: false,
                      color: const Color(0xFF053875),
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                      ),
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final idx = spot.x.toInt();
                          if (idx >= 0 && idx < fullDates.length) {
                            return LineTooltipItem(
                              'Date: ${fullDates[idx]}\nValue: ${spot.y.toInt()}',
                              const TextStyle(color: Colors.white, fontSize: 13),
                            );
                          }
                          return null;
                        }).toList();
                      },
                    ),
                    handleBuiltInTouches: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}