import 'package:db/screens/change_password_screen.dart';
import 'package:db/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../screens/crud_screen.dart';
import '../screens/documents_screen.dart';

class MenuDrawer extends StatelessWidget {
  final User user;

  const MenuDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = user.role == UserRole.admin;
    final bool canViewReferences = isAdmin || user.role != UserRole.guest;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Заголовок drawer
          UserAccountsDrawerHeader(
            accountName: Text(
              user.fullName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              radius: 40,
              backgroundColor: const Color.fromARGB(255, 253, 127, 192),
              child: Text(
                user.username[0].toUpperCase(),
                style: const TextStyle(fontSize: 36, color: Color(0xFF2C3E50)),
              ),
            ),
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 238, 72, 177),
            ),
          ),

          // Роль пользователя
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Chip(
              avatar: const Icon(Icons.person, color: Color.fromARGB(255, 166, 10, 127), size: 18),
              label: Text(
                user.role.displayName,
                style: const TextStyle(color: Color.fromARGB(255, 210, 27, 173), fontWeight: FontWeight.bold),
              ),
              backgroundColor: const Color.fromARGB(255, 250, 112, 183),
            ),
          ),
          const SizedBox(height: 10),

          // === Справочники === (адаптировано для IT-Школы)
          if (canViewReferences)
            ExpansionTile(
              leading: const Icon(Icons.library_books, color: Color.fromARGB(255, 182, 30, 118)),
              title: const Text('Справочники', style: TextStyle(fontWeight: FontWeight.bold)),
              initiallyExpanded: false,
              children: [
                _buildReferenceItem(context, 'Города', 'City', Icons.location_city),
                _buildReferenceItem(context, 'Учебные заведения', 'Educational_institution', Icons.school),
                _buildReferenceItem(context, 'Места работы', 'Place_of_work', Icons.work),
                _buildReferenceItem(context, 'Должности', 'Post', Icons.badge),
                _buildReferenceItem(context, 'Учёные звания', 'Academic_titles', Icons.star),
                _buildReferenceItem(context, 'Учёные степени', 'Academic_degree', Icons.auto_stories),
                _buildReferenceItem(context, 'Факультеты', 'Faculty', Icons.account_balance),
                _buildReferenceItem(context, 'Специальности', 'Specialty', Icons.book),
              ],
            ),

          // Документы и запросы
          _buildMenuItem(
            context,
            title: 'Документы и запросы',
            target: 'documents',
            icon: Icons.document_scanner,
          ),

          const Divider(),

          // Настройки
          ListTile(
            leading: const Icon(Icons.settings, color: Color.fromARGB(255, 129, 4, 125)),
            title: const Text('Настройки'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),

          // Смена пароля
          ListTile(
            leading: const Icon(Icons.lock, color: Color.fromARGB(255, 199, 21, 187)),
            title: const Text('Смена пароля'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangePasswordScreen(currentUser: user),
                ),
              );
            },
          ),

          // Руководство
          ListTile(
            leading: const Icon(Icons.help, color: Color.fromARGB(255, 120, 35, 173)),
            title: const Text('Руководство'),
            onTap: () => _showUserManual(context),
          ),

          // О программе
          ListTile(
            leading: const Icon(Icons.info, color: Color.fromARGB(255, 189, 26, 207)),
            title: const Text('О программе'),
            onTap: () => _showAbout(context),
          ),

          const Divider(),

          // Выход
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text('Выход', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Пункт справочника с человекочитаемым названием и иконкой
  ListTile _buildReferenceItem(
    BuildContext context,
    String title,
    String tableName,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color.fromARGB(255, 171, 27, 224)),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CrudScreen(
              tableName: tableName,
              displayName: title,
            ),
          ),
        );
      },
    );
  }

  // Общий пункт меню
  ListTile _buildMenuItem(
    BuildContext context, {
    required String title,
    required String target,
    IconData? icon,
  }) {
    return ListTile(
      leading: Icon(icon ?? Icons.table_chart, color: const Color.fromARGB(255, 190, 29, 164)),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        if (target == 'documents') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DocumentsScreen()),
          );
        }
      },
    );
  }

  // Диалоги справки (адаптировано для IT-Школы)
  void _showUserManual(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Руководство пользователя'),
        content: const SingleChildScrollView(
          child: Text(
            'Система предназначена для управления данными IT-Школы.\n\n'
            '• Справочники — просмотр и редактирование нормативно-справочной информации.\n'
            '• Документы — выполнение произвольных запросов к базе данных.\n'
            '• Роли определяют доступ к функциям системы.',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Закрыть')),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Система управления IT-Школой',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.school, size: 60),
      children: const [
        Text('Разработано в рамках лабораторных работ по дисциплине "Базы данных"'),
        Text('Студент: Леонтьев А.В.'),
        Text('Группа: АВТ-314'),
        Text('НГТУ, 2025'),
      ],
    );
  }
}