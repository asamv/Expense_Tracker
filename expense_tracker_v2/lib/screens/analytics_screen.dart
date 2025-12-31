import 'package:expense_tracker_v2/providers/analytics_provider.dart';
import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'package:expense_tracker_v2/services/pdf_report_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late AnalyticsProvider _analyticsProvider;
  late TooltipBehavior _tooltipBehavior;

  @override
  void initState() {
    super.initState();
    _analyticsProvider = AnalyticsProvider();
    _tooltipBehavior = TooltipBehavior(enable: true);
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      _analyticsProvider.fetchTransactions(userId, DateRange.lastMonth);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _analyticsProvider,
      child: Scaffold(
        appBar: AppBar(title: const Text('Analytics')),
        body: Consumer<AnalyticsProvider>(
          builder: (context, provider, child) {
            return Column(
              children: [
                _buildDateRangeSelector(context, provider),
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : provider.transactions.isEmpty
                          ? const Center(child: Text('No data for this period.'))
                          : SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle('Balance Over Time'),
                                  const SizedBox(height: 16),
                                  _buildLineChart(provider),
                                  const SizedBox(height: 32),
                                  _buildSectionTitle('Expense Breakdown'),
                                  _buildPieChart(provider),
                                ],
                              ),
                            ),
                ),
                _buildDownloadButton(context, provider),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildDateRangeSelector(BuildContext context, AnalyticsProvider provider) {
    final userId = context.read<AuthProvider>().currentUser?.id ?? '';
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SegmentedButton<DateRange>(
        segments: const [
          ButtonSegment(value: DateRange.lastWeek, label: Text('Week')),
          ButtonSegment(value: DateRange.lastMonth, label: Text('Month')),
          ButtonSegment(value: DateRange.lastYear, label: Text('Year')),
        ],
        selected: {provider.selectedRange},
        onSelectionChanged: (newSelection) {
          provider.fetchTransactions(userId, newSelection.first);
        },
      ),
    );
  }

  Widget _buildLineChart(AnalyticsProvider provider) {
    return SfCartesianChart(
      primaryXAxis: const CategoryAxis(),
      tooltipBehavior: _tooltipBehavior,
      series: <CartesianSeries<ChartDataPoint, String>>[
        LineSeries<ChartDataPoint, String>(
          dataSource: provider.balanceChartData,
          xValueMapper: (ChartDataPoint data, _) => data.x,
          yValueMapper: (ChartDataPoint data, _) => data.y,
          name: 'Balance',
        )
      ],
    );
  }

  Widget _buildPieChart(AnalyticsProvider provider) {
    return SfCircularChart(
      series: <CircularSeries<ChartDataPoint, String>>[
        DoughnutSeries<ChartDataPoint, String>(
          dataSource: provider.expenseByCategoryChartData,
          xValueMapper: (ChartDataPoint data, _) => data.x,
          yValueMapper: (ChartDataPoint data, _) => data.y,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        )
      ],
    );
  }

  Widget _buildDownloadButton(BuildContext context, AnalyticsProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton.icon(
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text('Download Report'),
        // The button is now always enabled if there are transactions.
        onPressed: provider.transactions.isEmpty
            ? null
            : () async {
                final reportService = PdfReportService();
                try {
                  final result = await reportService.generateReport(provider.transactions, provider.selectedRange.name);
                  if (!context.mounted) return;

                  if (kIsWeb) {
                     ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Report is downloading...')),
                    );
                  } else {
                    OpenFile.open(result);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to generate report: $e')),
                    );
                  }
                }
              },
      ),
    );
  }
}
