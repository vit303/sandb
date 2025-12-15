import 'package:db/settings/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final List<String> _fonts = ['Roboto', 'OpenSans', 'Montserrat'];
  final List<int> _fontSizes = [12, 14, 16, 18, 20, 22, 24];

  // Динамический градиент в зависимости от темы
  BoxDecoration _cardDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4A148C), // Тёмно-фиолетовый
            Color(0xFF880E4F), // Тёмно-розовый
            Color(0xFFC2185B), // Розовый акцент
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      );
    } else {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF0F5), // Нежно-розовый
            Color(0xFFFFE4E1),
            Color(0xFFFFC1E3),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Цвета текста — тёмные в dark mode, розовые в light
    final titleStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 16,
      color: isDark ? Colors.white : Colors.pink[800],
    );

    final subtitleStyle = TextStyle(
      fontSize: 14,
      color: isDark ? Colors.pink[200] : Colors.pinkAccent,
    );

    final dropdownTextStyle = TextStyle(
      color: isDark ? Colors.pink[100] : Colors.pinkAccent,
    );

    final dropdownBgColor = isDark ? Colors.pink[900]!.withOpacity(0.9) : Colors.pink[50];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color.fromARGB(255, 136, 14, 79) // Тёмно-розовый в dark mode
            : const Color.fromARGB(255, 220, 64, 147),
        title: const Text('Настройки'),
        elevation: 4,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),

          // Шрифт
          Container(
            decoration: _cardDecoration(context),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              title: Text('Шрифт', style: titleStyle),
              subtitle: Text(settings.fontFamily, style: subtitleStyle),
              trailing: DropdownButton<String>(
                value: settings.fontFamily,
                dropdownColor: dropdownBgColor,
                style: dropdownTextStyle,
                underline: Container(),
                items: _fonts.map((font) {
                  return DropdownMenuItem<String>(
                    value: font,
                    child: Text(font, style: dropdownTextStyle),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) settings.setFontFamily(value);
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Размер шрифта
          Container(
            decoration: _cardDecoration(context),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              title: Text('Размер шрифта', style: titleStyle),
              subtitle: Text('${settings.fontSize.toInt()} pt', style: subtitleStyle),
              trailing: DropdownButton<int>(
                value: settings.fontSize.toInt(),
                dropdownColor: dropdownBgColor,
                style: dropdownTextStyle,
                underline: Container(),
                items: _fontSizes.map((size) {
                  return DropdownMenuItem<int>(
                    value: size,
                    child: Text('$size pt', style: dropdownTextStyle),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) settings.setFontSize(value.toDouble());
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Язык приложения
          Container(
            decoration: _cardDecoration(context),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              title: Text('Язык приложения', style: titleStyle),
              subtitle: Text(
                settings.locale.languageCode == 'ru' ? 'Русский' : 'English',
                style: subtitleStyle,
              ),
              trailing: DropdownButton<Locale>(
                value: settings.locale,
                dropdownColor: dropdownBgColor,
                style: dropdownTextStyle,
                underline: Container(),
                items: const [
                  DropdownMenuItem(value: Locale('ru', 'RU'), child: Text('Русский')),
                  DropdownMenuItem(value: Locale('en', 'US'), child: Text('English')),
                ].map((item) {
                  return DropdownMenuItem<Locale>(
                    value: item.value,
                    child: Text(item.child?.toStringShort() ?? '', style: dropdownTextStyle),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) settings.setLocale(value);
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Тёмная тема
          Container(
            decoration: _cardDecoration(context),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              title: Text('Тёмная тема', style: titleStyle),
              value: settings.isDarkMode,
              onChanged: (value) => settings.setDarkMode(value),
              activeColor: Colors.pink[300],
              activeTrackColor: Colors.pink[700],
              inactiveThumbColor: isDark ? Colors.pink[800] : Colors.pink[100],
              inactiveTrackColor: isDark ? Colors.pink[900] : Colors.pink[50],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}