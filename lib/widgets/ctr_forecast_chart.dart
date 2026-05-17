import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/forecast.dart';

class CtrForecastChart extends StatelessWidget {
  final List<DailyMetric> history;
  final List<ForecastPoint> forecast;

  const CtrForecastChart(
      {super.key, required this.history, required this.forecast});

  @override
  Widget build(BuildContext context) {
    List<FlSpot> historySpots = [];
    List<FlSpot> forecastSpots = [];
    List<FlSpot> upperSpots = [];
    List<FlSpot> lowerSpots = [];

    int xIndex = 0;

    for (var h in history) {
      historySpots.add(FlSpot(xIndex.toDouble(), h.ctr));
      xIndex++;
    }

    // Connect the lines seamlessly
    if (history.isNotEmpty && forecast.isNotEmpty) {
      final lastX = (xIndex - 1).toDouble();
      final lastY = history.last.ctr;
      forecastSpots.add(FlSpot(lastX, lastY));
      upperSpots.add(FlSpot(lastX, lastY));
      lowerSpots.add(FlSpot(lastX, lastY));
    }

    for (var f in forecast) {
      forecastSpots.add(FlSpot(xIndex.toDouble(), f.predictedCtr));
      upperSpots.add(FlSpot(xIndex.toDouble(), f.upperBound));
      lowerSpots.add(FlSpot(xIndex.toDouble(), f.lowerBound));
      xIndex++;
    }

    // The index where "History" ends and "Forecast" begins
    final todayIndex = (history.length - 1).toDouble();

    return AspectRatio(
      aspectRatio: 1.5,
      child: Padding(
        padding: const EdgeInsets.only(right: 16.0), // Extra padding on right
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY:
                0.08, // Lock the maximum to 8% to prevent chaotic auto-scaling
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval:
                  0.02, // Only draw a horizontal line exactly every 2%
              getDrawingHorizontalLine: (value) =>
                  const FlLine(color: Colors.white10, strokeWidth: 1),
            ),

            // This creates the vertical dashed line marking "Today"
            extraLinesData: ExtraLinesData(
              verticalLines: [
                VerticalLine(
                  x: todayIndex,
                  color: Colors.grey.withOpacity(0.5),
                  strokeWidth: 1,
                  dashArray: [5, 5],
                ),
              ],
            ),

            titlesData: FlTitlesData(
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),

              // BULLETPROOF Y-AXIS
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize:
                      40, // Forces exactly 40px of space so labels don't overlap the chart
                  interval: 0.02,
                  getTitlesWidget: (value, meta) {
                    // Force the raw value into a clean 2-decimal number to avoid precision bugs
                    final double cleanValue =
                        double.parse(value.toStringAsFixed(2));

                    // ONLY render the label if it is exactly 0, 2%, 4%, 6%, or 8%
                    if (cleanValue == 0.00 ||
                        cleanValue == 0.02 ||
                        cleanValue == 0.04 ||
                        cleanValue == 0.06 ||
                        cleanValue == 0.08) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Text('${(cleanValue * 100).toInt()}%',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 11),
                            textAlign: TextAlign.right),
                      );
                    }
                    return const SizedBox
                        .shrink(); // Hide everything else completely
                  },
                ),
              ),

              // BULLETPROOF X-AXIS (Real Dates)
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    int index = value.toInt();

                    // Only show a label if it's the vertical divider ("Today") or every 8 days
                    bool isToday = index == todayIndex.toInt();
                    bool isEvenSpacing = index % 8 == 0;

                    if (!isToday && !isEvenSpacing)
                      return const SizedBox.shrink();

                    // Calculate real calendar dates
                    DateTime baseDate =
                        DateTime.now().subtract(Duration(days: history.length));
                    DateTime targetDate = baseDate.add(Duration(days: index));
                    String formattedDate =
                        DateFormat('dd MMM').format(targetDate);

                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(formattedDate,
                          style:
                              TextStyle(color: Colors.grey[500], fontSize: 10)),
                    );
                  },
                ),
              ),
            ),
            // BRING BACK THE LEFT AND BOTTOM BORDERS
            borderData: FlBorderData(
              show: true,
              border: const Border(
                bottom: BorderSide(color: Colors.white24, width: 1),
                left: BorderSide(color: Colors.white24, width: 1),
                right: BorderSide.none,
                top: BorderSide.none,
              ),
            ),
            lineBarsData: [
              // 0: Historical Line (Solid with Gradient Fill)
              LineChartBarData(
                spots: historySpots,
                isCurved: true,
                color: const Color(0xFF00E5FF),
                barWidth: 2,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF00E5FF).withOpacity(0.3),
                      const Color(0xFF00E5FF).withOpacity(0.0)
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              // 1: Forecast Line (Dashed)
              LineChartBarData(
                spots: forecastSpots,
                isCurved: true,
                color: const Color(0xFF00E5FF),
                barWidth: 2,
                dashArray: [5, 5],
                dotData: const FlDotData(show: false),
              ),
              // 2 & 3: Invisible Confidence Bounds
              LineChartBarData(
                  spots: upperSpots,
                  isCurved: true,
                  color: Colors.transparent,
                  dotData: const FlDotData(show: false)),
              LineChartBarData(
                  spots: lowerSpots,
                  isCurved: true,
                  color: Colors.transparent,
                  dotData: const FlDotData(show: false)),
            ],
            betweenBarsData: [
              BetweenBarsData(
                  fromIndex: 2,
                  toIndex: 3,
                  color: const Color(0xFF00E5FF).withOpacity(0.15))
            ],
          ),
        ),
      ),
    );
  }
}
