import 'package:flutter/material.dart';
import 'package:db/models/user.dart';
import 'package:db/services/postgres_service.dart';
import 'package:db/widgets/record_card.dart';

class RecordsScreen extends StatefulWidget {
  final UserRole userRole;
  final VoidCallback? onRefresh;
  final Function(Map<String, dynamic>)? onEdit;
  final Function(Map<String, dynamic>)? onDelete;

  const RecordsScreen({
    super.key,
    required this.userRole,
    this.onRefresh,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen>
    with SingleTickerProviderStateMixin {
  final List<Map<String, dynamic>> _allRecords = [];
  List<Map<String, dynamic>> _displayedRecords = [];
  String _selectedTab = 'Все';
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  late TabController _tabController;

  final List<String> _tabs = [
    'Все',
    'Участники',
    'Треки',
    'Занятия',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _selectedTab = 'Все';
    _tabController.index = 0;
    _loadRecords();
    _searchController.addListener(_applySearch);
    _tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      setState(() {
        _selectedTab = _tabs[_tabController.index];
        _applyFilterAndSearch();
      });
    }
  }

  void _applySearch() {
    setState(() {
      _applyFilterAndSearch();
    });
  }

  void _applyFilterAndSearch() {
    List<Map<String, dynamic>> temp = List.from(_allRecords);

    if (_selectedTab != 'Все') {
      final targetType = switch (_selectedTab) {
        'Участники' => 'Участник',
        'Треки' => 'Трек',
        'Занятия' => 'Занятие',
        _ => '',
      };
      temp = temp.where((r) => r['type'] == targetType).toList();
    }

    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      temp = temp.where((r) {
        return (r['title']?.toString() ?? '').toLowerCase().contains(query) ||
            (r['subtitle']?.toString() ?? '').toLowerCase().contains(query) ||
            (r['description']?.toString() ?? '').toLowerCase().contains(query);
      }).toList();
    }

    _displayedRecords = temp;
  }

  Future<void> _loadRecords() async {
    setState(() => _isLoading = true);
    _allRecords.clear();

    try {
      // Участники
      final participantsResult = await PostgresService.executeQuery('''
        SELECT 
          p.id,
          COALESCE(p.surname || ' ' || p.name || ' ' || COALESCE(p.fathername, ''), 'Участник ' || p.id) AS full_name
        FROM Participant p
        ORDER BY p.id
        LIMIT 50
      ''');

      final participants = participantsResult.map((row) {
        return {
          'id': row['id'],
          'title': row['full_name'] ?? 'Участник ${row['id']}',
          'subtitle': 'Школьник-участник',
          'description': 'IT-Школа',
          'type': 'Участник',
          'date': '2025-01-01',
          'status': 'Активен',
          'badges': <String>[],
          'color': Colors.blue,
          'icon': Icons.person,
        };
      }).toList();

      // Треки
      final tracksResult = await PostgresService.executeQuery('''
        SELECT id FROM Track ORDER BY id LIMIT 20
      ''');

      final tracks = tracksResult.map((row) {
        return {
          'id': row['id'],
          'title': 'Трек ${row['id']}',
          'subtitle': 'Образовательное направление',
          'description': 'Программа IT-школы',
          'type': 'Трек',
          'date': '2025-01-01',
          'status': 'Активен',
          'badges': <String>[],
          'color': Colors.green,
          'icon': Icons.category,
        };
      }).toList();

      // Занятия
      final lessonsResult = await PostgresService.executeQuery('''
        SELECT id FROM Lesson ORDER BY id LIMIT 30
      ''');

      final lessons = lessonsResult.map((row) {
        return {
          'id': row['id'],
          'title': 'Занятие ${row['id']}',
          'subtitle': 'Практическое занятие',
          'description': 'По расписанию',
          'type': 'Занятие',
          'date': '2025-01-01',
          'status': 'Запланировано',
          'badges': <String>[],
          'color': Colors.orange,
          'icon': Icons.event,
        };
      }).toList();

      _allRecords.addAll(participants);
      _allRecords.addAll(tracks);
      _allRecords.addAll(lessons);

      if (_allRecords.isEmpty) {
        _allRecords.add({
          'id': 999,
          'title': 'БД подключена',
          'subtitle': 'Таблицы пустые',
          'description': 'Добавьте данные',
          'type': 'Инфо',
          'date': DateTime.now().toString().substring(0, 10),
          'status': 'ОК',
          'badges': <String>['Подключение'],
          'color': Colors.grey,
          'icon': Icons.info,
        });
      }

      _applyFilterAndSearch();
    } catch (e) {
      print('Ошибка загрузки: $e');
      _allRecords.add({
        'id': -1,
        'title': 'Ошибка',
        'subtitle': 'Не удалось загрузить данные',
        'description': e.toString(),
        'type': 'Ошибка',
        'date': DateTime.now().toString().substring(0, 10),
        'status': 'Ошибка',
        'badges': <String>['БД'],
        'color': Colors.red,
        'icon': Icons.error,
      });
      _applyFilterAndSearch();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showDetails(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(record['title'] ?? 'Детали'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${record['id']}'),
            Text('Тип: ${record['type']}'),
            Text('Статус: ${record['status']}'),
            Text('Описание: ${record['description']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Закрыть')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: _tabs.map((t) => Tab(text: t)).toList(),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Поиск...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: _searchController.clear)
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                filled: true,
                fillColor: const Color.fromARGB(255, 255, 110, 236),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _displayedRecords.isEmpty
                    ? const Center(child: Text('Нет данных'))
                    : ListView.builder(
                        itemCount: _displayedRecords.length,
                        itemBuilder: (context, index) {
                          final record = _displayedRecords[index];
                          return RecordCard(
                            record: record,
                            userRole: widget.userRole,
                            onTap: () => _showDetails(record),
                            onEdit: (widget.userRole == UserRole.admin || widget.userRole == UserRole.teacher)
                                ? () => widget.onEdit?.call(record)
                                : null,
                            onDelete: widget.userRole == UserRole.admin
                                ? () => widget.onDelete?.call(record)
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: (widget.userRole == UserRole.admin || widget.userRole == UserRole.teacher)
          ? FloatingActionButton(
              onPressed: () {
                _loadRecords();
                widget.onRefresh?.call();
              },
              child: const Icon(Icons.refresh),
            )
          : null,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.removeListener(_applySearch);
    _searchController.dispose();
    super.dispose();
  }
}