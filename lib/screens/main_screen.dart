import 'package:db/models/user.dart';
import 'package:db/screens/dashboard_screen.dart';
import 'package:db/screens/records_screen.dart';
import 'package:db/services/postgres_service.dart';
import 'package:db/widgets/menu_drawer.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatefulWidget {
  final User? user;

  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late User _currentUser;
  late List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user ?? User.guest();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rebuildRecordsScreen();
  }

  void _rebuildRecordsScreen() {
    _widgetOptions = [
      RecordsScreen(
        userRole: _currentUser.role,
        onRefresh: _rebuildRecordsScreen,
        onEdit: _editRecord,
        onDelete: _deleteRecord,
      ),
      const DashboardScreen(),
      _buildProfileScreen(),
    ];
  }

  Widget _buildProfileScreen() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color.fromARGB(255, 239, 78, 215),
                    child: Icon(Icons.person, size: 40, color: const Color.fromARGB(255, 247, 83, 222)),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_currentUser.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Chip(label: Text(_currentUser.role.displayName, style: const TextStyle(color: Colors.white)), backgroundColor: const Color.fromARGB(255, 233, 82, 196)),
                        const SizedBox(height: 10),
                        Text('Email: ${_currentUser.email}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _buildStatCard('Участников', '89', Icons.people),
                _buildStatCard('Треков', '10', Icons.category),
                _buildStatCard('Аудиторий', '15', Icons.room),
                _buildStatCard('Занятий', '45', Icons.event),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: const Color.fromARGB(255, 251, 62, 223)),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Future<void> _editRecord(Map<String, dynamic> record) async {
    final type = record['type'] as String;
    final id = record['id'];

    Map<String, TextEditingController> controllers = {};
    String tableName = '';

    if (type == 'Участник') {
      tableName = 'Participant';
      controllers = {
        'surname': TextEditingController(text: record['surname']?.toString() ?? ''),
        'name': TextEditingController(text: record['name']?.toString() ?? ''),
        'fathername': TextEditingController(text: record['fathername']?.toString() ?? ''),
        'phone': TextEditingController(text: record['phone']?.toString() ?? ''),
        'email': TextEditingController(text: record['email']?.toString() ?? ''),
        'class': TextEditingController(text: record['class']?.toString() ?? ''), // если есть поле class
      };
    } else if (type == 'Трек') {
      tableName = 'Track';
      controllers = {
        'name': TextEditingController(text: record['name']?.toString() ?? 'Трек $id'),
        // Добавьте другие поля, если есть: 'description', 'capacity' и т.д.
      };
    } else if (type == 'Занятие') {
      tableName = 'Lesson';
      controllers = {
        'name': TextEditingController(text: record['name']?.toString() ?? 'Занятие $id'),
        'topic': TextEditingController(text: record['topic']?.toString() ?? ''),
        'lesson_name': TextEditingController(text: record['lesson_name']?.toString() ?? ''), // если есть
      };
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Редактирование этого типа не поддерживается')),
      );
      return;
    }

    if (controllers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нет полей для редактирования')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Редактировать $type #$id'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: controllers.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: TextFormField(
                    controller: entry.value,
                    decoration: InputDecoration(
                      labelText: entry.key,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () async {
              final params = <String, dynamic>{};
              for (var entry in controllers.entries) {
                final value = entry.value.text.trim();
                params[entry.key] = value.isEmpty ? null : value;
              }

              final setClause = params.keys.map((k) => '"$k" = @$k').join(', ');
              final sql = 'UPDATE "$tableName" SET $setClause WHERE id = $id';

              try {
                await PostgresService.executeUpdate(sql, params);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Запись успешно обновлена'), backgroundColor: Colors.green),
                );
                _rebuildRecordsScreen();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Ошибка обновления: $e'), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteRecord(Map<String, dynamic> record) async {
    final tableName = _getTableNameFromType(record['type'] as String);
    if (tableName.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить запись?'),
        content: Text('ID: ${record['id']}\n${record['title']}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await PostgresService.executeUpdate('DELETE FROM "$tableName" WHERE id = ${record['id']}', {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Запись удалена'), backgroundColor: Colors.green),
        );
        _rebuildRecordsScreen();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка удаления: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _getTableNameFromType(String type) {
    return switch (type) {
      'Участник' => 'Participant',
      'Трек' => 'Track',
      'Занятие' => 'Lesson',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 202, 22, 154),
        title: Row(
          children: [
            Image.asset('assets/logo_small.png', height: 30, errorBuilder: (_, __, ___) => const Icon(Icons.school, color: Color.fromARGB(255, 89, 5, 107))),
            const SizedBox(width: 10),
            const Text('IT-Школа'),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushReplacementNamed(context, '/')),
        ],
      ),
      drawer: MenuDrawer(user: _currentUser),
      body: _widgetOptions.isNotEmpty ? _widgetOptions[_selectedIndex] : const Center(child: CircularProgressIndicator()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        backgroundColor: Colors.pink[700],  // Цвет нижней панели под градиент
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.pink[200],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Записи'),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Панель'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
        ],
      ),
    );
  }
}