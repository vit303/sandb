import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../services/postgres_service.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final TextEditingController _sqlController = TextEditingController();

  List<Map<String, dynamic>> result = [];
  bool isLoading = false;
  String error = '';

  final List<String> _predefinedQueries = [
  // 1. Все участники (ФИО + город + учебное заведение)
  """
  SELECT 
    p.id,
    COALESCE(p.surname || ' ' || p.name || ' ' || COALESCE(p.fathername, ''), 'Участник ' || p.id) AS fio,
    c.city_name,
    ei.educational_institution_name
  FROM Participant p
  LEFT JOIN City c ON p.city_id = c.id
  LEFT JOIN Educational_institution ei ON p.educational_institution_id = ei.id
  ORDER BY p.surname, p.name;
  """,

  // 2. Статистика по трекам (количество участников на треке)
  """
  SELECT 
    t.id AS track_id,
    'Трек ' || t.id AS track_name,
    COUNT(pt.participant_id) AS participants_count
  FROM Track t
  LEFT JOIN Participant_track pt ON t.id = pt.track_id
  GROUP BY t.id
  ORDER BY participants_count DESC, t.id;
  """,

  // 3. Участники из Новосибирска (или любого другого города)
  """
  SELECT 
    p.id,
    COALESCE(p.surname || ' ' || p.name || ' ' || COALESCE(p.fathername, ''), 'Участник ' || p.id) AS fio,
    c.city_name,
    ei.educational_institution_name
  FROM Participant p
  LEFT JOIN City c ON p.city_id = c.id
  LEFT JOIN Educational_institution ei ON p.educational_institution_id = ei.id
  WHERE LOWER(c.city_name) LIKE '%новосибирск%'
     OR c.city_name IS NULL
  ORDER BY p.surname, p.name;
  """,
];

  final List<String> _queryNames = [
  'Все участники (ФИО + город + школа)',
  'Статистика по трекам (кол-во участников)',
  'Участники из Новосибирска',
];

  @override
  void initState() {
    super.initState();
    _sqlController.text = _predefinedQueries[0];
  }

  Future<void> _executeQuery() async {
    final query = _sqlController.text.trim();
    if (query.isEmpty) {
      setState(() => error = 'Введите SQL-запрос');
      return;
    }

    setState(() {
      isLoading = true;
      error = '';
      result = [];
    });

    try {
      final data = await PostgresService.executeQuery(query);
      setState(() => result = data);
    } catch (e) {
      setState(() => error = 'Ошибка выполнения запроса: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _exportToCsv() async {
    if (result.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нет данных для экспорта')),
      );
      return;
    }

    final rows = <List<dynamic>>[result.first.keys.toList()];
    rows.addAll(result.map((row) => row.values.toList()));

    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/query_result.csv');
    await file.writeAsString(csv);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Экспортировано в ${file.path}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Документы и запросы'),
        actions: [
          if (result.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _exportToCsv,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'Готовые запросы'),
              items: _queryNames.asMap().entries.map((e) {
                return DropdownMenuItem(value: e.key, child: Text(e.value));
              }).toList(),
              onChanged: (index) {
                if (index != null) {
                  _sqlController.text = _predefinedQueries[index];
                  result = [];
                  error = '';
                }
              },
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _sqlController,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'SQL-запрос (только SELECT)',
                border: OutlineInputBorder(),
                hintText: 'Введите свой запрос...',
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _executeQuery,
                child: isLoading
                    ? const CircularProgressIndicator(color: Color.fromARGB(255, 255, 180, 180))
                    : const Text('Выполнить запрос'),
              ),
            ),

            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(error,
                    style: const TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold)),
              ),

            const SizedBox(height: 10),

            Expanded(
              child: result.isEmpty
                  ? Center(
                      child: Text(
                        error.isEmpty
                            ? 'Результаты появятся после выполнения запроса'
                            : '',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: DataTable(
                          headingRowHeight: 56,
                          columns: result.first.keys
                              .map((key) => DataColumn(
                                    label: Text(key.toUpperCase(),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ))
                              .toList(),
                          rows: result
                              .map((row) => DataRow(
                                    cells: row.values
                                        .map((v) => DataCell(Text(
                                            v?.toString() ?? '',
                                            overflow: TextOverflow.ellipsis)))
                                        .toList(),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _sqlController.dispose();
    super.dispose();
  }
}