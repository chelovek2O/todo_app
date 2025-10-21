import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Список дел',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TodoList(),
    );
  }
}

class TodoList extends StatefulWidget {
  const TodoList({super.key});

  @override
  State<TodoList> createState() => _TodoListState();
}

class _TodoListState extends State<TodoList> {
  final List<Map<String, dynamic>> _todos = [];
  final TextEditingController _controller = TextEditingController();
  bool _showCompleted = true;
  String _selectedFont = 'OpenSans';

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

  List<Map<String, dynamic>> get _filteredTodos {
    return _showCompleted ? _todos : _todos.where((todo) => !todo['done']).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Список дел', style: TextStyle(fontFamily: _selectedFont)),
        actions: [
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
          // 3 простые картинки в ряд
          Container(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Картинка 1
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
                // Картинка 2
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
                // Картинка 3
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
          
          // Список задач
          Expanded(
            child: _filteredTodos.isEmpty
                ? const Center(
                    child: Text(
                      'Нет задач',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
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