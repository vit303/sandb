import 'package:db/models/user.dart';
import 'package:db/screens/main_screen.dart';
import 'package:db/services/postgres_service.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _connectionError = false;

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _connectionError = false;
    });

    try {
      final connection = await PostgresService.getConnection();
      if (connection.isOpen) {
        print('Подключение успешно!');
        setState(() => _connectionError = false);
      }
    } catch (e) {
      print('Ошибка подключения: $e');
      setState(() => _connectionError = true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    final user = await PostgresService.authenticate(username, password);

    if (user != null) {
      _navigateToMain(user);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Неверный логин или пароль'),
          backgroundColor: Colors.red,
        ),
      );
      // Гостевой режим при неудачной аутентификации
      _navigateToMain(User.guest());
    }

    setState(() => _isLoading = false);
  }

  void _navigateToMain(User user) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MainScreen(user: user)),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _testConnection());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.fromARGB(255, 255, 126, 126), Color.fromARGB(255, 219, 52, 211)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Логотип
                      Image.asset(
                        'assets/logo.png',
                        height: 80,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.school,
                          size: 80,
                          color: Color.fromARGB(255, 249, 109, 193),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Заголовок
                      const Text(
                        'IT-Школа: Образовательный проект',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 191, 42, 221),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),

                      // Поле логина
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: 'Логин',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Введите логин';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Поле пароля
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Пароль (любой для демо)',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Введите пароль';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      // Кнопка входа
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 255, 63, 233),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'ВОЙТИ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 10),

                      // Деморежим информация
                      const Text(
                        'Для демо-режима используйте:',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: const [
                          Chip(
                            label: Text('it_school_admin'),
                            backgroundColor: Colors.green,
                            labelStyle: TextStyle(color: Colors.white),
                          ),
                          Chip(
                            label: Text('track_teacher'),
                            backgroundColor: Colors.blue,
                            labelStyle: TextStyle(color: Colors.white),
                          ),
                          Chip(
                            label: Text('school_volunteer'),
                            backgroundColor: Colors.orange,
                            labelStyle: TextStyle(color: Colors.white),
                          ),
                          Chip(
                            label: Text('it_participant'),
                            backgroundColor: Colors.purple,
                            labelStyle: TextStyle(color: Colors.white),
                          ),
                          Chip(
                            label: Text('Любой пароль'),
                            backgroundColor: Colors.grey,
                            labelStyle: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // Кнопка проверки подключения
                      TextButton(
                        onPressed: _testConnection,
                        child: Text(
                          _connectionError
                              ? 'Ошибка подключения к БД'
                              : 'Проверить подключение к БД',
                          style: TextStyle(
                            color: _connectionError ? Colors.red : Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    PostgresService.closeConnection();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}