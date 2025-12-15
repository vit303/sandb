import 'package:db/models/user.dart';
import 'package:flutter/material.dart';

class RecordCard extends StatelessWidget {
  final Map<String, dynamic> record;
  final UserRole? userRole;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const RecordCard({
    super.key,
    required this.record,
    this.userRole,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  // Безопасное получение цвета
  Color _getCardColor() {
    if (record['color'] is Color) {
      return record['color'] as Color;
    }
    return const Color.fromARGB(255, 249, 97, 150); // fallback
  }

  // Безопасное получение иконки
  IconData _getIcon() {
    if (record['icon'] is IconData) {
      return record['icon'] as IconData;
    }
    return Icons.info;
  }

  // Безопасное получение статуса цвета
  Color _getStatusColor(String? status) {
    final s = status?.toLowerCase() ?? '';
    if (s.contains('активен') || s.contains('запланировано')) {
      return Colors.green;
    }
    if (s.contains('на рассмотрении')) {
      return Colors.orange;
    }
    return Colors.grey;
  }

  // Безопасное получение списка бейджей как List<String>
  List<String> _getBadges() {
    final List<String> badges = [];
    final rawBadges = record['badges'];

    if (rawBadges == null) return badges;

    if (rawBadges is List) {
      for (var badge in rawBadges) {
        badges.add(badge.toString());
      }
    } else if (rawBadges is String) {
      badges.add(rawBadges);
    }

    return badges;
  }

  @override
Widget build(BuildContext context) {
  final color = _getCardColor();  // Оставляем ваш текущий цвет для иконки и акцентов
  final icon = _getIcon();
  final title = record['title']?.toString() ?? 'Без названия';
  final subtitle = record['subtitle']?.toString() ?? '';
  final status = record['status']?.toString() ?? 'Не определён';
  final type = record['type']?.toString() ?? '';
  final date = record['date']?.toString() ?? '';
  final badges = _getBadges();

  return Card(
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Colors.pink[100]!, width: 1),  // Нежная розовая обводка
    ),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color.fromARGB(255, 248, 71, 130)!,    // Очень нежный розовый
            const Color.fromARGB(255, 240, 73, 198)!,   // Чуть насыщеннее
            const Color.fromARGB(255, 189, 2, 127),        // Переход в белый для мягкости
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Верхняя строка: иконка типа + заголовок + статус
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Иконка типа
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 12),

                  // Заголовок и статус
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(status, style: const TextStyle(fontSize: 12, color: Colors.white)),
                          backgroundColor: _getStatusColor(status),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Подзаголовок и описание
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                record['description']?.toString() ?? '',
                style: const TextStyle(fontSize: 12),
              ),

              // Бейджи, если есть
              if (badges.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: badges.map((badge) {
                      return Chip(
                        label: Text(
                          badge,
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: const Color.fromARGB(255, 147, 27, 135),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
                ),

              // Нижняя строка: дата, тип и действия
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    // Дата и тип
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: Color.fromARGB(255, 84, 39, 139)),
                        const SizedBox(width: 4),
                        Text(date, style: const TextStyle(fontSize: 12, color: Color.fromARGB(255, 84, 39, 139))),
                        const SizedBox(width: 12),
                        const Icon(Icons.category, size: 14, color: Color.fromARGB(255, 84, 39, 139)),
                        const SizedBox(width: 4),
                        Text(type, style: const TextStyle(fontSize: 12, color: Color.fromARGB(255, 84, 39, 139))),
                      ],
                    ),

                    const Spacer(),

                    // Кнопки действий (для админа/преподавателя/волонтера)
                    if (userRole == UserRole.admin ||
                        userRole == UserRole.teacher ||
                        userRole == UserRole.volunteer)
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_red_eye, size: 18, color: Colors.grey),
                            onPressed: onTap,
                            tooltip: 'Просмотр',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          if (onEdit != null)
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18, color: Color.fromARGB(255, 227, 37, 164)),
                              onPressed: onEdit,
                              tooltip: 'Редактировать',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          if (onDelete != null &&
                              (userRole == UserRole.admin))
                            IconButton(
                              icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                              onPressed: onDelete,
                              tooltip: 'Удалить',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}