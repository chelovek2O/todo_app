import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Список дел',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthWrapper(),
    );
  }
}

// AuthWrapper для проверки авторизации
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() async {
    final isLoggedIn = await _authService.isLoggedIn();
    setState(() {
      _isLoading = false;
    });
    
    if (!isLoggedIn && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return const TodoList();
  }
}

// Сервис авторизации
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  Map<String, dynamic>? _userData;

  Future<File> get _userFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/user_data.json');
  }

  Future<void> login(String name, String email) async {
    _userData = {
      'name': name,
      'email': email,
      'loginTime': DateTime.now().toString(),
    };
    await _saveUserData();
  }

  Future<void> logout() async {
    _userData = null;
    final file = await _userFile;
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<bool> isLoggedIn() async {
    if (_userData != null) return true;
    await _loadUserData();
    return _userData != null;
  }

  Future<void> _loadUserData() async {
    try {
      final file = await _userFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        _userData = json.decode(contents);
      }
    } catch (e) {
      print('Ошибка загрузки пользователя: $e');
    }
  }

  Future<void> _saveUserData() async {
    try {
      final file = await _userFile;
      await file.writeAsString(json.encode(_userData));
    } catch (e) {
      print('Ошибка сохранения пользователя: $e');
    }
  }

  String? get userName => _userData?['name'];
  String? get userEmail => _userData?['email'];
}

// Экран входа !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final AuthService _authService = AuthService();

  void _login() async {
    if (_nameController.text.trim().isEmpty || _emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля')),
      );
      return;
    }

    await _authService.login(
      _nameController.text.trim(),
      _emailController.text.trim(),
    );
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TodoList()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Ваше имя',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _login,
              child: const Text('Войти'),
            ),
          ],
        ),
      ),
    );
  }
}

// Главный экран со списком дел !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
class TodoList extends StatefulWidget {
  const TodoList({super.key});

  @override
  State<TodoList> createState() => _TodoListState();
}

class _TodoListState extends State<TodoList> {
  final List<Map<String, dynamic>> _todos = [];
  final TextEditingController _controller = TextEditingController();
  final AuthService _authService = AuthService();
  bool _showCompleted = true;
  String _selectedFont = 'OpenSans';
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    _loadCounter();
    _loadTodos();
  }

  // счетчик !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  
  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/counter.txt');
  }

 
  Future<void> _loadCounter() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        setState(() {
          _counter = int.tryParse(contents) ?? 0;
        });
      }
    } catch (e) {
      print('Ошибка загрузки счетчика: $e');
    }
  }

  Future<void> _saveCounter() async {
    try {
      final file = await _localFile;
      await file.writeAsString('$_counter');
    } catch (e) {
      print('Ошибка сохранения счетчика: $e');
    }
  }


  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    _saveCounter();
  }

  
  void _resetCounter() {
    setState(() {
      _counter = 0;
    });
    _saveCounter();
  }
// заметки !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
  void _loadTodos() {
    
    setState(() {
      _todos.addAll([
        {'text': 'Пример заметки 1', 'done': false},
        {'text': 'Пример заметки 2', 'done': true},
      ]);
    });
  }

  void _addTodo() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _todos.add({'text': _controller.text.trim(), 'done': false});
    });
    _controller.clear();
    Navigator.pop(context);
  }

  void _deleteTodo(int index) => setState(() => _todos.removeAt(index));

  void _toggleTodo(int index) => setState(() => _todos[index]['done'] = !_todos[index]['done']);

  void _editTodo(int index) {
    _controller.text = _todos[index]['text'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Редактировать', style: TextStyle(fontFamily: _selectedFont)),
        content: TextField(controller: _controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Отмена', style: TextStyle(fontFamily: _selectedFont))),
          ElevatedButton(
            onPressed: () {
              if (_controller.text.trim().isNotEmpty) {
                setState(() => _todos[index]['text'] = _controller.text.trim());
                _controller.clear();
                Navigator.pop(context);
              }
            },
            child: Text('Сохранить', style: TextStyle(fontFamily: _selectedFont)),
          ),
        ],
      ),
    );
  }

  void _showAddDialog() {
    _controller.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Новая задача', style: TextStyle(fontFamily: _selectedFont)),
        content: TextField(controller: _controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Отмена', style: TextStyle(fontFamily: _selectedFont))),
          ElevatedButton(onPressed: _addTodo, child: Text('Добавить', style: TextStyle(fontFamily: _selectedFont))),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выход'),
        content: const Text('Вы уверены, что хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              await _authService.logout();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredTodos {
    return _showCompleted ? _todos : _todos.where((todo) => !todo['done']).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Список дел', style: TextStyle(fontFamily: _selectedFont)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Выйти',
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'OpenSans', child: Text('Обычный шрифт')),
              const PopupMenuItem(value: 'Pacifico', child: Text('Красивый шрифт')),
            ],
            onSelected: (value) => setState(() => _selectedFont = value),
          ),
          IconButton(
            icon: Icon(_showCompleted ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _showCompleted = !_showCompleted),
          ),
        ],
      ),
      body: Column(
        children: [
          // Счетчик !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                
                Text(
                  'Привет, ${_authService.userName ?? "Пользователь"}!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                    fontFamily: _selectedFont,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'СДВГ Счетчик ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: _selectedFont,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$_counter',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                    fontFamily: _selectedFont,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _incrementCounter,
                      icon: const Icon(Icons.add),
                      label: const Text('ТЫК'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: _resetCounter,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Сбросить'),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'сигмо счеткик V3',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontFamily: _selectedFont,
                  ),
                ),
              ],
            ),
          ),

          //  картинки !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
          Container(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Image.asset(
                  'assets/images/image1.jpg',
                  width: 100,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 100,
                      height: 80,
                      color: Colors.blue[100],
                      child: const Icon(Icons.photo, color: Colors.blue),
                    );
                  },
                ),
                Image.asset(
                  'assets/images/image2.jpg',
                  width: 100,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 100,
                      height: 80,
                      color: Colors.green[100],
                      child: const Icon(Icons.photo, color: Colors.green),
                    );
                  },
                ),
                Image.asset(
                  'assets/images/image3.jpg',
                  width: 100,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 100,
                      height: 80,
                      color: Colors.orange[100],
                      child: const Icon(Icons.photo, color: Colors.orange),
                    );
                  },
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Заголовок !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Мои заметки',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: _selectedFont,
              ),
            ),
          ),
          
          // Список !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
          Expanded(
            child: _filteredTodos.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.checklist, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Нет заметок',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = _filteredTodos[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: Checkbox(
                            value: todo['done'],
                            onChanged: (value) => _toggleTodo(_todos.indexOf(todo)),
                          ),
                          title: Text(
                            todo['text'],
                            style: TextStyle(
                              fontFamily: _selectedFont,
                              decoration: todo['done'] ? TextDecoration.lineThrough : null,
                              color: todo['done'] ? Colors.grey : null,
                            ),
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                              const PopupMenuItem(value: 'delete', child: Text('Удалить')),
                            ],
                            onSelected: (value) {
                              final i = _todos.indexOf(todo);
                              if (value == 'edit') _editTodo(i);
                              if (value == 'delete') _deleteTodo(i);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}