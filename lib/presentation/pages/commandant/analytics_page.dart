import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../viewmodel/analytics_viewmodel.dart';

class ServiceBooking {
  final String serviceName;
  final int bookings;

  ServiceBooking(this.serviceName, this.bookings);
}

class ApplicationTypeData {
  final String type;
  final int count;

  ApplicationTypeData(this.type, this.count);
}

class ActivityPoint {
  final String label;
  final int value;

  ActivityPoint(this.label, this.value);
}

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AnalyticsViewModel()..fetchAnalytics(),
      child: const Scaffold(
        appBar: AnalyticsAppBar(),
        body: AnalyticsContent(),
      ),
    );
  }
}

class AnalyticsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AnalyticsAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Аналитика'),
      centerTitle: true,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class AnalyticsContent extends StatelessWidget {
  const AnalyticsContent({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AnalyticsViewModel>();

    if (vm.loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final serviceData = vm.bookingsByService.entries
        .map((e) => ServiceBooking(e.key, e.value))
        .toList();

    final applicationTypeData = vm.applicationsByType.entries
        .map((e) => ApplicationTypeData(e.key, e.value))
        .toList();

    final weeklyActivityData = vm.activityByDay.entries
        .map((e) => ActivityPoint(e.key, e.value))
        .toList();

    return RefreshIndicator(
      onRefresh: vm.fetchAnalytics,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateFilter(context, vm),
            const SizedBox(height: 20),

            const Text(
              'Основные показатели',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.35,
              children: [
                _statCard(
                  title: 'Всего заявок',
                  value: vm.totalApplications.toString(),
                  icon: Icons.assignment_outlined,
                ),
                _statCard(
                  title: 'Новых заявок',
                  value: vm.pendingApplications.toString(),
                  icon: Icons.fiber_new_outlined,
                ),
                _statCard(
                  title: 'Всего бронирований',
                  value: vm.totalBookings.toString(),
                  icon: Icons.calendar_month_outlined,
                ),
                _statCard(
                  title: 'Популярная услуга',
                  value: vm.topService.isEmpty ? '-' : vm.topService,
                  icon: Icons.local_laundry_service_outlined,
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Аналитика новостей',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.35,
              children: [
                _statCard(
                  title: 'Всего новостей',
                  value: vm.totalNews.toString(),
                  icon: Icons.newspaper_outlined,
                ),
                _statCard(
                  title: 'Всего комментариев',
                  value: vm.totalComments.toString(),
                  icon: Icons.mode_comment_outlined,
                ),
                _statCard(
                  title: 'Самый активный этаж',
                  value: vm.mostActiveFloorLabel,
                  icon: Icons.apartment_outlined,
                ),
                _statCard(
                  title: 'Среднее комментариев на новость',
                  value: vm.averageCommentsPerNews.toStringAsFixed(1),
                  icon: Icons.analytics_outlined,
                ),
              ],
            ),

            const SizedBox(height: 28),

            _sectionTitle('Статусы заявок'),
            const SizedBox(height: 10),
            _chartCard(
              child: SizedBox(
                height: 300,
                child: vm.applicationsByStatus.isEmpty
                    ? const Center(child: Text('Нет данных'))
                    : SfCircularChart(
                        legend: const Legend(isVisible: true),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <CircularSeries>[
                          PieSeries<MapEntry<String, int>, String>(
                            dataSource:
                                vm.applicationsByStatus.entries.toList(),
                            xValueMapper: (data, _) => data.key,
                            yValueMapper: (data, _) => data.value,
                            dataLabelSettings:
                                const DataLabelSettings(isVisible: true),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 28),

            _sectionTitle('Бронирования по услугам'),
            const SizedBox(height: 10),
            _chartCard(
              child: SizedBox(
                height: 320,
                child: serviceData.isEmpty
                    ? const Center(child: Text('Нет данных'))
                    : SfCartesianChart(
                        primaryXAxis: CategoryAxis(labelRotation: 30),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <CartesianSeries<ServiceBooking, String>>[
                          ColumnSeries<ServiceBooking, String>(
                            dataSource: serviceData,
                            xValueMapper: (data, _) => data.serviceName,
                            yValueMapper: (data, _) => data.bookings,
                            dataLabelSettings: const DataLabelSettings(
                              isVisible: true,
                              labelAlignment: ChartDataLabelAlignment.top,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 28),

            _sectionTitle('Типы заявлений'),
            const SizedBox(height: 10),
            _chartCard(
              child: SizedBox(
                height: 300,
                child: applicationTypeData.isEmpty
                    ? const Center(child: Text('Нет данных'))
                    : SfCircularChart(
                        legend: const Legend(isVisible: true),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <CircularSeries>[
                          DoughnutSeries<ApplicationTypeData, String>(
                            dataSource: applicationTypeData,
                            xValueMapper: (data, _) => data.type,
                            yValueMapper: (data, _) => data.count,
                            dataLabelSettings:
                                const DataLabelSettings(isVisible: true),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 28),

            _sectionTitle('Общая активность по дням'),
            const SizedBox(height: 10),
            _chartCard(
              child: SizedBox(
                height: 320,
                child: weeklyActivityData.every((e) => e.value == 0)
                    ? const Center(child: Text('Нет данных'))
                    : SfCartesianChart(
                        primaryXAxis: CategoryAxis(),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <CartesianSeries<ActivityPoint, String>>[
                          LineSeries<ActivityPoint, String>(
                            dataSource: weeklyActivityData,
                            xValueMapper: (data, _) => data.label,
                            yValueMapper: (data, _) => data.value,
                            markerSettings:
                                const MarkerSettings(isVisible: true),
                            dataLabelSettings:
                                const DataLabelSettings(isVisible: true),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 28),

            _sectionTitle('Сводная таблица'),
            const SizedBox(height: 10),
            _tableCard(vm),

            const SizedBox(height: 28),

            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.download),
                label: const Text('Экспорт аналитики в CSV'),
                onPressed: () async {
                  final directory = await getApplicationDocumentsDirectory();
                  final path = '${directory.path}/analytics.csv';
                  final file = File(path);

                  final buffer = StringBuffer();

                  buffer.writeln('ОСНОВНЫЕ KPI');
                  buffer.writeln('Всего заявок,${vm.totalApplications}');
                  buffer.writeln('Новых заявок,${vm.pendingApplications}');
                  buffer.writeln('Всего бронирований,${vm.totalBookings}');
                  buffer.writeln('Популярная услуга,${vm.topService}');
                  buffer.writeln('Всего новостей,${vm.totalNews}');
                  buffer.writeln('Всего комментариев,${vm.totalComments}');
                  buffer.writeln(
                    'Среднее комментариев на новость,${vm.averageCommentsPerNews.toStringAsFixed(1)}',
                  );
                  buffer.writeln('Самый активный этаж,${vm.mostActiveFloorLabel}');

                  buffer.writeln('');
                  buffer.writeln('Статусы заявок');
                  buffer.writeln('Статус,Количество');
                  vm.applicationsByStatus.forEach((key, value) {
                    buffer.writeln('$key,$value');
                  });

                  buffer.writeln('');
                  buffer.writeln('Типы заявлений');
                  buffer.writeln('Тип,Количество');
                  vm.applicationsByType.forEach((key, value) {
                    buffer.writeln('$key,$value');
                  });

                  buffer.writeln('');
                  buffer.writeln('Бронирования по услугам');
                  buffer.writeln('Услуга,Количество');
                  vm.bookingsByService.forEach((key, value) {
                    buffer.writeln('$key,$value');
                  });

                  buffer.writeln('');
                  buffer.writeln('Активность по дням');
                  buffer.writeln('День,Активность');
                  vm.activityByDay.forEach((key, value) {
                    buffer.writeln('$key,$value');
                  });

                  await file.writeAsString(buffer.toString());

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Файл сохранён: $path'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateFilter(BuildContext context, AnalyticsViewModel vm) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: vm.startDate ?? DateTime.now(),
                  firstDate: DateTime(2023),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  vm.setStartDate(date);
                }
              },
              icon: const Icon(Icons.date_range),
              label: Text(
                vm.startDate == null
                    ? 'Дата с'
                    : vm.startDate!.toString().substring(0, 10),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: vm.endDate ?? DateTime.now(),
                  firstDate: DateTime(2023),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  vm.setEndDate(date);
                }
              },
              icon: const Icon(Icons.date_range_outlined),
              label: Text(
                vm.endDate == null
                    ? 'Дата по'
                    : vm.endDate!.toString().substring(0, 10),
              ),
            ),
            ElevatedButton.icon(
              onPressed: vm.fetchAnalytics,
              icon: const Icon(Icons.filter_alt_outlined),
              label: const Text('Применить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _chartCard({required Widget child}) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: child,
      ),
    );
  }

  Widget _tableCard(AnalyticsViewModel vm) {
    final rows = <Map<String, String>>[
      {
        'metric': 'Всего заявок',
        'value': vm.totalApplications.toString(),
      },
      {
        'metric': 'Новых заявок',
        'value': vm.pendingApplications.toString(),
      },
      {
        'metric': 'Всего бронирований',
        'value': vm.totalBookings.toString(),
      },
      {
        'metric': 'Всего новостей',
        'value': vm.totalNews.toString(),
      },
      {
        'metric': 'Всего комментариев',
        'value': vm.totalComments.toString(),
      },
      {
        'metric': 'Популярная услуга',
        'value': vm.topService.isEmpty ? '-' : vm.topService,
      },
      {
        'metric': 'Самый активный этаж',
        'value': vm.mostActiveFloorLabel,
      },
    ];

    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Показатель')),
            DataColumn(label: Text('Значение')),
          ],
          rows: rows.map((row) {
            return DataRow(
              cells: [
                DataCell(Text(row['metric']!)),
                DataCell(Text(row['value']!)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22),
                const SizedBox(height: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}