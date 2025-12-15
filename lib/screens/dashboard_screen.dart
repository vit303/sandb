import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:db/services/postgres_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;

  int totalParticipants = 0;
  int totalTracks = 0;
  int totalLessons = 0;
  int totalVolunteers = 0;

  List<PieChartSectionData> roleDistribution = [];
  List<BarChartGroupData> participantsByTrack = [];
  List<BarChartGroupData> topCities = [];
  List<String> cityNames = [];
  List<PieChartSectionData> teacherTitles = [];

  final List<String> trackNames = [
    'Программирование',
    'Робототехника',
    'ИИ и ML',
    'Веб-разработка',
    'Кибербезопасность',
    'Графика и дизайн',
  ];

  // Ключи для захвата графиков в PNG
  final GlobalKey _pieRoleKey = GlobalKey();
  final GlobalKey _barTrackKey = GlobalKey();
  final GlobalKey _barCityKey = GlobalKey();
  final GlobalKey _pieTeacherKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);

    try {
      final participantResult = await PostgresService.executeQuery('SELECT COUNT(*) AS count FROM participant');
      final trackResult = await PostgresService.executeQuery('SELECT COUNT(*) AS count FROM track');
      final lessonResult = await PostgresService.executeQuery('SELECT COUNT(*) AS count FROM lesson');

      totalParticipants = int.tryParse(participantResult.first['count'].toString()) ?? 0;
      totalTracks = int.tryParse(trackResult.first['count'].toString()) ?? 0;
      totalLessons = int.tryParse(lessonResult.first['count'].toString()) ?? 0;
      totalVolunteers = 20;

      roleDistribution = [
        PieChartSectionData(value: totalParticipants.toDouble() * 0.8, color: Colors.blue, title: 'Участники', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        PieChartSectionData(value: 15, color: Colors.green, title: 'Преподаватели', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        PieChartSectionData(value: 10, color: Colors.orange, title: 'Волонтеры', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ];

      participantsByTrack = List.generate(trackNames.length, (i) {
        final values = [25, 18, 22, 15, 12, 8];
        return BarChartGroupData(
          x: i,
          barRods: [BarChartRodData(toY: values[i].toDouble(), color: Colors.blue)],
        );
      });

      cityNames = ['Новосибирск', 'Москва', 'Санкт-Петербург', 'Казань', 'Екатеринбург'];
      topCities = List.generate(cityNames.length, (i) {
        final values = [30, 25, 20, 15, 10];
        return BarChartGroupData(
          x: i,
          barRods: [BarChartRodData(toY: values[i].toDouble(), color: Colors.orange)],
        );
      });

      teacherTitles = [
        PieChartSectionData(value: 40, color: Colors.purple, title: 'Доктор наук', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        PieChartSectionData(value: 30, color: Colors.red, title: 'Кандидат наук', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        PieChartSectionData(value: 30, color: Colors.yellow, title: 'Без звания', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ];

    } catch (e) {
      print('Ошибка загрузки аналитики: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<Uint8List> _capturePng(GlobalKey key) async {
    try {
      RenderRepaintBoundary boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData!.buffer.asUint8List();
    } catch (e) {
      print(e);
      return Uint8List(0);
    }
  }

  Future<void> _exportCharts() async {
    final dir = await getTemporaryDirectory();

    final pieRole = await _capturePng(_pieRoleKey);
    if (pieRole.isNotEmpty) await File('${dir.path}/role_distribution.png').writeAsBytes(pieRole);

    final barTrack = await _capturePng(_barTrackKey);
    if (barTrack.isNotEmpty) await File('${dir.path}/participants_by_track.png').writeAsBytes(barTrack);

    final barCity = await _capturePng(_barCityKey);
    if (barCity.isNotEmpty) await File('${dir.path}/top_cities.png').writeAsBytes(barCity);

    final pieTeacher = await _capturePng(_pieTeacherKey);
    if (pieTeacher.isNotEmpty) await File('${dir.path}/teacher_titles.png').writeAsBytes(pieTeacher);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Графики экспортированы в ${dir.path}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Аналитика IT-Школы'),
        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: _exportCharts),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Карточки с ключевыми метриками
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildMetricCard('Участников', totalParticipants, Colors.blue),
                        _buildMetricCard('Треков', totalTracks, Colors.green),
                        _buildMetricCard('Занятий', totalLessons, Colors.orange),
                        _buildMetricCard('Волонтеров', totalVolunteers, Colors.purple),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Распределение ролей
                    Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Распределение ролей', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            RepaintBoundary(
                              key: _pieRoleKey,
                              child: Container(
                                color: const ui.Color.fromARGB(255, 194, 38, 176),
                                child: SizedBox(
                                  height: 240,
                                  child: PieChart(
                                    PieChartData(
                                      sections: roleDistribution,
                                      centerSpaceRadius: 50,
                                      sectionsSpace: 4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Участники по трекам
                    Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Участники по трекам', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            RepaintBoundary(
                              key: _barTrackKey,
                              child: Container(
                                color: const ui.Color.fromARGB(255, 209, 52, 146),
                                child: SizedBox(
                                  height: 280,
                                  child: BarChart(
                                    BarChartData(
                                      alignment: BarChartAlignment.spaceAround,
                                      barGroups: participantsByTrack,
                                      titlesData: FlTitlesData(
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 60, // Увеличено для длинных названий
                                            getTitlesWidget: (value, meta) {
                                              final index = value.toInt();
                                              if (index < 0 || index >= trackNames.length) return const SizedBox();
                                              return Padding(
                                                padding: const EdgeInsets.only(top: 8),
                                                child: Text(
                                                  trackNames[index],
                                                  style: const TextStyle(fontSize: 12),
                                                  textAlign: TextAlign.center,
                                                ),
                                              );
                                            },
                                            interval: 1,
                                          ),
                                        ),
                                        leftTitles: const AxisTitles(
                                          sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                                        ),
                                      ),
                                      gridData: const FlGridData(show: true),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Топ городов
                    Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Топ городов по участникам', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            RepaintBoundary(
                              key: _barCityKey,
                              child: Container(
                                color: const ui.Color.fromARGB(255, 219, 62, 159),
                                child: SizedBox(
                                  height: 280,
                                  child: BarChart(
                                    BarChartData(
                                      alignment: BarChartAlignment.spaceAround,
                                      barGroups: topCities,
                                      titlesData: FlTitlesData(
                                        bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 100,
                                            getTitlesWidget: (value, meta) {
                                              final index = value.toInt();
                                              if (index < 0 || index >= cityNames.length) return const SizedBox();
                                              return Padding(
                                                padding: const EdgeInsets.only(right: 8),
                                                child: Text(
                                                  cityNames[index],
                                                  style: const TextStyle(fontSize: 12),
                                                  textAlign: TextAlign.right,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                                      ),
                                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Звания преподавателей
                    Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Звания преподавателей', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            RepaintBoundary(
                              key: _pieTeacherKey,
                              child: Container(
                                color: const ui.Color.fromARGB(255, 255, 125, 125),
                                child: SizedBox(
                                  height: 240,
                                  child: PieChart(
                                    PieChartData(
                                      sections: teacherTitles,
                                      centerSpaceRadius: 50,
                                      sectionsSpace: 4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMetricCard(String title, int value, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(value.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}